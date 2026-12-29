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
    final_files = extracted_files(extracted)
    reference_files = extracted_files(reference)
    require(final_files.keys() == reference_files.keys(),
        "Fillisten afviger fra referenceudpakkingen")
    for relative in sorted(final_files, key=str):
        if relative == Path("disc/region.bin"):
            continue
        require(final_files[relative].read_bytes() == reference_files[relative].read_bytes(),
            f"Uventet ændring i {relative}")


def extracted_files(root):
    ignored_names = {"setup.bat", "setup.sh", "setup.txt"}
    return {
        path.relative_to(root): path
        for path in root.rglob("*")
        if path.is_file() and path.name not in ignored_names
    }


def differences(before, after):
    require(len(before) == len(after), "En metadatafil har ændret størrelse")
    return {index for index, (left, right) in enumerate(zip(before, after)) if left != right}


def validate_start_metadata(extracted, expected_ios, expected_common_key):
    ticket = (extracted / "ticket.bin").read_bytes()
    tmd = (extracted / "tmd.bin").read_bytes()
    boot = (extracted / "sys/boot.bin").read_bytes()
    require(len(ticket) >= 0x24E, "Ticketfilen er for kort")
    require(len(tmd) >= 0x208, "TMDfilen er for kort")
    require(len(boot) >= 4, "boot.bin er for kort")
    require(struct.unpack_from(">I", tmd, 0)[0] == 0x10001, "Uventet TMDsignaturtype")
    require(tmd[0x184:0x18C] == struct.pack(">II", 1, expected_ios),
        f"TMDsystemversion er ikke IOS {expected_ios}")
    require(ticket[0x1F1] == expected_common_key,
        f"common_key_index er ikke {expected_common_key}")
    ticket_title = ticket[0x1DC:0x1E4]
    tmd_title = tmd[0x18C:0x194]
    boot_title = b"\x00\x01\x00\x00" + boot[:4]
    require(ticket_title == tmd_title == boot_title, "Ticket, TMD og boot har forskellige title IDer")


def validate_concept_delta(extracted, basis):
    final_files = extracted_files(extracted)
    basis_files = extracted_files(basis)
    require(final_files.keys() == basis_files.keys(), "Fillisten afviger fra IOS 21basis")
    allowed_tmd = {0x18B} | set(range(0x19A, 0x1D8)) | set(range(0x1F4, 0x208))

    for relative in sorted(final_files, key=str):
        before = basis_files[relative].read_bytes()
        after = final_files[relative].read_bytes()
        name = str(relative)
        changed = differences(before, after)
        if name == "ticket.bin":
            require(changed == {0x1F1, 0x24C, 0x24D}, f"Uventede ticketændringer: {sorted(changed)}")
            require(before[0x1F1] == 0x97 and after[0x1F1] == 0x00,
                "Ticketens nøgleindeks er ikke ændret fra 151 til 0")
            require(before[0x24C:0x24E] == b"\x62\x04" and after[0x24C:0x24E] == b"\x35\x00",
                "Ticketens afledte maskebyte har uventede værdier")
            require(before[0x1BF:0x1CF] == after[0x1BF:0x1CF], "Ticketens title key er ændret")
        elif name == "tmd.bin":
            require(changed <= allowed_tmd, "TMD er ændret uden for de tilladte felter")
            require(0x18B in changed and before[0x18B] == 0x15 and after[0x18B] == 0x35,
                "TMDens IOSbyte er ikke ændret fra 21 til 53")
            require(before[:0x140] == after[:0x140], "TMDsignaturen er ændret")
        elif name == "sys/boot.bin":
            require(changed <= set(range(0x420, 0x430)), "boot.bin er ændret uden for placeringsfelterne")
        elif name == "h3.bin":
            require(changed <= set(range(0x00, 0x14)), "h3.bin er ændret uden for kontrolsumområdet")
        elif changed:
            raise ValueError(f"Uventet ændring i {name}: {sorted(changed)}")


def run(args):
    require((args.reference_udpakning is None) == (args.reference_region is None),
        "Referenceudpakning og referenceregion skal angives sammen")
    require((args.ios is None) == (args.common_key is None),
        "IOS og common key skal angives sammen")
    require((args.basis_udpakning is None) == (args.ios is None),
        "Basisudpakning kræver IOS og common key og omvendt")
    dol_data = args.dol.read_bytes()
    wbfs_data = args.wbfs.read_bytes()
    entry_point, section_count = validate_dol(dol_data)
    sector_size = validate_wbfs(wbfs_data)
    title = validate_disc(args.udpakning, args.id, args.titel, args.region)
    extracted_dol = (args.udpakning / "sys/main.dol").read_bytes()
    extracted_apploader = (args.udpakning / "sys/apploader.img").read_bytes()
    extracted_bi2 = (args.udpakning / "sys/bi2.bin").read_bytes()
    source_apploader = (args.skabelon / "sys/apploader.img").read_bytes()
    source_bi2 = (args.skabelon / "sys/bi2.bin").read_bytes()
    require(extracted_dol == dol_data, "Udpakkede main.dol afviger fra det forventede DOL")
    require(extracted_apploader == source_apploader, "Apploaderen er ændret")
    require(extracted_bi2 == source_bi2, "BI2 er ændret")
    if args.reference_udpakning is not None:
        validate_disc(args.reference_udpakning, args.id, args.titel, args.reference_region)
        validate_reference(args.udpakning, args.reference_udpakning)
    if args.ios is not None:
        validate_start_metadata(args.udpakning, args.ios, args.common_key)
    if args.basis_udpakning is not None:
        validate_concept_delta(args.udpakning, args.basis_udpakning)

    print(f"DOL: {section_count} afsnit og startpunkt 0x{entry_point:08x} er gyldige")
    print(f"WBFS: magi og sektorjustering er gyldige ved {sector_size} byte")
    print(f"Disk: {title}, {args.id} og {args.region} er gyldige")
    print("Kontrol af udpakning: main.dol, apploader.img og bi2.bin er byteidentiske med kilderne")
    if args.reference_udpakning is not None:
        print("Referencekontrol: Kun regionsfeltet og WITs setupmetadata er ændret")
    if args.ios is not None:
        print(f"Startmetadata: IOS {args.ios}, common_key_index {args.common_key} og konsistente title IDer")
    if args.basis_udpakning is not None:
        print("Basiskontrol: Kun ticket, TMD og tilladte afledte felter er ændret")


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
    parser.add_argument("--basis-udpakning", type=Path)
    parser.add_argument("--ios", type=int)
    parser.add_argument("--common-key", type=int)
    args = parser.parse_args()
    try:
        run(args)
    except (OSError, UnicodeError, ValueError) as error:
        parser.exit(1, f"Validering fejlede: {error}\n")


if __name__ == "__main__":
    main()
