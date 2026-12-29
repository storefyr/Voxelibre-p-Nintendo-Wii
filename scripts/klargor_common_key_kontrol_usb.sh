#!/usr/bin/env bash
set -euo pipefail

ORIGINAL_SHA256=0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765
ORIGINAL_FILE_SIZE=6291456
EXPECTED_DOL_SHA256=7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e
REFERENCE_APPLOADER_SHA256=b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3
REFERENCE_BI2_SHA256=e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c
FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='common-key-test [KBPP01].wbfs'
WIT_URL=https://wit.wiimm.de/download/wit-v3.05a-r8638-x86_64.tar.gz
WIT_SHA256=df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f

usage() {
	printf 'Brug: %s USB_MONTERINGSSTI [APPLOADER_SHA256 [BI2_SHA256]]\n' "$0"
	printf '%s\n' 'Destinationsfilen skal være TMDtesten med referenceparret, IOS 53 og common_key_index 151.'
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
	printf '%s\n' 'Genoprettelsen returnerer til TMDtesten umiddelbart før common keytesten. Ældre sikkerhedskopier bevares uændret.'
	printf '%s\n' 'Den lokale testfil og donorindholdet versionsstyres ikke.'
	printf '%s\n' 'Fysiske trin, som scriptet ikke kan udføre:'
	printf '%s\n' '1. Afmonter USBdrevet sikkert fra computeren.'
	printf '%s\n' '2. Sæt USBdrevet i Nintendo Wii.'
	printf '%s\n' '3. Start USBLoader GX, og åbn spiloversigten med WBFSfiler.'
	printf '%s\n' '4. Vælg konceptbevis [KBPP01].wbfs, og tryk START. Åbn ikke Homebrew Launcher.'
	printf '%s\n' '5. Tryk ikke på HOME under testen. Notér den sidste synlige linje, og om Sekunder stiger.'
	printf '%s\n' 'Resultattolkning:'
	printf '%s\n' '- Sekunder stiger: common_key_index 0 sammen med det beholdte IOS 53 og referencepar tillader discstart. Nøgleindekset er dermed et hovedspor.'
	printf '%s\n' '- Ingen tekst: Heller ikke nøgleindeksændringen er tilstrækkelig. Ticket og TMDsignering, cIOS samt DOLens discmiljø skal derefter undersøges isoleret.'
	printf '%s\n' '- Stop ved TRIN 2: WPAD VENTER: Fejlen peger på WPAD_Init() i discmiljøet.'
	printf '%s\n' '- TRIN 2: WPAD OK vises, men Sekunder står stille: Fejlen peger på den efterfølgende løkke i discmiljøet.'
	printf '%s\n' 'En vellykket destinationsprøve beviser start med det ændrede nøgleindeks, ikke en fuldt uafhængig åben startkæde.'
}

write_restore_script() {
	local backup_dir=$1
	cat > "$backup_dir/gendan.sh" <<'RESTORE'
#!/usr/bin/env bash
set -euo pipefail

FILENAME='konceptbevis [KBPP01].wbfs'
TEST_FILENAME='common-key-test [KBPP01].wbfs'
BACKUP_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
WBFS_DIR=$(CDPATH= cd -- "$BACKUP_DIR/.." && pwd)
BACKUP="$BACKUP_DIR/$FILENAME"
DESTINATION="$WBFS_DIR/$FILENAME"
TEST_COPY="$BACKUP_DIR/$TEST_FILENAME"
EXPECTED_BASE=$(cat "$BACKUP_DIR/key-base.sha256")
EXPECTED_TEST=$(cat "$BACKUP_DIR/key-test.sha256")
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
		printf 'TMDtesten før common keytesten er allerede genoprettet: %s\n' "$DESTINATION"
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
printf 'TMDtesten før common keytesten er genoprettet: %s\n' "$DESTINATION"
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

TEMPORARY=$(mktemp -d /tmp/voxelibre-common-key-XXXXXX)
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

printf '%s\n' 'Kontrollerer at destinationen er TMDtesten med IOS 53 og nøgleindeks 151.'
if ! "$WIT" extract --psel DATA "$DESTINATION" "$TEMPORARY/previous" >/dev/null 2>&1; then
	printf '%s\n' 'TMDtestfilen kunne ikke udpakkes. Ingen filer er ændret.' >&2
	exit 1
fi

python3 - "$TEMPORARY/original" "$TEMPORARY/previous" \
	"$EXPECTED_APPLOADER_SHA256" "$EXPECTED_BI2_SHA256" "$EXPECTED_DOL_SHA256" <<'PY'
import hashlib
import struct
import sys
from pathlib import Path


def handle_value_error(exception_type, exception, traceback):
    if exception_type is ValueError:
        print(f"Stop: {exception}", file=sys.stderr)
    else:
        sys.__excepthook__(exception_type, exception, traceback)


sys.excepthook = handle_value_error

original = Path(sys.argv[1])
previous = Path(sys.argv[2])
expected_apploader = sys.argv[3]
expected_bi2 = sys.argv[4]
expected_dol = sys.argv[5]
ignored = {"setup.bat", "setup.sh", "setup.txt"}


def files(root):
    return {
        path.relative_to(root): path
        for path in root.rglob("*")
        if path.is_file() and path.name not in ignored
    }


def digest(data):
    return hashlib.sha256(data).hexdigest()


def system_version(data):
    if struct.unpack_from(">I", data, 0)[0] != 0x10001:
        raise ValueError("Uventet TMDsignaturtype")
    return data[0x184:0x18C].hex()


original_files = files(original)
previous_files = files(previous)
if original_files.keys() != previous_files.keys():
    raise ValueError("Fillisterne afviger mellem original og TMDtest")

original_dol = (original / "sys/main.dol").read_bytes()
previous_dol = (previous / "sys/main.dol").read_bytes()
if original_dol != previous_dol or digest(previous_dol) != expected_dol:
    raise ValueError("TMDtestens DOL er ikke den kontrollerede egne DOL")

original_apploader = (original / "sys/apploader.img").read_bytes()
previous_apploader = (previous / "sys/apploader.img").read_bytes()
original_bi2 = (original / "sys/bi2.bin").read_bytes()
previous_bi2 = (previous / "sys/bi2.bin").read_bytes()
if previous_apploader == original_apploader or digest(previous_apploader) != expected_apploader:
    raise ValueError("TMDtestens apploader er ikke den forventede reference")
if previous_bi2 == original_bi2 or digest(previous_bi2) != expected_bi2:
    raise ValueError("TMDtestens BI2 er ikke den forventede reference")

original_ticket = (original / "ticket.bin").read_bytes()
previous_ticket = (previous / "ticket.bin").read_bytes()
if original_ticket != previous_ticket:
    raise ValueError("TMDtestens ticket er ikke den oprindelige ticket")
if previous_ticket[0x1F1] != 0x97:
    raise ValueError("TMDtestens common_key_index er ikke 151")

original_tmd = (original / "tmd.bin").read_bytes()
previous_tmd = (previous / "tmd.bin").read_bytes()
if system_version(original_tmd) != "0000000100000015":
    raise ValueError("Originalen har ikke TMDsystemversion IOS 21")
if system_version(previous_tmd) != "0000000100000035":
    raise ValueError("Destinationen er ikke TMDtesten med IOS 53")

original_boot = (original / "sys/boot.bin").read_bytes()
previous_boot = (previous / "sys/boot.bin").read_bytes()
original_ticket_title = original_ticket[0x1DC:0x1E4]
original_tmd_title = original_tmd[0x18C:0x194]
original_boot_title = b"\x00\x01\x00\x00" + original_boot[:4]
previous_ticket_title = previous_ticket[0x1DC:0x1E4]
previous_tmd_title = previous_tmd[0x18C:0x194]
previous_boot_title = b"\x00\x01\x00\x00" + previous_boot[:4]
if not original_ticket_title == original_tmd_title == original_boot_title:
    raise ValueError("Originalens title IDer er ikke konsistente")
if not previous_ticket_title == previous_tmd_title == previous_boot_title:
    raise ValueError("TMDtestens title IDer er ikke konsistente")
if previous_ticket_title != original_ticket_title:
    raise ValueError("TMDtestens title ID afviger fra originalen")

print("Forudsætninger bestået: IOS 53, referencepar, egen DOL, konsistente title IDer og nøgleindeks 151.")
PY

mkdir "$TEMPORARY/compose"
cp -a "$TEMPORARY/previous/." "$TEMPORARY/compose/"
rm -f -- "$TEMPORARY/compose/setup.bat" "$TEMPORARY/compose/setup.sh" "$TEMPORARY/compose/setup.txt"

printf '%s\n' 'Ændrer kun common_key_index fra 151 til 0 og WITs afledte maskebyte i den midlertidige kopi.'
if ! "$WIT" copy --overwrite --common-key 0 "$TEMPORARY/compose" "$TEMPORARY/common-key-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke bygges. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" verify "$TEMPORARY/common-key-test.wbfs" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen bestod ikke WITverifikation. Ingen destinationsfil er ændret.' >&2
	exit 1
fi
if ! "$WIT" extract --psel DATA "$TEMPORARY/common-key-test.wbfs" "$TEMPORARY/test" >/dev/null 2>&1; then
	printf '%s\n' 'Testfilen kunne ikke udpakkes til kontrol. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

python3 - "$TEMPORARY/original" "$TEMPORARY/previous" "$TEMPORARY/test" "$WIT" \
	"$ORIGINAL_BASE" "$DESTINATION" "$TEMPORARY/common-key-test.wbfs" \
	"$EXPECTED_APPLOADER_SHA256" "$EXPECTED_BI2_SHA256" "$EXPECTED_DOL_SHA256" <<'PY'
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
previous = Path(sys.argv[2])
test = Path(sys.argv[3])
wit = sys.argv[4]
original_wbfs = Path(sys.argv[5])
previous_wbfs = Path(sys.argv[6])
test_wbfs = Path(sys.argv[7])
expected_apploader = sys.argv[8]
expected_bi2 = sys.argv[9]
expected_dol = sys.argv[10]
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
if original_files.keys() != previous_files.keys() or previous_files.keys() != test_files.keys():
    raise ValueError("Fillisterne afviger mellem original, TMDtest og common keytest")

for relative in sorted(previous_files, key=str):
    before = previous_files[relative].read_bytes()
    after = test_files[relative].read_bytes()
    name = str(relative)
    changed = differences(before, after)
    if name == "ticket.bin":
        if changed != [0x1F1, 0x24C, 0x24D]:
            raise ValueError(f"Uventede ticketændringer: {changed}")
    elif changed:
        raise ValueError(f"Uventet ændring i {name}: {changed}")

original_ticket = (original / "ticket.bin").read_bytes()
previous_ticket = (previous / "ticket.bin").read_bytes()
test_ticket = (test / "ticket.bin").read_bytes()
if original_ticket != previous_ticket:
    raise ValueError("TMDtestens ticket er ikke den oprindelige ticket")
if previous_ticket[0x1F1] != 0x97 or test_ticket[0x1F1] != 0x00:
    raise ValueError("common_key_index ændredes ikke fra 151 til 0")
if previous_ticket[0x24C:0x24E] != b"\x62\x04" or test_ticket[0x24C:0x24E] != b"\x35\x00":
    raise ValueError("WITs afledte maskebyte har uventede værdier")
if previous_ticket[0x1BF:0x1CF] != test_ticket[0x1BF:0x1CF]:
    raise ValueError("Ticketens title key er ændret")

original_tmd = (original / "tmd.bin").read_bytes()
previous_tmd = (previous / "tmd.bin").read_bytes()
test_tmd = (test / "tmd.bin").read_bytes()
if system_version(original_tmd) != "0000000100000015":
    raise ValueError("Originalen har ikke IOS 21")
if system_version(previous_tmd) != "0000000100000035" or system_version(test_tmd) != "0000000100000035":
    raise ValueError("TMDsystemversion IOS 53 er ikke bevaret")
if previous_tmd != test_tmd:
    raise ValueError("TMD er ændret under common keytesten")

original_dol = (original / "sys/main.dol").read_bytes()
previous_dol = (previous / "sys/main.dol").read_bytes()
test_dol = (test / "sys/main.dol").read_bytes()
if original_dol != previous_dol or previous_dol != test_dol or digest(test_dol) != expected_dol:
    raise ValueError("Den egne DOL er ændret")

for name, expected in (("sys/apploader.img", expected_apploader), ("sys/bi2.bin", expected_bi2)):
    before = (previous / name).read_bytes()
    after = (test / name).read_bytes()
    if before != after or digest(after) != expected:
        raise ValueError(f"Referencefilen {name} er ændret")

previous_boot = (previous / "sys/boot.bin").read_bytes()
test_boot = (test / "sys/boot.bin").read_bytes()
ticket_title = test_ticket[0x1DC:0x1E4]
tmd_title = test_tmd[0x18C:0x194]
boot_title = b"\x00\x01\x00\x00" + test_boot[:4]
if not ticket_title == tmd_title == boot_title:
    raise ValueError("Testfilens title IDer er ikke konsistente")

metadata = [dump_metadata(path) for path in (original_wbfs, previous_wbfs, test_wbfs)]
if metadata[0][0] != metadata[1][0] or metadata[1][0] != metadata[2][0]:
    raise ValueError("DATAoffset er ændret")
if metadata[0][1] != 151 or metadata[1][1] != 151 or metadata[2][1] != 0:
    raise ValueError("common_key_index har uventede værdier")
if metadata[0][2] != ("00000001", "00000015"):
    raise ValueError("Originalen har uventet TMDsystemversion")
if metadata[1][2] != ("00000001", "00000035") or metadata[2][2] != ("00000001", "00000035"):
    raise ValueError("TMDsystemversion IOS 53 er ikke bevaret")

print("Sammenligning bestået: Kun ticketens nøgleindeks og to afledte maskebyte er ændret fra TMDtesten.")
print("TMD, DOL, apploader, BI2, boot.bin, FST, certifikat, h3, DiscID og region er byteidentiske med TMDtesten.")
print("Ticketens title key samt ticket- og TMDsignaturfelterne er uændrede.")
print(f"DATAoffset: {metadata[2][0]} (uændret)")
print(f"common_key_index før: {metadata[1][1]}")
print(f"common_key_index efter: {metadata[2][1]}")
print(f"TMDsystemversion før: {metadata[1][2][0]} {metadata[1][2][1]} = IOS 53")
print(f"TMDsystemversion efter: {metadata[2][2][0]} {metadata[2][2][1]} = IOS 53")
PY

TEST_SHA256=$(hash_file "$TEMPORARY/common-key-test.wbfs")
printf 'TMDtestens SHA256: %s\n' "$CURRENT_BASE_SHA256"
printf 'Common keytestens SHA256: %s\n' "$TEST_SHA256"

backup_dir=$(mktemp -d "$WBFS_DIR/kontrol-backup-XXXXXX")
mv -- "$DESTINATION" "$backup_dir/$FILENAME"
printf '%s\n' "$CURRENT_BASE_SHA256" > "$backup_dir/key-base.sha256"
printf '%s\n' "$TEST_SHA256" > "$backup_dir/key-test.sha256"
write_restore_script "$backup_dir"
mv -- "$TEMPORARY/common-key-test.wbfs" "$DESTINATION"
sync "$DESTINATION" "$backup_dir/$FILENAME" "$backup_dir/key-base.sha256" "$backup_dir/key-test.sha256" "$backup_dir/gendan.sh"

if [[ "$(hash_file "$DESTINATION")" != "$TEST_SHA256" ]]; then
	printf '%s\n' 'Destinationsfilens SHA256 er forkert. TMDtesten genoprettes.' >&2
	exit 1
fi
if [[ "$(hash_file "$backup_dir/$FILENAME")" != "$CURRENT_BASE_SHA256" ]]; then
	printf '%s\n' 'Sikkerhedskopiens SHA256 er forkert. TMDtesten genoprettes.' >&2
	exit 1
fi

prepared=1
printf '%s\n' 'Common keytesten er bygget, kontrolleret og placeret på USB.'
print_next_steps "$backup_dir"
