#!/usr/bin/env bash
set -euo pipefail

BASE_SHA256=0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765
REFERENCE_DONOR_SHA256=b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3
FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='apploader-test [KBPP01].wbfs'
WIT_URL=https://wit.wiimm.de/download/wit-v3.05a-r8638-x86_64.tar.gz
WIT_SHA256=df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f

usage() {
	printf 'Brug: %s USB_MONTERINGSSTI [DONOR_WBFS [DONOR_APPLOADER_SHA256]]\n' "$0"
	printf '%s\n' 'Uden DONOR_WBFS søges der efter referenceapploaderen uden at vise filnavne.'
	printf 'Standard donor-SHA256: %s\n' "$REFERENCE_DONOR_SHA256"
	printf 'Eksempel: %s /mnt/usb\n' "$0"
}

hash_file() {
	local result
	result=$(sha256sum "$1")
	printf '%s' "${result%% *}"
}

print_next_steps() {
	local backup_dir=$1
	printf 'Testfil: %s\n' "$DESTINATION"
	printf 'Testfilens SHA256: %s\n' "$TEST_SHA256"
	printf 'Mappe med sikkerhedskopi: %s\n' "$backup_dir"
	printf 'Genopret senere med kommandoen: bash "%s/gendan.sh"\n' "$backup_dir"
	printf '%s\n' 'Donorfilens navn, spiltitel og DiscID vises ikke. Donorfilen er ikke ændret.'
	printf '%s\n' 'Donorapploaderen findes kun i den lokale testfil og versionsstyres ikke.'
	printf '%s\n' 'Fysiske trin, som scriptet ikke kan udføre:'
	printf '%s\n' '1. Afmonter USBdrevet sikkert fra computeren.'
	printf '%s\n' '2. Sæt USBdrevet i Nintendo Wii.'
	printf '%s\n' '3. Start USBLoader GX, og åbn spiloversigten med WBFSfiler.'
	printf '%s\n' '4. Vælg konceptbevis [KBPP01].wbfs, og tryk START. Åbn ikke Homebrew Launcher.'
	printf '%s\n' '5. Tryk ikke på HOME under testen. Notér den sidste synlige linje, og om Sekunder stiger.'
	printf '%s\n' 'Resultattolkning:'
	printf '%s\n' '- Sekunder stiger: Donorapploaderen tillader discstart. HackMiiapploaderens kompatibilitet er dermed et hovedspor.'
	printf '%s\n' '- Ingen tekst: Apploader alene er ikke tilstrækkelig. Samspillet mellem apploader og BI2 samt tidligere led skal undersøges.'
	printf '%s\n' '- Stop ved TRIN 2: WPAD VENTER: Fejlen peger på WPAD_Init() i discmiljøet.'
	printf '%s\n' '- TRIN 2: WPAD OK vises, men Sekunder står stille: Fejlen peger på den efterfølgende løkke i discmiljøet.'
	printf '%s\n' 'En vellykket destinationsprøve beviser start med donorapploader, ikke en fuldt uafhængig åben apploader.'
}

write_restore_script() {
	local backup_dir=$1
	cat > "$backup_dir/gendan.sh" <<'RESTORE'
#!/usr/bin/env bash
set -euo pipefail

EXPECTED_BASE=0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765
FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='apploader-test [KBPP01].wbfs'
BACKUP_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
WBFS_DIR=$(CDPATH= cd -- "$BACKUP_DIR/.." && pwd)
BACKUP="$BACKUP_DIR/$FILENAME"
DESTINATION="$WBFS_DIR/$FILENAME"
TEST_COPY="$BACKUP_DIR/$TEST_FILENAME"
EXPECTED_TEST=$(cat "$BACKUP_DIR/test.sha256")
restored=0

hash_file() {
	local result
	result=$(sha256sum "$1")
	printf '%s' "${result%% *}"
}

cleanup() {
	local status=$?
	set +e
	if [[ "$restored" -eq 0 && -f "$TEST_COPY" && ! -e "$DESTINATION" ]]; then
		mv -- "$TEST_COPY" "$DESTINATION"
	fi
	return "$status"
}
trap cleanup EXIT

for command_name in cat dirname mv sha256sum sync; do
	command -v "$command_name" >/dev/null || {
		printf 'Kommandoen %s mangler.\n' "$command_name" >&2
		exit 1
	}
done

if [[ ! "$EXPECTED_TEST" =~ ^[0-9a-f]{64}$ ]]; then
	printf '%s\n' 'Testfilens kontrolsum er ugyldig. Genoprettelse er stoppet.' >&2
	exit 1
fi

if [[ ! -f "$BACKUP" ]]; then
	printf 'Sikkerhedskopifilen findes ikke: %s\n' "$BACKUP" >&2
	exit 1
fi

if [[ "$(hash_file "$BACKUP")" != "$EXPECTED_BASE" ]]; then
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
if [[ "$(hash_file "$DESTINATION")" != "$EXPECTED_BASE" ]]; then
	printf '%s\n' 'Den genoprettede fils SHA256 er forkert.' >&2
	exit 1
fi
restored=1
printf 'Den tidligere koncept-WBFS er genoprettet: %s\n' "$DESTINATION"
if [[ -f "$TEST_COPY" ]]; then
	printf 'Den afprøvede WBFS er bevaret: %s\n' "$TEST_COPY"
fi
RESTORE
}

if [[ $# -lt 1 || $# -gt 3 ]]; then
	usage >&2
	exit 2
fi

for command_name in cat cp curl find mktemp mv rm sha256sum sync tar python3 uname; do
	command -v "$command_name" >/dev/null || {
		printf 'Kommandoen %s mangler. Installér den, og kør scriptet igen.\n' "$command_name" >&2
		exit 1
	}
done

if [[ $(uname -s) != Linux || $(uname -m) != x86_64 ]]; then
	printf '%s\n' 'Den fastlåste WITversion kræver Linux x86_64.' >&2
	exit 1
fi

if [[ ! -d "$1" ]]; then
	printf 'Stien er ikke en mappe: %s\n' "$1" >&2
	usage >&2
	exit 1
fi

USB_PATH=$(CDPATH= cd -- "$1" && pwd)
if [[ "$USB_PATH" == / ]]; then
	printf '%s\n' 'Rodmappen / kan ikke bruges som USBmonteringspunkt.' >&2
	exit 1
fi

WBFS_DIR="$USB_PATH/wbfs"
if [[ ! -d "$WBFS_DIR" ]]; then
	printf 'Mappen wbfs findes ikke under %s.\n' "$USB_PATH" >&2
	exit 1
fi

DESTINATION="$WBFS_DIR/$FILENAME"
if [[ ! -f "$DESTINATION" ]]; then
	printf 'Den kendte konceptfil findes ikke: %s\n' "$DESTINATION" >&2
	exit 1
fi

ACTUAL_BASE_SHA256=$(hash_file "$DESTINATION")
if [[ "$ACTUAL_BASE_SHA256" != "$BASE_SHA256" ]]; then
	printf 'Basisfilen har uventet SHA256: %s\n' "$ACTUAL_BASE_SHA256" >&2
	printf 'Forventet SHA256: %s\n' "$BASE_SHA256" >&2
	printf '%s\n' 'Ingen filer er ændret.' >&2
	exit 1
fi

DONOR_INPUT=${2:-}
EXPECTED_DONOR_SHA256=${3:-$REFERENCE_DONOR_SHA256}
if [[ ! "$EXPECTED_DONOR_SHA256" =~ ^[0-9a-f]{64}$ ]]; then
	printf '%s\n' 'Donorens SHA256 skal bestå af 64 små hexadecimale tegn.' >&2
	exit 2
fi

TEMPORARY=$(mktemp -d /tmp/voxelibre-apploader-XXXXXX)
backup_dir=""
prepared=0
TEST_SHA256=""
cleanup() {
	local status=$?
	set +e
	rm -rf -- "$TEMPORARY"
	if [[ "$prepared" -eq 0 && -n "$backup_dir" && -f "$backup_dir/$FILENAME" ]]; then
		if [[ -f "$DESTINATION" ]]; then
			mv -- "$DESTINATION" "$backup_dir/$TEST_FILENAME"
		fi
		if [[ ! -e "$DESTINATION" ]]; then
			mv -- "$backup_dir/$FILENAME" "$DESTINATION"
		fi
	fi
	return "$status"
}
trap cleanup EXIT

printf '%s\n' 'Henter og kontrollerer den fastlåste WITversion.'
curl -fsSL --retry 2 "$WIT_URL" -o "$TEMPORARY/wit.tar.gz"
printf '%s  %s\n' "$WIT_SHA256" "$TEMPORARY/wit.tar.gz" | sha256sum -c --status
tar -xzf "$TEMPORARY/wit.tar.gz" -C "$TEMPORARY"
WIT="$TEMPORARY/wit-v3.05a-r8638-x86_64/bin/wit"

printf '%s\n' 'Udpakker den egne basis-WBFS til sammenligning.'
if ! "$WIT" extract --psel DATA "$DESTINATION" "$TEMPORARY/base" >/dev/null 2>&1; then
	printf '%s\n' 'Basisfilen kunne ikke udpakkes. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

donor_apploader=""
if [[ -n "$DONOR_INPUT" ]]; then
	if [[ ! -f "$DONOR_INPUT" ]]; then
		printf '%s\n' 'Den angivne donorfil findes ikke. Ingen destinationsfil er ændret.' >&2
		exit 1
	fi
	if ! "$WIT" extract --psel DATA --files '+sys/apploader.img' --files '-*' \
		"$DONOR_INPUT" "$TEMPORARY/donor" >/dev/null 2>&1; then
		printf '%s\n' 'Donorapploaderen kunne ikke uddrages. Ingen destinationsfil er ændret.' >&2
		exit 1
	fi
	donor_apploader="$TEMPORARY/donor/sys/apploader.img"
	ACTUAL_DONOR_SHA256=$(hash_file "$donor_apploader")
	if [[ "$ACTUAL_DONOR_SHA256" != "$EXPECTED_DONOR_SHA256" ]]; then
		printf 'Donorapploaderens SHA256 er %s, men %s blev forventet.\n' \
			"$ACTUAL_DONOR_SHA256" "$EXPECTED_DONOR_SHA256" >&2
		printf '%s\n' 'Ingen destinationsfil er ændret.' >&2
		exit 1
	fi
else
	printf 'Søger efter donorapploader med SHA256 %s. Filnavne vises ikke.\n' "$EXPECTED_DONOR_SHA256"
	index=0
	while IFS= read -r -d '' candidate; do
		case "$candidate" in
			*'/kontrol-backup-'*) continue ;;
		esac
		index=$((index + 1))
		candidate_dir="$TEMPORARY/kandidat-$index"
		if "$WIT" extract --psel DATA --files '+sys/apploader.img' --files '-*' \
			"$candidate" "$candidate_dir" >/dev/null 2>&1; then
			candidate_apploader="$candidate_dir/sys/apploader.img"
			if [[ -f "$candidate_apploader" && "$(hash_file "$candidate_apploader")" == "$EXPECTED_DONOR_SHA256" ]]; then
				donor_apploader="$candidate_apploader"
				break
			fi
		fi
	done < <(find "$WBFS_DIR" -maxdepth 4 -type f -iname '*.wbfs' -print0 2>/dev/null)
	if [[ -z "$donor_apploader" ]]; then
		printf 'Ingen donorapploader med SHA256 %s blev fundet.\n' "$EXPECTED_DONOR_SHA256" >&2
		printf '%s\n' 'Ingen destinationsfil er ændret.' >&2
		exit 1
	fi
fi

DONOR_SHA256=$(hash_file "$donor_apploader")
printf 'Donorapploader fundet med SHA256 %s. Filnavn og titel vises ikke.\n' "$DONOR_SHA256"

mkdir "$TEMPORARY/compose"
cp -a "$TEMPORARY/base/." "$TEMPORARY/compose/"
rm -f -- "$TEMPORARY/compose/setup.bat" "$TEMPORARY/compose/setup.sh" "$TEMPORARY/compose/setup.txt"
cp -- "$donor_apploader" "$TEMPORARY/compose/sys/apploader.img"

printf '%s\n' 'Bygger og verificerer den lokale A/Btest for apploader.'
if ! "$WIT" copy --overwrite "$TEMPORARY/compose" "$TEMPORARY/apploader-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke bygges. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" verify "$TEMPORARY/apploader-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen bestod ikke WITverifikation. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" extract --psel DATA "$TEMPORARY/apploader-test.wbfs" "$TEMPORARY/test" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke udpakkes til kontrol. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

python3 - "$TEMPORARY/base" "$TEMPORARY/test" "$donor_apploader" "$WIT" "$DESTINATION" "$TEMPORARY/apploader-test.wbfs" <<'PY'
import hashlib
import re
import struct
import subprocess
import sys
from pathlib import Path

base = Path(sys.argv[1])
test = Path(sys.argv[2])
donor = Path(sys.argv[3])
wit = sys.argv[4]
base_wbfs = Path(sys.argv[5])
test_wbfs = Path(sys.argv[6])
ignored = {"setup.bat", "setup.sh", "setup.txt"}
allowed_changes = {"sys/apploader.img", "sys/boot.bin", "tmd.bin", "h3.bin"}


def files(root):
    return {
        path.relative_to(root): path
        for path in root.rglob("*")
        if path.is_file() and path.name not in ignored
    }


def digest(data):
    return hashlib.sha256(data).hexdigest()


def dump_metadata(path):
    result = subprocess.run(
        [wit, "dump", "-lll", str(path)],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    if result.returncode != 0:
        raise ValueError("WITdump fejlede for basis- eller testfilen")
    text = result.stdout
    data = re.search(r"^\s*\d+\.\d+\s+DATA 0\s+([0-9a-fA-F]+)\s+\.\.", text, re.M)
    key = re.search(r"Common key index:\s*(\d+)", text)
    system = re.search(r"System version:\s*([0-9a-fA-F]+)\s+([0-9a-fA-F]+)", text)
    if not data or not key or not system:
        raise ValueError("Nødvendige discmetadata mangler i WITdump")
    return data.group(1).lower(), int(key.group(1)), system.groups()


base_files = files(base)
test_files = files(test)
if base_files.keys() != test_files.keys():
    raise ValueError("Fillisten afviger mellem basis- og testfilen")

for relative in sorted(base_files, key=str):
    before = base_files[relative].read_bytes()
    after = test_files[relative].read_bytes()
    name = str(relative)
    if name == "sys/apploader.img":
        if after != donor.read_bytes():
            raise ValueError("Testens apploader afviger fra donorapploaderen")
    elif name == "sys/main.dol":
        if after != before:
            raise ValueError("Den egne DOL er ændret")
        if digest(after) != "7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e":
            raise ValueError("Den egne DOL har uventet SHA256")
    elif name == "sys/boot.bin":
        differences = {index for index, (left, right) in enumerate(zip(before, after)) if left != right}
        if len(before) != len(after) or not differences <= set(range(0x420, 0x430)):
            raise ValueError("boot.bin er ændret uden for placeringsfelterne")
    elif name == "tmd.bin":
        differences = {index for index, (left, right) in enumerate(zip(before, after)) if left != right}
        allowed = set(range(0x19A, 0x1D8)) | set(range(0x1F4, 0x208))
        if len(before) != len(after) or not differences <= allowed:
            raise ValueError("TMD er ændret uden for fake_sign og indholdskontrolsummen")
    elif name in allowed_changes:
        continue
    elif before != after:
        raise ValueError(f"Uventet ændring i {name}")

base_metadata = dump_metadata(base_wbfs)
test_metadata = dump_metadata(test_wbfs)
if base_metadata != test_metadata:
    raise ValueError("DATAoffset, common key eller IOS er ændret")

apploader = donor.read_bytes()
if len(apploader) < 0x20:
    raise ValueError("Donorapploaderen er for kort")
entry, size, trailer, unknown = struct.unpack_from(">4I", apploader, 0x10)
print("Sammenligning bestået: Egen DOL, BI2, FST, ticket, certifikat, DiscID og region er uændrede.")
print("Tilladte afvigelser er kun apploader samt afledte placeringer og kontrolsumsdata.")
print(f"DATAoffset: {base_metadata[0]} (uændret)")
print(f"common_key_index: {base_metadata[1]} (uændret)")
print(f"TMDsystemversion: {base_metadata[2][0]} {base_metadata[2][1]} (uændret)")
print(f"Donorapploader entry: 0x{entry:08x}")
print(f"Donorapploader size: 0x{size:x}")
print(f"Donorapploader trailer: 0x{trailer:x}")
print(f"Donorapploader filstørrelse: {len(apploader)} byte")
print(f"Donorapploader SHA256: {digest(apploader)}")
PY

TEST_SHA256=$(hash_file "$TEMPORARY/apploader-test.wbfs")
printf 'Testfilens SHA256: %s\n' "$TEST_SHA256"

backup_dir=$(mktemp -d "$WBFS_DIR/kontrol-backup-XXXXXX")
mv -- "$DESTINATION" "$backup_dir/$FILENAME"
printf '%s\n' "$TEST_SHA256" > "$backup_dir/test.sha256"
write_restore_script "$backup_dir"
mv -- "$TEMPORARY/apploader-test.wbfs" "$DESTINATION"
sync "$DESTINATION" "$backup_dir/$FILENAME" "$backup_dir/test.sha256" "$backup_dir/gendan.sh"

if [[ "$(hash_file "$DESTINATION")" != "$TEST_SHA256" ]]; then
	printf '%s\n' 'Destinationsfilens SHA256 er forkert. Basisfilen genoprettes.' >&2
	exit 1
fi
if [[ "$(hash_file "$backup_dir/$FILENAME")" != "$BASE_SHA256" ]]; then
	printf '%s\n' 'Sikkerhedskopiens SHA256 er forkert. Basisfilen genoprettes.' >&2
	exit 1
fi

prepared=1
printf '%s\n' 'A/Btesten for apploader er bygget, kontrolleret og placeret på USB.'
print_next_steps "$backup_dir"
