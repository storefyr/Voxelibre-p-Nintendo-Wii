# Kildeanalyse af den fejlede WBFSstart

## Formål og afgrænsning

Dette notat samler den skrivebeskyttede kildeanalyse af startkæden for de egne WBFSfiler. Formålet er at undgå en tilfældig kombinationsændring af IOS, region, ticket, apploader og WBFSgeometri. Der er endnu ikke fundet en bevist rodårsag.

Den løse DOL og WBFSstarten er to forskellige prøver. Den løse DOL virkede gennem USBLoader GXs Homebrew Launcher. Alle de egne WBFSvarianter fejlede derimod fra spiloversigten med sort skærm og frysning. HOMEfejlen efter den løse DOL holdes adskilt fra dette spor.

## Fastlåste kilder

- USBLoader GX r1272, commit `8172a19c42943add5479fe4ceed72190874d59e2`:
  [GameBooter.cpp](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/usbloader/GameBooter.cpp),
  [apploader.c](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/usbloader/apploader.c),
  [disc.c](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/usbloader/disc.c),
  [sys.cpp](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/sys.cpp) og
  [libwbfs.c](https://raw.githubusercontent.com/wiidev/usbloadergx/8172a19c42943add5479fe4ceed72190874d59e2/source/libs/libwbfs/libwbfs.c).
- d2x-cIOS, commit `33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7`:
  [DIPplugin.c](https://raw.githubusercontent.com/wiidev/d2x-cios/33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7/source/dip-plugin/plugin.c),
  [ESplugin.c](https://raw.githubusercontent.com/wiidev/d2x-cios/33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7/source/es-plugin/plugin.c) og
  [wiidisc.c](https://raw.githubusercontent.com/wiidev/d2x-cios/33ad1eeeb8f562df99e7d7ca428fdd36e0e31be7/source/cios-lib/libwbfs/wiidisc.c).
- HackMiis beskrivelse af den åbne apploader og ISOskabelon:
  [Open-Source Apploader, ISO template](https://hackmii.com/2008/08/open-source-apploader-iso-template/).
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
| Apploaderheader | Entry `0x81200000`, size `0x2000`, trailer `0x1000` | Samme | Endnu ikke aflæst |
| Destinationsresultat | Sort skærm og frysning | Sort skærm og frysning | Starter normalt |

De kommercielle metadata er afledte oplysninger fra den allerede gennemførte lokale aflæsning. Spiltitel, filnavn, nøgler og hele filens kontrolsum er ikke registreret her.

## IOSvalg i den faktiske r1272kilde

Den nonstokastiske instans har aflæst **USBLoader GX revision 1272**. Både `direkte-pal` og det virkende kommercielle spil står til **Game IOS: Use global**.

I `source/usbloader/GameBooter.cpp:266` vælger r1272:

```cpp
u8 iosChoice = game_cfg->ios == INHERIT ? Settings.cios : game_cfg->ios;
```

`Use global` svarer dermed til `INHERIT` og bruger den samme globale `Settings.cios` for begge spil. Den fundne TMDbaserede automatiske IOSlæsning i den nyere enhancedgren ved commit `e25c4f3501ed957b7db73f79c51fdf00715ab2e2` må ikke tillægges r1272.

Den numeriske globale værdi samt cIOSbase og revision er stadig ukendt. Da begge spil arver samme værdi, er en forskel i den viste Game IOSindstilling ikke en forklaring på den observerede forskel. En inkompatibel cIOSbase kan stadig være relevant for de egne discmetadata.

## WBFSgeometri og fragmentlæsning

Alle fire egne WBFSfiler har samme første headerfelter:

```text
57 42 46 53 00 00 30 00 09 15 01 00 01 00 00 00
```

Det giver:

- `n_hd_sec = 12288` og HDsektorstørrelse `512` byte.
- WBFSsektorstørrelse `2.097.152` byte.
- Fillængde `6.291.456` byte, svarende til `12288 × 512`.
- Formatversion `1` og aktiv disc i slot `0`.

WLBAtabellerne har to aktive blokke:

- Direkte PAL: virtuel blok `0 → fysisk 1` og `4 → 2`.
- FSTgenskabte varianter: virtuel blok `0 → fysisk 1` og `124 → 2`.

Den gamle r1272kode beregner `n_wii_sec` med heltalsdivision:

```cpp
p->n_wii_sec = (p->n_hd_sec / p->wii_sec_sz) * p->hd_sec_sz;
```

For den lille fil giver det `0`, fordi `12288 / 32768` afrundes til `0`. Den nyere WITformel giver `192`. Dette er en reel afvigelse, men ikke i sig selv bevis for startfejlen. `wbfs_disc_read` bruger WLBAtabellen direkte, og `wbfs_get_fragments` bruger primært `n_wbfs_sec_per_disc`. Slot `0` ligger inden for den beregnede discgrænse.

En lokal simulering af fragmentlisten med korrekte partitionsrelative adresser gav de forventede virtuelle adresser for partitionstabellen og begge DATAoffsets. Simuleringen er ikke en hardwaretest og beviser ikke cIOSdekryptering. WBFSgeometri må derfor ikke ændres som en påstået rettelse uden en ny isoleret prøve.

WIT rapporterede tidligere `file_size = 4194304` og `virtual_size = 4699979776` ved analyse af den direkte fil, mens den faktiske fillængde er 6.291.456 byte. Forskellen er ikke afklaret og må ikke bruges som korruptionsbevis uden yderligere kontrol.

## Ticket, TMD og common key

De egne discbilleder har nulstillede signaturfelter, og WIT rapporterer falsk signering. Den kommercielle reference har gyldigt signerede ticket og TMD ifølge WIT. Falsk signering er en kompatibilitetsfaktor, men er ikke bevist som den udløsende fejl, fordi cIOS normalt er beregnet til at håndtere sådanne discbilleder.

Ticketbyte `0x1f1` er `151` i de egne filer og `0` i den kommercielle reference. Et lokalt eksperiment med `wit copy --common-key 0` ændrede kun to byte i `ticket.bin` og efterlod stadig falsk signering og IOS 21. Artefakten blev ikke sendt til Wii og er ikke en dokumenteret rettelse.

HackMiis historiske kilde beskriver, at traditionelle IOS bruger common key 4, mens koreanske IOS kan vælge en anden nøgle ud fra ticketbyte `0x1f1`. En nyere offentlig [rivoændring](https://github.com/pudding-pudding00/rivo/pull/20) beskriver tilsvarende, at andre værdier end `1` behandles som standard Common Key 0. Den præcise opførsel i den installerede cIOS er ikke målt. Common key `151` er derfor nedprioriteret som selvstændig årsag, ikke endeligt udelukket.

Kilden til d2x har i `source/cios-lib/libwbfs/wiidisc.c` en hjælpefunktion med en fast fællesnøgle og uden kontrol af indekset for common key. Den fil er ikke i sig selv bevis for hele den installerede cIOSstartkæde. ESpluginens `IOCTL_ES_DIVERIFY` kalder den underliggende EShandler, mens DIPpluginens læsesti vælger mellem fragment, WBFS, DVD og WOD.

## Apploader og hukommelsesinitialisering

Den medfølgende HackMiiapploader kommer fra `tredjepart/wii-apploader.tar.gz` med SHA256 `6f3ee1e6fb25f709511f78615ac79794fd02a9ab8a6f6abdb32258aa3a3335a7`.

Header og layout er:

```text
dato:    2008/05/23
entry:   0x81200000
size:    0x2000
trailer: 0x1000
image:   12320 byte
```

ELFlayoutet har `.text` ved `0x81200000`, `.data` ved `0x81200808`, stack ved `0x81208000` og BSS ved `0x81210000`. Vigtige symboler er `al_start`, `al_enter`, `al_load`, `al_exit`, `header_buffer`, `di_buffer` og `disk_header`.

r1272s `source/usbloader/apploader.c:44-80` læser apploaderheaderen ved partitionsrelativ offset `0x2440`, beregner længden som `size + trailer`, indlæser koden ved `0x81200000` og kalder entrypunktet. Hovedløkken kalder `WDVD_Read(dst, len, offset << 2)` og flusher de indlæste områder.

HackMiiapploaderens `al_load` nulstiller DOLens BSS, når DOLafsnittene er indlæst. USBLoader GXs `AppCleanUp()` i `source/sys.cpp:78-121` nulstiller ikke apploaderens eget BSSområde. Det er et åbent kompatibilitetsspørgsmål, men der er ikke dokumentation for, at netop dette område indeholder fejlværdier på destinationsmaskinellen. Den mærkelige `disk_header_info`-pointer bruges ikke senere og er ikke i sig selv en bevist fejl.

HackMiis artikel beskriver skabelonen som en DVDorienteret 2008skabelon med Truchaafhængighed. Artiklen nævner også 32 MiB plads og behov for padding før brænding. Det dokumenterer ikke kompatibilitet med moderne USBLoader GX og cIOS, men det er heller ikke bevis for, at den aktuelle WBFSfejl skyldes padding.

## Konklusion og næste handling

Der er ikke grundlag for at ændre common key, IOS, apploader, PALtilstand og WBFSgeometri samtidigt. Den enkle forskel i den viste Game IOSindstilling er afkræftet som forklaring, fordi begge spil bruger `Use global` og r1272 dermed vælger samme globale cIOS.

Næste handling er en skrivebeskyttet aflæsning af den virkende kommercielle references apploaderheader og WBFSgeometri med:

```bash
./scripts/aflaes_reference_metadata.sh "/sti/til/virkende-spil.wbfs"
```

Scriptet henter den fastlåste WITversion til en entydig midlertidig mappe, kontrollerer SHA256, udtrækker kun små metadatafiler og sletter mellemlageret. Uddata indeholder ikke spiltitel, filnavn, DiscID, titel- eller partitionsnøgler eller hele WBFSfilens kontrolsum.

Sammenligningen skal bruges til at vælge én efterfølgende variabel. Hvis apploaderen skal testes i en sammenligning, ændres kun apploaderen. Hvis ticket eller TMD skal testes, ændres kun det område. Der fremstilles ikke en ny WBFSartefakt, før den lokale analyse har navngivet det første fejlede trin: cIOSåbning og verifikation, apploaderindlæsning og initialisering eller DOLentry.

## Separat HOMEspor

Den løse DOL kalder `exit(0)` ved HOME. Resultatet var sort skærm med bred rød kant og frysning. Dette kan vedrøre libogcs retur.stub eller loaderens retursti og skal undersøges separat. Der må ikke installeres den medfølgende WADfil til forwarder som en del af WBFSdiagnosticeringen.
