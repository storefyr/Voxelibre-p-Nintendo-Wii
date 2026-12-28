# Validering af konceptbeviset og kontrollen

## Automatisk resultat

To på hinanden følgende bygninger er gennemført med samme resultat. Følgende kontroller er bestået for begge WBFSfiler:

| Kontrol | Konceptbevis | Kontrol |
| --- | --- | --- |
| DiscID og bootID | `KBPP01` | `KBCP01` |
| Disk og startsektor | `konceptbevis` | `kontrol` |
| Region | `EUROPE` | `EUROPE` |
| WIT partitionsverifikation | `+OK` | `+OK` |
| WBFSmagi og sektorjustering | 512 byte | 512 byte |
| DOLafsnit | To gyldige afsnit | To gyldige afsnit |
| DOLstartpunkt | `0x80003f00` | `0x80004000` |
| Udpakkede `main.dol` | Byteidentisk med kilden | Byteidentisk med kilden |
| Udpakkede `apploader.img` | Byteidentisk med skabelonen | Byteidentisk med skabelonen |

Kompilering med `-Wall -Wextra -Werror` er bestået. DOLafsnittene har gyldige filgrænser, 32bytejustering og Wiiadresser. Startpunkterne ligger i tekstafsnit.

Forskellen mellem startpunkterne er en observation, ikke en dokumenteret årsag til frysningen.

## Artefaktidentitet

```text
7b8390443f48255f09493263ee011c034f8646ec6222743f7ce37c0ff60dc596  konceptbevis.dol
e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec  konceptbevis [KBPP01].wbfs
ff3c749f9c9a6117998b956eca36baa18b335c7745903f0e5fb5771a2b1c00d7  kontrol [KBCP01].wbfs
```

Begge WBFSfiler fylder 6 MiB som enkeltfiler og skal ikke opdeles ved FAT32. Gentagen bygning gav identiske SHA256værdier. Begge automatiske USBkopier var byteidentiske med artefakterne.

## Udførte kommandoer

Den første og den gentagne bygning med USBkopi blev kørt som:

```bash
VOXELIBRE_PACKAGE_CACHE=/tmp/voxelibre-kontrol-006756/pakkecache ./scripts/byg_konceptbevis.sh
VOXELIBRE_PACKAGE_CACHE=/tmp/voxelibre-kontrol-006756/pakkecache ./scripts/byg_konceptbevis.sh --usb-sti /tmp/voxelibre-kontrol-usb-006756
```

De officielle pakkeværter afviste sandkassens forespørgsler. Den midlertidige løsning var derfor et forudfyldt pakkemellemlager fra `wii.leseratte10.de`, mens selve byggescriptet kun indeholder de officielle adresser. Alle pakker blev kontrolleret mod fastlåste SHA256værdier. Mellemlageret og USBtestmappen er ikke versionsstyret og fjernes efter afsluttet validering.

## Udført destinationsprøve

`konceptbevis [KBPP01].wbfs` er afprøvet på Nintendo Wii PAL med USBLoader GX:

1. Filen kunne vises og vælges i loaderens oversigt.
2. Loaderens skærm med HOME og START kunne vises.
3. Efter START opstod sort skærm og en frosset Wii.
4. Maskinen kunne genstartes fysisk med tænd/slukknappen.
5. USBkopiens SHA256 matchede `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec`.

Dette er et programnedbrud, ikke en muret Wii. Resultatet viser ikke, om fejlen ligger i discstarten eller i samspillet mellem discstarteren og DOLfilen.

## Udført direkte DOLprøve

Den løse fil `/konceptbevis/boot.dol` er startet gennem USBLoader GX’ **Homebrew Launcher**:

1. Loaderens vindue viste `/konceptbevis/boot.dol` med størrelsen 307,62 KB, svarende til artefaktets 315.008 byte.
2. Programmet viste `KONCEPTBEVIS.WBFS`, PALteksten og en stigende sekunderæller.
3. Efter HOME opstod et sort skærmbillede med en bred rød kant uden tekst og en frosset Wii.
4. Maskinen kunne slukkes fysisk ved at holde tænd/slukknappen inde.

Dette dokumenterer, at den løse DOLfil og PALvideoinitialiseringen kan fungere under USBLoader GX’ Homebrew Launcher. Det dokumenterer **ikke**, at WBFSfilen kan startes gennem loaderens almindelige spilstart.

HOMEresultatet er ikke årsagsbestemt. Den aktuelle kode kalder `exit(0)`, som bruger libogcs retur.stub. Fejlen kan ligge i programmets nedlukning eller i loaderens retursti. Den skal undersøges separat fra WBFSkontrollen.

## Næste destinationsprøve

**`kontrol [KBCP01].wbfs` er ikke afprøvet fysisk endnu.**

Filen skal lægges direkte under `wbfs` og startes fra USBLoader GX’ **spiloversigt med WBFSfiler**. Den skal ikke startes fra Homebrew Launcher, som bruges til løse DOL- og ELFfiler. Kontrollen beholder skabelonens originale `main.dol`, som viser `Loading The Homebrew Channel...` og derefter er beregnet til at indlæse Homebrew Channel.

| Observeret resultat | Efterfølgende fejlspor |
| --- | --- |
| `Loading The Homebrew Channel...` og derefter en Homebrew Channelmenu | Den fælles discstart kan fungere. Da den løse konceptbevisDOL også virker, skal forskellene mellem WBFSfilerne, DOLhukommelseslayoutet og discmetadata undersøges. |
| Sort skærm og frysning | Undersøg apploaderen, discskabelonen og cIOSkombinationen, som også påvirker skabelonens originale program. |
| Anden fejlmeddelelse | Notér meddelelsen ordret sammen med versionerne af USBLoader GX og cIOS. |

Der skal ikke installeres WADfiler eller ændres cIOS under denne kontrol.
