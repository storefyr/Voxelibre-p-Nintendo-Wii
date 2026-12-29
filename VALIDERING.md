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
aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3  konceptbevis [KBPP01].wbfs
ff3c749f9c9a6117998b956eca36baa18b335c7745903f0e5fb5771a2b1c00d7  kontrol [KBCP01].wbfs
5e961d8255cd4bedaed0f31ab01f5162121a05d9fe55e9abe4b0a42711a97ca4  original [TMPLTP].wbfs
bc1e28520c1e51b40cb4fe6791b181b945b86d1c3d673210276926b8245c1374  direkte-pal [TMPLTP].wbfs
```

Alle WBFSfiler fylder 6 MiB som enkeltfiler og skal ikke opdeles ved FAT32. De tidligere artefakter var reproducerbare ved gentagen bygning. Den aktuelle konceptartefakt er standardkandidaten med IOS 53 og nøgleindeks `0`, som er valideret separat nedenfor. Alle tre kontrolartefakter er byteidentiske med de tidligere validerede versioner. Alle fire automatiske WBFS USBkopier i den tidligere bygning var byteidentiske med artefakterne.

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

Den gamle r1272beregning af `n_wii_sec` giver `0` for de små WBFSfiler på grund af heltalsdivision. `wbfs_disc_read` bruger imidlertid WLBAtabellen direkte og ikke `n_wii_sec`. Start fra FAT bruger desuden `get_frag_list()` og `set_frag_list()`, hvor d2x nulfylder ikkeallokerede huller inden for fragmentlistens størrelse. Den faktiske remap og cIOSversion er ikke målt på destinationsmaskinellen. Geometrien er derfor ikke udråbt til rodårsag, men heller ikke endeligt udelukket.

WITs fastlåste kilde ved commit `fc1c0b840cb3ac41ca6e4f1d5e16da12b47eab58` kalder feltet ved byte `0x0a` for `wbfs_version` med kommentaren “informative version number”. r1272s ældre struktur kalder samme område `padding`. Feltet er derfor ikke dokumenteret som årsag til startfejlen. Metadatascriptet bruger nu betegnelsen `Informativ WBFSversion (wbfs_version)`.

HackMiiapploaderen har `entry` `0x81200000`, `size` `0x2000`, `trailer` `0x1000` og en billedstørrelse på 12.320 byte. r1272 indlæser den ved `0x81200000` og kalder dens startpunkt. Apploaderen nulstiller DOLens BSS. Loaderens `AppCleanUp()` nulstiller ikke apploaderens eget BSSområde, men det er ikke bevist, at dette forårsager frysningen. Alle egne DOLhoveder består HackMiiapploaderens egen validering af offsetjustering, adresser og startpunkt. Det overlappende område for apploader og DOL i den direkte skabelon er heller ikke en eneårsag, fordi de FSTgenskabte varianter med en anden placering også fejler.

De reproducerede åbne eksperimenter med common key ændrede tre ticketbyte og er dokumenteret nedenfor. Common key `151` var på daværende tidspunkt det næste isolerede spor, men den installerede cIOSopførsel er stadig ikke målt. Der er ikke fremstillet en artefakt med kombinerede ændringer.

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

WITværten gav HTTP 502 under de tidligere lokale BI2test og ved den daværende rawkørsel. Funktionstestene og rawkørslen brugte det allerede SHA256verificerede WITarkiv som midlertidig testdublet, som blev fjernet omgående efter hver testperiode. Almindelig WIThentning var derfor ikke dokumenteret som bestået for netop den daværende BI2rawkørsel. Den efterfølgende TMDvalidering nedenfor gennemførte derimod almindelig WIThentning uden testdublet.

Den kommercielle BI2test blev efterfølgende startet fra USBLoader GXs spiloversigt. Destinationsresultatet var `Sort skærm igen, frosset Wii`. Referenceapploaderen og referenceBI2 er dermed ikke tilstrækkelige som par, og testen skal ikke gentages. Testfilens faktiske SHA256 er ikke oplyst og registreres ikke som en gættet værdi. Ingen kommerciel fil eller genereret WBFStestfil er versionsstyret.

## Isoleret TMDkontrol efter BI2fejl

Scriptcommit `88563c96deb5fe2c77406fd3fb9139911fd29108` bygger videre på den fejlede BI2test og ændrer kun TMDsystemversion fra IOS 21 til IOS 53. Kommandoen er:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/88563c96deb5fe2c77406fd3fb9139911fd29108/scripts/klargor_tmd_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Destinationsfilen skal stadig være BI2testen med referenceapploader og referenceBI2. Den egne DOL, den oprindelige ticket, `common_key_index = 151`, DATAoffset og alle øvrige kontrollerede metadata skal bevares. Den oprindelige basisfil skal findes med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`. Scriptet stopper uden destinationsændring, hvis disse forudsætninger ikke er opfyldt.

Kildegrundlaget er d2xcommit `33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7`. `__ES_RemoveError002()` bruger `titleMetaData->sys_version` direkte gennem `os_kernel_set_version()`, og `IOCTL_ES_DIVERIFY` kalder funktionen før `ES_HandleIoctlv()`. Samtidig bruger `_decrypt_title_key()` i `source/cios-lib/libwbfs/wiidisc.c` en fast fællesnøgle uden at læse `common_key_index`. Det gjorde på daværende tidspunkt TMDsystemversion til det daværende isolerede spor og common keyændring til et svagere spor. Den efterfølgende kildekontrol og TMDfejl har siden gjort common keyindekset til næste spor, som dokumenteret nedenfor. Den installerede cIOSopførsel, kørselstilpasning af title ID og `fakelaunch` er stadig ikke målt.

TMDen har signaturtype `0x10001`, payload ved `0x140` og `sys_version` ved absolut offset `0x184`. IOSens lave byte ved `0x18b` ændres fra `0x15` til `0x35`. WIT ændrer desuden `0x19a` og `0x19b`. Følgende åbne kontroller er bestået:

- En manuel patch af den versionsstyrede original ændrede kun TMDbyte `0x18b`, `0x19a` og `0x19b`. `cert.bin`, `disc/header.bin`, `disc/region.bin`, `h3.bin`, `sys/apploader.img`, `sys/bi2.bin`, `sys/boot.bin`, `sys/fst.bin`, `sys/main.dol` og `ticket.bin` var byteidentiske efter ny udpakning.
- Den åbne syntetiske BI2test blev dannet fra den versionsstyrede original med apploaderens sidste byte XOR `0x5a` samt BI2felterne `simulated_memory_size = 0x01800000`, `country_code = 2` og `dol_limit = 0x00100000`. Dens SHA256 er `e29dbf148e1bc0fa1f51198eb0fd7c8e4835ef8b726380f03a5991f8d77eac7f`.
- Scriptet ændrede den syntetiske BI2test til TMDsystemversion `0000000100000035` med SHA256 `1d248187783fc08d38fb028fb00e8a1d6c1efc873c40ddb7ac721710d4ddb108`. Begge kontrolsummer er udelukkende syntetiske testværdier og ikke den nonstokastiske instans’ kommercielle testværdier.
- Trevejs sammenligningen tillod kun `0x18b`, `0x19a` og `0x19b` fra BI2testen til TMDtesten. TMDens indholdskontrolsum ved `0x1f4` til `0x207` forblev uændret. DOL, apploader, BI2, `boot.bin`, FST, ticket, certifikat, `h3.bin`, DiscID og region bestod de krævede bytesammenligninger.
- DATAoffset forblev `0xf800000`, og `common_key_index` forblev `151`. WIT copy, WIT verify og efterfølgende udpakning blev gennemført før installation.
- Sikkerhedskopi, genoprettelse, gentagen genoprettelse og bevarelse af både basisfil og testfil bestod. En ændret destination eller testkopi blev afvist uden overskrivning.
- Allerede IOS 53, forkerte kontrolsummer for apploader og BI2, oprindelig destinationsfil, manglende originalkopi og en destinationsfil på 6.291.457 byte stoppede uden destinationsændring. Den store fil stoppede på størrelseskontrollen før kontrolsumberegning.
- `bash -n`, syntakskontrol af begge indlejrede Pythonblokke, artefakternes SHA256SUMS, `git diff --check` samt sprog- og stedordskontrol blev bestået.
- RawURLen var byteidentisk med scriptfilen. Rawscriptet gennemførte en frisk åben syntetisk TMDtest og genoprettelse med almindelig WIThentning og syntetiske referencekontrolsummer som ekstra argumenter. Ingen testdublet blev brugt. Standardkommandoen med de kommercielle standardværdier er ikke kørt mod en kommerciel fil under valideringen.

Den kommercielle TMDtest blev efterfølgende startet fra USBLoader GXs spiloversigt. Destinationsresultatet var `Sort skærm igen, frosset Wii`. TMDsystemversion IOS 53 er dermed ikke tilstrækkelig alene, og testen skal ikke gentages. Testfilens faktiske SHA256 er efterfølgende oplyst som `685c1ab1efa2ac7597eb02869f7b3fd57f3ebc1e9df5112ab99490c7d2628dd1`. Den aktuelle analysestatus findes i [KONTROL.md](KONTROL.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).

## Isoleret common keykontrol efter TMDfejl

Scriptcommit `a669e8c9734f3030e0324e9990d3b3f35a7fd237` bygger videre på den fejlede TMDtest og ændrer kun `common_key_index` fra `151` til `0` samt WITs to afledte maskebyte. Kommandoen er:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/a669e8c9734f3030e0324e9990d3b3f35a7fd237/scripts/klargor_common_key_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Destinationsfilen skal stadig være TMDtesten med referenceapploader, referenceBI2, IOS 53, egen DOL og original ticket med nøgleindeks `151`. Den oprindelige basisfil skal findes med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`. Scriptet stopper uden destinationsændring, hvis forudsætningerne ikke er opfyldt.

WIT viser nøgleindeks `151` som `?`, mens den kommercielle reference bruger `0`. d2x’ `_decrypt_title_key()` bruger en fast fællesnøgle uden at læse indekset, men det forklarer kun partitionsdekrypteringen. Den underliggende ESkontrol af ticket og signering er ikke synlig i koden for den medfølgende ESplugin. De statiske title IDer i `boot.bin`, ticket og TMD er konsistente, og libogc v3.0.4s `crt0` kalder `PPCEarlyInit`, `SYS_Init` og `SYS_PreMain` før `main()`. Nøgleindekset er derfor valgt som næste isolerede hypotese, ikke som en bevist rodårsag.

Følgende åbne kontroller er bestået:

- Direkte WBFSkopiering med `wit copy --common-key 0` ændrede kun `ticket.bin` ved `0x1f1`, `0x24c` og `0x24d`. Den tidligere notits om to byte er korrigeret til tre.
- Samme transformation på den syntetiske IOS 53tilstand beviste, at TMD forblev `0000000100000035`, og at DOL, apploader, BI2, title key og signaturfelter var byteidentiske.
- Mappekomposition gav samme resultat som direkte kopiering. Begge byggemåder frembragte den syntetiske common keytest med SHA256 `83ae5335f8b2fe40632710da10f5135babdae3aaf68f995ab675a5baad5ca243` oven på den syntetiske TMDtest `1d248187783fc08d38fb028fb00e8a1d6c1efc873c40ddb7ac721710d4ddb108`. Begge værdier er udelukkende syntetiske og ikke den nonstokastiske instans’ kommercielle testværdier.
- De præcise ticketændringer er `0x1f1: 0x97 → 0x00`, `0x24c: 0x62 → 0x35` og `0x24d: 0x04 → 0x00`. Ingen andre uddragne filer eller byte ændredes.
- DATAoffset forblev `0xf800000`, `common_key_index` ændredes fra `151` til `0`, og TMDsystemversion forblev IOS `53`. WIT copy, WIT verify og efterfølgende udpakning blev gennemført før installation.
- Sikkerhedskopi, genoprettelse, gentagen genoprettelse og bevarelse af både basisfil og testfil bestod. En ændret destination eller testkopi blev afvist uden overskrivning.
- Allerede ændret ticket, forkerte kontrolsummer for apploader og BI2, IOS 21, oprindelig destinationsfil, manglende originalkopi og en destinationsfil på 6.291.457 byte stoppede uden destinationsændring. Den store fil stoppede på størrelseskontrollen før kontrolsumberegning.
- Forventede stop med `ValueError` vises nu som en kort dansk meddelelse, som begynder med `Stop:`, uden Pythontraceback. Uventede programmeringsfejl kan stadig vises med traceback.
- `bash -n`, syntakskontrol af begge indlejrede Pythonblokke, artefakternes SHA256SUMS, `git diff --check` samt sprogkontrol, stedordskontrol og terminologkontrol blev bestået.
- RawURLen var byteidentisk med scriptfilen. Rawscriptet gennemførte en frisk åben syntetisk common keytest og genoprettelse med almindelig WIThentning og syntetiske referencekontrolsummer som ekstra argumenter. Ingen testdublet blev brugt. Standardkommandoen med de kommercielle standardværdier var ikke kørt mod en kommerciel fil under den forudgående åbne validering. Den efterfølgende destinationskørsel er registreret nedenfor.

Den kommercielle common keytest blev efterfølgende startet fra USBLoader GXs spiloversigt. Den nonstokastiske instans rapporterede `ekunder` stiger. Meldingen fortolkes som `Sekunder` stiger. WBFSstart og DOLens tælleløkke virkede dermed med nøgleindeks `0`, det beholdte IOS 53 og referenceparret. Den foregående TMDtest med nøgleindeks `151` fejlede, så nøgleindeksændringen er den observerede forskel i dette A/Bforløb.

Resultatet er ikke en fuldt uafhængig åben startkæde, fordi referenceapploaderen og referenceBI2 stadig er kommercielle. Testfilens faktiske SHA256 er efterfølgende oplyst som `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`, og common keysikkerhedskopien er `wbfs/kontrol-backup-2RJi65`. Den præcise sidste skærmlinje er ikke oplyst, men den rapporterede tællerstigning er registreret. Den vellykkede fil skal bevares som udgangspunkt for den isolerede apploadertest. Ingen kommerciel fil eller genereret WBFStestfil er versionsstyret. Den aktuelle status findes i [KONTROL.md](KONTROL.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).

## Isoleret kontrol med egen apploader efter common keystart

Scriptcommit `fe95b8f890e0a3da5a9953506114f97697014807` bygger videre på den vellykkede common keytest med SHA256 `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`. Kun referenceapploaderen udskiftes med den egne version med SHA256 `85cfe6cc33dbab76baa3164efa14c125a820c6f4de5332fd1a5f5cd6cba4dea4`. ReferenceBI2, IOS 53, nøgleindeks `0`, egen DOL, ticket og øvrige kontrollerede metadata bevares. Kommandoen er:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/fe95b8f890e0a3da5a9953506114f97697014807/scripts/klargor_egen_apploader_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Destinationens størrelse og præcise kontrolsum kontrolleres før WIT hentes. Den oprindelige basisfil med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` skal findes i en sikkerhedskopi. Scriptet stopper uden destinationsændring, hvis forudsætningerne ikke er opfyldt.

Følgende åbne kontroller er bestået:

- Den syntetiske common keybasis med SHA256 `83ae5335f8b2fe40632710da10f5135babdae3aaf68f995ab675a5baad5ca243` og syntetiske referencekontrolsummer gav apploadertesten SHA256 `88fc62c6e7b8544f71bf3f6341a0a9d3938bceb9f3da9e8e24cde94fdf357981`. Begge værdier er udelukkende syntetiske og ikke den nonstokastiske instans’ kommercielle testværdier.
- En yderligere syntetisk placeringsvariant med SHA256 `4416aacfb0f04d1c35d3eae26eeb90e1e18ceba32252cb83cdf8f4d694eedd52` for basisfilen gav samme slutsum `88fc62c6e7b8544f71bf3f6341a0a9d3938bceb9f3da9e8e24cde94fdf357981`. Varianten kontrollerede afledte ændringer i `boot.bin` ved `0x422` og `0x426`.
- Den første syntetiske test ændrede `tmd.bin` ved `0x19a` og `0x1f4..0x207` samt `h3.bin` ved `0x0..0x13`. `boot.bin` var uændret. Alle ændringer lå inden for de udtrykkeligt tilladte afledte felter.
- BI2, DOL, ticket, FST, certifikat, DiscID og region var byteidentiske med common keybasis. DATAoffset forblev `0xf800000`, nøgleindeks `0` og TMDsystemversion IOS 53. Testfilens størrelse forblev 6.291.456 byte.
- Gentagen kørsel stoppede på den ændrede destinationskontrolsum uden ny sikkerhedskopi. Forkert referenceapploader og manglende original stoppede uden destinationsændring. En destinationsfil på 6.291.457 byte stoppede før kontrolsumberegning.
- Genoprettelse returnerede til common keybasis og bevarede både basisfil og testfil. Gentagen genoprettelse bestod. En ændret destination og en ændret testkopi blev afvist uden overskrivning.
- Forventede Pythonfejl vises som korte danske meddelelser, som begynder med `Stop:`, uden Pythontraceback. `bash -n`, begge indlejrede Pythonblokke, artefakternes SHA256SUMS, `git diff --check` samt sprogkontrol, stedordskontrol og terminologkontrol bestod. Shellcheck er ikke installeret og blev ikke kørt.
- RawURLen var byteidentisk med scriptfilen. Rawscriptet gennemførte en frisk åben syntetisk test og genoprettelse med almindelig WIThentning, syntetiske ekstra argumenter og ingen testdublet. Standardkommandoen med de kommercielle standardværdier var ikke kørt mod en kommerciel fil under den forudgående åbne validering. Den efterfølgende destinationsrapport er registreret nedenfor.

Den nonstokastiske instans rapporterede efterfølgende **Stigende** `Sekunder`. Den egne apploader og DOLens tælleløkke virkede dermed i discmiljøet med referenceBI2, IOS 53 og nøgleindeks `0`. Den kommercielle apploaderafhængighed er fjernet for denne kombination. Testfilens faktiske SHA256 er efterfølgende aflæst som `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e`, og apploadersikkerhedskopien er `wbfs/kontrol-backup-vVFGAo`. Aflæsningen viste samme kontrolsum for den aktuelle fil og testmetadata i mappen. Common keybasis i mappen er `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`. Den syntetiske værdi `88fc62c6e7b8544f71bf3f6341a0a9d3938bceb9f3da9e8e24cde94fdf357981` tilhører ikke destinationsfilen. Den aktuelle fil skal bevares som udgangspunkt for BI2testen. Ingen kommerciel fil eller genereret WBFStestfil er versionsstyret. Den aktuelle status findes i [KONTROL.md](KONTROL.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).

## Isoleret kontrol med egen BI2 efter apploaderstart

Scriptcommit `73ea96873d95a404fa60261c66436e8f1e2f8eb3` bygger videre på den vellykkede apploadertest med SHA256 `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e` og sikkerhedskopien `wbfs/kontrol-backup-vVFGAo`. Kun referenceBI2 udskiftes med den egne version med SHA256 `681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6`. Den egne apploader, IOS 53, nøgleindeks `0`, egen DOL, ticket og øvrige kontrollerede metadata bevares. Kommandoen er:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/73ea96873d95a404fa60261c66436e8f1e2f8eb3/scripts/klargor_egen_bi2_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Destinationens størrelse og præcise kontrolsum kontrolleres før WIT hentes. Den oprindelige basisfil med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` skal findes i en sikkerhedskopi. Scriptet stopper uden destinationsændring, hvis forudsætningerne ikke er opfyldt.

Følgende åbne kontroller er bestået:

- Den syntetiske apploaderbasis med SHA256 `88fc62c6e7b8544f71bf3f6341a0a9d3938bceb9f3da9e8e24cde94fdf357981` og syntetisk referenceBI2 gav BI2testen SHA256 `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3`. Begge udgangsværdier var syntetiske på daværende tidspunkt. Den senere åbne standardbygning gav samme slutsum, fordi begge forløb ender med de samme egne komponenter og metadata, som dokumenteret nedenfor.
- Testen ændrede `tmd.bin` ved `0x19a..0x19b`, `0x1f4..0x1fe` og `0x200..0x207` samt `h3.bin` ved `0x0..0x4` og `0x6..0x13`. `boot.bin` var uændret. Alle ændringer lå inden for de udtrykkeligt tilladte afledte felter.
- Apploader, DOL, ticket, FST, certifikat, DiscID og region var byteidentiske med apploaderbasis. DATAoffset forblev `0xf800000`, nøgleindeks `0` og TMDsystemversion IOS 53. Testfilens størrelse forblev 6.291.456 byte.
- Gentagen kørsel stoppede på den ændrede destinationskontrolsum uden ny sikkerhedskopi. Forkert referenceBI2, manglende original og allerede egen BI2 stoppede uden destinationsændring. En destinationsfil på 6.291.457 byte stoppede før kontrolsumberegning.
- Genoprettelse returnerede til apploaderbasis og bevarede både basisfil og testfil. Gentagen genoprettelse bestod. En ændret destination og en ændret testkopi blev afvist uden overskrivning.
- Forventede Pythonfejl vises som korte danske meddelelser, som begynder med `Stop:`, uden Pythontraceback. `bash -n`, begge indlejrede Pythonblokke, artefakternes SHA256SUMS, `git diff --check` samt sprogkontrol, stedordskontrol og terminologkontrol bestod. Shellcheck er ikke installeret og blev ikke kørt.
- RawURLen var byteidentisk med scriptfilen. Rawscriptet gennemførte en frisk åben syntetisk test og genoprettelse med almindelig WIThentning, syntetiske ekstra argumenter og ingen testdublet. Standardkommandoen med de kommercielle standardværdier er ikke kørt mod en kommerciel fil under den lokale validering.

Den nonstokastiske instans rapporterede efterfølgende **Stigende sekunder** fra USBLoader GXs spiloversigt. Den egne apploader og den egne BI2 virkede dermed sammen med den egne DOL, IOS 53 og nøgleindeks `0`. Begge kommercielle referencekomponenter er fjernet for netop denne kombination. Den præcise sidste skærmlinje er ikke oplyst. Den efterfølgende skrivebeskyttede aflæsning bekræftede testfilens identitet og standardgengivelsen som dokumenteret nedenfor. Ingen kommerciel donorfil er versionsstyret.

## Standardgengivelse efter vellykket egen BI2start

Scriptkontrollen af de isolerede tests viser, at ticket og TMD stammer fra den åbne original. Referenceapploaderen og referenceBI2 var de eneste kommercielle komponenter i den vellykkede kæde. Standardbygningen er derfor opdateret til at:

1. Bygge den tidligere åbne konceptfil som IOS 21basis med nøgleindeks `151`.
2. Ændre TMDsystemversion til IOS 53 og komponere med WIT.
3. Ændre `common_key_index` til `0` med WIT og komponere standardkandidaten.
4. Verificere, pakke ud og sammenligne alle filer med IOS 21basis.

`scripts/valider_artefakter.py` kontrollerer nu også BI2 mod kilden, IOS, nøgleindeks og konsistente title IDer. For standardkonceptet tillades kun:

- `ticket.bin`: præcist `0x1f1`, `0x24c` og `0x24d` med de dokumenterede værdier og uændret title key.
- `tmd.bin`: IOSbyten `0x18b` samt de tidligere dokumenterede afledte felter. Signaturfeltet skal være uændret.
- `sys/boot.bin`: kun placeringsfelterne `0x420..0x42f`, hvis WIT ændrer dem.
- `h3.bin`: kun kontrolsumområdet `0x00..0x13`, hvis WIT ændrer det.

Alle andre filer skal være byteidentiske. DATAoffset skal fortsat være `0xf800000`.

### Faktisk åben bygning

Den fulde kommando `./scripts/byg_konceptbevis.sh` stoppede før artefaktændring, fordi den første pakke fra `pkg.devkitpro.org` gav HTTP 403. For at validere artefaktændringen uden at omgå afvisningen blev den uændrede versionsstyrede DOL brugt sammen med de officielle WITskabeloner og HackMiiISOen. To uafhængige artefaktbygninger uden kompilering blev kørt med den fastlåste WITversion og kontrollerede SHA256værdier.

Følgende kontroller bestod for begge bygninger:

- IOS 21basis var byteidentisk med den tidligere versionsstyrede konceptfil med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`.
- Standardkandidaten var byteidentisk mellem bygningerne og med den separate metadatabygning.
- `kontrol [KBCP01].wbfs`, `original [TMPLTP].wbfs` og `direkte-pal [TMPLTP].wbfs` var byteidentiske med de tidligere artefakter.
- WITverifikation og efterfølgende udpakning bestod for alle fire WBFSfiler.
- DOL, apploader og BI2 var byteidentiske med kilderne.
- IOS 53, nøgleindeks `0`, konsistente title IDer og DATAoffset `0xf800000` bestod.
- Den faktiske forskel fra IOS 21basis var kun `ticket.bin` ved `0x1f1`, `0x24c..0x24d` og `tmd.bin` ved `0x18b`, `0x19a..0x19b`. `boot.bin` og `h3.bin` var uændrede.
- Standardkandidatens størrelse var 6.291.456 byte og SHA256 `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3`.

Samme slutsum som i den tidligere syntetiske BI2test er dermed reproduceret direkte fra den versionsstyrede åbne basis. Den efterfølgende destinationsaflæsning bekræftede, at den reproducerede artefakt er byteidentisk med den faktiske vellykkede fil.

Fire negative kontroller bestod: ændret egen BI2, ændret ticket title key, ændret TMDsignatur og forkert forventet IOS blev alle afvist. `bash -n`, Pythonsyntakskontrol, artefakternes SHA256SUMS og `git diff --check` bestod. Shellcheck er ikke installeret og blev ikke kørt.

### Skrivebeskyttet destinationsaflæsning

`scripts/aflaes_egen_bi2_resultat_usb.sh` kræver filstørrelsen 6.291.456 byte før hashing, sammenligner den aktuelle konceptfil med standardkandidaten og viser BI2sikkerhedskopiernes basis- og testkontrolsummer. Scriptet ændrer ingen filer og kontrolsummerer ingen store fremmede WBFSfiler.

Lokale kontroller bestod for en matchende kandidat, en afvigende fil og en fil på 6.291.457 byte. Den forkerte størrelse stoppede før kontrolsumberegning. RawURLen ved commit `9624c3a1b8c8b26f652e82af2af87552715e3293` blev også kontrolleret byteidentisk og bestod en frisk syntetisk aflæsningstest.

Den faktiske destinationsaflæsning er nu gennemført mod `/run/media/cric/WII`. Den aktuelle fil og standardkandidaten har begge SHA256 `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3`. Sikkerhedskopien er `/run/media/cric/WII/wbfs/kontrol-backup-VIUQ2B` med basis SHA256 `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e` og samme test SHA256 som den aktuelle fil. Scriptet meldte, at metadata matcher den aktuelle fil, og at ingen filer blev ændret.

Standardgengivelsen er derfor bekræftet. Den åbne standardartefakt er byteidentisk med den fil, som gav stigende sekunder på Wii, og ingen ny destinationsprøve er nødvendig for at dokumentere dette resultat.

## Bygning på GitHub Actions

Alle nye bygninger køres på GitHub Actions med `.github/workflows/byg.yml`. Workflowen startes ved PRændringer, push til `main` og manuel start. Der køres ingen bygning på den nonstokastiske instans’ maskinel.

Workflowen bevarer `artefakter/SHA256SUMS` før bygningen og kører `./scripts/byg_konceptbevis.sh` på `ubuntu-latest`. Derefter kontrolleres alle fem artefakter mod de bevarede kontrolsummer, og `git diff --exit-code -- artefakter` kræver, at de versionsstyrede filer er uændrede. Der uploades eller offentliggøres ingen pakker.

Den første kørsel `52585394235` fejlede i byggetrinnet efter 12 sekunder, fordi den første devkitPropakke gav HTTP 403. Den officielle APTvej gav samme afvisning under kildekontrollen og bruges ikke.

De første containerkørsler genbrugte imagets devkitPPC gennem `VOXELIBRE_DEVKITPRO=/opt/devkitpro` og sprang de tilsvarende `.pkg.tar.zst`hentninger over. Den midlertidige genbrugslogik er fjernet igen efter at versionsforskellene blev konstateret. WIT, skabeloner og HackMiiISO hentes med fastlåste kontrolsummer. `zstd` installeres fra Debians officielle lager.

Den første containerkørsel `52586737376` hentede imaget `20260127` og installerede `zstd`, men stoppede med exit 127, fordi `powerpc-eabi-gcc` ikke blev fundet. Imaget definerede `DEVKITPPC`, men ikke dets binmappe i `PATH`. Ved den efterfølgende kørsel eksporterede workflowen `/opt/devkitpro/devkitPPC/bin` og `/opt/devkitpro/tools/bin` før versionskontrollen. `actions/checkout` er samtidig opgraderet fra v4 til v5 efter runnerens Node20advarsel.

Den efterfølgende kørsel `52587280913` gennemførte kompilering, WBFSkomposition og alle indlejrede valideringer. Den afsluttende sammenligning fejlede kun for DOL og konceptWBFS:

- Fremstillet DOL: `47213fe7f9288ce2c4ee0be0478de7474abf672f77bde6eb523bac434325e524`; kendt vellykket DOL: `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e`.
- Fremstillet konceptWBFS: `3e5e91ad453cfc44bb80dbdf68cfad2e0991d9f3cfe5b6bb4781555b724dd871`; kendt vellykket WBFS: `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3`.
- `kontrol`, `original` og `direkte-pal` var byteidentiske med de versionsstyrede artefakter.

Loggen viste disse afvigelser fra scriptets fastlåste pakker: `newlib 4.6.0.20260123-1` mod `-4`, `crtls 2.0.0-1` mod `2.1.0-1`, `general-tools 1.4.4-1` mod `1.3.1-1` og `libogc 3.0.1-1` mod `3.0.4-1`. Binutils, GCC, rules og gamecube-tools matchede. Det enkelte pakkes bidrag til hashforskellen er ikke isoleret. De kendte artefakter er ikke erstattet.

Kørsel `52605141164` med imaget `20260503` gennemførte også kompilering og indlejrede valideringer, men den afsluttende sammenligning fejlede. Den fremstillede DOL havde SHA256 `d321834fd827f402ffd900c76f0a50c901ff8c85990f4a0cd5d0ce21625b8f96`, og konceptWBFS havde SHA256 `4930895c94cb7fd9e3219c9c68e8da2573e75ca4a4292de66f9c124c651e0e43`. De tre kontrolartefakter var igen byteidentiske. Imaget havde GCC `16.1.0-1`, binutils `2.46.0-1`, libogc `3.1.0-1`, newlib `4.6.0.20260123-4`, crtls `2.0.0-1` og general-tools `1.4.4-1`. De undersøgte images matcher derfor ikke hele det fastlåste versionssæt.

Kørsel `52605520332` bekræftede, at den direkte hentning af den fastlåste binutils-pakke også inde i GitHubcontaineren stoppede med HTTP 403. Den direkte officielle pakkevej er derfor ikke brugbar i de målte miljøer.

## Midlertidig pakkekilde fra tredjepartsarkiv

Den nonstokastiske instans godkendte fortsat arbejde med `wii.leseratte10.de` som udtrykkeligt midlertidig pakkekilde. Alle ni præcise filer blev hentet sekventielt fra arkivet og kontrolleret mod de uændrede SHA256værdier i `scripts/byg_konceptbevis.sh`:

| Fil | Byte | Verificeret SHA256 |
| --- | ---: | --- |
| `devkitppc-binutils-2.45.1-2-linux_x86_64.pkg.tar.zst` | 5.632.451 | `d88df32097d70e578cc1d8f9607fbf8f90e1e7c85b8caa25db1e1d19834f3eac` |
| `devkitppc-mn10200-binutils-2.24-3-linux_x86_64.pkg.tar.zst` | 1.847.775 | `4c2242325db033b250479e0377dd3cc8309877853fa1e347e64cfdbe38f481d6` |
| `devkitppc-gcc-15.2.0-7-linux_x86_64.pkg.tar.zst` | 76.924.698 | `ff3407235013b0ecd9b9b345f4d24771237d32bad80d8d75b5ebe1226c526d45` |
| `devkitppc-newlib-4.6.0.20260123-4-any.pkg.tar.zst` | 583.754 | `2c5277c6b07a5558c9fd8e631d958c6d7784860aa55f5c320cb51371bc07e21b` |
| `devkitppc-rules-1.2.1-1-any.pkg.tar.zst` | 6.421 | `0c3394da451c9dfb3b428d9d61b044eb1eafb947b2b5090ff88525f55c785278` |
| `devkitppc-crtls-2.1.0-1-any.pkg.tar.zst` | 9.590 | `5a1144d515579eee73bb936ca36a8ea739b00d8cf32af3fa4dda21a039881bcd` |
| `general-tools-1.3.1-1-linux_x86_64.pkg.tar.zst` | 29.973 | `7811c6621c43f7c13da3792828644ab3b93ff443f983f810e2afec91cac00d25` |
| `gamecube-tools-1.0.7-1-linux_x86_64.pkg.tar.zst` | 2.795.718 | `e7dea3d441f3951be336a5b52849bdabf191d7157b765b5b3a603ecf6ba233b4` |
| `libogc-3.0.4-1-any.pkg.tar.zst` | 3.908.551 | `879f48e2686e42c54cb90ce3f9e535bd30fa304dc357bcd900fc129c06d5e584` |

De verificerede adresser er registreret i `scripts/pakkearkiv.tsv`. GitHubworkflowen aktiverer dem udtrykkeligt med `VOXELIBRE_PACKAGE_ARCHIVE=1`. Uden denne variabel bruger byggescriptet stadig de officielle URLer. Arkivet er ikke en officiel devkitProvært, og løsningen skal fjernes, når en officiel forsyningsvej igen er mulig. Kontrolkopierne blev fjernet efter hashkontrollen. Der er ikke kørt en lokal kompilering.

GitHub Actionskørsel `52613895442` på commit `62495e24bbbf3aba0804ac671b5b7f33b30df5b4` bestod alle trin den `2026-12-29T21:08:08Z`. Loggen viser præcist ni hentninger fra `wii.leseratte10.de` og nul hentninger fra `pkg.devkitpro.org`. Den anvendte oversætter var `powerpc-eabi-gcc (devkitPPC) 15.2.0`.

Kompilering, WBFSkomposition, udpakning og alle indlejrede valideringer bestod. Den afsluttende kontrol meldte `OK` for alle fem artefakter, og `git diff --exit-code -- artefakter` var tom:

- DOL: `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e`.
- KonceptWBFS: `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3`.
- KontrolWBFS: `ff3c749f9c9a6117998b956eca36baa18b335c7745903f0e5fb5771a2b1c00d7`.
- Originalkontrol: `5e961d8255cd4bedaed0f31ab01f5162121a05d9fe55e9abe4b0a42711a97ca4`.
- Direkte PALkontrol: `bc1e28520c1e51b40cb4fe6791b181b945b86d1c3d673210276926b8245c1374`.

Den fulde standardbygning inklusive kompilering er dermed reproduceret på GitHub uden kommercielle referencefiler. Resultatet er byteidentisk med den fil, som allerede er afprøvet på destinationsmaskinellen, så ingen ny destinationsprøve er nødvendig. Arkivkilden er stadig en midlertidig tredjepartsløsning og skal fjernes, når en officiel forsyningsvej igen er mulig.

Manifestet bestod kontrol for ni entydige filer og fuld dækning. Scriptet stoppede korrekt ved en ugyldig arkivværdi og ved et manglende manifest. `bash -n`, YAMLparking, terminologkontrol, stedordskontrol og `git diff --check` bestod. Shellcheck og actionlint er ikke installeret og blev ikke kørt.
