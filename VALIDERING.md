# Validering af konceptbeviset og kontrollerne

## Automatisk resultat

To på hinanden følgende bygninger er gennemført med samme resultat. Følgende kontroller er bestået for de tre FSTbaserede WBFSfiler:

| Kontrol | Konceptbevis | Patchet kontrol | FSTgenskabt original |
| --- | --- | --- | --- |
| DiscID og bootID | `KBPP01` | `KBCP01` | `TMPLTP` |
| Disk og startsektor | `konceptbevis` | `kontrol` | `Sample Template ISO` |
| Region | `EUROPE` | `EUROPE` | `JAPAN` |
| WIT partitionsverifikation | `+OK` | `+OK` | `+OK` |
| WBFSmagi og sektorjustering | 512 byte | 512 byte | 512 byte |
| DOLafsnit | To gyldige afsnit | To gyldige afsnit | To gyldige afsnit |
| DOLstartpunkt | `0x80003f00` | `0x80004000` | `0x80004000` |
| Udpakkede `main.dol` | Byteidentisk med kilden | Byteidentisk med kilden | Byteidentisk med kilden |
| Udpakkede `apploader.img` | Byteidentisk med skabelonen | Byteidentisk med skabelonen | Byteidentisk med skabelonen |

Kompilering med `-Wall -Wextra -Werror` er bestået. DOLafsnittene har gyldige filgrænser, 32bytejustering og Wiiadresser. Startpunkterne ligger i tekstafsnit. Forskelle i startpunkter er observationer, ikke dokumenterede årsager til frysning.

## Direkte PALkontrol

`direkte-pal [TMPLTP].wbfs` dannes direkte fra HackMiis `iso_template.iso` med:

```bash
wit copy --overwrite --region EUROPE iso_template.iso direkte-pal.wbfs
```

Følgende kontroller er bestået:

| Kontrol | Resultat |
| --- | --- |
| DiscID og bootID | `TMPLTP` |
| Disctitel | `Sample Template ISO` |
| Region | `EUROPE` |
| Datapartitionsoffset | `0x50000` |
| WIT partitionsverifikation | `+OK` |
| WBFSmagi og sektorjustering | 512 byte |
| DOLafsnit og startpunkt | To gyldige afsnit, `0x80004000` |
| DOL og apploader | Byteidentiske med HackMiis ISO |
| Referencekontrol | Kun `disc/region.bin` og WITs setupmetadata afviger fra ISOudpakkingen |
| Gentagen bygning | Byteidentisk SHA256 |
| USBkopi | Byteidentisk med artefakten |

Den direkte USAkonvertering og PALkonverteringen er også sammenlignet. Den eneste ændring i de udpakkede discfiler er én byte i `disc/region.bin`: `01` for USA ændres til `02` for Europa. `cert.bin`, `disc/header.bin`, `h3.bin`, `sys/apploader.img`, `sys/bi2.bin`, `sys/boot.bin`, `sys/fst.bin`, `sys/main.dol`, `ticket.bin` og `tmd.bin` er identiske.

## Artefaktidentitet

```text
7b8390443f48255f09493263ee011c034f8646ec6222743f7ce37c0ff60dc596  konceptbevis.dol
e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec  konceptbevis [KBPP01].wbfs
ff3c749f9c9a6117998b956eca36baa18b335c7745903f0e5fb5771a2b1c00d7  kontrol [KBCP01].wbfs
5e961d8255cd4bedaed0f31ab01f5162121a05d9fe55e9abe4b0a42711a97ca4  original [TMPLTP].wbfs
bc1e28520c1e51b40cb4fe6791b181b945b86d1c3d673210276926b8245c1374  direkte-pal [TMPLTP].wbfs
```

Alle WBFSfiler fylder 6 MiB som enkeltfiler og skal ikke opdeles ved FAT32. Gentagen bygning gav identiske SHA256værdier. Alle fire automatiske WBFS USBkopier var byteidentiske med artefakterne.

## Rettelse af den tidligere originalkontrol

Den tidligere `original [TMPLTP].wbfs` blev fremstillet fra WITs `composing-template.zip`. Den er ikke en direkte konvertering af HackMiis ISO.

WITs inspektion viste følgende forskelle:

| Egenskab | HackMii ISO og direkte PALvariant | Tidligere FSTgenskabt original |
| --- | --- | --- |
| Region | USA i ISO, Europa efter den udtrykkelige PALpatch | Japan |
| Datapartition | `0x50000` | `0xf800000` |
| `sys/fst.bin` | 16 byte | 12 byte |
| `h3.bin`, `sys/boot.bin` og `tmd.bin` | Bevaret ved direkte konvertering | Ændret ved FSTgenskabelse |

Den tidligere originaltest kan derfor ikke bruges som bevis for, at HackMiis oprindelige ISO fejler. Den nye direkte PALkontrol er den relevante næste prøve.

## Udførte kommandoer

Den første og den gentagne bygning med USBkopi blev kørt som:

```bash
VOXELIBRE_PACKAGE_CACHE=/tmp/voxelibre-pal-build-006756-c ./scripts/byg_konceptbevis.sh --usb-sti /tmp/voxelibre-pal-usb-006756
VOXELIBRE_PACKAGE_CACHE=/tmp/voxelibre-pal-build-006756-c ./scripts/byg_konceptbevis.sh --usb-sti /tmp/voxelibre-pal-usb-006756
```

De officielle pakkeværter afviste sandkassens forespørgsler med HTTP 403. Den midlertidige løsning var derfor et forudfyldt pakkemellemlager fra `wii.leseratte10.de/devkitPro`, mens selve byggescriptet kun indeholder de officielle adresser. Alle pakker blev kontrolleret mod fastlåste SHA256værdier. Mellemlageret og USBtestmappen er ikke versionsstyret og fjernes efter afsluttet validering.

HackMiis komprimerede ISO har SHA256 `343fdf001de68807da1b925c952b9209a638ffec5494c87e34125c215a6a3afa`. Den udpakkede ISO har SHA256 `afdbbaad54dcfc86bc08bcda496932422ad5a15371e032577757fb5442473ff2`. Begge kontrolleres af byggescriptet.

## Udførte destinationsprøver

### Konceptbevis som WBFS

`konceptbevis [KBPP01].wbfs` kunne vises og vælges i USBLoader GX. Efter START opstod sort skærm og frysning. USBkopiens SHA256 matchede `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec`.

### Løs DOL gennem Homebrew Launcher

Den løse `/konceptbevis/boot.dol` på 315.008 byte startede gennem USBLoader GX’ Homebrew Launcher. Programmet viste tekst og en stigende sekunderæller. Dette dokumenterer, at DOLfilen og PALvideoinitialiseringen kan fungere, men ikke at WBFSstarten fungerer.

Efter HOME opstod sort skærm med en bred rød kant uden tekst og frysning. Den aktuelle kode kalder `exit(0)`, som bruger libogcs retur.stub. Fejlen kan ligge i programmets nedlukning eller loaderens retursti. Årsagen er ikke fastlagt og skal undersøges separat.

### Patchet kontrol som WBFS

`kontrol [KBCP01].wbfs` blev startet fra USBLoader GX’ spiloversigt med WBFSfiler. Resultatet var sort skærm og en frosset Wii.

### FSTgenskabt original som WBFS

`original [TMPLTP].wbfs` blev startet fra spiloversigten med WBFSfiler. Resultatet var sort skærm og en frosset Wii. Denne prøve er gennemført, men artefakten var FSTgenskabt og ikke en direkte HackMii ISOkonvertering.

### Direkte PALkontrol som WBFS

`direkte-pal [TMPLTP].wbfs` blev startet fra spiloversigten med WBFSfiler efter at den gamle original var flyttet til en arkivmappe. Resultatet var sort skærm og en frosset Wii.

Dermed fejler både den FSTgenskabte variant og den direkte ISOkonvertering. Region eller FSTgenskabelse alene er ikke årsagen. Den direkte PALkontrol skal ikke gentages.

## Fælles spor efter den direkte PALkontrol

Alle de hidtidige HackMiibaserede varianter har TMDsystemversion IOS 21. USBLoader GX’ standardindstilling er `AutoIOS = GAME_IOS_AUTO` og `cios = 249`. Ved `AutoIOS` læser loaderen den ønskede IOS fra TMD og vælger derefter en installeret d2x-cIOS. Det er et konkret spor, men den faktiske loaderversion, spillets IOSindstilling og de installerede cIOSversioner er ikke kendt.

Kilder: [USBLoader GX GameBooter.cpp](https://github.com/wiidev/usbloadergx/blob/e25c4f3501ed957b7db73f79c51fdf00715ab2e2/source/usbloader/GameBooter.cpp) og [USBLoader GX CSettings.cpp](https://github.com/wiidev/usbloadergx/blob/e25c4f3501ed957b7db73f79c51fdf00715ab2e2/source/settings/CSettings.cpp), begge ved fastlåst commit.

## Gennemført kommerciel referencekontrol

Kommercielle WBFSspil starter normalt med **USBLoader GX 3.0** på samme Wii og USBdrev. En generel fejl i USBdrevet er derfor usandsynlig, men cIOS kan stadig være involveret gennem det enkelte spils IOSvalg. Fejlsporet er metadata i de egne discbilleder, apploader eller IOSvalg.

## Næste destinationsprøve: IOSsammenligning

**Game IOS** skal aflæses for `direkte-pal` og et kommercielt spil, som starter normalt. Begge værdier aflæses via **Settings → Game Load → Game IOS** uden at ændre eller gemme indstillinger. Loaderens fulde revisionsnummer skal også noteres, hvis det vises.

| Observation | Efterfølgende fejlspor |
| --- | --- |
| Begge spil bruger samme Game IOS | IOSindstillingen er ikke forskellen. TMD, apploader og partitionslayout skal sammenlignes. |
| Spillene bruger forskellige Game IOS | IOSforskellen kan isoleres med én reversibel ændring efter en ny udtrykkelig plan. |
| Værdien ikke kan findes | De synlige menupunkter noteres ordret, så vejledningen kan tilpasses revisionen. |

De egne WBFSfiler skal ikke startes under aflæsningen. Der skal ikke installeres WADfiler eller ændres cIOS.
