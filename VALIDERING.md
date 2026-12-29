# Validering af konceptbeviset og kontrollerne

## Automatisk resultat

To på hinanden følgende bygninger af den tidligere konceptversion er gennemført med samme resultat. Følgende kontroller er bestået for de tre FSTbaserede WBFSfiler. Den nye videokontrol er valideret separat nedenfor.

| Kontrol | Konceptbevis | Rettet kontrol | FSTgenskabt original |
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
7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e  konceptbevis.dol
0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765  konceptbevis [KBPP01].wbfs
ff3c749f9c9a6117998b956eca36baa18b335c7745903f0e5fb5771a2b1c00d7  kontrol [KBCP01].wbfs
5e961d8255cd4bedaed0f31ab01f5162121a05d9fe55e9abe4b0a42711a97ca4  original [TMPLTP].wbfs
bc1e28520c1e51b40cb4fe6791b181b945b86d1c3d673210276926b8245c1374  direkte-pal [TMPLTP].wbfs
```

Alle WBFSfiler fylder 6 MiB som enkeltfiler og skal ikke opdeles ved FAT32. De tidligere artefakter var reproducerbare ved gentagen bygning. Den nye videokontrol er bygget én gang, mens alle tre kontrolartefakter er byteidentiske med de tidligere validerede versioner. Alle fire automatiske WBFS USBkopier i den tidligere bygning var byteidentiske med artefakterne.

## Isoleret video- og WPADvariant

Artefaktcommit `edf0dc16a74f1e2e74105393fbf124cd1a289941` ændrer kun `program/source/main.c` og de afledte konceptartefakter. `WPAD_Init()` er flyttet efter billedbufferinitialiseringen og de første synlige trinmarkører. HOMEhåndteringen er ikke ændret og indgår ikke i testen.

Bygning med de fastlåste værktøjer og `scripts/valider_artefakter.py` er bestået. WIT rapporterede `+OK`, og den udpakkede DOL og apploader er byteidentiske med kilderne. Følgende sammenligning mod den tidligere koncept-WBFS er gennemført:

| Område | Resultat |
| --- | --- |
| DOLstørrelse | 315.008 → 315.072 byte |
| DOLstartpunkt | Uændret `0x80003f00` |
| `sys/main.dol` | Ændret med de nye trinmarkører |
| `sys/boot.bin` | Kun placeringfeltet ændret; FSToffset `0x522e0` → `0x52320` |
| `tmd.bin` | Kun fake_sign og DOLens indholdskontrolsum ændret, 22 byte |
| `h3.bin` | Ændrede kontrolsumsdata som følge af det nye discindhold |
| Apploader, BI2 og FST | Byteidentiske |
| Ticket, certifikat, DiscID og region | Byteidentiske |
| `common_key_index` og IOS | Uændret `151` og IOS 21 |
| `kontrol`, `original` og `direkte-pal` | Byteidentiske med forrige bygning |

Den nye artefakt er testet på destinationsmaskinellen fra USBLoader GXs spiloversigt. Resultatet var sort skærm og frysning uden synlige trinmarkører. Den præcise nye DOL er efterfølgende testet som løs fil gennem Homebrew Launcher og meldtes med `Sekunder stiger.` DOLens videoinitialisering, `WPAD_Init()` og tælleløkke er dermed dokumenteret i miljøet i Homebrew Launcher, men ikke i discmiljøet. Apploaderen blev derefter valgt som næste isolerede variabel. Den tidligere SHA256 `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec` tilhører den første fejlede version.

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

De officielle pakkeværter afviste sandkassens forespørgsler med HTTP 403. Den midlertidige løsning var derfor et forudfyldt pakkemellemlager fra `wii.leseratte10.de/devkitPro`, mens selve byggescriptet kun indeholder de officielle adresser. Alle pakker blev kontrolleret mod fastlåste SHA256værdier. Mellemlageret og USBtestmappen er ikke versionsstyret og fjernes efter afsluttet validering. Den nye videokontrol brugte samme kontrollerede metode med en ny entydig pakkecache, som er fjernet efter bygningen.

HackMiis komprimerede ISO har SHA256 `343fdf001de68807da1b925c952b9209a638ffec5494c87e34125c215a6a3afa`. Den udpakkede ISO har SHA256 `afdbbaad54dcfc86bc08bcda496932422ad5a15371e032577757fb5442473ff2`. Begge kontrolleres af byggescriptet.

## Udførte destinationsprøver

### Konceptbevis som WBFS

`konceptbevis [KBPP01].wbfs` kunne vises og vælges i USBLoader GX. Efter START opstod sort skærm og frysning. USBkopiens SHA256 matchede `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec`.

### Løs DOL gennem Homebrew Launcher

Den løse `/konceptbevis/boot.dol` på 315.008 byte startede gennem USBLoader GX’ Homebrew Launcher. Programmet viste tekst og en stigende sekunderæller. Dette dokumenterer, at DOLfilen og PALvideoinitialiseringen kan fungere, men ikke at WBFSstarten fungerer.

Efter HOME opstod sort skærm med en bred rød kant uden tekst og frysning. Den aktuelle kode kalder `exit(0)`, som bruger libogcs retur.stub. Fejlen kan ligge i programmets nedlukning eller loaderens retursti. Årsagen er ikke fastlagt og skal undersøges separat.

Den præcise nye DOL på 315.072 byte med SHA256 `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e` er også startet gennem Homebrew Launcher. Destinationsmeldingen var `Sekunder stiger.` Det dokumenterer videoinitialisering, `WPAD_Init()` og tælleløkken i dette miljø, men er ikke et WBFSbevis og ikke en dokumentation af discmiljøet.

### Rettet kontrol som WBFS

`kontrol [KBCP01].wbfs` blev startet fra USBLoader GX’ spiloversigt med WBFSfiler. Resultatet var sort skærm og en frosset Wii.

### FSTgenskabt original som WBFS

`original [TMPLTP].wbfs` blev startet fra spiloversigten med WBFSfiler. Resultatet var sort skærm og en frosset Wii. Denne prøve er gennemført, men artefakten var FSTgenskabt og ikke en direkte HackMii ISOkonvertering.

### Direkte PALkontrol som WBFS

`direkte-pal [TMPLTP].wbfs` blev startet fra spiloversigten med WBFSfiler efter at den gamle original var flyttet til en arkivmappe. Resultatet var sort skærm og en frosset Wii.

Dermed fejler både den FSTgenskabte variant og den direkte ISOkonvertering. Region eller FSTgenskabelse alene er ikke årsagen. Den direkte PALkontrol skal ikke gentages.

## Fælles spor efter den direkte PALkontrol

Alle de hidtidige HackMiibaserede varianter har TMDsystemversion IOS 21. Den faktiske loaderrevision er aflæst som **1272**, og både `direkte-pal` og det virkende kommercielle spil bruger **Game IOS: Use global**.

I r1272 vælger `source/usbloader/GameBooter.cpp:266` IOS med:

```cpp
u8 iosChoice = game_cfg->ios == INHERIT ? Settings.cios : game_cfg->ios;
```

Begge spil arver derfor samme globale `Settings.cios`. Den tidligere beskrivelse af `AutoIOS = GAME_IOS_AUTO` og TMDbaseret IOSvalg stammede fra en nyere udvidet gren og var ikke gyldig for r1272. Den numeriske globale værdi samt cIOSbase og revision er stadig ukendt, men en forskel i den viste Game IOSindstilling forklarer ikke destinationsresultaterne.

Kilderne er fastlåst i [ANALYSE.md](ANALYSE.md), herunder [GameBooter.cpp ved r1272](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/usbloader/GameBooter.cpp).

## Gennemført kommerciel referencekontrol

Kommercielle WBFSspil starter normalt med **USBLoader GX 3.0 revision 1272** på samme Wii og USBdrev. En generel fejl i USBdrevet er derfor usandsynlig. Den seneste kommercielle aflæsning har DATAoffset `0xf800000`, `common_key_index` `0`, IOS 53 og en apploader på 246.012 byte med `entry` `0x81200294`, `size` `0x1b5c`, `trailer` `0x3a580` og dato `2009/02/24`. Apploaderens feltværdier er indbyrdes konsistente: `0x1b5c + 0x3a580 + 0x20 = 246.012` byte.

De egne direkte og FSTgenskabte varianter har falsk signering, `common_key_index` `151`, IOS 21 og en apploader på 12.320 byte. Direkte PAL har DATAoffset `0x50000`, mens de FSTgenskabte varianter har `0xf800000`. Forskellene er observationer, ikke en samlet årsagsforklaring.

To kommercielle metadataaflæsninger har samme apploaderstørrelse og apploaderkontrolsum samt samme kontrolsum for `bi2.bin`, men forskellige kontrolsummer for `boot.bin` og `fst.bin`. Spiltitel og filnavn er ikke oplyst, så aflæsningerne må ikke antages at komme fra samme titel eller partitionsplacering. Kun fælles dokumenterede felter er brugt i sammenligningen. Ingen kommerciel fil er uploadet eller versionsstyret.

## Kildekontrol af WBFS og apploader

Den gamle r1272beregning af `n_wii_sec` giver `0` for de små WBFSfiler på grund af heltalsdivision. Læsning af discen bruger imidlertid WLBAtabellen direkte, og fragmentgenereringen bruger primært `n_wbfs_sec_per_disc`. En lokal offsetsimulering gav de forventede virtuelle adresser for partitionstabeller og DATAoffsets. Geometrien er derfor ikke udråbt til rodårsag.

WITs fastlåste kilde ved commit `fc1c0b840cb3ac41ca6e4f1d5e16da12b47eab58` kalder feltet ved byte `0x0a` for `wbfs_version` med kommentaren “informative version number”. r1272s ældre struktur kalder samme område `padding`. Feltet er derfor ikke dokumenteret som årsag til startfejlen. Metadatascriptet bruger nu betegnelsen `Informativ WBFSversion (wbfs_version)`.

HackMiiapploaderen har `entry` `0x81200000`, `size` `0x2000`, `trailer` `0x1000` og en billedstørrelse på 12.320 byte. r1272 indlæser den ved `0x81200000` og kalder dens startpunkt. Apploaderen nulstiller DOLens BSS. Loaderens `AppCleanUp()` nulstiller ikke apploaderens eget BSSområde, men det er ikke bevist, at dette forårsager frysningen. Alle egne DOLhoveder består HackMiiapploaderens egen validering af offsetjustering, adresser og startpunkt. Det overlappende område for apploader og DOL i den direkte skabelon er heller ikke en eneårsag, fordi de FSTgenskabte varianter med en anden placering også fejler.

Et lokalt eksperiment med common key ændrede kun to ticketbyte og blev ikke testet på Wii. Common key `151` er nedprioriteret, men den installerede cIOSopførsel er ikke målt. Der er ikke fremstillet en ny artefakt med kombinerede ændringer.

## Gennemført kontrol af den præcise nye DOL som løs fil

WBFSprøven med scriptcommit `75b03737cc6df6740e1c3024877b65eaac6f1f16` gav sort skærm uden trinmarkører og skal ikke gentages uændret. En efterfølgende interaktiv installationskommando kunne lukke terminalen, men kontrollen viste bagefter, at `apps/konceptbevis/boot.dol` stadig havde den gamle SHA256 `7b8390443f48255f09493263ee011c034f8646ec6222743f7ce37c0ff60dc596`, mens WBFSfilen havde den nye SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`. Der var ikke oprettet en ny DOLsikkerhedskopi, så ingen genoprettelse var nødvendig.

Den efterfølgende kontrol installerede den præcise DOL fra artefaktcommit `edf0dc16a74f1e2e74105393fbf124cd1a289941` med scriptcommit `36c6f3c361c5f45180ed8acff6c031ce6f449023`:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/36c6f3c361c5f45180ed8acff6c031ce6f449023/scripts/klargor_video_dol_usb.sh' | bash -s -- /run/media/cric/WII
```

Kommandoen kørte scriptet i en separat `bash`-proces. RawURLen var byteidentisk med den lokale scriptfil, og fjernkommandoen var kørt mod en entydig midlertidig USBefterligning. Installation, gentagen kørsel, sikkerhedskopi, genoprettelse, afvisning af ukendt indhold og fejlstatus uden terminallukning var bestået. Scriptet brugte ingen `chmod` og ændrede ikke WBFSfilen eller loaderens cachefiler.

Den fysiske kontrol er nu gennemført gennem Homebrew Launcher. Destinationsmeldingen var `Sekunder stiger.` Dette er ikke et WBFSbevis, men det flytter hovedmistanken til discstartkæden før DOLens første markør. HOMEfejlen fra den tidligere DOL forbliver et separat spor.

## Isoleret A/Bkontrol for apploader

Scriptcommit `f5aef46fa7fff1cb351915b6d0bbd1041edffc2d` tilføjer en lokal A/Btest, hvor kun apploaderen udskiftes. Kommandoen er:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/f5aef46fa7fff1cb351915b6d0bbd1041edffc2d/scripts/klargor_apploader_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Følgende kontroller er bestået:

- Åben A/A med egen apploader og SHA256 `85cfe6cc33dbab76baa3164efa14c125a820c6f4de5332fd1a5f5cd6cba4dea4` gav en byteidentisk testfil.
- En åben syntetisk A/B med apploaderens trailer udvidet fra `0x1000` til `0x2000` og filstørrelse 16.416 byte gav ændrede placeringer og kontrolsummer samt en afvigende testfil.
- Egen DOL forblev byteidentisk med SHA256 `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e`. BI2, FST, ticket, certifikat, DiscID og region forblev uændrede. DATAoffset, `common_key_index` og TMDsystemversion var ens.
- WIT copy, WIT verify og efterfølgende udpakning blev gennemført før installation.
- Entydig sikkerhedskopi, syntakskontrolleret `gendan.sh`, genoprettelse af basisfilen og bevarelse af den afprøvede testfil blev kontrolleret for både A/A og syntetisk A/B.
- Ukendt basiskontrolsum, forkert donorkontrolsum og manglende donor stoppede uden destinationsændring eller ny sikkerhedskopi.
- Donorens filnavn blev ikke vist. Der blev ikke beregnet kontrolsum for hele kommercielle WBFSfiler.
- RawURLen var byteidentisk med scriptfilen. Den præcise fjernkommando gennemførte åben A/A og genoprettelse mod en ny midlertidig USBefterligning.
- `bash -n`, syntakskontrol af den indlejrede Python, artefakternes SHA256SUMS, `git diff --check` samt sprog- og stedordskontrol blev bestået. Hovedscriptet bruger ingen `chmod`.

WITværten gav periodevis HTTP 502 under testene. Fejlgrenene for donorkontrolsum og manglende donor blev derfor også kørt med det allerede SHA256verificerede WITarkiv som midlertidig testdublet. Testdubletten blev fjernet omgående efter kørslen. De fulde forløb for A/A og syntetisk A/B samt fjernkommandoen blev gennemført med den almindelige hentning.

Den kommercielle donor har ikke været tilgængelig lokalt. Standardforløbet med den kommercielle donor blev imidlertid brugt til en destinationsprøve, som gav sort skærm og en frosset Wii fra spiloversigten. Apploaderen alene er dermed ikke tilstrækkelig. Testfilens SHA256 er ikke oplyst og registreres ikke som gættet værdi. Testfilen og donorapploaderen skal forblive lokale på USBlagerpinden og må ikke versionsstyres.

## Isoleret BI2kontrol efter apploaderfejl

Scriptcommit `9316fa1a46e6ba7950636cbb093613a2050cb475` bygger videre på den fejlede apploadertest og udskifter kun BI2. Kommandoen er:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/9316fa1a46e6ba7950636cbb093613a2050cb475/scripts/klargor_bi2_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Den oprindelige BI2 er 8.192 byte med SHA256 `681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6`. Dens første felter omfatter `debug_monitor_size = 0`, `simulated_memory_size = 0`, `country_code = 0` og `dol_limit = 0`. ReferenceBI2 har SHA256 `e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c`. Scriptet viser begge sæt tekniske felter før installation.

Følgende åbne kontroller er bestået:

- En syntetisk donor med ændret apploader og BI2 gennemgik først den validerede apploadertest og derefter den nye BI2test.
- Trevejs sammenligningen dokumenterede, at den forrige fil kun havde apploaderændringer samt afledte data, og at den nye test kun havde BI2ændringer samt afledte kontrolsummer.
- Egen DOL, apploader under BI2testen, `boot.bin` under BI2testen, FST, ticket, certifikat, DiscID og region forblev uændrede. DATAoffset, `common_key_index` og TMDsystemversion var ens.
- Automatisk donorsøgning fandt det syntetiske par uden at vise dets filnavn, titel eller DiscID.
- WIT copy, WIT verify og efterfølgende udpakning blev gennemført før installation. WIT bevarede donorBI2 byteidentisk, også med en bevidst afvigende `country_code`.
- Kædet genoprettelse returnerede først til apploadertesten og derefter via den ældre sikkerhedskopi til den oprindelige basisfil. Begge testfiler blev bevaret med korrekte kontrolsummer.
- Genoprettelsen afviste en destination, som var ændret siden testen, uden at overskrive den eller sikkerhedskopien.
- Forkert donor, manglende donor, oprindelig destinationsfil og allerede udskiftet BI2 stoppede uden destinationsændring eller ny sikkerhedskopi.
- En 128 MiB stor destinationsfil stoppede på størrelseskontrollen før kontrolsumberegning. Dermed kontrolsummeres en stor fremmed fil ikke.
- `bash -n`, syntakskontrol af den indlejrede Python, artefakternes SHA256SUMS, `git diff --check` samt sprog- og stedordskontrol blev bestået. Hovedscriptet bruger ingen `chmod`.
- RawURLen er byteidentisk med scriptfilen. Den præcise rawkommando gennemførte åben syntetisk BI2test og genoprettelse med kun WIThentningen erstattet af det verificerede lokale arkiv.

WITværten gav HTTP 502 under de lokale test og ved almindelig hentning til fjernkørslen. Funktionstestene og rawkørslen brugte det allerede SHA256verificerede WITarkiv som midlertidig testdublet, som blev fjernet omgående efter hver testperiode. Almindelig WIThentning er derfor ikke dokumenteret som bestået. Den kommercielle BI2test afventer også destinationsprøve. Ingen kommerciel fil eller genereret test-WBFS er versionsstyret. Den selvstændige vejledning findes i [KONTROL.md](KONTROL.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).
