#!/usr/bin/env bash
set -euo pipefail

ORIGINAL_SHA256=0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765
ORIGINAL_FILE_SIZE=6291456
EXPECTED_DOL_SHA256=7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e
REFERENCE_APPLOADER_SHA256=b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3
REFERENCE_BI2_SHA256=e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c
FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='tmd-test [KBPP01].wbfs'
WIT_URL=https://wit.wiimm.de/download/wit-v3.05a-r8638-x86_64.tar.gz
WIT_SHA256=df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f

usage() {
	printf 'Brug: %s USB_MONTERINGSSTI [APPLOADER_SHA256 [BI2_SHA256]]\n' "$0"
	printf '%s\n' 'Destinationsfilen skal være BI2testen med referenceparret og TMDsystemversion IOS 21.'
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
	printf '%s\n' 'Genoprettelsen returnerer til BI2testen umiddelbart før TMDtesten. Ældre sikkerhedskopier bevares uændret.'
	printf '%s\n' 'Den lokale testfil og donorindholdet versionsstyres ikke.'
	printf '%s\n' 'Fysiske trin, som scriptet ikke kan udføre:'
	printf '%s\n' '1. Afmonter USBdrevet sikkert fra computeren.'
	printf '%s\n' '2. Sæt USBdrevet i Nintendo Wii.'
	printf '%s\n' '3. Start USBLoader GX, og åbn spiloversigten med WBFSfiler.'
	printf '%s\n' '4. Vælg konceptbevis [KBPP01].wbfs, og tryk START. Åbn ikke Homebrew Launcher.'
	printf '%s\n' '5. Tryk ikke på HOME under testen. Notér den sidste synlige linje, og om Sekunder stiger.'
	printf '%s\n' 'Resultattolkning:'
	printf '%s\n' '- Sekunder stiger: TMDsystemversion IOS 53 sammen med det beholdte apploader/BI2par tillader discstart. TMDens IOSfelt er dermed et hovedspor.'
	printf '%s\n' '- Ingen tekst: Heller ikke TMDændringen er tilstrækkelig. Ticket og signering, cIOS samt DOLens discmiljø skal derefter undersøges isoleret.'
	printf '%s\n' '- Stop ved TRIN 2: WPAD VENTER: Fejlen peger på WPAD_Init() i discmiljøet.'
	printf '%s\n' '- TRIN 2: WPAD OK vises, men Sekunder står stille: Fejlen peger på den efterfølgende løkke i discmiljøet.'
	printf '%s\n' 'En vellykket destinationsprøve beviser start med den ændrede TMD, ikke en fuldt uafhængig åben startkæde.'
}

write_restore_script() {
	local backup_dir=$1
	cat > "$backup_dir/gendan.sh" <<'RESTORE'
#!/usr/bin/env bash
set -euo pipefail

FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='tmd-test [KBPP01].wbfs'
BACKUP_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
WBFS_DIR=$(CDPATH= cd -- "$BACKUP_DIR/.." && pwd)
BACKUP="$BACKUP_DIR/$FILENAME"
DESTINATION="$WBFS_DIR/$FILENAME"
TEST_COPY="$BACKUP_DIR/$TEST_FILENAME"
EXPECTED_BASE=$(cat "$BACKUP_DIR/tmd-base.sha256")
EXPECTED_TEST=$(cat "$BACKUP_DIR/tmd-test.sha256")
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

for command_name in cat cp dirname mv sha256sum sync; do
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
	CURRENT_SHA256=$(hash_file "$DESTINATION")
	if [[ "$CURRENT_SHA256" == "$EXPECTED_BASE" ]]; then
		restored=1
		printf 'BI2testen før TMDtesten er allerede genoprettet: %s\n' "$DESTINATION"
		exit 0
	fi
	if [[ "$CURRENT_SHA256" != "$EXPECTED_TEST" ]]; then
		printf '%s\n' 'Destinationen er ændret siden testen. Genoprettelse er stoppet.' >&2
		exit 1
	fi
	if [[ -e "$TEST_COPY" ]]; then
		if [[ ! -f "$TEST_COPY" || "$(hash_file "$TEST_COPY")" != "$EXPECTED_TEST" ]]; then
			printf 'Testkopien er ændret: %s\n' "$TEST_COPY" >&2
			exit 1
		fi
	else
		mv -- "$DESTINATION" "$TEST_COPY"
	fi
fi

cp -- "$BACKUP" "$DESTINATION"
sync "$DESTINATION"
if [[ "$(hash_file "$DESTINATION")" != "$EXPECTED_BASE" ]]; then
	printf '%s\n' 'Den genoprettede fils SHA256 er forkert.' >&2
	exit 1
fi
restored=1
printf 'BI2testen før TMDtesten er genoprettet: %s\n' "$DESTINATION"
if [[ -f "$TEST_COPY" ]]; then
	printf 'Den afprøvede WBFS er bevaret: %s\n' "$TEST_COPY"
fi
RESTORE
}

if [[ $# -lt 1 || $# -gt 3 ]]; then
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
EXPECTED_APPLOADER_SHA256=${2:-$REFERENCE_APPLOADER_SHA256}
EXPECTED_BI2_SHA256=${3:-$REFERENCE_BI2_SHA256}
if [[ ! "$EXPECTED_APPLOADER_SHA256" =~ ^[0-9a-f]{64}$ || ! "$EXPECTED_BI2_SHA256" =~ ^[0-9a-f]{64}$ ]]; then
	printf '%s\n' 'Referencekontrolsummerne skal bestå af 64 små hexadecimale tegn.' >&2
	exit 2
fi

TEMPORARY=$(mktemp -d /tmp/voxelibre-tmd-XXXXXX)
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

printf '%s\n' 'Kontrollerer at destinationen er BI2testen med det forventede referencepar.'
if ! "$WIT" extract --psel DATA --files '+sys/apploader.img' --files '+sys/bi2.bin' \
	--files '+sys/main.dol' --files '+ticket.bin' --files '-*' \
	"$DESTINATION" "$TEMPORARY/previous-check" >/dev/null 2>&1; then
	printf '%s\n' 'Destinationsfilens startfiler kunne ikke uddrages. Ingen filer er ændret.' >&2
	exit 1
fi
if [[ "$(hash_file "$TEMPORARY/previous-check/sys/apploader.img")" != "$EXPECTED_APPLOADER_SHA256" ]]; then
	printf '%s\n' 'Destinationsfilen har ikke den forventede referenceapploader. BI2testen skal ikke gentages; ingen filer er ændret.' >&2
	exit 1
fi
if [[ "$(hash_file "$TEMPORARY/previous-check/sys/bi2.bin")" != "$EXPECTED_BI2_SHA256" ]]; then
	printf '%s\n' 'Destinationsfilen har ikke den forventede referenceBI2. BI2testen skal ikke gentages; ingen filer er ændret.' >&2
	exit 1
fi
if ! cmp -s "$TEMPORARY/previous-check/sys/main.dol" "$TEMPORARY/original/sys/main.dol"; then
	printf '%s\n' 'Destinationsfilens DOL afviger fra den kontrollerede DOL. Ingen filer er ændret.' >&2
	exit 1
fi
if ! cmp -s "$TEMPORARY/previous-check/ticket.bin" "$TEMPORARY/original/ticket.bin"; then
	printf '%s\n' 'Destinationsfilens ticket er ændret. Common_key_index skal bevares under TMDtesten; ingen filer er ændret.' >&2
	exit 1
fi

if ! "$WIT" extract --psel DATA "$DESTINATION" "$TEMPORARY/previous" >/dev/null 2>&1; then
	printf '%s\n' 'BI2testfilen kunne ikke udpakkes. Ingen filer er ændret.' >&2
	exit 1
fi

mkdir "$TEMPORARY/compose"
cp -a "$TEMPORARY/previous/." "$TEMPORARY/compose/"
rm -f -- "$TEMPORARY/compose/setup.bat" "$TEMPORARY/compose/setup.sh" "$TEMPORARY/compose/setup.txt"

printf '%s\n' 'Ændrer kun TMDsystemversion fra IOS 21 til IOS 53 i den midlertidige kopi.'
python3 - "$TEMPORARY/compose/tmd.bin" <<'PY'
from pathlib import Path
import struct
import sys

path = Path(sys.argv[1])
data = bytearray(path.read_bytes())
signature_type = struct.unpack_from(">I", data, 0)[0]
if signature_type != 0x10001:
    raise ValueError("Uventet TMDsignaturtype")
payload = 0x140
old_version = data[payload + 0x44:payload + 0x4C]
if old_version.hex() != "0000000100000015":
    raise ValueError("TMDsystemversion er ikke IOS 21 og er måske allerede ændret")
struct.pack_into(">Q", data, payload + 0x44, 0x0000000100000035)
path.write_bytes(data)
print("Midlertidig TMDsystemversion: 0000000100000035 = IOS 53")
PY

printf '%s\n' 'Bygger og verificerer den lokale TMDtest.'
if ! "$WIT" copy --overwrite "$TEMPORARY/compose" "$TEMPORARY/tmd-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke bygges. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" verify "$TEMPORARY/tmd-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen bestod ikke WITverifikation. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" extract --psel DATA "$TEMPORARY/tmd-test.wbfs" "$TEMPORARY/test" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke udpakkes til kontrol. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

python3 - "$TEMPORARY/original" "$TEMPORARY/previous" "$TEMPORARY/test" "$WIT" \
	"$ORIGINAL_BASE" "$DESTINATION" "$TEMPORARY/tmd-test.wbfs" \
	"$EXPECTED_APPLOADER_SHA256" "$EXPECTED_BI2_SHA256" <<'PY'
import hashlib
import re
import struct
import subprocess
import sys
from pathlib import Path

original = Path(sys.argv[1])
previous = Path(sys.argv[2])
test = Path(sys.argv[3])
wit = sys.argv[4]
original_wbfs = Path(sys.argv[5])
previous_wbfs = Path(sys.argv[6])
test_wbfs = Path(sys.argv[7])
expected_apploader = sys.argv[8]
expected_bi2 = sys.argv[9]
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


def system_version(data):
    if struct.unpack_from(">I", data, 0)[0] != 0x10001:
        raise ValueError("Uventet TMDsignaturtype")
    return data[0x140 + 0x44:0x140 + 0x4C].hex()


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
    return data.group(1).lower(), int(key.group(1)), tuple(value.lower() for value in system.groups())


original_files = files(original)
previous_files = files(previous)
test_files = files(test)
if original_files.keys() != previous_files.keys() or original_files.keys() != test_files.keys():
    raise ValueError("Fillisterne afviger mellem original, BI2test og TMDtest")

original_apploader = (original / "sys/apploader.img").read_bytes()
previous_apploader = (previous / "sys/apploader.img").read_bytes()
original_bi2 = (original / "sys/bi2.bin").read_bytes()
previous_bi2 = (previous / "sys/bi2.bin").read_bytes()
if previous_apploader == original_apploader or digest(previous_apploader) != expected_apploader:
    raise ValueError("BI2testens apploader er ikke det forventede referencepar")
if previous_bi2 == original_bi2 or digest(previous_bi2) != expected_bi2:
    raise ValueError("BI2testens BI2 er ikke det forventede referencepar")

original_tmd = (original / "tmd.bin").read_bytes()
previous_tmd = (previous / "tmd.bin").read_bytes()
test_tmd = (test / "tmd.bin").read_bytes()
if system_version(original_tmd) != "0000000100000015" or system_version(previous_tmd) != "0000000100000015":
    raise ValueError("Original eller BI2test har ikke TMDsystemversion IOS 21")
if system_version(test_tmd) != "0000000100000035":
    raise ValueError("TMDtesten har ikke TMDsystemversion IOS 53")

allowed_previous_tmd = set(range(0x19A, 0x1D8)) | set(range(0x1F4, 0x208))
allowed_new_tmd = {0x18B, 0x19A, 0x19B}
if not differences(original_tmd, previous_tmd) <= allowed_previous_tmd:
    raise ValueError("BI2testens TMD afviger uden for de tidligere tilladte felter")
new_tmd_differences = differences(previous_tmd, test_tmd)
if not new_tmd_differences <= allowed_new_tmd or 0x18B not in new_tmd_differences:
    raise ValueError("TMDtesten ændrer mere end IOSbyten og WITs to afledte byte")
if previous_tmd[0x1F4:0x208] != test_tmd[0x1F4:0x208]:
    raise ValueError("TMDens indholdskontrolsum er ændret")

for relative in sorted(original_files, key=str):
    before_original = original_files[relative].read_bytes()
    before_previous = previous_files[relative].read_bytes()
    after = test_files[relative].read_bytes()
    name = str(relative)
    if name == "sys/main.dol":
        if before_original != before_previous or before_previous != after or digest(after) != expected_dol:
            raise ValueError("Den egne DOL er ændret")
    elif name == "sys/apploader.img":
        if before_previous != after:
            raise ValueError("Apploaderen er ændret under TMDtesten")
    elif name == "sys/bi2.bin":
        if before_previous != after:
            raise ValueError("BI2 er ændret under TMDtesten")
    elif name == "sys/boot.bin":
        if not differences(before_original, before_previous) <= set(range(0x420, 0x430)):
            raise ValueError("BI2testens boot.bin er ændret uden for de tidligere placeringer")
        if before_previous != after:
            raise ValueError("boot.bin er ændret under TMDtesten")
    elif name == "tmd.bin":
        continue
    elif name == "h3.bin":
        if len(before_original) != len(before_previous) or before_previous != after:
            raise ValueError("h3.bin er ændret under TMDtesten")
    elif before_original != before_previous or before_previous != after:
        raise ValueError(f"Uventet ændring i {name}")

metadata = [dump_metadata(path) for path in (original_wbfs, previous_wbfs, test_wbfs)]
if metadata[0][0] != metadata[1][0] or metadata[1][0] != metadata[2][0]:
    raise ValueError("DATAoffset er ændret")
if any(item[1] != 151 for item in metadata):
    raise ValueError("common_key_index er ændret")
if metadata[0][2] != ("00000001", "00000015") or metadata[1][2] != ("00000001", "00000015"):
    raise ValueError("Original eller BI2test har uventet TMDsystemversion")
if metadata[2][2] != ("00000001", "00000035"):
    raise ValueError("TMDtesten har uventet TMDsystemversion")

print("Sammenligning bestået: Kun TMDens IOSbyte og WITs to afledte TMDbyte er ændret fra BI2testen.")
print("DOL, apploader, BI2, boot.bin, FST, ticket, certifikat, h3, DiscID og region er byteidentiske med BI2testen.")
print(f"DATAoffset: {metadata[2][0]} (uændret)")
print(f"common_key_index: {metadata[2][1]} (uændret)")
print(f"TMDsystemversion før: {metadata[1][2][0]} {metadata[1][2][1]} = IOS 21")
print(f"TMDsystemversion efter: {metadata[2][2][0]} {metadata[2][2][1]} = IOS 53")
PY

TEST_SHA256=$(hash_file "$TEMPORARY/tmd-test.wbfs")
printf 'BI2testens SHA256: %s\n' "$CURRENT_BASE_SHA256"
printf 'TMDtestens SHA256: %s\n' "$TEST_SHA256"

backup_dir=$(mktemp -d "$WBFS_DIR/kontrol-backup-XXXXXX")
mv -- "$DESTINATION" "$backup_dir/$FILENAME"
printf '%s\n' "$CURRENT_BASE_SHA256" > "$backup_dir/tmd-base.sha256"
printf '%s\n' "$TEST_SHA256" > "$backup_dir/tmd-test.sha256"
write_restore_script "$backup_dir"
mv -- "$TEMPORARY/tmd-test.wbfs" "$DESTINATION"
sync "$DESTINATION" "$backup_dir/$FILENAME" "$backup_dir/tmd-base.sha256" "$backup_dir/tmd-test.sha256" "$backup_dir/gendan.sh"

if [[ "$(hash_file "$DESTINATION")" != "$TEST_SHA256" ]]; then
	printf '%s\n' 'Destinationsfilens SHA256 er forkert. BI2testen genoprettes.' >&2
	exit 1
fi
if [[ "$(hash_file "$backup_dir/$FILENAME")" != "$CURRENT_BASE_SHA256" ]]; then
	printf '%s\n' 'Sikkerhedskopiens SHA256 er forkert. BI2testen genoprettes.' >&2
	exit 1
fi

prepared=1
printf '%s\n' 'TMDtesten er bygget, kontrolleret og placeret på USB.'
print_next_steps "$backup_dir"
