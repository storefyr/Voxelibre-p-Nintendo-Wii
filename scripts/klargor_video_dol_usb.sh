#!/usr/bin/env bash
set -euo pipefail

ARTIFACT_SHA256=7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e
PREVIOUS_SHA256=7b8390443f48255f09493263ee011c034f8646ec6222743f7ce37c0ff60dc596
ARTIFACT_URL=https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/edf0dc16a74f1e2e74105393fbf124cd1a289941/artefakter/konceptbevis.dol

usage() {
	printf 'Brug: %s USB_MONTERINGSSTI\n' "$0"
	printf '%s\n' 'USB_MONTERINGSSTI skal være roden af det monterede USB-drev.'
	printf '%s\n' 'Roden skal indeholde mappen apps/konceptbevis.'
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
	printf '%s\n' 'Dette er en kontrol af den løse DOL og ikke et WBFSbevis.'
	printf '%s\n' 'Fysiske trin, som scriptet ikke kan udføre:'
	printf '%s\n' '1. Afmonter USB-drevet sikkert fra computeren.'
	printf '%s\n' '2. Sæt USB-drevet i Nintendo Wii.'
	printf '%s\n' '3. Start USBLoader GX, og åbn Homebrew Launcher.'
	printf '%s\n' '4. Vælg /konceptbevis/..., derefter boot.dol og Load.'
	printf '%s\n' '5. Tryk ikke på HOME under testen. Notér den sidste synlige linje, og om Sekunder stiger.'
	printf '%s\n' 'Resultattolkning:'
	printf '%s\n' '- Ingen tekst: Den nye DOL når heller ikke videomarkøren som løs fil.'
	printf '%s\n' '- Stop ved TRIN 2: WPAD VENTER: Fejlen peger på WPAD_Init().'
	printf '%s\n' '- TRIN 2: WPAD OK vises, men Sekunder står stille: Fejlen peger på den efterfølgende løkke.'
	printf '%s\n' '- Sekunder stiger: Den løse DOL virker, og WBFSfejlen skal findes før videomarkøren.'
}

write_restore_script() {
	local backup_dir=$1
	cat > "$backup_dir/gendan.sh" <<'RESTORE'
#!/usr/bin/env bash
set -euo pipefail

EXPECTED_PREVIOUS=7b8390443f48255f09493263ee011c034f8646ec6222743f7ce37c0ff60dc596
EXPECTED_TEST=7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e
BACKUP_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
USB_PATH=$(CDPATH= cd -- "$BACKUP_DIR/.." && pwd)
APP_DIR="$USB_PATH/apps/konceptbevis"
BACKUP="$BACKUP_DIR/boot.dol"
DESTINATION="$APP_DIR/boot.dol"
TEST_COPY="$BACKUP_DIR/video-test.dol"
temporary=""
restored=0

hash_file() {
	local result
	result=$(sha256sum "$1")
	printf '%s' "${result%% *}"
}

cleanup() {
	if [[ -n "$temporary" ]]; then
		rm -f -- "$temporary"
	fi
	if [[ "$restored" -eq 0 && -f "$TEST_COPY" && ! -e "$DESTINATION" ]]; then
		cp -- "$TEST_COPY" "$DESTINATION"
	fi
}
trap cleanup EXIT

for command_name in cp dirname mktemp mv rm sha256sum sync; do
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
	cp -- "$DESTINATION" "$TEST_COPY"
	if [[ "$(hash_file "$TEST_COPY")" != "$EXPECTED_TEST" ]]; then
		printf '%s\n' 'Testkopiens SHA256 er forkert. Genoprettelse er stoppet.' >&2
		exit 1
	fi
fi

temporary=$(mktemp "$APP_DIR/.boot-dol-restore-XXXXXX")
cp -- "$BACKUP" "$temporary"
if [[ "$(hash_file "$temporary")" != "$EXPECTED_PREVIOUS" ]]; then
	printf '%s\n' 'Den midlertidige genoprettelsesfils SHA256 er forkert.' >&2
	exit 1
fi
mv -- "$temporary" "$DESTINATION"
temporary=""
sync "$DESTINATION"
if [[ "$(hash_file "$DESTINATION")" != "$EXPECTED_PREVIOUS" ]]; then
	printf '%s\n' 'Den genoprettede fils SHA256 er forkert.' >&2
	exit 1
fi
restored=1
printf 'Den tidligere DOL er genoprettet: %s\n' "$DESTINATION"
if [[ -f "$TEST_COPY" ]]; then
	printf 'Den afprøvede DOL er bevaret: %s\n' "$TEST_COPY"
fi
RESTORE
}

if [[ $# -ne 1 ]]; then
	usage >&2
	exit 2
fi

for command_name in cat cp curl mktemp mv rm sha256sum sync; do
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

APP_DIR="$USB_PATH/apps/konceptbevis"
if [[ ! -d "$APP_DIR" ]]; then
	printf 'Mappen apps/konceptbevis findes ikke under %s.\n' "$USB_PATH" >&2
	printf '%s\n' 'Vælg roden af USB-drevet, ikke selve appmappen.' >&2
	exit 1
fi

DESTINATION="$APP_DIR/boot.dol"
if [[ ! -f "$DESTINATION" ]]; then
	printf 'Den kendte DOLfil findes ikke: %s\n' "$DESTINATION" >&2
	exit 1
fi

ACTUAL_SHA256=$(hash_file "$DESTINATION")
if [[ "$ACTUAL_SHA256" == "$ARTIFACT_SHA256" ]]; then
	printf '%s\n' 'Videokontrollens DOL findes allerede med den korrekte kontrolsum.'
	print_next_steps
	exit 0
fi

if [[ "$ACTUAL_SHA256" != "$PREVIOUS_SHA256" ]]; then
	printf 'En ukendt eller ændret DOL overskrives ikke: %s\n' "$DESTINATION" >&2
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
	if [[ "$prepared" -eq 0 && "$installed" -eq 1 && -n "$backup_dir" && -f "$backup_dir/boot.dol" ]]; then
		cp -- "$backup_dir/boot.dol" "$DESTINATION"
	fi
}
trap cleanup EXIT

printf '%s\n' 'Henter den nye DOL og kontrollerer SHA256.'
temporary=$(mktemp "$APP_DIR/.boot-dol-download-XXXXXX")
if ! curl -fsSL --retry 2 "$ARTIFACT_URL" -o "$temporary"; then
	printf '%s\n' 'Hentning af DOLkontrollen mislykkedes. Den oprindelige DOL er ikke ændret.' >&2
	exit 1
fi

if ! printf '%s  %s\n' "$ARTIFACT_SHA256" "$temporary" | sha256sum -c --status; then
	printf '%s\n' 'Hentningens SHA256 er forkert. Den midlertidige fil slettes.' >&2
	exit 1
fi

printf '%s\n' 'Opretter sikkerhedskopi og genoprettelsesscript.'
backup_dir=$(mktemp -d "$USB_PATH/kontrol-backup-XXXXXX")
cp -- "$DESTINATION" "$backup_dir/boot.dol"
if [[ "$(hash_file "$backup_dir/boot.dol")" != "$PREVIOUS_SHA256" ]]; then
	printf '%s\n' 'Sikkerhedskopiens SHA256 er forkert. Den oprindelige DOL er ikke ændret.' >&2
	exit 1
fi
write_restore_script "$backup_dir"

printf '%s\n' 'Installerer den kontrollerede DOL.'
mv -- "$temporary" "$DESTINATION"
temporary=""
installed=1
sync "$DESTINATION" "$backup_dir/boot.dol" "$backup_dir/gendan.sh"

if [[ "$(hash_file "$DESTINATION")" != "$ARTIFACT_SHA256" ]]; then
	printf '%s\n' 'Destinationsfilens SHA256 er forkert. Den tidligere DOL genoprettes.' >&2
	exit 1
fi

prepared=1
printf '%s\n' 'Hentning, SHA256kontrol, sikkerhedskopi og USBplacering er gennemført.'
print_next_steps "$backup_dir"
