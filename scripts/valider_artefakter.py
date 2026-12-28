#!/usr/bin/env python3
import argparse
import struct
from pathlib import Path


def require(condition, message):
    if not condition:
        raise ValueError(message)


def validate_dol(data):
    require(len(data) >= 0x100, "DOLfilen er kortere end headeren")
    words = struct.unpack(">57I", data[:228])
    offsets = words[0:18]
    addresses = words[18:36]
    sizes = words[36:54]
    bss_address = words[54]
    entry_point = words[56]
    section_count = 0
    entry_valid = False

    for index, (offset, address, size) in enumerate(zip(offsets, addresses, sizes)):
        if size == 0:
            continue
        section_count += 1
        require(offset >= 0x100, f"Afsnit {index} overlapper DOLheaderen")
        require(offset % 32 == 0, f"Afsnit {index} har ujusteret filoffset")
        require(address % 32 == 0, f"Afsnit {index} har ujusteret adresse")
        require(offset + size <= len(data), f"Afsnit {index} rækker ud over filen")
        if address != 0:
            require(address & 0x80000000, f"Afsnit {index} ligger under 2 GiB")
            require(address <= 0x81200000, f"Afsnit {index} ligger over apploadergrænsen")
        if index < 7 and address <= entry_point < address + size:
            entry_valid = True

    require(section_count > 0, "DOLfilen har ingen indlæste afsnit")
    require(not bss_address or bss_address & 0x80000000, "BSS ligger under 2 GiB")
    require(entry_valid, "Startpunktet ligger ikke i et tekstafsnit")
    return entry_point, section_count


def validate_wbfs(data):
    require(len(data) >= 1024, "WBFSfilen er for kort")
    require(data[:4] == b"WBFS", "WBFSmagien mangler")
    sector_shift = data[8]
    require(7 <= sector_shift <= 16, "WBFSsektorstørrelsen er ugyldig")
    sector_size = 1 << sector_shift
    require(len(data) % sector_size == 0, "WBFSfilen er ikke sektorjusteret")
    return sector_size


def validate_disc(extracted, expected_id, expected_title, expected_region):
    header = (extracted / "disc/header.bin").read_bytes()
    region = (extracted / "disc/region.bin").read_bytes()
    boot = (extracted / "sys/boot.bin").read_bytes()
    region_codes = {"JAPAN": 0, "USA": 1, "EUROPE": 2, "KOREA": 3}
    require(len(header) >= 0x60, "Discheaderen er for kort")
    require(header[:6] == expected_id.encode("ascii"), f"DiscID er ikke {expected_id}")
    require(boot[:6] == expected_id.encode("ascii"), f"BootID er ikke {expected_id}")
    title = header[0x20:0x60].rstrip(b"\0").decode("ascii")
    require(title == expected_title, f"Disctitlen er ikke {expected_title}")
    require(boot[0x20:0x60].rstrip(b"\0").decode("ascii") == title,
        "Disc og boot har forskellige titler")
    require(len(region) == 32, "Regionsfeltet har forkert længde")
    require(expected_region in region_codes, f"Ukendt region {expected_region}")
    require(struct.unpack(">I", region[:4])[0] == region_codes[expected_region],
        f"Regionen er ikke {expected_region}")
    return title


def validate_reference(extracted, reference):
    ignored_names = {"setup.bat", "setup.sh", "setup.txt"}

    def files(root):
        return {
            path.relative_to(root): path
            for path in root.rglob("*")
            if path.is_file() and path.name not in ignored_names
        }

    extracted_files = files(extracted)
    reference_files = files(reference)
    require(extracted_files.keys() == reference_files.keys(),
        "Fillisten afviger fra referenceudpakkingen")
    for relative in sorted(extracted_files, key=str):
        if relative == Path("disc/region.bin"):
            continue
        require(extracted_files[relative].read_bytes() == reference_files[relative].read_bytes(),
            f"Uventet ændring i {relative}")


def run(args):
    require((args.reference_udpakning is None) == (args.reference_region is None),
        "Referenceudpakning og referenceregion skal angives sammen")
    dol_data = args.dol.read_bytes()
    wbfs_data = args.wbfs.read_bytes()
    entry_point, section_count = validate_dol(dol_data)
    sector_size = validate_wbfs(wbfs_data)
    title = validate_disc(args.udpakning, args.id, args.titel, args.region)
    extracted_dol = (args.udpakning / "sys/main.dol").read_bytes()
    extracted_apploader = (args.udpakning / "sys/apploader.img").read_bytes()
    source_apploader = (args.skabelon / "sys/apploader.img").read_bytes()
    require(extracted_dol == dol_data, "Udpakkede main.dol afviger fra det forventede DOL")
    require(extracted_apploader == source_apploader, "Apploaderen er ændret")
    if args.reference_udpakning is not None:
        validate_disc(args.reference_udpakning, args.id, args.titel, args.reference_region)
        validate_reference(args.udpakning, args.reference_udpakning)

    print(f"DOL: {section_count} afsnit og startpunkt 0x{entry_point:08x} er gyldige")
    print(f"WBFS: magi og sektorjustering er gyldige ved {sector_size} byte")
    print(f"Disk: {title}, {args.id} og {args.region} er gyldige")
    print("Kontrol af udpakning: main.dol og apploader.img er byteidentiske med kilderne")
    if args.reference_udpakning is not None:
        print("Referencekontrol: Kun regionsfeltet og WITs setupmetadata er ændret")


def main():
    parser = argparse.ArgumentParser(description="Valider DOL og WBFS")
    parser.add_argument("--dol", type=Path, required=True)
    parser.add_argument("--wbfs", type=Path, required=True)
    parser.add_argument("--udpakning", type=Path, required=True)
    parser.add_argument("--skabelon", type=Path, required=True)
    parser.add_argument("--id", default="KBPP01")
    parser.add_argument("--titel", default="konceptbevis")
    parser.add_argument("--region", default="EUROPE")
    parser.add_argument("--reference-udpakning", type=Path)
    parser.add_argument("--reference-region")
    args = parser.parse_args()
    try:
        run(args)
    except (OSError, UnicodeError, ValueError) as error:
        parser.exit(1, f"Validering fejlede: {error}\n")


if __name__ == "__main__":
    main()
