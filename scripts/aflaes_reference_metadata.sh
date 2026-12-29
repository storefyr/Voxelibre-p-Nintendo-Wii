#!/usr/bin/env bash
set -euo pipefail

WIT_URL=https://wit.wiimm.de/download/wit-v3.05a-r8638-x86_64.tar.gz
WIT_SHA256=df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f

usage() {
	printf 'Brug: %s WBFSFIL\n' "$0"
	printf '%s\n' 'WBFSFIL skal være et kommercielt spil, som starter på destinationsmaskinellen.'
	printf '%s\n' 'Kun afledte metadata vises. Filnavn, spiltitel, DiscID og nøgler vises ikke.'
}

if [[ $# -ne 1 ]]; then
	usage >&2
	exit 2
fi

for command_name in curl tar sha256sum mktemp python3 rm dirname basename; do
	command -v "$command_name" >/dev/null || {
		printf 'Kommandoen %s mangler.\n' "$command_name" >&2
		exit 1
	}
done

if [[ ! -f $1 || ! -r $1 ]]; then
	printf '%s\n' 'Filen findes ikke eller kan ikke læses.' >&2
	usage >&2
	exit 1
fi

INPUT_DIR=$(CDPATH= cd -- "$(dirname -- "$1")" && pwd)
INPUT="$INPUT_DIR/$(basename -- "$1")"
TEMPORARY=$(mktemp -d /tmp/voxelibre-reference-XXXXXX)
cleanup() {
	rm -rf -- "$TEMPORARY"
}
trap cleanup EXIT

curl -fsSL --retry 2 "$WIT_URL" -o "$TEMPORARY/wit.tar.gz"
printf '%s  %s\n' "$WIT_SHA256" "$TEMPORARY/wit.tar.gz" | sha256sum -c --status
tar -xzf "$TEMPORARY/wit.tar.gz" -C "$TEMPORARY"
WIT="$TEMPORARY/wit-v3.05a-r8638-x86_64/bin/wit"

if ! "$WIT" extract --psel DATA \
	--files '+sys/apploader.img' --files '+sys/boot.bin' \
	--files '+sys/bi2.bin' --files '+sys/fst.bin' \
	--files '+ticket.bin' --files '+tmd.bin' --files '-*' \
	"$INPUT" "$TEMPORARY/ud" >/dev/null 2>&1; then
	printf '%s\n' 'WIT kunne ikke udtrække metadata. Kontrollér, at stien peger på en læsbar WBFSfil med en DATApartition.' >&2
	exit 1
fi

python3 - "$INPUT" "$TEMPORARY/ud" <<'PY'
import hashlib
import struct
import sys
from pathlib import Path

source = Path(sys.argv[1])
root = Path(sys.argv[2])


def be32(data, offset):
    return struct.unpack_from(">I", data, offset)[0]


def payload_and_signature(data):
    signature_type = be32(data, 0)
    layouts = {
        0x10000: (0x240, 512),
        0x10001: (0x140, 256),
    }
    if signature_type not in layouts:
        raise ValueError("Ukendt signaturtype i ticket eller TMD")
    payload_offset, signature_size = layouts[signature_type]
    if len(data) < payload_offset:
        raise ValueError("For kort signeret metadatafil")
    return data[payload_offset:], data[4:4 + signature_size]


def digest(data):
    return hashlib.sha256(data).hexdigest()


with source.open("rb") as stream:
    header = stream.read(16)
    stream.seek(0, 2)
    file_size = stream.tell()

if len(header) != 16 or header[:4] != b"WBFS":
    raise ValueError("Filen har ikke WBFSmagi")

n_hd_sec = be32(header, 4)
hd_shift = header[8]
wbfs_shift = header[9]
if not 0 <= hd_shift <= 30 or not 0 <= wbfs_shift <= 30:
    raise ValueError("Ugyldig WBFSsektorgeometri")

apploader = (root / "sys/apploader.img").read_bytes()
boot = (root / "sys/boot.bin").read_bytes()
bi2 = (root / "sys/bi2.bin").read_bytes()
fst = (root / "sys/fst.bin").read_bytes()
ticket = (root / "ticket.bin").read_bytes()
tmd = (root / "tmd.bin").read_bytes()

if len(apploader) < 0x20 or len(boot) < 0x440:
    raise ValueError("Apploader eller bootmetadata er for kort")

entry, apploader_size, trailer_size, unknown = struct.unpack_from(">4I", apploader, 0x10)
apploader_date = apploader[:16].split(b"\0", 1)[0].decode("ascii", "replace")
layout = struct.unpack_from(">8I", boot, 0x420)
ticket_payload, ticket_signature = payload_and_signature(ticket)
tmd_payload, tmd_signature = payload_and_signature(tmd)

if len(ticket_payload) < 0xB2 or len(tmd_payload) < 0x4C:
    raise ValueError("Ticket eller TMD er for kort")

common_key_index = ticket_payload[0xB1]
system_version = tmd_payload[0x44:0x4C]
ios = be32(tmd_payload, 0x48)


def danish_number(value):
    return f"{value:,}".replace(",", ".")


def signature_text(signature):
    if not any(signature):
        return "Nulstillet (falsk signering)"
    return "Ikke nulstillet (signaturfeltet indeholder data)"


print("VOXELIBRE_REFERENCE_METADATA")
print("Referenceaflæsning af den valgte WBFSfil")
print("Formål: Sammenligning med de egne konceptfiler.")
print("Dette er en aflæsning, ikke en fejlmeddelelse.")
print("Filnavn, spiltitel, DiscID og nøgler vises ikke.")
print()
print("1. APPLOADER")
print("   Apploaderen indlæser spillets hovedprogram (DOL).")
print(f"   Startadresse (entry): 0x{entry:08x}")
print(f"   Kodestørrelse (size): {danish_number(apploader_size)} byte (0x{apploader_size:x})")
print(f"   Trailerfeltets størrelse (trailer): {danish_number(trailer_size)} byte (0x{trailer_size:x})")
print(f"   Ukendt reservefelt (unknown): 0x{unknown:x}")
print(f"   Apploaderfilens størrelse: {danish_number(len(apploader))} byte")
print(f"   Dato i apploaderheaderen: {apploader_date}")
print()
print("2. TICKET, TMD OG IOS")
print("   Ticket og TMD beskriver discens identitet og IOSkrav.")
print(f"   Nøgleindeks for common key (common_key_index): {common_key_index}")
print(f"   Ticketsignaturfelt: {signature_text(ticket_signature)}")
print(f"   TMDsignaturfelt: {signature_text(tmd_signature)}")
print(f"   TMDsystemversion (system_version): {system_version.hex()}")
print(f"   IOSversion (IOS): {ios}")
print()
print("3. WBFSFILEN")
print("   WBFS er containeren, som USBloaderen læser.")
print(f"   Filstørrelse: {danish_number(file_size)} byte")
print(f"   Antal harddisksektorer (n_hd_sec): {danish_number(n_hd_sec)}")
print(f"   Harddisksektorstørrelse (hd_sektor_shift): {danish_number(1 << hd_shift)} byte (forskydning {hd_shift})")
print(f"   WBFSsektorstørrelse (wbfs_sektor_shift): {danish_number(1 << wbfs_shift)} byte (forskydning {wbfs_shift})")
print(f"   Informativ WBFSversion (wbfs_version): {header[10]}")
print(f"   Første discplads aktiv (disc_table_slot_0): {'ja' if header[12] else 'nej'} ({header[12]})")
print()
print("4. BOOTMETADATA")
print("   Disse værdier angiver placering af hovedprogram og filtabel.")
print(f"   DOLoffset (dol_offset_ord): 0x{layout[0]:x} ord (32 bit) = 0x{layout[0] * 4:x} byte")
print(f"   FSToffset (fst_offset_ord): 0x{layout[1]:x} ord (32 bit) = 0x{layout[1] * 4:x} byte")
print(f"   FSTstørrelse (fst_størrelse_ord): 0x{layout[2]:x} ord (32 bit) = {danish_number(layout[2] * 4)} byte")
print(f"   boot.bin (discheader): {danish_number(len(boot))} byte")
print(f"   bi2.bin (systeminformation): {danish_number(len(bi2))} byte")
print(f"   fst.bin (filtabel): {danish_number(len(fst))} byte")
print()
print("5. KONTROLLSUMMER FOR DE UDLÆSTE FILER")
print("   Kontrolsummerne bruges til teknisk sammenligning.")
print(f"   apploader.img: {digest(apploader)}")
print(f"   boot.bin: {digest(boot)}")
print(f"   bi2.bin: {digest(bi2)}")
print(f"   fst.bin: {digest(fst)}")
print()
print("FORKLARING")
print("   Nulstillet signaturfelt betyder falsk signering.")
print("   Ikke nulstillet betyder kun, at feltet indeholder data; scriptet verificerer ikke signaturen kryptografisk.")
print("   Nøgleindeks og placeringer er tekniske metadata, ikke fejlmeddelelser.")
print("   Ingen filer på USBlagerpinden eller indstillinger på Wii er ændret.")
PY
