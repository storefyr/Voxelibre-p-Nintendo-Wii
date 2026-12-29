# Kildeanalyse af WBFSstarten

## Formål og afgrænsning

Dette notat samler den skrivebeskyttede kildeanalyse af startkæden for de egne WBFSfiler. Formålet er at undgå en tilfældig kombinationsændring af IOS, region, ticket, apploader og WBFSgeometri. Common keyindekset, den egne apploader og den egne BI2 er bekræftet i discmiljøet. En generel rodårsag og den installerede cIOSopførsel er stadig ikke bevist. Standardbygningen er opdateret til den observerede konfiguration, og den skrivebeskyttede aflæsning har bekræftet byteidentitet med destinationsfilen.

Den løse DOL og WBFSstarten er to forskellige prøver. Den tidligere løse DOL virkede gennem USBLoader GXs Homebrew Launcher, og den præcise nye DOL meldtes efterfølgende med `Sekunder stiger.` De oprindelige egne WBFSvarianter fejlede derimod fra spiloversigten med sort skærm og frysning. Testen med kommerciel referenceapploader og oprindelig BI2 gav samme resultat. Den efterfølgende test, som også udskiftede BI2 med den kommercielle referenceBI2, gav `Sort skærm igen, frosset Wii`. Den efterfølgende TMDtest med IOS 53 og nøgleindeks `151` fejlede også. Common keytesten ændrede derefter kun nøgleindekset til `0` og WITs to afledte maskebyte. Meldingen `ekunder` stiger fortolkes som `Sekunder` stiger. Apploadertesten udskiftede derefter kun referenceapploaderen med den egne version og meldte **Stigende** `Sekunder`. BI2testen udskiftede til sidst kun referenceBI2 med den egne version og meldte **Stigende sekunder**. Dermed virkede både den egne apploader og den egne BI2 i discmiljøet med IOS 53 og nøgleindeks `0`. HOMEfejlen efter den tidligere løse DOL holdes adskilt fra dette spor.

## Fastlåste kilder

- USBLoader GX r1272, commit `8172a19c42943add5479fe4ceed72190874d59e2`:
  [GameBooter.cpp](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/usbloader/GameBooter.cpp),
  [apploader.c](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/usbloader/apploader.c),
  [disc.c](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/usbloader/disc.c),
  [frag.c](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/usbloader/frag.c),
  [sys.cpp](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/sys.cpp) og
  [libwbfs.c](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/libs/libwbfs/libwbfs.c).
- d2x-cIOS, commit `33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7`:
  [DIPplugin.c](https://raw.githubusercontent.com/wiidev/d2x-cios/33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7/source/dip-plugin/plugin.c),
  [ESplugin.c](https://raw.githubusercontent.com/wiidev/d2x-cios/33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7/source/es-plugin/plugin.c),
  [frag.c](https://raw.githubusercontent.com/wiidev/d2x-cios/33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7/source/dip-plugin/frag.c) og
  [wiidisc.c](https://raw.githubusercontent.com/wiidev/d2x-cios/33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7/source/cios-lib/libwbfs/wiidisc.c).
- libogc v3.0.4, commit `20d90e944b83c8991538e88b00b1e5f309428e85`:
  [common_crt0.S](https://raw.githubusercontent.com/devkitPro/libogc/20d90e944b83c8991538e88b00b1e5f309428e85/tuxedo/common_crt0.S).
- USBLoader GX r1272s rettelser:
  [gamepatches.c](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/patches/gamepatches.c),
  [patchcode.c](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/patches/patchcode.c) og
  [CSettings.cpp](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/settings/CSettings.cpp).
- WITs fastlåste formatdefinition ved commit `fc1c0b840cb3ac41ca6e4f1d5e16da12b47eab58`:
  [file-formats.h](https://raw.githubusercontent.com/Wiimm/wiimms-iso-tools/fc1c0b840cb3ac41ca6e4f1d5e16da12b47eab58/project/src/libwbfs/file-formats.h).
- HackMiis beskrivelse af den åbne apploader og ISOskabelon:
  [Open-Source Apploader, ISO template](https://hackmii.com/2008/08/open-source-apploader-iso-template/).
- Generel apploaderdokumentation med BI2 og lowmem:
  [Apploader hos GC-Forever](https://www.gc-forever.com/wiki/index.php?title=Apploader).
- HackMiis beskrivelse af ticketfeltet ved `0x1f1`:
  [Korean Wii](https://hackmii.com/2008/09/korean-wii/).

GitHubfilerne er hentet fra `raw.githubusercontent.com` med fuld commit-SHA. En nyere enhancedgren af USBLoader GX er ikke brugt som beskrivelse af r1272.

## Observationsmatrix

| Egenskab | Egen direkte PALvariant | Egen FSTgenskabt variant | Virkende kommerciel reference |
| --- | --- | --- | --- |
| DATAoffset | `0x50000` | `0xf800000` | `0xf800000` |
| DATAs størrelse | `0x2020000` | `0x220000` | `0x107bc0000` |
| Ticket og TMD | Falsk signering | Falsk signering | Gyldigt signeret ifølge WIT |
| `common_key_index` | `151` | `151` | `0` |
| TMDsystemversion | IOS 21 | IOS 21 | IOS 53 |
| Apploader | 12.320 byte | 12.320 byte | 246.012 byte |
| Apploaderheader | Entry `0x81200000`, size `0x2000`, trailer `0x1000` | Samme | Entry `0x81200294`, size `0x1b5c`, trailer `0x3a580` |
| Destinationsresultat | Sort skærm og frysning | Sort skærm og frysning | Starter normalt |

De kommercielle metadata er afledte oplysninger fra den allerede gennemførte lokale aflæsning. Spiltitel, filnavn, nøgler og hele filens kontrolsum er ikke registreret her. To aflæsninger har forskellige `boot.bin`- og `fst.bin`kontrolsummer, så samme titel eller partitionsplacering kan ikke antages. Kun fælles dokumenterede felter sammenlignes.

## IOSvalg i den faktiske r1272kilde

Den nonstokastiske instans har aflæst **USBLoader GX revision 1272**. Både `direkte-pal` og det virkende kommercielle spil står til **Game IOS: Use global**.

I `source/usbloader/GameBooter.cpp:266` vælger r1272:

```cpp
u8 iosChoice = game_cfg->ios == INHERIT ? Settings.cios : game_cfg->ios;
```

`Use global` svarer dermed til `INHERIT` og bruger den samme globale `Settings.cios` for begge spil. Den fundne TMDbaserede automatiske IOSlæsning i den nyere udvidede gren ved commit `e25c4f3501ed957b7db73f79c51fdf00715ab2e2` må ikke tillægges r1272.

Den numeriske globale værdi samt cIOSbase og revision er stadig ukendt. Da begge spil arver samme værdi, er en forskel i den viste Game IOSindstilling ikke en forklaring på den observerede forskel. En inkompatibel cIOSbase kan stadig være relevant for de egne discmetadata.

`BlockIOSReload()` kaldes for d2x med `iosChoice`, altså den samme globale cIOSværdi, og ikke med TMDens IOS21. d2x modtager `mode = 2` og dette IOSnummer gennem `IOCTL_ES_SET_FAKE_IOS_LAUNCH`. Loaderens globale IOSvalg er derfor ikke i sig selv bevis for, at TMDfeltet er uden betydning.

d2x’ ESplugin bruger nemlig TMDens `sys_version` direkte i `__ES_RemoveError002()`:

```cpp
os_kernel_set_version((((u32)titleMetaData->sys_version)<<16) | 0xFFFF);
```

`IOCTL_ES_DIVERIFY` kalder `__ES_RemoveError002()` før `ES_HandleIoctlv()`. TMDens title ID skal desuden matche `config.title_id`, og `config.fakelaunch != 0` kræves. De statiske title IDer er nu kontrolleret på tværs af `boot.bin`, ticket og TMD: Alle peger på `00010000 4b425050` (`KBPP`), og WIT viser samme ID for disc, ticket, TMD og boot. Den faktiske kørselstilpasning og `fakelaunch` er stadig ikke målt på destinationsmaskinellen. Den efterfølgende destinationsprøve med IOS 53 gav `Sort skærm igen, frosset Wii`, så TMDsystemversion alene er ikke tilstrækkelig.

## WBFSgeometri og fragmentlæsning

Alle fire egne WBFSfiler har samme første headerfelter:

```text
57 42 46 53 00 00 30 00 09 15 01 00 01 00 00 00
```

Det giver:

- `n_hd_sec = 12288` og HDsektorstørrelse `512` byte.
- WBFSsektorstørrelse `2.097.152` byte.
- Fillængde `6.291.456` byte, svarende til `12288 × 512`.
- Informativ WBFSversion `1` og aktiv disc i slot `0`.

WITs fastlåste `file-formats.h` definerer byte `0x0a` som `wbfs_version` med kommentaren “informative version number”. r1272s ældre `wbfs_head_t` har i stedet to reservebyte efter sektorfelterne. Den forskellige betegnelse er dokumenteret, men ingen af kilderne viser, at værdien `1` forårsager startfejlen.

WLBAtabellerne har to aktive blokke:

- Direkte PAL: virtuel blok `0 → fysisk 1` og `4 → 2`.
- FSTgenskabte varianter: virtuel blok `0 → fysisk 1` og `124 → 2`.

Den gamle r1272kode beregner `n_wii_sec` med heltalsdivision:

```cpp
p->n_wii_sec = (p->n_hd_sec / p->wii_sec_sz) * p->hd_sec_sz;
```

For den lille fil giver det `0`, fordi `12288 / 32768` afrundes til `0`. Den nyere WITformel giver `192`. Dette er en reel afvigelse, men `n_wii_sec` bruges ikke af `wbfs_disc_read`, som læser gennem WLBAtabellen. Feltet indgår derimod i ledigplads og trimning.

Start fra FAT bruger `get_frag_list()` og `set_frag_list()`. `wbfs_get_fragments()` og `frag_remap()` oversætter de allokerede WBFSblokke til en logisk fragmentliste, og d2x’ `Frag_Read()` nulfylder ikkeallokerede huller inden for `ff->size`, men returnerer fejl uden for størrelsen. Den faktiske remap og cIOSversion er ikke målt på destinationsmaskinellen. Geometrien er derfor hverken bevist som rodårsag eller endeligt udelukket, men der vælges ikke en geometriændring som næste kontrol.

WIT rapporterede tidligere `file_size = 4194304` og `virtual_size = 4699979776` ved analyse af den direkte fil, mens den faktiske fillængde er 6.291.456 byte. Forskellen er ikke afklaret og må ikke bruges som korruptionsbevis uden yderligere kontrol.

## Ticket, TMD og common key

De egne discbilleder har nulstillede signaturfelter, og WIT rapporterer falsk signering. Den kommercielle reference har gyldigt signerede ticket og TMD ifølge WIT. Falsk signering er en kompatibilitetsfaktor, men er ikke bevist som den udløsende fejl, fordi cIOS normalt er beregnet til at håndtere sådanne discbilleder.

Ticketbyte `0x1f1` er `151` i de egne filer og `0` i den kommercielle reference. WIT betegner `151` som `?`. Et reproduceret åbent eksperiment med `wit copy --common-key 0` ændrede tre byte i `ticket.bin`: `0x1f1: 0x97 → 0x00`, `0x24c: 0x62 → 0x35` og `0x24d: 0x04 → 0x00`. De to sidste er afledte maskebyte. Den tidligere notits om to byte er dermed korrigeret. Originaltesten beholdt falsk signering og IOS 21 og blev ikke sendt til Wii.

HackMiis historiske kilde beskriver, at traditionelle IOS bruger common key 4, mens koreanske IOS kan vælge en anden nøgle ud fra ticketbyte `0x1f1`. En nyere offentlig [rivoændring](https://github.com/pudding-pudding00/rivo/pull/20) beskriver tilsvarende, at andre værdier end `1` behandles som standard Common Key 0. Den præcise opførsel i den installerede cIOS er ikke målt.

Kilden til d2x har i `source/cios-lib/libwbfs/wiidisc.c` funktionen `_decrypt_title_key()` med en fast fællesnøgle og uden kontrol af `common_key_index`. Det forklarer kun partitionsdekrypteringen. ESpluginens `IOCTL_ES_DIVERIFY` kalder den underliggende EShåndtering, men selve kontrollen af ticket og signering fremgår ikke af koden i den medfølgende ESplugin. Den faste nøgle er derfor ikke bevis for, at ES accepterer indeks `151`. DIPpluginens læsesti vælger mellem fragment, WBFS, DVD og WOD. Den faktisk installerede cIOSbase og revision er stadig ukendt.

En åben A/B på den syntetiske IOS 53tilstand bekræftede, at både direkte WBFSkopiering og mappekomposition kun ændrer de tre nævnte ticketbyte. TMD forblev IOS 53, og DOL, apploader, BI2, title key og signaturfelter var byteidentiske. Common keyindekset blev derfor valgt som daværende næste isolerede variabel, ikke som en bevist rettelse.

## Apploader og hukommelsesinitialisering

Den medfølgende HackMiiapploader kommer fra `tredjepart/wii-apploader.tar.gz` med SHA256 `6f3ee1e6fb25f709511f78615ac79794fd02a9ab8a6f6abdb32258aa3a3335a7`.

Apploaderens felter og placering er:

```text
dato:    2008/05/23
entry:   0x81200000
size:    0x2000
trailer: 0x1000
image:   12320 byte
```

ELFplaceringen har `.text` ved `0x81200000`, `.data` ved `0x81200808`, stak ved `0x81208000` og BSS ved `0x81210000`. Vigtige symboler er `al_start`, `al_enter`, `al_load`, `al_exit`, `header_buffer`, `di_buffer` og `disk_header`.

r1272s `source/usbloader/apploader.c:44-80` læser apploaderens indledende felter ved partitionsrelativ offset `0x2440`, beregner længden som `size + trailer`, indlæser koden ved `0x81200000` og kalder startpunktet. Hovedløkken kalder `WDVD_Read(dst, len, offset << 2)` og synkroniserer de indlæste områder.

HackMiiapploaderens `al_load` nulstiller DOLens BSS, når DOLafsnittene er indlæst. USBLoader GXs `AppCleanUp()` i `source/sys.cpp:78-121` nulstiller ikke apploaderens eget BSSområde. Det er et åbent kompatibilitetsspørgsmål, men der er ikke dokumentation for, at netop dette område indeholder fejlværdier på destinationsmaskinellen. Den mærkelige værdi af `disk_header_info` bruges ikke senere og er ikke i sig selv en bevist fejl.

Den kommercielle reference har `entry` `0x81200294`, `size` `0x1b5c`, `trailer` `0x3a580` og filstørrelse 246.012 byte. Feltværdierne er indbyrdes konsistente, men uden den kommercielle binærfil kan hukommelsesplaceringen ikke sammenlignes yderligere. Alle egne DOLhoveder består HackMiiapploaderens egen validering. Den direkte skabelon har `main.dol` ved `0x2f10` inde i det deklarerede apploaderområde, mens de FSTgenskabte varianter placerer den ved `0x5460` uden for området. Begge placeringer fejler, så overlap alene er ikke årsagen.

HackMiis artikel beskriver skabelonen som en DVDorienteret 2008skabelon med Truchaafhængighed. Artiklen nævner også 32 MiB plads og behov for udfyldning før brænding. Det dokumenterer ikke kompatibilitet med moderne USBLoader GX og cIOS, men det er heller ikke bevis for, at den aktuelle WBFSfejl skyldes udfyldning.

## BI2 og hukommelsesinitialisering

Den oprindelige `sys/bi2.bin` er 8.192 byte med SHA256 `681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6`. De første tolv 32bitord er aflæst lokalt fra den validerede artefakt:

```text
debug_monitor_size:    0x00000000
simulated_memory_size: 0x00000000
argument_offset:       0x00000000
debug_flag:            0x00000000
track_location:        0x00000000
track_size:            0x00000000
country_code:          0x00000000
unknown_1:             0x00000001
unknown_2:             0x00000001
unknown_3:             0x00000005
dol_limit:             0x00000000
unknown_4:             0x04000000
```

HackMiiapploaderens `al_load` har et trin, som læser hele BI2området ved offset `0x440` til `fst_address - 0x2000`. Det efterfølgende trin sætter `lowmem->a_bi2` til denne adresse, men sætter selv `a_arena_hi`, `a_fst`, `a_fst_max_size` og `a_simulated_memory_size = 0x01800000`. BI2indholdet bruges dermed ikke af denne kilde til netop disse lowmemværdier. DOLen kan stadig læse BI2 gennem den gemte adresse.

Den generelle apploaderdokumentation beskriver en anden kæde. Først læses de første 32 byte af BI2. Derefter bruges `debugMonSize` og `simMemSize` til debugmonitor og simuleret hukommelse, FSTadressen justeres, hele BI2 indlæses før FST, og `dolLimit` kontrolleres under DOLindlæsningen. Det gør BI2 relevant for samspillet med en kommerciel apploader, men dokumentationen beviser ikke den præcise opførsel i den anvendte kommercielle binær.

Destinationsprøven med kommerciel referenceapploader og den oprindelige BI2 gav sort skærm og frysning. Den efterfølgende isolerede test beholdte netop denne apploader og udskiftede kun BI2 med den kommercielle referenceBI2. Resultatet var `Sort skærm igen, frosset Wii`. Apploader/BI2parret er dermed ikke tilstrækkeligt, og ingen af de to tests skal gentages. Resultatet udelukker ikke ticket, TMD, `common_key_index`, cIOS eller DOLens discmiljø.

Den senere test med den allerede vellykkede egne apploader udskiftede kun referenceBI2 med den egne BI2. Destinationsmeldingen var **Stigende sekunder**. Den egne BI2 er dermed også bekræftet i discmiljøet for kombinationen med egen DOL, IOS 53 og nøgleindeks `0`. Den efterfølgende aflæsning bekræftede testfilens SHA256 som `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3` og sikkerhedskopien som `wbfs/kontrol-backup-VIUQ2B`.

## DOLinitialisering og loaderens rettelser

Den tidligere `program/source/main.c` kaldte `VIDEO_Init()` og derefter `WPAD_Init()`, før billedbuffer blev allokeret, `VIDEO_SetBlack(FALSE)` blev kaldt og den første tekst blev vist. En fejl i `WPAD_Init()` kunne derfor give sort skærm uden at nå programmets synlige tekst. Den tidligere løse DOL virkede under Homebrew Launcher, mens HOMEfejlen viser, at styrings- og returmiljøet skal holdes adskilt fra WBFScontaineren. Den præcise nye DOL er efterfølgende kontrolleret som løs fil og meldtes med `Sekunder stiger.` Det dokumenterer initialiseringen i miljøet i Homebrew Launcher, men ikke i discmiljøet.

libogc v3.0.4s `tuxedo/common_crt0.S` viser, at `__app_start` kalder `PPCEarlyInit`, `PPCExcptInit`, `KThreadInit`, `KIrqInit`, `SYS_Init` og `SYS_PreMain` før `main()`. Manglende systeminitialisering i DOLens startkode er derfor ikke hovedhypotesen. En discspecifik fejl under disse kald eller senere i `main()` er ikke udelukket.

r1272 laver også rettelser i DOLen før startpunktet. Standardværdierne har `videoPatchDol = OFF`, `videopatch = OFF`, `Hooktype = 0` og `GameAspectRatio = ASPECT_SYSTEM_DEFAULT`. `Anti_002_fix()` køres uafhængigt af disse valg, men dets 12bytemønster findes ikke i den tidligere koncept-DOL. De faktiske globale indstillinger er ikke aflæst, så disse rettelser er ikke endeligt udelukket. De er ikke ændret i den valgte test.

## Konklusion og næste handling

Referenceapploaderen med oprindelig BI2, referenceapploaderen med referenceBI2 og TMDtesten med IOS 53 og nøgleindeks `151` gav alle sort skærm og frysning. Common keytesten ændrede derefter kun nøgleindekset til `0` og WITs to afledte maskebyte. Den rapporterede stigende sekundtæller viser WBFSstart og DOLens tælleløkke i discmiljøet for netop denne kombination.

Den faktiske TMDtest har SHA256 `685c1ab1efa2ac7597eb02869f7b3fd57f3ebc1e9df5112ab99490c7d2628dd1`, og den vellykkede common keytest har SHA256 `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`. Common keysikkerhedskopien er `wbfs/kontrol-backup-2RJi65`. Nøgleindeksændringen er den observerede forskel fra den fejlede TMDtest, men resultatet beviser ikke en generel rodårsag eller en fuldt uafhængig åben startkæde.

Apploadertesten udskiftede kun referenceapploaderen med den egne version med SHA256 `85cfe6cc33dbab76baa3164efa14c125a820c6f4de5332fd1a5f5cd6cba4dea4`. Den faktiske testfil har SHA256 `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e`, og sikkerhedskopien er `wbfs/kontrol-backup-vVFGAo`. Mappens common keybasis er `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`. Den nonstokastiske instans rapporterede **Stigende** `Sekunder`.

Den egne apploader og DOLens tælleløkke virkede dermed i discmiljøet med referenceBI2, IOS 53 og nøgleindeks `0`. Den kommercielle apploaderafhængighed er fjernet for denne kombination. Aflæsningen bekræftede samme kontrolsum for den aktuelle fil og apploadertesten i sikkerhedskopien.

BI2testen brugte scriptcommit `73ea96873d95a404fa60261c66436e8f1e2f8eb3` og udskiftede kun referenceBI2 med SHA256 `e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c` med den egne BI2 med SHA256 `681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6`. Den egne apploader, IOS 53, nøgleindeks `0`, egen DOL, ticket og øvrige kontrollerede metadata blev bevaret. Den nonstokastiske instans rapporterede **Stigende sekunder**. Begge kommercielle referencekomponenter er dermed fjernet for den testede kombination.

Scriptkontrollen viser samtidig, at originalens ticket kun afviger ved de dokumenterede nøglebyte, og at TMDen stammer fra den åbne original. Den vellykkede konfiguration kan derfor genskabes uden kommercielle referencefiler. Standardbygningen udfører nu IOSændringen og nøgleændringen direkte på den åbne basis. Den nye kandidat har SHA256 `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3` og kun seks ændrede byte i `ticket.bin` og `tmd.bin`.

Den skrivebeskyttede aflæsning med `scripts/aflaes_egen_bi2_resultat_usb.sh` har bekræftet destinationsfilens SHA256 som `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3` og sikkerhedskopien som `wbfs/kontrol-backup-VIUQ2B`. Metadata matcher den aktuelle fil, så standardgengivelsen er bekræftet uden en ny destinationsprøve. GitHub Actionskørsel `52613895442` bekræftede efterfølgende den fulde standardbygning inklusive kompilering med byteidentiske artefakter. Konceptbeviset kan derfor bruges som basis for den videre Voxelibreplanlægning. Den midlertidige tredjepartspakkekilde skal fjernes, når en officiel forsyningsvej igen er mulig. Den faktiske cIOSopførsel er stadig ikke målt. Valideringsgrænserne findes i [KONTROL.md](KONTROL.md), og testresultaterne findes i [VALIDERING.md](VALIDERING.md).

## Separat HOMEspor

Den løse DOL kalder `exit(0)` ved HOME. Resultatet var sort skærm med bred rød kant og frysning. Dette kan vedrøre libogcs retur.stub eller loaderens retursti og skal undersøges separat. Der må ikke installeres den medfølgende WADfil til forwarder som en del af WBFSdiagnosticeringen.
