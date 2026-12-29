# Selvstændig vejledning til BI2kontrol fra spiloversigten

## Formål og aktuelt resultat

Den forrige A/Btest udskiftede kun HackMiiapploaderen med den kommercielle referenceapploader og beholdt den oprindelige BI2. Testen gav sort skærm og en frosset Wii fra USBLoader GXs spiloversigt. Apploaderen alene er derfor ikke tilstrækkelig, og den test skal ikke gentages.

Næste kontrol bygger videre på netop den fejlede fil. Referenceapploaderen beholdes uændret, og kun BI2 udskiftes med referenceBI2 fra en virkende kommerciel WBFSfil. Dermed er BI2 den eneste ændrede startfil i forhold til den forrige destinationsprøve.

Den almindelige apploaderdokumentation viser, at BI2 bruges til debugmonitor, simuleret hukommelse, FSTplacering og DOLgrænse. Den oprindelige BI2 har SHA256 `681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6`, `simulated_memory_size = 0` og `dol_limit = 0`. Scriptet viser de tekniske BI2felter for både den oprindelige fil og donorfilen.

HOMEfejlen fra den tidligere løse DOL holdes adskilt. Der skal ikke trykkes på HOME under denne test.

## Forudsætninger

- USBlagerpinden er monteret på computeren, og `wbfs/konceptbevis [KBPP01].wbfs` er stadig den forrige apploadertest med referenceapploaderen og den oprindelige BI2.
- Den oprindelige basisfil findes i apploaderens sikkerhedskopi under `wbfs/kontrol-backup-XXXXXX` med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`.
- Destinationsfilen og basisfilen er begge 6.291.456 byte. Størrelsen kontrolleres før kontrolsumberegning.
- En kommerciel WBFSfil med referenceparret findes under `wbfs`. Apploaderen har SHA256 `b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3`, og BI2 har SHA256 `e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c`.
- Linux x86_64 med `bash`, `cat`, `cmp`, `cp`, `curl`, `find`, `mkdir`, `mktemp`, `mv`, `rm`, `sha256sum`, `stat`, `sync`, `tar`, `python3` og `uname`.
- Der er netadgang til den fastlåste WIThentning. Arkivet kontrolleres med SHA256 `df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f`.
- Ingen WADinstallation, cIOSændring, formatering, ændring af loaderens indstillinger eller brug af en separat USBlagerpind.

Hvis en forudsætning ikke er opfyldt, stopper scriptet uden at ændre destinationsfilen. Apploadertesten skal ikke gentages for at omgå en stopmeddelelse.

## Kør forberedelsen som én kommando

Når USBlagerpindens rod er monteret som `/run/media/cric/WII`, køres:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/9316fa1a46e6ba7950636cbb093613a2050cb475/scripts/klargor_bi2_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Hvis monteringsstien er en anden, erstattes kun det sidste argument med den faktiske rodsti. Rodstien skal indeholde mappen `wbfs`.

Kommandoen kører scriptet i en separat proces med `bash`, så en scriptfejl ikke kan lukke den interaktive terminal. Scriptcommit `9316fa1a46e6ba7950636cbb093613a2050cb475` er fastlåst i rawURLen.

## Hvad scriptet automatiserer

1. Kontrollerer destinationsfilens størrelse før dens SHA256 beregnes.
2. Finder den oprindelige basisfil med den fastlåste kontrolsum i destinationen eller en sikkerhedskopi.
3. Henter og kontrollerer den fastlåste WITversion.
4. Søger efter donorparret uden at vise donorens filnavn, spiltitel eller DiscID. Mapper med navnet `kontrol-backup-*` springes over. Kun `sys/apploader.img` og `sys/bi2.bin` uddrages, og hele kommercielle WBFSfiler kontrolsummeres ikke.
5. Kontrollerer, at destinationsfilen har donorapploaderen, den oprindelige BI2 og den kontrollerede DOL. Dermed afvises både grundfilen og en allerede udført BI2test.
6. Erstatter kun BI2 i en midlertidig kopi og bygger testfilen med WIT.
7. Verificerer testfilen og sammenligner original, forrige apploadertest og ny test. Under BI2testen skal apploader, DOL, `boot.bin`, FST, ticket, certifikat, DiscID, region, DATAoffset, `common_key_index` og TMDsystemversion være uændrede. Kun BI2 og afledte kontrolsummer må afvige.
8. Viser de tekniske BI2felter og opretter en entydig sikkerhedskopi med `base.sha256`, `test.sha256` og `gendan.sh`.
9. Placerer testfilen som `wbfs/konceptbevis [KBPP01].wbfs` og kontrollerer den endelige kontrolsum.

Donorfilen ændres ikke. Donorapploaderen og donorBI2 findes kun i den lokale testfil og versionsstyres ikke.

## Start kontrollen på Wii

1. Afmonter USBlagerpinden sikkert fra computeren.
2. Sæt den i Nintendo Wii.
3. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
4. Vælg `konceptbevis [KBPP01].wbfs`, og tryk på START. Åbn ikke Homebrew Launcher.
5. Tryk ikke på HOME. Notér den sidste synlige linje, og om `Sekunder` stiger.

## Tolkning af resultatet

| Observeret resultat | Teknisk betydning |
| --- | --- |
| `Sekunder` stiger | Kombinationen af donorapploader og donorBI2 tillader discstart. Samspillet mellem apploader og BI2 bliver hovedsporet, men en fuldt uafhængig åben startkæde skal stadig fremstilles. |
| Ingen tekst | Heller ikke apploader/BI2parret er tilstrækkeligt. Ticket, `common_key_index`, cIOS og tidligere discmetadata skal derefter undersøges isoleret. |
| Stop ved `TRIN 2: WPAD VENTER` | Fejlen peger på `WPAD_Init()` i discmiljøet. |
| `TRIN 2: WPAD OK` vises, men `Sekunder` står stille | Fejlen peger på den efterfølgende løkke i discmiljøet. |

## Valideringsgrænse

Scriptcommit `9316fa1a46e6ba7950636cbb093613a2050cb475` er kontrolleret byteidentisk gennem rawURLen. Lokale åbne test omfatter syntetiske donorpar, automatisk donorsøgning, anonymisering, trevejs sammenligning, kædet genoprettelse og afvisning af en ændret destination.

Fejltest dækker forkert donor, manglende donor, oprindelig destinationsfil, allerede udskiftet BI2 og en stor destinationsfil, som stoppes før kontrolsumberegning. WIT bevarede også en bevidst afvigende BI2region byte for byte.

Den præcise rawkommando gennemførte den åbne syntetiske BI2test og genoprettelse med kun WIThentningen erstattet af det allerede SHA256verificerede lokale arkiv. Testdubletten blev fjernet omgående. Almindelig WIThentning gav HTTP 502 og er ikke dokumenteret som bestået. Den kommercielle BI2destinationsprøve afventer.

## Genopret tilstanden før BI2testen

Den præcise kommando står i scriptets uddata. Den har denne form, hvor `XXXXXX` erstattes af sikkerhedskopimappens faktiske suffiks:

```bash
bash "/run/media/cric/WII/wbfs/kontrol-backup-XXXXXX/gendan.sh"
```

Hvis kommandoen ikke længere er synlig, findes BI2sikkerhedskopiens basisfil med:

```bash
find /run/media/cric/WII -maxdepth 3 -type f -name base.sha256 -print
```

Brug den tilhørende mappe og kør `bash "MAPPESTI/gendan.sh"`. Genoprettelsen kontrollerer begge kontrolsummer, bevarer den afprøvede WBFSfil som `bi2-test [KBPP01].wbfs` og returnerer til apploadertesten umiddelbart før BI2testen. En destination, som er ændret siden testen, overskrives ikke.

Den ældre apploadersikkerhedskopi bevares uændret og kan bruges separat til at returnere til den oprindelige basisfil.

Den tekniske validering findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).
