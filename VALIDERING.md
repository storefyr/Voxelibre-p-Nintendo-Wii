# Validering af konceptbeviset

## Automatisk resultat

To på hinanden følgende bygninger er gennemført med samme resultat. Følgende kontroller er bestået:

| Kontrol | Resultat |
| --- | --- |
| Kompilering med `-Wall -Wextra -Werror` | Bestået |
| DOLafsnit og filgrænser | To indlæste afsnit, alle inden for filen |
| DOLjustering og hukommelsesadresser | 32bytejustering og gyldige adresser på Wii |
| DOLstartpunkt | `0x80003f00` inde i et tekstafsnit |
| WBFSmagi og sektorjustering | Gyldig med sektorer på 512 byte |
| WIT partitionsverifikation | `+OK` for `DATA` og `KBPP01` |
| DiscID og bootID | `KBPP01` |
| Disk og startsektor | Begge har titlen `konceptbevis` |
| Region | `EUROPE` |
| Videotilstand i kilden | `TVPal576IntDfScale`, PAL 50 Hz |
| Udpakkede `main.dol` | Byteidentisk med det byggede DOL |
| Udpakkede `apploader.img` | Byteidentisk med skabelonens åbne apploader |
| Gentagen bygning | Identiske SHA256værdier |
| Automatisk USBkopi | Byteidentisk med det validerede artefakt |

## Artefaktidentitet

```text
7b8390443f48255f09493263ee011c034f8646ec6222743f7ce37c0ff60dc596  konceptbevis.dol
e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec  konceptbevis.wbfs
```

WBFSfilen fylder 6 MiB som enkeltfil og skal ikke opdeles ved FAT32.

## Udførte kommandoer

Hovedbygningen og den gentagne bygning med USBkopi blev kørt som:

```bash
VOXELIBRE_PACKAGE_CACHE=/tmp/voxelibre-konceptbevis-006756/pakkecache ./scripts/byg_konceptbevis.sh
VOXELIBRE_PACKAGE_CACHE=/tmp/voxelibre-konceptbevis-006756/pakkecache ./scripts/byg_konceptbevis.sh --usb-sti /tmp/voxelibre-usbtest-006756
```

De officielle pakkeværter afviste sandkassens forespørgsler. Den midlertidige løsning var derfor et forudfyldt pakkemellemlager fra `wii.leseratte10.de`, mens selve byggescriptet kun indeholder de officielle adresser. Alle pakker blev kontrolleret mod fastlåste SHA256værdier. Mellemlageret og USBtestmappen er ikke versionsstyret og fjernes efter afsluttet validering.

## Åben destinationsprøve

**Fysisk afprøvning på Nintendo Wii PAL med USBLoader GX er ikke udført.**

Hypotesen er dermed teknisk sandsynliggjort, men ikke endeligt bevist på destinationsmaskinellen.

Den fysiske prøve skal bekræfte:

1. At USBLoader GX genkender `wbfs/konceptbevis [KBPP01]/KBPP01.wbfs`.
2. At start ikke giver sort skærm eller tilbagefald til USBLoader GX.
3. At teksten `KONCEPTBEVIS.WBFS` og `PAL 50 HZ - WBFS START ER OK` vises.
4. At `Sekunder` stiger omtrent én gang i sekundet.
5. At HOME har den forventede afslutningsadfærd.

Ved afvigelse skal versionen af USBLoader GX, versionen af cIOS, TVtilstand, observeret fejl og artefaktens SHA256 noteres til den næste stokastiske symbolsyntetisator.
