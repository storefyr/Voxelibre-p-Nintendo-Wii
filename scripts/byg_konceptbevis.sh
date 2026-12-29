#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BUILD_ROOT="$ROOT_DIR/.bygning"
BUILD_DIR="$BUILD_ROOT/konceptbevis"
TOOLS_DIR="$BUILD_ROOT/vaerktoejer"
PACKAGE_CACHE=${VOXELIBRE_PACKAGE_CACHE:-$BUILD_ROOT/pakker}
ARTIFACT_DIR="$ROOT_DIR/artefakter"
USB_PATH=""

usage() {
	printf 'Brug: %s [--usb-sti MONTERINGSSTI]\n' "$0"
	printf '%s\n' 'Bygger og validerer konceptbevis, kontrolWBFS og to originalkontroller.'
	printf '%s\n' '--usb-sti kopierer alle fire til wbfs med DiscID i filnavnene.'
}

while [[ $# -gt 0 ]]; do
	case "$1" in
		--usb-sti)
			[[ $# -ge 2 ]] || { usage; exit 2; }
			USB_PATH=$2
			shift 2
			;;
		-h|--help)
			usage
			exit 0
			;;
		*)
			printf 'Ukendt argument: %s\n' "$1" >&2
			usage >&2
			exit 2
			;;
	esac
done

if [[ $(uname -s) != Linux || $(uname -m) != x86_64 ]]; then
	printf '%s\n' 'De fastlåste værktøjer kræver Linux x86_64.' >&2
	exit 1
fi

for command_name in curl tar zstd python3 make sha256sum; do
	command -v "$command_name" >/dev/null || {
		printf 'Manglende kommando: %s\n' "$command_name" >&2
		exit 1
	}
done

case "${VOXELIBRE_PACKAGE_ARCHIVE:-0}" in
	0|1) ;;
	*)
		printf '%s\n' 'VOXELIBRE_PACKAGE_ARCHIVE skal være 0 eller 1.' >&2
		exit 2
		;;
esac
if [[ "${VOXELIBRE_PACKAGE_ARCHIVE:-0}" == 1 && ! -r "$ROOT_DIR/scripts/pakkearkiv.tsv" ]]; then
	printf 'Pakkearkivet kan ikke læses: %s\n' "$ROOT_DIR/scripts/pakkearkiv.tsv" >&2
	exit 1
fi

if [[ -n "$USB_PATH" ]]; then
	[[ -d "$USB_PATH" ]] || {
		printf 'USBstien er ikke en mappe: %s\n' "$USB_PATH" >&2
		exit 1
	}
	USB_PATH=$(CDPATH= cd -- "$USB_PATH" && pwd)
fi

mkdir -p "$PACKAGE_CACHE"
ANY_BASE=https://pkg.devkitpro.org/packages
LINUX_BASE=https://pkg.devkitpro.org/packages/linux/x86_64
PACKAGES=(
"$LINUX_BASE/devkitppc-binutils-2.45.1-2-linux_x86_64.pkg.tar.zst|devkitppc-binutils-2.45.1-2-linux_x86_64.pkg.tar.zst|d88df32097d70e578cc1d8f9607fbf8f90e1e7c85b8caa25db1e1d19834f3eac"
"$LINUX_BASE/devkitppc-mn10200-binutils-2.24-3-linux_x86_64.pkg.tar.zst|devkitppc-mn10200-binutils-2.24-3-linux_x86_64.pkg.tar.zst|4c2242325db033b250479e0377dd3cc8309877853fa1e347e64cfdbe38f481d6"
"$LINUX_BASE/devkitppc-gcc-15.2.0-7-linux_x86_64.pkg.tar.zst|devkitppc-gcc-15.2.0-7-linux_x86_64.pkg.tar.zst|ff3407235013b0ecd9b9b345f4d24771237d32bad80d8d75b5ebe1226c526d45"
"$ANY_BASE/devkitppc-newlib-4.6.0.20260123-4-any.pkg.tar.zst|devkitppc-newlib-4.6.0.20260123-4-any.pkg.tar.zst|2c5277c6b07a5558c9fd8e631d958c6d7784860aa55f5c320cb51371bc07e21b"
"$ANY_BASE/devkitppc-rules-1.2.1-1-any.pkg.tar.zst|devkitppc-rules-1.2.1-1-any.pkg.tar.zst|0c3394da451c9dfb3b428d9d61b044eb1eafb947b2b5090ff88525f55c785278"
"$ANY_BASE/devkitppc-crtls-2.1.0-1-any.pkg.tar.zst|devkitppc-crtls-2.1.0-1-any.pkg.tar.zst|5a1144d515579eee73bb936ca36a8ea739b00d8cf32af3fa4dda21a039881bcd"
"$LINUX_BASE/general-tools-1.3.1-1-linux_x86_64.pkg.tar.zst|general-tools-1.3.1-1-linux_x86_64.pkg.tar.zst|7811c6621c43f7c13da3792828644ab3b93ff443f983f810e2afec91cac00d25"
"$LINUX_BASE/gamecube-tools-1.0.7-1-linux_x86_64.pkg.tar.zst|gamecube-tools-1.0.7-1-linux_x86_64.pkg.tar.zst|e7dea3d441f3951be336a5b52849bdabf191d7157b765b5b3a603ecf6ba233b4"
"$ANY_BASE/libogc-3.0.4-1-any.pkg.tar.zst|libogc-3.0.4-1-any.pkg.tar.zst|879f48e2686e42c54cb90ce3f9e535bd30fa304dc357bcd900fc129c06d5e584"
"https://wit.wiimm.de/download/wit-v3.05a-r8638-x86_64.tar.gz|wit-v3.05a-r8638-x86_64.tar.gz|df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f"
"https://wit.wiimm.de/download/composing-template.zip|composing-template.zip|625c83e694202048076a9f70c44bd12b95f827969ebd008b3e3c5c4763183745"
)
HACKMII_ISO_URL=https://static.hackmii.com/iso_template.iso.bz2
HACKMII_ISO_BZ2_SHA256=343fdf001de68807da1b925c952b9209a638ffec5494c87e34125c215a6a3afa
HACKMII_ISO_SHA256=afdbbaad54dcfc86bc08bcda496932422ad5a15371e032577757fb5442473ff2

fetch() {
	local url=$1
	local filename=$2
	local expected=$3
	local destination="$PACKAGE_CACHE/$filename"
	local temporary

	if [[ ! -f "$destination" ]]; then
		temporary=$(mktemp "$PACKAGE_CACHE/.hent.XXXXXX")
		printf 'Henter %s\n' "$url"
		if ! curl -fsSL --retry 2 "$url" -o "$temporary"; then
			rm -f "$temporary"
			return 1
		fi
		if ! printf '%s  %s\n' "$expected" "$temporary" | sha256sum -c --status; then
			rm -f "$temporary"
			printf 'SHA256 afviger for %s\n' "$url" >&2
			return 1
		fi
		mv "$temporary" "$destination"
	fi

	if ! printf '%s  %s\n' "$expected" "$destination" | sha256sum -c --status; then
		printf 'Mellemlagret fil har forkert SHA256: %s\n' "$destination" >&2
		return 1
	fi
}

if [[ "${VOXELIBRE_PACKAGE_ARCHIVE:-0}" == 1 ]]; then
	printf 'Midlertidig tredjepartskilde: %s\n' "$ROOT_DIR/scripts/pakkearkiv.tsv"
fi
for specification in "${PACKAGES[@]}"; do
	IFS='|' read -r url filename expected <<< "$specification"
	if [[ "${VOXELIBRE_PACKAGE_ARCHIVE:-0}" == 1 && "$filename" == *.pkg.tar.zst ]]; then
		archive_urls=()
		while IFS=$'\t' read -r archive_file archive_url; do
			if [[ "$archive_file" == "$filename" ]]; then
				archive_urls+=("$archive_url")
			fi
		done < "$ROOT_DIR/scripts/pakkearkiv.tsv"
		if [[ ${#archive_urls[@]} -ne 1 ]]; then
			printf 'Pakkearkivet skal have præcist én adresse for %s\n' "$filename" >&2
			exit 1
		fi
		url=${archive_urls[0]}
	fi
	fetch "$url" "$filename" "$expected"
done
fetch "$HACKMII_ISO_URL" iso_template.iso.bz2 "$HACKMII_ISO_BZ2_SHA256"

rm -rf "$TOOLS_DIR" "$BUILD_DIR"
mkdir -p "$TOOLS_DIR" "$BUILD_DIR" "$ARTIFACT_DIR"

for specification in "${PACKAGES[@]}"; do
	IFS='|' read -r url filename expected <<< "$specification"
	if [[ "$filename" == *.pkg.tar.zst ]]; then
		tar --warning=no-unknown-keyword --zstd -xf "$PACKAGE_CACHE/$filename" \
			-C "$TOOLS_DIR" --strip-components=2
	fi
done

tar -xzf "$PACKAGE_CACHE/wit-v3.05a-r8638-x86_64.tar.gz" -C "$TOOLS_DIR"
python3 - "$PACKAGE_CACHE/composing-template.zip" "$BUILD_DIR/skabelon" <<'PY'
import sys
import zipfile

with zipfile.ZipFile(sys.argv[1]) as archive:
    archive.extractall(sys.argv[2])
PY
python3 - "$PACKAGE_CACHE/iso_template.iso.bz2" "$BUILD_DIR/hackmii.iso" "$HACKMII_ISO_SHA256" <<'PY'
import bz2
import hashlib
import sys

digest = hashlib.sha256()
with bz2.open(sys.argv[1], "rb") as source, open(sys.argv[2], "wb") as destination:
    while True:
        block = source.read(1024 * 1024)
        if not block:
            break
        digest.update(block)
        destination.write(block)
if digest.hexdigest() != sys.argv[3]:
    raise SystemExit("SHA256 afviger for den udpakkede HackMii ISO")
PY

export DEVKITPRO="$TOOLS_DIR"
export DEVKITPPC="$TOOLS_DIR/devkitPPC"
export PATH="$TOOLS_DIR/tools/bin:$DEVKITPPC/bin:$PATH"
printf 'Anvender DEVKITPRO=%s\n' "$DEVKITPRO"
powerpc-eabi-gcc --version
export PAGER=cat
WIT="$TOOLS_DIR/wit-v3.05a-r8638-x86_64/bin/wit"

build_wbfs() {
	local source=$1
	local output=$2
	local disc_id=$3
	local title=$4
	local extraction=$5

	"$WIT" copy --overwrite --id "$disc_id" --name "$title" --region EUROPE \
		"$source" "$output"
	"$WIT" verify "$output"
	mkdir -p "$extraction"
	"$WIT" extract --overwrite "$output" "$extraction"
	python3 "$ROOT_DIR/scripts/valider_artefakter.py" \
		--dol "$source/sys/main.dol" \
		--wbfs "$output" \
		--udpakning "$extraction" \
		--skabelon "$source" \
		--id "$disc_id" \
		--titel "$title"
}

build_standard_concept_wbfs() {
	local source=$1
	local output=$2
	local extraction=$3
	local basis=$4
	local basis_extraction=$5
	local ios53="$BUILD_DIR/konceptbevis-ios53.wbfs"
	local compose_ios53="$BUILD_DIR/compose-ios53"
	local compose_key="$BUILD_DIR/compose-key"

	build_wbfs "$source" "$basis" KBPP01 konceptbevis "$basis_extraction"
	mkdir -p "$compose_ios53"
	cp -a "$basis_extraction/." "$compose_ios53/"
	rm -f -- "$compose_ios53/setup.bat" "$compose_ios53/setup.sh" "$compose_ios53/setup.txt"
	python3 - "$compose_ios53/tmd.bin" "$compose_ios53/ticket.bin" <<'PY'
from pathlib import Path
import struct
import sys

tmd_path = Path(sys.argv[1])
ticket_path = Path(sys.argv[2])
tmd = bytearray(tmd_path.read_bytes())
ticket = ticket_path.read_bytes()
if struct.unpack_from(">I", tmd, 0)[0] != 0x10001:
    raise ValueError("Uventet TMDsignaturtype")
if tmd[0x184:0x18C] != struct.pack(">II", 1, 21):
    raise ValueError("Basisfilen har ikke TMDsystemversion IOS 21")
if len(ticket) < 0x24E or ticket[0x1F1] != 151:
    raise ValueError("Basisfilen har ikke common_key_index 151")
struct.pack_into(">II", tmd, 0x184, 1, 53)
tmd_path.write_bytes(tmd)
PY
	"$WIT" copy --overwrite "$compose_ios53" "$ios53"
	"$WIT" verify "$ios53"
	mkdir -p "$compose_key"
	"$WIT" extract --overwrite "$ios53" "$compose_key"
	rm -f -- "$compose_key/setup.bat" "$compose_key/setup.sh" "$compose_key/setup.txt"
	"$WIT" copy --overwrite --common-key 0 "$compose_key" "$output"
	"$WIT" verify "$output"
	mkdir -p "$extraction"
	"$WIT" extract --overwrite "$output" "$extraction"
	python3 "$ROOT_DIR/scripts/valider_artefakter.py" \
		--dol "$source/sys/main.dol" \
		--wbfs "$output" \
		--udpakning "$extraction" \
		--skabelon "$source" \
		--basis-udpakning "$basis_extraction" \
		--id KBPP01 \
		--titel konceptbevis \
		--region EUROPE \
		--ios 53 \
		--common-key 0
	"$WIT" dump -lll "$output" | grep -E 'DATA 0[[:space:]]+f800000[[:space:]]' >/dev/null
}

build_original_wbfs() {
	local source=$1
	local output=$2
	local extraction=$3

	"$WIT" copy --overwrite "$source" "$output"
	"$WIT" verify "$output"
	mkdir -p "$extraction"
	"$WIT" extract --overwrite "$output" "$extraction"
	python3 "$ROOT_DIR/scripts/valider_artefakter.py" \
		--dol "$source/sys/main.dol" \
		--wbfs "$output" \
		--udpakning "$extraction" \
		--skabelon "$source" \
		--id TMPLTP \
		--titel "Sample Template ISO" \
		--region JAPAN
}

build_direct_pal_wbfs() {
	local source=$1
	local output=$2
	local extraction=$3
	local reference=$4

	"$WIT" copy --overwrite --region EUROPE "$source" "$output"
	"$WIT" verify "$output"
	mkdir -p "$extraction" "$reference"
	"$WIT" extract --overwrite "$output" "$extraction"
	"$WIT" extract --overwrite "$source" "$reference"
	python3 "$ROOT_DIR/scripts/valider_artefakter.py" \
		--dol "$reference/sys/main.dol" \
		--wbfs "$output" \
		--udpakning "$extraction" \
		--skabelon "$reference" \
		--id TMPLTP \
		--titel "Sample Template ISO" \
		--region EUROPE \
		--reference-udpakning "$reference" \
		--reference-region USA
	"$WIT" dump -lll "$output" | grep -E 'DATA 0[[:space:]]+50000[[:space:]]' >/dev/null
}

copy_usb() {
	local source=$1
	local destination=$2

	if [[ -e "$destination" ]] && ! cmp -s "$source" "$destination"; then
		printf 'Afviser overskrivning af en afvigende fil: %s\n' "$destination" >&2
		return 1
	fi
	cp --sparse=always "$source" "$destination"
	cmp "$source" "$destination"
	printf 'USBkopi: %s\n' "$destination"
}

make -C "$ROOT_DIR/program" clean
make -C "$ROOT_DIR/program" all
cp -a "$BUILD_DIR/skabelon/composing-template" "$BUILD_DIR/fst"
cp -a "$BUILD_DIR/skabelon/composing-template" "$BUILD_DIR/kontrol-fst"
cp -a "$BUILD_DIR/skabelon/composing-template" "$BUILD_DIR/original-fst"
cp "$ROOT_DIR/program/konceptbevis.dol" "$BUILD_DIR/fst/sys/main.dol"

build_standard_concept_wbfs "$BUILD_DIR/fst" "$BUILD_DIR/konceptbevis.wbfs" \
	"$BUILD_DIR/udpakning" "$BUILD_DIR/konceptbevis-ios21.wbfs" "$BUILD_DIR/ios21-udpakning"
build_wbfs "$BUILD_DIR/kontrol-fst" "$BUILD_DIR/kontrol.wbfs" \
	KBCP01 kontrol "$BUILD_DIR/kontrol-udpakning"
build_original_wbfs "$BUILD_DIR/original-fst" "$BUILD_DIR/original.wbfs" \
	"$BUILD_DIR/original-udpakning"
build_direct_pal_wbfs "$BUILD_DIR/hackmii.iso" "$BUILD_DIR/direkte-pal.wbfs" \
	"$BUILD_DIR/direkte-pal-udpakning" "$BUILD_DIR/hackmii-udpakning"

CONCEPT_ARTIFACT="$ARTIFACT_DIR/konceptbevis [KBPP01].wbfs"
CONTROL_ARTIFACT="$ARTIFACT_DIR/kontrol [KBCP01].wbfs"
ORIGINAL_ARTIFACT="$ARTIFACT_DIR/original [TMPLTP].wbfs"
DIRECT_PAL_ARTIFACT="$ARTIFACT_DIR/direkte-pal [TMPLTP].wbfs"
cp "$ROOT_DIR/program/konceptbevis.dol" "$ARTIFACT_DIR/konceptbevis.dol"
cp --sparse=always "$BUILD_DIR/konceptbevis.wbfs" "$CONCEPT_ARTIFACT"
cp --sparse=always "$BUILD_DIR/kontrol.wbfs" "$CONTROL_ARTIFACT"
cp --sparse=always "$BUILD_DIR/original.wbfs" "$ORIGINAL_ARTIFACT"
cp --sparse=always "$BUILD_DIR/direkte-pal.wbfs" "$DIRECT_PAL_ARTIFACT"
(
	cd "$ARTIFACT_DIR"
	sha256sum konceptbevis.dol 'konceptbevis [KBPP01].wbfs' 'kontrol [KBCP01].wbfs' 'original [TMPLTP].wbfs' 'direkte-pal [TMPLTP].wbfs' > SHA256SUMS
)

if [[ -n "$USB_PATH" ]]; then
	mkdir -p "$USB_PATH/wbfs"
	copy_usb "$CONCEPT_ARTIFACT" "$USB_PATH/wbfs/konceptbevis [KBPP01].wbfs"
	copy_usb "$CONTROL_ARTIFACT" "$USB_PATH/wbfs/kontrol [KBCP01].wbfs"
	copy_usb "$ORIGINAL_ARTIFACT" "$USB_PATH/wbfs/original [TMPLTP].wbfs"
	copy_usb "$DIRECT_PAL_ARTIFACT" "$USB_PATH/wbfs/direkte-pal [TMPLTP].wbfs"
fi

printf 'DOL: %s\n' "$ARTIFACT_DIR/konceptbevis.dol"
printf 'WBFS: %s\n' "$CONCEPT_ARTIFACT"
printf 'KontrolWBFS: %s\n' "$CONTROL_ARTIFACT"
printf 'Originalkontrol: %s\n' "$ORIGINAL_ARTIFACT"
printf 'Direkte PAL-kontrol: %s\n' "$DIRECT_PAL_ARTIFACT"
cat "$ARTIFACT_DIR/SHA256SUMS"
