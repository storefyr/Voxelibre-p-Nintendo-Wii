#!/usr/bin/env bash
set -euo pipefail

EXPECTED_SHA256=bc1e28520c1e51b40cb4fe6791b181b945b86d1c3d673210276926b8245c1374
CONTROL_URL=https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/c33e56967ba00597f36649d44f835c77e68d2831/artefakter/direkte-pal%20%5BTMPLTP%5D.wbfs

usage() {
	printf 'Brug: %s USB_MONTERINGSSTI\n' "$0"
	printf '%s\n' 'USB_MONTERINGSSTI skal være roden af det monterede USB-drev.'
	printf '%s\n' 'Roden er den mappe, som indeholder mappen wbfs.'
	printf 'Eksempel: %s /mnt/usb\n' "$0"
}

print_next_steps() {
	printf 'Kontrolfil: %s\n' "$DESTINATION"
	printf 'SHA256: %s\n' "$EXPECTED_SHA256"
	printf '%s\n' 'Fysiske trin, som scriptet ikke kan udføre:'
	printf '%s\n' '1. Afmonter USB-drevet sikkert fra computeren.'
	printf '%s\n' '2. Sæt USB-drevet i Nintendo Wii.'
	printf '%s\n' '3. Start USBLoader GX, og åbn spiloversigten med WBFSfiler.'
	printf '%s\n' '4. Vælg direkte-pal [TMPLTP].wbfs, og tryk START. Åbn ikke Homebrew Launcher.'
	printf '%s\n' 'Skriv resultatet: menu fra Homebrew Channel, sort skærm med frysning eller en fejlmeddelelse.'
}

hash_file() {
	local result
	result=$(sha256sum "$1")
	printf '%s' "${result%% *}"
}

if [[ $# -ne 1 ]]; then
	usage >&2
	exit 2
fi

for command_name in curl sha256sum mktemp mv rm sync; do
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

DESTINATION="$WBFS_DIR/direkte-pal [TMPLTP].wbfs"

if [[ -e "$DESTINATION" ]]; then
	if [[ ! -f "$DESTINATION" ]]; then
		printf 'Destinationen er ikke en almindelig fil: %s\n' "$DESTINATION" >&2
		exit 1
	fi
	ACTUAL_SHA256=$(hash_file "$DESTINATION")
	if [[ "$ACTUAL_SHA256" == "$EXPECTED_SHA256" ]]; then
		printf '%s\n' 'Kontrolfilen findes allerede med den korrekte kontrolsum.'
		print_next_steps
		exit 0
	fi
	printf 'En afvigende fil findes allerede og overskrives ikke: %s\n' "$DESTINATION" >&2
	printf 'Fundet SHA256: %s\n' "$ACTUAL_SHA256" >&2
	exit 1
fi

temporary=""
cleanup() {
	if [[ -n "$temporary" ]]; then
		rm -f -- "$temporary"
	fi
}
trap cleanup EXIT

temporary=$(mktemp "$WBFS_DIR/.kontrol-download-XXXXXX")
if ! curl -fsSL --retry 2 "$CONTROL_URL" -o "$temporary"; then
	printf '%s\n' 'Download af kontrolfilen mislykkedes. Ingen destinationsfil er ændret.' >&2
	exit 1
fi

if ! printf '%s  %s\n' "$EXPECTED_SHA256" "$temporary" | sha256sum -c --status; then
	printf '%s\n' 'Downloadens SHA256 er forkert. Den midlertidige fil slettes.' >&2
	exit 1
fi

mv -- "$temporary" "$DESTINATION"
temporary=""
sync "$DESTINATION"
ACTUAL_SHA256=$(hash_file "$DESTINATION")
if [[ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]]; then
	printf 'Destinationsfilens SHA256 er forkert: %s\n' "$ACTUAL_SHA256" >&2
	exit 1
fi

printf '%s\n' 'Download, SHA256kontrol og USBplacering er gennemført.'
print_next_steps
