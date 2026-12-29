#!/usr/bin/env bash
set -euo pipefail

FILENAME='konceptbevis [KBPP01].wbfs'
EXPECTED_SIZE=6291456
STANDARD_SHA256=aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3

usage() {
	printf 'Brug: %s USB_MONTERINGSSTI\n' "$0"
	printf '%s\n' 'Aflæser den aktuelle BI2test og dens sikkerhedskopimetadata uden ændringer.'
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

for command_name in cat dirname find sha256sum stat sort; do
	command -v "$command_name" >/dev/null || {
		printf 'Kommandoen %s mangler.\n' "$command_name" >&2
		exit 1
	}
done

if [[ ! -d "$1" ]]; then
	printf 'Stien er ikke en mappe: %s\n' "$1" >&2
	exit 1
fi

USB_PATH=$(CDPATH= cd -- "$1" && pwd)
WBFS_DIR="$USB_PATH/wbfs"
DESTINATION="$WBFS_DIR/$FILENAME"
if [[ ! -d "$WBFS_DIR" ]]; then
	printf 'Mappen wbfs findes ikke under %s.\n' "$USB_PATH" >&2
	exit 1
fi
if [[ ! -f "$DESTINATION" ]]; then
	printf 'Den kendte konceptfil findes ikke: %s\n' "$DESTINATION" >&2
	exit 1
fi

CURRENT_SIZE=$(stat -c %s "$DESTINATION")
if [[ "$CURRENT_SIZE" != "$EXPECTED_SIZE" ]]; then
	printf 'Destinationsfilens størrelse er %s byte, men %s byte blev forventet. Filen kontrolsummeres ikke.\n' \
		"$CURRENT_SIZE" "$EXPECTED_SIZE" >&2
	exit 1
fi

CURRENT_SHA256=$(hash_file "$DESTINATION")
printf 'Aktuel fil: %s\n' "$DESTINATION"
printf 'Aktuel SHA256: %s\n' "$CURRENT_SHA256"
printf 'Standardkandidatens SHA256: %s\n' "$STANDARD_SHA256"
if [[ "$CURRENT_SHA256" == "$STANDARD_SHA256" ]]; then
	printf '%s\n' 'Sammenligning: Den aktuelle fil er byteidentisk med standardkandidaten.'
else
	printf '%s\n' 'Sammenligning: Den aktuelle fil afviger fra standardkandidaten.'
fi

metadata_count=0
while IFS= read -r -d '' metadata; do
	metadata_count=$((metadata_count + 1))
	backup_dir=$(dirname "$metadata")
	test_hash=$(cat "$metadata")
	base_hash=$(cat "$backup_dir/bi2-base.sha256")
	if [[ ! "$test_hash" =~ ^[0-9a-f]{64}$ || ! "$base_hash" =~ ^[0-9a-f]{64}$ ]]; then
		printf 'Ugyldig kontrolsum i metadata: %s\n' "$backup_dir" >&2
		exit 1
	fi
	printf 'BI2sikkerhedskopi: %s\n' "$backup_dir"
	printf '  Basis SHA256: %s\n' "$base_hash"
	printf '  Test SHA256: %s\n' "$test_hash"
	if [[ "$test_hash" == "$CURRENT_SHA256" ]]; then
		printf '%s\n' '  Metadata matcher den aktuelle fil.'
	else
		printf '%s\n' '  Metadata matcher ikke den aktuelle fil.'
	fi
done < <(find "$WBFS_DIR" -maxdepth 2 -type f -name 'bi2-test.sha256' -print0 | sort -z)

if [[ "$metadata_count" -eq 0 ]]; then
	printf '%s\n' 'Ingen BI2sikkerhedskopimetadata blev fundet.'
fi
printf '%s\n' 'Aflæsningen er skrivebeskyttet. Ingen filer er ændret.'
