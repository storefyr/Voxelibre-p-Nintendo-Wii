#!/usr/bin/env bash
set -euo pipefail

ORIGINAL_SHA256=0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765
ORIGINAL_FILE_SIZE=6291456
REFERENCE_APPLOADER_SHA256=b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3
REFERENCE_BI2_SHA256=e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c
FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='bi2-test [KBPP01].wbfs'
WIT_URL=https://wit.wiimm.de/download/wit-v3.05a-r8638-x86_64.tar.gz
WIT_SHA256=df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f

usage() {
	printf 'Brug: %s USB_MONTERINGSSTI [DONOR_WBFS [DONOR_APPLOADER_SHA256 [DONOR_BI2_SHA256]]]\n' "$0"
	printf '%s\n' 'Destinationsfilen skal være den forrige apploadertest med den oprindelige BI2.'
	printf '%s\n' 'Uden DONOR_WBFS søges der efter donorparret uden at vise filnavne.'
	printf 'Standard SHA256 for apploader: %s\n' "$REFERENCE_APPLOADER_SHA256"
	printf 'Standard SHA256 for BI2: %s\n' "$REFERENCE_BI2_SHA256"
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
	printf '%s\n' 'Genoprettelsen returnerer til tilstanden umiddelbart før BI2testen. Den ældre apploadersikkerhedskopi bevares uændret.'
	printf '%s\n' 'Donorfilens navn, spiltitel og DiscID vises ikke. Donorfilen er ikke ændret.'
	printf '%s\n' 'Donorapploaderen og donor-BI2 findes kun i den lokale testfil og versionsstyres ikke.'
	printf '%s\n' 'Fysiske trin, som scriptet ikke kan udføre:'
	printf '%s\n' '1. Afmonter USBdrevet sikkert fra computeren.'
	printf '%s\n' '2. Sæt USBdrevet i Nintendo Wii.'
	printf '%s\n' '3. Start USBLoader GX, og åbn spiloversigten med WBFSfiler.'
	printf '%s\n' '4. Vælg konceptbevis [KBPP01].wbfs, og tryk START. Åbn ikke Homebrew Launcher.'
	printf '%s\n' '5. Tryk ikke på HOME under testen. Notér den sidste synlige linje, og om Sekunder stiger.'
	printf '%s\n' 'Resultattolkning:'
	printf '%s\n' '- Sekunder stiger: Kombinationen af donorapploader og donor-BI2 tillader discstart. Samspillet mellem apploader og BI2 er dermed et hovedspor.'
	printf '%s\n' '- Ingen tekst: Heller ikke apploader/BI2parret er tilstrækkeligt. Ticket, common_key_index, cIOS og tidligere discmetadata skal derefter undersøges isoleret.'
	printf '%s\n' '- Stop ved TRIN 2: WPAD VENTER: Fejlen peger på WPAD_Init() i discmiljøet.'
	printf '%s\n' '- TRIN 2: WPAD OK vises, men Sekunder står stille: Fejlen peger på den efterfølgende løkke i discmiljøet.'
	printf '%s\n' 'En vellykket destinationsprøve beviser start med donorparret, ikke en fuldt uafhængig åben startkæde.'
}

write_restore_script() {
	local backup_dir=$1
	cat > "$backup_dir/gendan.sh" <<'RESTORE'
#!/usr/bin/env bash
set -euo pipefail

FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='bi2-test [KBPP01].wbfs'
BACKUP_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
WBFS_DIR=$(CDPATH= cd -- "$BACKUP_DIR/.." && pwd)
BACKUP="$BACKUP_DIR/$FILENAME"
DESTINATION="$WBFS_DIR/$FILENAME"
TEST_COPY="$BACKUP_DIR/$TEST_FILENAME"
EXPECTED_BASE=$(cat "$BACKUP_DIR/base.sha256")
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

if [[ ! "$EXPECTED_BASE" =~ ^[0-9a-f]{64}$ || ! "$EXPECTED_TEST" =~ ^[0-9a-f]{64}$ ]]; then
	printf '%s\n' 'En kontrolsum i sikkerhedskopien er ugyldig. Genoprettelse er stoppet.' >&2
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
printf 'Tilstanden før BI2testen er genoprettet: %s\n' "$DESTINATION"
if [[ -f "$TEST_COPY" ]]; then
	printf 'Den afprøvede WBFS er bevaret: %s\n' "$TEST_COPY"
fi
RESTORE
}

if [[ $# -lt 1 || $# -gt 4 ]]; then
	usage >&2
	exit 2
fi

for command_name in cat cmp cp curl find mktemp mv rm sha256sum stat sync tar python3 uname mkdir; do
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

CURRENT_SIZE=$(stat -c %s "$DESTINATION")
if [[ "$CURRENT_SIZE" != "$ORIGINAL_FILE_SIZE" ]]; then
	printf 'Destinationsfilens størrelse er %s byte, men %s byte blev forventet. Filen kontrolsummeres ikke, og ingen filer er ændret.\n' \
		"$CURRENT_SIZE" "$ORIGINAL_FILE_SIZE" >&2
	exit 1
fi

CURRENT_BASE_SHA256=$(hash_file "$DESTINATION")
DONOR_INPUT=${2:-}
EXPECTED_APPLOADER_SHA256=${3:-$REFERENCE_APPLOADER_SHA256}
EXPECTED_BI2_SHA256=${4:-$REFERENCE_BI2_SHA256}
if [[ ! "$EXPECTED_APPLOADER_SHA256" =~ ^[0-9a-f]{64}$ || ! "$EXPECTED_BI2_SHA256" =~ ^[0-9a-f]{64}$ ]]; then
	printf '%s\n' 'Donorens kontrolsummer skal bestå af 64 små hexadecimale tegn.' >&2
	exit 2
fi

TEMPORARY=$(mktemp -d /tmp/voxelibre-bi2-XXXXXX)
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

ORIGINAL_BASE=""
for candidate in "$DESTINATION" "$WBFS_DIR"/kontrol-backup-*/"$FILENAME"; do
	if [[ -f "$candidate" ]] && [[ "$(stat -c %s "$candidate")" == "$ORIGINAL_FILE_SIZE" ]] \
		&& [[ "$(hash_file "$candidate")" == "$ORIGINAL_SHA256" ]]; then
		ORIGINAL_BASE=$candidate
		break
	fi
done
if [[ -z "$ORIGINAL_BASE" ]]; then
	printf '%s\n' 'Den oprindelige basisfil med den forventede SHA256 findes ikke som destination eller i en sikkerhedskopi. Ingen filer er ændret.' >&2
	exit 1
fi

printf '%s\n' 'Udpakker den kontrollerede oprindelige basisfil.'
if ! "$WIT" extract --psel DATA "$ORIGINAL_BASE" "$TEMPORARY/original" >/dev/null 2>&1; then
	printf '%s\n' 'Basisfilen kunne ikke udpakkes. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

donor_dir=""
if [[ -n "$DONOR_INPUT" ]]; then
	if [[ ! -f "$DONOR_INPUT" ]]; then
		printf '%s\n' 'Den angivne donorfil findes ikke. Ingen destinationsfil er ændret.' >&2
		exit 1
	fi
	if ! "$WIT" extract --psel DATA --files '+sys/apploader.img' --files '+sys/bi2.bin' --files '-*' \
		"$DONOR_INPUT" "$TEMPORARY/donor" >/dev/null 2>&1; then
		printf '%s\n' 'Donorparret kunne ikke uddrages. Ingen destinationsfil er ændret.' >&2
		exit 1
	fi
	donor_dir="$TEMPORARY/donor"
else
	printf 'Søger efter donorparret uden at vise filnavne.\n'
	index=0
	while IFS= read -r -d '' candidate; do
		case "$candidate" in
			*'/kontrol-backup-'*) continue ;;
		esac
		index=$((index + 1))
		candidate_dir="$TEMPORARY/kandidat-$index"
		if "$WIT" extract --psel DATA --files '+sys/apploader.img' --files '+sys/bi2.bin' --files '-*' \
			"$candidate" "$candidate_dir" >/dev/null 2>&1; then
			if [[ -f "$candidate_dir/sys/apploader.img" && -f "$candidate_dir/sys/bi2.bin" \
				&& "$(hash_file "$candidate_dir/sys/apploader.img")" == "$EXPECTED_APPLOADER_SHA256" \
				&& "$(hash_file "$candidate_dir/sys/bi2.bin")" == "$EXPECTED_BI2_SHA256" ]]; then
				donor_dir=$candidate_dir
				break
			fi
		fi
	done < <(find "$WBFS_DIR" -maxdepth 4 -type f -iname '*.wbfs' -print0 2>/dev/null)
fi

if [[ -z "$donor_dir" || ! -f "$donor_dir/sys/apploader.img" || ! -f "$donor_dir/sys/bi2.bin" ]]; then
	printf '%s\n' 'Intet donorpar med de forventede kontrolsummer blev fundet. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

DONOR_APPLOADER="$donor_dir/sys/apploader.img"
DONOR_BI2="$donor_dir/sys/bi2.bin"
ACTUAL_APPLOADER_SHA256=$(hash_file "$DONOR_APPLOADER")
ACTUAL_BI2_SHA256=$(hash_file "$DONOR_BI2")
if [[ "$ACTUAL_APPLOADER_SHA256" != "$EXPECTED_APPLOADER_SHA256" || "$ACTUAL_BI2_SHA256" != "$EXPECTED_BI2_SHA256" ]]; then
	printf '%s\n' 'Donorparrets kontrolsummer afviger fra de forventede. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
printf 'Donorapploader SHA256: %s\n' "$ACTUAL_APPLOADER_SHA256"
printf 'Donor-BI2 SHA256: %s\n' "$ACTUAL_BI2_SHA256"
printf '%s\n' 'Donorfilens navn, spiltitel og DiscID vises ikke.'

printf '%s\n' 'Kontrollerer at destinationen er den forrige apploadertest med oprindelig BI2.'
if ! "$WIT" extract --psel DATA --files '+sys/apploader.img' --files '+sys/bi2.bin' --files '+sys/main.dol' --files '-*' \
	"$DESTINATION" "$TEMPORARY/previous-check" >/dev/null 2>&1; then
	printf '%s\n' 'Destinationsfilens startfiler kunne ikke uddrages. Ingen filer er ændret.' >&2
	exit 1
fi
if ! cmp -s "$TEMPORARY/previous-check/sys/apploader.img" "$DONOR_APPLOADER"; then
	printf '%s\n' 'Destinationsfilen har ikke donorapploaderen fra den forrige test. Apploadertesten skal ikke gentages; ingen filer er ændret.' >&2
	exit 1
fi
if ! cmp -s "$TEMPORARY/previous-check/sys/bi2.bin" "$TEMPORARY/original/sys/bi2.bin"; then
	printf '%s\n' 'Destinationsfilens BI2 er allerede ændret. Ingen filer er ændret.' >&2
	exit 1
fi
if ! cmp -s "$TEMPORARY/previous-check/sys/main.dol" "$TEMPORARY/original/sys/main.dol"; then
	printf '%s\n' 'Destinationsfilens DOL afviger fra den kontrollerede DOL. Ingen filer er ændret.' >&2
	exit 1
fi

if ! "$WIT" extract --psel DATA "$DESTINATION" "$TEMPORARY/previous" >/dev/null 2>&1; then
	printf '%s\n' 'Den forrige testfil kunne ikke udpakkes. Ingen filer er ændret.' >&2
	exit 1
fi

mkdir "$TEMPORARY/compose"
cp -a "$TEMPORARY/previous/." "$TEMPORARY/compose/"
rm -f -- "$TEMPORARY/compose/setup.bat" "$TEMPORARY/compose/setup.sh" "$TEMPORARY/compose/setup.txt"
cp -- "$DONOR_BI2" "$TEMPORARY/compose/sys/bi2.bin"

printf '%s\n' 'Bygger og verificerer den lokale BI2test.'
if ! "$WIT" copy --overwrite "$TEMPORARY/compose" "$TEMPORARY/bi2-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke bygges. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" verify "$TEMPORARY/bi2-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen bestod ikke WITverifikation. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" extract --psel DATA "$TEMPORARY/bi2-test.wbfs" "$TEMPORARY/test" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke udpakkes til kontrol. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

python3 - "$TEMPORARY/original" "$TEMPORARY/previous" "$TEMPORARY/test" \
	"$DONOR_APPLOADER" "$DONOR_BI2" "$WIT" "$ORIGINAL_BASE" "$DESTINATION" "$TEMPORARY/bi2-test.wbfs" <<'PY'
import hashlib
import re
import struct
import subprocess
import sys
from pathlib import Path

original = Path(sys.argv[1])
previous = Path(sys.argv[2])
test = Path(sys.argv[3])
donor_apploader = Path(sys.argv[4])
donor_bi2 = Path(sys.argv[5])
wit = sys.argv[6]
original_wbfs = Path(sys.argv[7])
previous_wbfs = Path(sys.argv[8])
test_wbfs = Path(sys.argv[9])
ignored = {"setup.bat", "setup.sh", "setup.txt"}
expected_dol = "7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e"


def files(root):
    return {
        path.relative_to(root): path
        for path in root.rglob("*")
        if path.is_file() and path.name not in ignored
    }


def digest(data):
    return hashlib.sha256(data).hexdigest()


def differences(before, after):
    if len(before) != len(after):
        raise ValueError("En metadatafil har ændret størrelse")
    return {index for index, (left, right) in enumerate(zip(before, after)) if left != right}


def dump_metadata(path):
    result = subprocess.run(
        [wit, "dump", "-lll", str(path)],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    if result.returncode != 0:
        raise ValueError("WITdump fejlede for en af WBFSfilerne")
    text = result.stdout
    data = re.search(r"^\s*\d+\.\d+\s+DATA 0\s+([0-9a-fA-F]+)\s+\.\.", text, re.M)
    key = re.search(r"Common key index:\s*(\d+)", text)
    system = re.search(r"System version:\s*([0-9a-fA-F]+)\s+([0-9a-fA-F]+)", text)
    if not data or not key or not system:
        raise ValueError("Nødvendige discmetadata mangler i WITdump")
    return data.group(1).lower(), int(key.group(1)), system.groups()


original_files = files(original)
previous_files = files(previous)
test_files = files(test)
if original_files.keys() != previous_files.keys() or original_files.keys() != test_files.keys():
    raise ValueError("Fillisterne afviger mellem original, forrige test og ny test")

original_apploader = (original / "sys/apploader.img").read_bytes()
previous_apploader = (previous / "sys/apploader.img").read_bytes()
original_bi2 = (original / "sys/bi2.bin").read_bytes()
previous_bi2 = (previous / "sys/bi2.bin").read_bytes()
new_bi2 = donor_bi2.read_bytes()
if previous_apploader == original_apploader:
    raise ValueError("Destinationsfilen er ikke en ændret apploadertest")
if previous_apploader != donor_apploader.read_bytes():
    raise ValueError("Den forrige apploader afviger fra donorapploaderen")
if previous_bi2 != original_bi2:
    raise ValueError("Den forrige test har ikke den oprindelige BI2")
if new_bi2 == original_bi2:
    raise ValueError("Donor-BI2 er identisk med den oprindelige BI2")
if len(original_bi2) != 0x2000 or len(new_bi2) != len(original_bi2):
    raise ValueError("BI2filerne skal begge være 8192 byte")

allowed_tmd = set(range(0x19A, 0x1D8)) | set(range(0x1F4, 0x208))
for relative in sorted(original_files, key=str):
    before_original = original_files[relative].read_bytes()
    before_previous = previous_files[relative].read_bytes()
    after = test_files[relative].read_bytes()
    name = str(relative)
    if name == "sys/main.dol":
        if before_original != before_previous or before_previous != after:
            raise ValueError("Den egne DOL er ændret")
        if digest(after) != expected_dol:
            raise ValueError("Den egne DOL har uventet SHA256")
    elif name == "sys/apploader.img":
        if before_previous != after or after != donor_apploader.read_bytes():
            raise ValueError("Apploaderen er ændret under BI2testen")
    elif name == "sys/bi2.bin":
        if before_original != before_previous or after != new_bi2:
            raise ValueError("Testens BI2 afviger fra donor-BI2")
    elif name == "sys/boot.bin":
        if not differences(before_original, before_previous) <= set(range(0x420, 0x430)):
            raise ValueError("Den forrige boot.bin er ændret uden for apploaderplaceringerne")
        if before_previous != after:
            raise ValueError("boot.bin er ændret under BI2testen")
    elif name == "tmd.bin":
        if not differences(before_original, before_previous) <= allowed_tmd:
            raise ValueError("Den forrige TMD er ændret uden for fake_sign og indholdskontrolsummen")
        if not differences(before_previous, after) <= allowed_tmd:
            raise ValueError("TMD er ændret uden for fake_sign og indholdskontrolsummen under BI2testen")
    elif name == "h3.bin":
        if len(before_original) != len(before_previous) or len(before_previous) != len(after):
            raise ValueError("h3.bin har ændret størrelse")
    elif before_original != before_previous or before_previous != after:
        raise ValueError(f"Uventet ændring i {name}")

metadata = [dump_metadata(path) for path in (original_wbfs, previous_wbfs, test_wbfs)]
if metadata[0] != metadata[1] or metadata[1] != metadata[2]:
    raise ValueError("DATAoffset, common key eller IOS er ændret")

labels = [
    "debug_monitor_size",
    "simulated_memory_size",
    "argument_offset",
    "debug_flag",
    "track_location",
    "track_size",
    "country_code",
    "unknown_1",
    "unknown_2",
    "unknown_3",
    "dol_limit",
    "unknown_4",
]
original_values = struct.unpack_from(">12I", original_bi2, 0)
donor_values = struct.unpack_from(">12I", new_bi2, 0)
print("Sammenligning bestået: Den forrige fil har apploaderændringer samt afledte data, og den nye test har kun BI2ændringer samt afledte kontrolsummer.")
print("Egen DOL, apploader under BI2testen, boot.bin under BI2testen, FST, ticket, certifikat, DiscID og region er uændrede.")
print(f"DATAoffset: {metadata[0][0]} (uændret)")
print(f"common_key_index: {metadata[0][1]} (uændret)")
print(f"TMDsystemversion: {metadata[0][2][0]} {metadata[0][2][1]} (uændret)")
print(f"Oprindelig BI2 SHA256: {digest(original_bi2)}")
print(f"Donor-BI2 SHA256: {digest(new_bi2)}")
for label, own_value, donor_value in zip(labels, original_values, donor_values):
    print(f"BI2 {label}: egen 0x{own_value:08x}, donor 0x{donor_value:08x}")
PY

TEST_SHA256=$(hash_file "$TEMPORARY/bi2-test.wbfs")
printf 'Forrige testfils SHA256: %s\n' "$CURRENT_BASE_SHA256"
printf 'Ny testfils SHA256: %s\n' "$TEST_SHA256"

backup_dir=$(mktemp -d "$WBFS_DIR/kontrol-backup-XXXXXX")
mv -- "$DESTINATION" "$backup_dir/$FILENAME"
printf '%s\n' "$CURRENT_BASE_SHA256" > "$backup_dir/base.sha256"
printf '%s\n' "$TEST_SHA256" > "$backup_dir/test.sha256"
write_restore_script "$backup_dir"
mv -- "$TEMPORARY/bi2-test.wbfs" "$DESTINATION"
sync "$DESTINATION" "$backup_dir/$FILENAME" "$backup_dir/base.sha256" "$backup_dir/test.sha256" "$backup_dir/gendan.sh"

if [[ "$(hash_file "$DESTINATION")" != "$TEST_SHA256" ]]; then
	printf '%s\n' 'Destinationsfilens SHA256 er forkert. Tilstanden før BI2testen genoprettes.' >&2
	exit 1
fi
if [[ "$(hash_file "$backup_dir/$FILENAME")" != "$CURRENT_BASE_SHA256" ]]; then
	printf '%s\n' 'Sikkerhedskopiens SHA256 er forkert. Tilstanden før BI2testen genoprettes.' >&2
	exit 1
fi

prepared=1
printf '%s\n' 'BI2testen er bygget, kontrolleret og placeret på USB.'
print_next_steps "$backup_dir"
