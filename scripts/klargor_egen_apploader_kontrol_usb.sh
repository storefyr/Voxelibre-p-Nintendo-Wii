#!/usr/bin/env bash
set -euo pipefail

ORIGINAL_SHA256=0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765
COMMON_KEY_SHA256=392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a
ORIGINAL_FILE_SIZE=6291456
EXPECTED_DOL_SHA256=7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e
OWN_APPLOADER_SHA256=85cfe6cc33dbab76baa3164efa14c125a820c6f4de5332fd1a5f5cd6cba4dea4
OWN_BI2_SHA256=681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6
REFERENCE_APPLOADER_SHA256=b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3
REFERENCE_BI2_SHA256=e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c
FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='egen-apploader-test [KBPP01].wbfs'
WIT_URL=https://wit.wiimm.de/download/wit-v3.05a-r8638-x86_64.tar.gz
WIT_SHA256=df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f

usage() {
	printf 'Brug: %s USB_MONTERINGSSTI [COMMON_KEY_SHA256 [REFERENCE_APPLOADER_SHA256 [REFERENCE_BI2_SHA256]]]\n' "$0"
	printf '%s\n' 'Destinationsfilen skal være den vellykkede common keytest med referenceparret, IOS 53 og common_key_index 0.'
	printf 'Standard SHA256 for common keytesten: %s\n' "$COMMON_KEY_SHA256"
	printf 'Standard SHA256 for referenceapploader: %s\n' "$REFERENCE_APPLOADER_SHA256"
	printf 'Standard SHA256 for referenceBI2: %s\n' "$REFERENCE_BI2_SHA256"
	printf '%s\n' 'De valgfri kontrolsummer bruges kun til åben syntetisk validering.'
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
	printf 'Egen apploadertestens SHA256: %s\n' "$TEST_SHA256"
	printf 'Mappe med sikkerhedskopi: %s\n' "$backup_dir"
	printf 'Genopret senere med kommandoen: bash "%s/gendan.sh"\n' "$backup_dir"
	printf 'Genoprettelsen returnerer til common keytesten med SHA256 %s. Ældre sikkerhedskopier bevares uændret.\n' "$EXPECTED_COMMON_KEY_SHA256"
	printf '%s\n' 'Den lokale testfil og donorindholdet versionsstyres ikke.'
	printf '%s\n' 'Fysiske trin, som scriptet ikke kan udføre:'
	printf '%s\n' '1. Afmonter USBdrevet sikkert fra computeren.'
	printf '%s\n' '2. Sæt USBdrevet i Nintendo Wii.'
	printf '%s\n' '3. Start USBLoader GX, og åbn spiloversigten med WBFSfiler.'
	printf '%s\n' '4. Vælg konceptbevis [KBPP01].wbfs, og tryk START. Åbn ikke Homebrew Launcher.'
	printf '%s\n' '5. Tryk ikke på HOME under testen. Notér den sidste synlige linje, og om Sekunder stiger.'
	printf '%s\n' 'Resultattolkning:'
	printf '%s\n' '- Sekunder stiger: Den egne apploader fungerer med referenceBI2, IOS 53 og nøgleindeks 0. Kun apploaderafhængigheden er dermed fjernet.'
	printf '%s\n' '- Ingen tekst: Den egne apploader er ikke tilstrækkelig i denne kombination. Common keytesten skal genoprettes før en ny isoleret kontrol.'
	printf '%s\n' '- Stop ved TRIN 2: WPAD VENTER: Fejlen peger på WPAD_Init() i discmiljøet.'
	printf '%s\n' '- TRIN 2: WPAD OK vises, men Sekunder står stille: Fejlen peger på den efterfølgende løkke i discmiljøet.'
	printf '%s\n' 'ReferenceBI2 indgår stadig. En vellykket test beviser ikke en fuldt uafhængig åben startkæde.'
}

write_restore_script() {
	local backup_dir=$1
	cat > "$backup_dir/gendan.sh" <<'RESTORE'
#!/usr/bin/env bash
set -euo pipefail

FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='egen-apploader-test [KBPP01].wbfs'
BACKUP_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
WBFS_DIR=$(CDPATH= cd -- "$BACKUP_DIR/.." && pwd)
BACKUP="$BACKUP_DIR/$FILENAME"
DESTINATION="$WBFS_DIR/$FILENAME"
TEST_COPY="$BACKUP_DIR/$TEST_FILENAME"
EXPECTED_BASE=$(cat "$BACKUP_DIR/apploader-base.sha256")
EXPECTED_TEST=$(cat "$BACKUP_DIR/apploader-test.sha256")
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
		printf 'Common keytesten er allerede genoprettet: %s\n' "$DESTINATION"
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
printf 'Common keytesten er genoprettet: %s\n' "$DESTINATION"
if [[ -f "$TEST_COPY" ]]; then
	printf 'Den afprøvede WBFS er bevaret: %s\n' "$TEST_COPY"
fi
RESTORE
}

if [[ $# -lt 1 || $# -gt 4 ]]; then
	usage >&2
	exit 2
fi

for command_name in cat cp curl mktemp mv rm sha256sum stat sync tar python3 uname mkdir; do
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
EXPECTED_COMMON_KEY_SHA256=${2:-$COMMON_KEY_SHA256}
EXPECTED_APPLOADER_SHA256=${3:-$REFERENCE_APPLOADER_SHA256}
EXPECTED_BI2_SHA256=${4:-$REFERENCE_BI2_SHA256}
for expected in "$EXPECTED_COMMON_KEY_SHA256" "$EXPECTED_APPLOADER_SHA256" "$EXPECTED_BI2_SHA256"; do
	if [[ ! "$expected" =~ ^[0-9a-f]{64}$ ]]; then
		printf '%s\n' 'Kontrolsummerne skal bestå af 64 små hexadecimale tegn.' >&2
		exit 2
	fi
done
if [[ "$CURRENT_BASE_SHA256" != "$EXPECTED_COMMON_KEY_SHA256" ]]; then
	printf 'Destinationens SHA256 er %s, men den vellykkede common keytest har SHA256 %s. Ingen filer er ændret.\n' \
		"$CURRENT_BASE_SHA256" "$EXPECTED_COMMON_KEY_SHA256" >&2
	exit 1
fi

TEMPORARY=$(mktemp -d /tmp/voxelibre-egen-apploader-XXXXXX)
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

printf '%s\n' 'Kontrollerer at destinationen er den vellykkede common keytest.'
if ! "$WIT" extract --psel DATA "$DESTINATION" "$TEMPORARY/base" >/dev/null 2>&1; then
	printf '%s\n' 'Common keytestfilen kunne ikke udpakkes. Ingen filer er ændret.' >&2
	exit 1
fi

python3 - "$TEMPORARY/original" "$TEMPORARY/base" "$WIT" "$DESTINATION" \
	"$EXPECTED_APPLOADER_SHA256" "$EXPECTED_BI2_SHA256" <<'PY'
import hashlib
import re
import struct
import subprocess
import sys
from pathlib import Path


def handle_value_error(exception_type, exception, traceback):
    if exception_type is ValueError:
        print(f"Stop: {exception}", file=sys.stderr)
    else:
        sys.__excepthook__(exception_type, exception, traceback)


sys.excepthook = handle_value_error

original = Path(sys.argv[1])
base = Path(sys.argv[2])
wit = sys.argv[3]
base_wbfs = Path(sys.argv[4])
expected_apploader = sys.argv[5]
expected_bi2 = sys.argv[6]
expected_dol = "7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e"
expected_own_apploader = "85cfe6cc33dbab76baa3164efa14c125a820c6f4de5332fd1a5f5cd6cba4dea4"
expected_own_bi2 = "681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6"
ignored = {"setup.bat", "setup.sh", "setup.txt"}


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
    return [index for index, (left, right) in enumerate(zip(before, after)) if left != right]


def system_version(data):
    if struct.unpack_from(">I", data, 0)[0] != 0x10001:
        raise ValueError("Uventet TMDsignaturtype")
    return data[0x184:0x18C].hex()


def dump_metadata(path):
    result = subprocess.run(
        [wit, "dump", "-lll", str(path)],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    if result.returncode != 0:
        raise ValueError("WITdump fejlede for common keytesten")
    text = result.stdout
    data = re.search(r"^\s*\d+\.\d+\s+DATA 0\s+([0-9a-fA-F]+)\s+\.\.", text, re.M)
    key = re.search(r"Common key index:\s*(\d+)", text)
    system = re.search(r"System version:\s*([0-9a-fA-F]+)\s+([0-9a-fA-F]+)", text)
    if not data or not key or not system:
        raise ValueError("Nødvendige discmetadata mangler i WITdump")
    return data.group(1).lower(), int(key.group(1)), tuple(value.lower() for value in system.groups())


original_files = files(original)
base_files = files(base)
if original_files.keys() != base_files.keys():
    raise ValueError("Fillisterne afviger mellem original og common keytest")

original_apploader = (original / "sys/apploader.img").read_bytes()
base_apploader = (base / "sys/apploader.img").read_bytes()
if digest(original_apploader) != expected_own_apploader:
    raise ValueError("Originalens apploader er ikke den kontrollerede egne apploader")
if base_apploader == original_apploader or digest(base_apploader) != expected_apploader:
    raise ValueError("Common keytestens apploader er ikke den forventede reference")

original_bi2 = (original / "sys/bi2.bin").read_bytes()
base_bi2 = (base / "sys/bi2.bin").read_bytes()
if digest(original_bi2) != expected_own_bi2:
    raise ValueError("Originalens BI2 er ikke den kontrollerede egne BI2")
if base_bi2 == original_bi2 or digest(base_bi2) != expected_bi2:
    raise ValueError("Common keytestens BI2 er ikke den forventede reference")

original_dol = (original / "sys/main.dol").read_bytes()
base_dol = (base / "sys/main.dol").read_bytes()
if original_dol != base_dol or digest(base_dol) != expected_dol:
    raise ValueError("Common keytestens DOL er ikke den kontrollerede egne DOL")

original_ticket = (original / "ticket.bin").read_bytes()
base_ticket = (base / "ticket.bin").read_bytes()
if differences(original_ticket, base_ticket) != [0x1F1, 0x24C, 0x24D]:
    raise ValueError("Common keytestens ticket afviger mere end den dokumenterede nøgleændring")
if original_ticket[0x1F1] != 0x97 or base_ticket[0x1F1] != 0x00:
    raise ValueError("common_key_index er ikke ændret fra 151 til 0")
if original_ticket[0x24C:0x24E] != b"\x62\x04" or base_ticket[0x24C:0x24E] != b"\x35\x00":
    raise ValueError("Ticketens afledte maskebyte har uventede værdier")

original_tmd = (original / "tmd.bin").read_bytes()
base_tmd = (base / "tmd.bin").read_bytes()
if system_version(original_tmd) != "0000000100000015":
    raise ValueError("Originalen har ikke TMDsystemversion IOS 21")
if system_version(base_tmd) != "0000000100000035":
    raise ValueError("Common keytesten har ikke TMDsystemversion IOS 53")

original_boot = (original / "sys/boot.bin").read_bytes()
base_boot = (base / "sys/boot.bin").read_bytes()
original_title = original_ticket[0x1DC:0x1E4]
base_title = base_ticket[0x1DC:0x1E4]
if original_title != original_tmd[0x18C:0x194] or original_title != b"\x00\x01\x00\x00" + original_boot[:4]:
    raise ValueError("Originalens title IDer er ikke konsistente")
if base_title != base_tmd[0x18C:0x194] or base_title != b"\x00\x01\x00\x00" + base_boot[:4]:
    raise ValueError("Common keytestens title IDer er ikke konsistente")
if base_title != original_title:
    raise ValueError("Common keytestens title ID afviger fra originalen")

metadata = dump_metadata(base_wbfs)
if metadata[0] != "f800000" or metadata[1] != 0 or metadata[2] != ("00000001", "00000035"):
    raise ValueError("Common keytestens DATAoffset, nøgleindeks eller IOS er uventet")

print("Forudsætninger bestået: Vellykket common keytest, referencepar, egen DOL, IOS 53 og nøgleindeks 0.")
PY

mkdir "$TEMPORARY/compose"
cp -a "$TEMPORARY/base/." "$TEMPORARY/compose/"
rm -f -- "$TEMPORARY/compose/setup.bat" "$TEMPORARY/compose/setup.sh" "$TEMPORARY/compose/setup.txt"
cp -- "$TEMPORARY/original/sys/apploader.img" "$TEMPORARY/compose/sys/apploader.img"

printf '%s\n' 'Udskifter kun apploaderen med den kontrollerede egne version i den midlertidige kopi.'
if ! "$WIT" copy --overwrite "$TEMPORARY/compose" "$TEMPORARY/egen-apploader-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke bygges. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" verify "$TEMPORARY/egen-apploader-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen bestod ikke WITverifikation. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" extract --psel DATA "$TEMPORARY/egen-apploader-test.wbfs" "$TEMPORARY/test" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke udpakkes til kontrol. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

python3 - "$TEMPORARY/original" "$TEMPORARY/base" "$TEMPORARY/test" "$WIT" \
	"$DESTINATION" "$TEMPORARY/egen-apploader-test.wbfs" \
	"$EXPECTED_APPLOADER_SHA256" "$EXPECTED_BI2_SHA256" <<'PY'
import hashlib
import re
import struct
import subprocess
import sys
from pathlib import Path


def handle_value_error(exception_type, exception, traceback):
    if exception_type is ValueError:
        print(f"Stop: {exception}", file=sys.stderr)
    else:
        sys.__excepthook__(exception_type, exception, traceback)


sys.excepthook = handle_value_error

original = Path(sys.argv[1])
base = Path(sys.argv[2])
test = Path(sys.argv[3])
wit = sys.argv[4]
base_wbfs = Path(sys.argv[5])
test_wbfs = Path(sys.argv[6])
expected_apploader = sys.argv[7]
expected_bi2 = sys.argv[8]
expected_dol = "7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e"
expected_own_apploader = "85cfe6cc33dbab76baa3164efa14c125a820c6f4de5332fd1a5f5cd6cba4dea4"
ignored = {"setup.bat", "setup.sh", "setup.txt"}
allowed_tmd = set(range(0x19A, 0x1D8)) | set(range(0x1F4, 0x208))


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
    return data[0x184:0x18C].hex()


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
    return data.group(1).lower(), int(key.group(1)), tuple(value.lower() for value in system.groups())


def offset_text(indices):
    values = sorted(indices)
    if not values:
        return "ingen"
    ranges = []
    start = previous = values[0]
    for value in values[1:]:
        if value != previous + 1:
            ranges.append((start, previous))
            start = value
        previous = value
    ranges.append((start, previous))
    return ", ".join(
        f"0x{start:x}" if start == end else f"0x{start:x}..0x{end:x}"
        for start, end in ranges
    )


original_files = files(original)
base_files = files(base)
test_files = files(test)
if original_files.keys() != base_files.keys() or base_files.keys() != test_files.keys():
    raise ValueError("Fillisterne afviger mellem original, common keytest og apploadertest")

derived = {}
for relative in sorted(base_files, key=str):
    before = base_files[relative].read_bytes()
    after = test_files[relative].read_bytes()
    name = str(relative)
    if name == "sys/apploader.img":
        continue
    changed = differences(before, after)
    if name == "sys/boot.bin":
        if not changed <= set(range(0x420, 0x430)):
            raise ValueError("boot.bin er ændret uden for placeringsfelterne")
        derived[name] = changed
    elif name == "tmd.bin":
        if not changed <= allowed_tmd:
            raise ValueError("TMD er ændret uden for afledte felter")
        derived[name] = changed
    elif name == "h3.bin":
        if not changed <= set(range(0x00, 0x14)):
            raise ValueError("h3.bin er ændret uden for det afledte kontrolsumsområde")
        derived[name] = changed
    elif changed:
        raise ValueError(f"Uventet ændring i {name}: {offset_text(changed)}")

original_apploader = (original / "sys/apploader.img").read_bytes()
base_apploader = (base / "sys/apploader.img").read_bytes()
test_apploader = (test / "sys/apploader.img").read_bytes()
if test_apploader != original_apploader or digest(test_apploader) != expected_own_apploader:
    raise ValueError("Testens apploader er ikke den kontrollerede egne version")
if base_apploader == test_apploader or digest(base_apploader) != expected_apploader:
    raise ValueError("Udgangspunktets referenceapploader er uventet")

base_bi2 = (base / "sys/bi2.bin").read_bytes()
test_bi2 = (test / "sys/bi2.bin").read_bytes()
if base_bi2 != test_bi2 or digest(test_bi2) != expected_bi2:
    raise ValueError("ReferenceBI2 er ændret")

original_dol = (original / "sys/main.dol").read_bytes()
base_dol = (base / "sys/main.dol").read_bytes()
test_dol = (test / "sys/main.dol").read_bytes()
if original_dol != base_dol or base_dol != test_dol or digest(test_dol) != expected_dol:
    raise ValueError("Den egne DOL er ændret")

base_ticket = (base / "ticket.bin").read_bytes()
test_ticket = (test / "ticket.bin").read_bytes()
if base_ticket != test_ticket or test_ticket[0x1F1] != 0x00:
    raise ValueError("Ticket eller nøgleindeks 0 er ændret")

base_tmd = (base / "tmd.bin").read_bytes()
test_tmd = (test / "tmd.bin").read_bytes()
if system_version(base_tmd) != "0000000100000035" or system_version(test_tmd) != "0000000100000035":
    raise ValueError("TMDsystemversion IOS 53 er ikke bevaret")
if base_tmd[0x18C:0x194] != test_tmd[0x18C:0x194]:
    raise ValueError("TMDens title ID er ændret")

base_boot = (base / "sys/boot.bin").read_bytes()
test_boot = (test / "sys/boot.bin").read_bytes()
test_title = test_ticket[0x1DC:0x1E4]
if test_title != test_tmd[0x18C:0x194] or test_title != b"\x00\x01\x00\x00" + test_boot[:4]:
    raise ValueError("Testfilens title IDer er ikke konsistente")
if test_title != base_ticket[0x1DC:0x1E4]:
    raise ValueError("Testfilens title ID afviger fra common keytesten")

base_metadata = dump_metadata(base_wbfs)
test_metadata = dump_metadata(test_wbfs)
if base_metadata != test_metadata:
    raise ValueError("DATAoffset, common key eller IOS er ændret")
if test_metadata[0] != "f800000" or test_metadata[1] != 0 or test_metadata[2] != ("00000001", "00000035"):
    raise ValueError("Testfilens DATAoffset, nøgleindeks eller IOS er uventet")

if len(test_apploader) < 0x20:
    raise ValueError("Den egne apploader er for kort")
entry, size, trailer, unknown = struct.unpack_from(">4I", test_apploader, 0x10)
print("Sammenligning bestået: Kun apploaderen samt afledte placeringer og kontrolsummer er ændret.")
print("BI2, DOL, ticket, FST, certifikat, DiscID og region er byteidentiske med common keytesten.")
print(f"Afledte ændringer i boot.bin: {offset_text(derived.get('sys/boot.bin', set()))}")
print(f"Afledte ændringer i tmd.bin: {offset_text(derived.get('tmd.bin', set()))}")
print(f"Afledte ændringer i h3.bin: {offset_text(derived.get('h3.bin', set()))}")
print(f"DATAoffset: {test_metadata[0]} (uændret)")
print(f"common_key_index: {test_metadata[1]} (uændret)")
print(f"TMDsystemversion: {test_metadata[2][0]} {test_metadata[2][1]} = IOS 53 (uændret)")
print(f"Egen apploader startadresse (entry): 0x{entry:08x}")
print(f"Egen apploader kodestørrelse (size): 0x{size:x}")
print(f"Egen apploader trailerfelt (trailer): 0x{trailer:x}")
print(f"Egen apploader filstørrelse: {len(test_apploader)} byte")
print(f"Referenceapploaderens SHA256: {digest(base_apploader)}")
print(f"SHA256 for egen apploader: {digest(test_apploader)}")
PY

TEST_SIZE=$(stat -c %s "$TEMPORARY/egen-apploader-test.wbfs")
if [[ "$TEST_SIZE" != "$ORIGINAL_FILE_SIZE" ]]; then
	printf 'Testfilens størrelse er %s byte, men %s byte blev forventet. Ingen destinationsfil er ændret.\n' \
		"$TEST_SIZE" "$ORIGINAL_FILE_SIZE" >&2
	exit 1
fi

TEST_SHA256=$(hash_file "$TEMPORARY/egen-apploader-test.wbfs")
printf 'Common keytestens SHA256: %s\n' "$CURRENT_BASE_SHA256"
printf 'Egen apploadertestens SHA256: %s\n' "$TEST_SHA256"

backup_dir=$(mktemp -d "$WBFS_DIR/kontrol-backup-XXXXXX")
mv -- "$DESTINATION" "$backup_dir/$FILENAME"
printf '%s\n' "$CURRENT_BASE_SHA256" > "$backup_dir/apploader-base.sha256"
printf '%s\n' "$TEST_SHA256" > "$backup_dir/apploader-test.sha256"
write_restore_script "$backup_dir"
mv -- "$TEMPORARY/egen-apploader-test.wbfs" "$DESTINATION"
sync "$DESTINATION" "$backup_dir/$FILENAME" "$backup_dir/apploader-base.sha256" "$backup_dir/apploader-test.sha256" "$backup_dir/gendan.sh"

if [[ "$(hash_file "$DESTINATION")" != "$TEST_SHA256" ]]; then
	printf '%s\n' 'Destinationsfilens SHA256 er forkert. Common keytesten genoprettes.' >&2
	exit 1
fi
if [[ "$(hash_file "$backup_dir/$FILENAME")" != "$CURRENT_BASE_SHA256" ]]; then
	printf '%s\n' 'Sikkerhedskopiens SHA256 er forkert. Common keytesten genoprettes.' >&2
	exit 1
fi

prepared=1
printf '%s\n' 'Testen med egen apploader er bygget, kontrolleret og placeret på USB.'
print_next_steps "$backup_dir"
