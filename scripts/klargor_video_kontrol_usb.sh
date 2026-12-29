#!/usr/bin/env bash
set -euo pipefail

ARTIFACT_SHA256=0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765
PREVIOUS_SHA256=e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec
ARTIFACT_URL=https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/edf0dc16a74f1e2e74105393fbf124cd1a289941/artefakter/konceptbevis%20%5BKBPP01%5D.wbfs
FILENAME='konceptbevis [KBPP01].wbfs'

usage() {
	printf 'Brug: %s USB_MONTERINGSSTI\n' "$0"
	printf '%s\n' 'USB_MONTERINGSSTI skal være roden af det monterede USB-drev.'
	printf '%s\n' 'Roden er den mappe, som indeholder mappen wbfs.'
	printf 'Eksempel: %s /mnt/usb\n' "$0"
}

hash_file() {
	local result
	result=$(sha256sum "$1")
	printf '%s' "${result%% *}"
}

print_next_steps() {
	local backup_dir=${1:-}
	printf 'Kontrolfil: %s\n' "$DESTINATION"
	printf 'SHA256: %s\n' "$ARTIFACT_SHA256"
	if [[ -n "$backup_dir" ]]; then
		printf 'Mappe med sikkerhedskopi: %s\n' "$backup_dir"
		printf 'Genopret senere med kommandoen: bash "%s/gendan.sh"\n' "$backup_dir"
	fi
	printf '%s\n' 'Fysiske trin, som scriptet ikke kan udføre:'
	printf '%s\n' '1. Afmonter USB-drevet sikkert fra computeren.'
	printf '%s\n' '2. Sæt USB-drevet i Nintendo Wii.'
	printf '%s\n' '3. Start USBLoader GX, og åbn spiloversigten med WBFSfiler.'
	printf '%s\n' '4. Vælg konceptbevis [KBPP01].wbfs, og tryk START. Åbn ikke Homebrew Launcher.'
	printf '%s\n' '5. Tryk ikke på HOME under testen. Notér den sidste synlige linje, og om Sekunder stiger.'
	printf '%s\n' 'Resultattolkning:'
	printf '%s\n' '- Ingen tekst: Fejlen opstår før videomarkøren.'
	printf '%s\n' '- Stop ved TRIN 2: WPAD VENTER: Fejlen peger på WPAD_Init().'
	printf '%s\n' '- TRIN 2: WPAD OK vises, men Sekunder står stille: Fejlen peger på den efterfølgende løkke.'
	printf '%s\n' '- Sekunder stiger: WBFSstarten og den isolerede videoinitialisering virker.'
}

write_restore_script() {
	local backup_dir=$1
	cat > "$backup_dir/gendan.sh" <<'RESTORE'
#!/usr/bin/env bash
set -euo pipefail

EXPECTED_PREVIOUS=e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec
EXPECTED_TEST=0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765
FILENAME='konceptbevis [KBPP01].wbfs'
BACKUP_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
WBFS_DIR=$(CDPATH= cd -- "$BACKUP_DIR/.." && pwd)
BACKUP="$BACKUP_DIR/$FILENAME"
DESTINATION="$WBFS_DIR/$FILENAME"
TEST_COPY="$BACKUP_DIR/video-test [KBPP01].wbfs"
restored=0

hash_file() {
	local result
	result=$(sha256sum "$1")
	printf '%s' "${result%% *}"
}

cleanup() {
	if [[ "$restored" -eq 0 && -f "$TEST_COPY" && ! -e "$DESTINATION" ]]; then
		mv -- "$TEST_COPY" "$DESTINATION"
	fi
}
trap cleanup EXIT

for command_name in sha256sum mv sync; do
	command -v "$command_name" >/dev/null || {
		printf 'Kommandoen %s mangler.\n' "$command_name" >&2
		exit 1
	}
done

if [[ ! -f "$BACKUP" ]]; then
	printf 'Sikkerhedskopifilen findes ikke: %s\n' "$BACKUP" >&2
	exit 1
fi

if [[ "$(hash_file "$BACKUP")" != "$EXPECTED_PREVIOUS" ]]; then
	printf '%s\n' 'Sikkerhedskopifilens SHA256 er forkert. Genoprettelse er stoppet.' >&2
	exit 1
fi

if [[ -e "$DESTINATION" ]]; then
	if [[ ! -f "$DESTINATION" ]]; then
		printf 'Destinationen er ikke en almindelig fil: %s\n' "$DESTINATION" >&2
		exit 1
	fi
	if [[ "$(hash_file "$DESTINATION")" != "$EXPECTED_TEST" ]]; then
		printf '%s\n' 'Destinationen er ændret siden testen. Genoprettelse er stoppet.' >&2
		exit 1
	fi
	if [[ -e "$TEST_COPY" ]]; then
		printf 'Testkopien findes allerede: %s\n' "$TEST_COPY" >&2
		exit 1
	fi
	mv -- "$DESTINATION" "$TEST_COPY"
fi

mv -- "$BACKUP" "$DESTINATION"
sync "$DESTINATION"
if [[ "$(hash_file "$DESTINATION")" != "$EXPECTED_PREVIOUS" ]]; then
	printf '%s\n' 'Den genoprettede fils SHA256 er forkert.' >&2
	exit 1
fi
restored=1
printf 'Den tidligere koncept-WBFS er genoprettet: %s\n' "$DESTINATION"
if [[ -f "$TEST_COPY" ]]; then
	printf 'Den afprøvede WBFS er bevaret: %s\n' "$TEST_COPY"
fi
RESTORE
	chmod +x "$backup_dir/gendan.sh"
}

if [[ $# -ne 1 ]]; then
	usage >&2
	exit 2
fi

for command_name in curl sha256sum mktemp mv rm sync chmod; do
	command -v "$command_name" >/dev/null || {
		printf 'Kommandoen %s mangler. Installér den, og kør scriptet igen.\n' "$command_name" >&2
		exit 1
	}
done

if [[ ! -d "$1" ]]; then
	printf 'Stien er ikke en mappe: %s\n' "$1" >&2
	usage >&2
	exit 1
fi

USB_PATH=$(CDPATH= cd -- "$1" && pwd)
if [[ "$USB_PATH" == / ]]; then
	printf '%s\n' 'Rodmappen / kan ikke bruges som USB-monteringspunkt.' >&2
	exit 1
fi

WBFS_DIR="$USB_PATH/wbfs"
if [[ ! -d "$WBFS_DIR" ]]; then
	printf 'Mappen wbfs findes ikke under %s.\n' "$USB_PATH" >&2
	printf '%s\n' 'Vælg roden af USB-drevet, ikke selve wbfs-mappen.' >&2
	exit 1
fi

DESTINATION="$WBFS_DIR/$FILENAME"
if [[ ! -f "$DESTINATION" ]]; then
	printf 'Den kendte konceptfil findes ikke: %s\n' "$DESTINATION" >&2
	exit 1
fi

ACTUAL_SHA256=$(hash_file "$DESTINATION")
if [[ "$ACTUAL_SHA256" == "$ARTIFACT_SHA256" ]]; then
	printf '%s\n' 'Videokontrollen findes allerede med den korrekte kontrolsum.'
	print_next_steps
	exit 0
fi

if [[ "$ACTUAL_SHA256" != "$PREVIOUS_SHA256" ]]; then
	printf 'En ukendt eller ændret fil overskrives ikke: %s\n' "$DESTINATION" >&2
	printf 'Fundet SHA256: %s\n' "$ACTUAL_SHA256" >&2
	printf 'Forventet tidligere SHA256: %s\n' "$PREVIOUS_SHA256" >&2
	exit 1
fi

temporary=""
backup_dir=""
installed=0
prepared=0
cleanup() {
	if [[ -n "$temporary" ]]; then
		rm -f -- "$temporary"
	fi
	if [[ "$prepared" -eq 0 && -n "$backup_dir" && -f "$backup_dir/$FILENAME" ]]; then
		if [[ "$installed" -eq 1 && -f "$DESTINATION" ]]; then
			rm -f -- "$DESTINATION"
		fi
		if [[ ! -e "$DESTINATION" ]]; then
			mv -- "$backup_dir/$FILENAME" "$DESTINATION"
		fi
	fi
}
trap cleanup EXIT

temporary=$(mktemp "$WBFS_DIR/.video-kontrol-download-XXXXXX")
if ! curl -fsSL --retry 2 "$ARTIFACT_URL" -o "$temporary"; then
	printf '%s\n' 'Hentning af videokontrollen mislykkedes. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

if ! printf '%s  %s\n' "$ARTIFACT_SHA256" "$temporary" | sha256sum -c --status; then
	printf '%s\n' 'Hentningens SHA256 er forkert. Den midlertidige fil slettes.' >&2
	exit 1
fi

backup_dir=$(mktemp -d "$WBFS_DIR/kontrol-backup-XXXXXX")
write_restore_script "$backup_dir"
mv -- "$DESTINATION" "$backup_dir/$FILENAME"
mv -- "$temporary" "$DESTINATION"
temporary=""
installed=1
sync "$DESTINATION" "$backup_dir/$FILENAME" "$backup_dir/gendan.sh"

if [[ "$(hash_file "$DESTINATION")" != "$ARTIFACT_SHA256" ]]; then
	printf '%s\n' 'Destinationsfilens SHA256 er forkert. Den tidligere fil genoprettes.' >&2
	exit 1
fi

if [[ "$(hash_file "$backup_dir/$FILENAME")" != "$PREVIOUS_SHA256" ]]; then
	printf '%s\n' 'Sikkerhedskopifilens SHA256 er forkert. Den tidligere fil genoprettes.' >&2
	exit 1
fi

prepared=1
printf '%s\n' 'Hentning, SHA256kontrol, sikkerhedskopi og USBplacering er gennemført.'
print_next_steps "$backup_dir"
