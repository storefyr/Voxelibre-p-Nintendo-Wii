# Selvstændig vejledning til TMDkontrol fra spiloversigten

## Formål og aktuelt resultat

Den kommercielle referenceapploader blev først testet med den oprindelige BI2 og derefter med den kommercielle referenceBI2. Begge tests gav sort skærm og en frosset Wii fra USBLoader GXs spiloversigt. Ingen af disse to tests skal gentages.

Næste kontrol ændrer kun TMDfeltet `sys_version` fra IOS 21 til IOS 53. Referenceapploaderen, referenceBI2, den egne DOL, ticket, `common_key_index = 151` og de øvrige discmetadata bevares fra den seneste BI2test. Dermed er TMDsystemversion den eneste tilsigtede ændring i forhold til den netop fejlede test.

Kilden til d2x bruger TMDens `sys_version` direkte i `__ES_RemoveError002()`. Samtidig bruger hjælpefunktionen til WBFS i d2x en fast fællesnøgle uden at læse `common_key_index`. Det gør TMDsystemversion til et stærkere isoleret spor end en ny common keyændring. Den installerede cIOSopførsel er stadig ikke målt, og hypotesen er ikke en bevist rodårsag.

HOMEfejlen fra den tidligere løse DOL holdes adskilt. Der skal ikke trykkes på HOME under denne test.

## Forudsætninger

- USBlagerpinden er monteret på computeren.
- `wbfs/konceptbevis [KBPP01].wbfs` er stadig den seneste BI2test med den kommercielle referenceapploader og den kommercielle referenceBI2. Den aktuelle fil må ikke genoprettes eller erstattes før TMDtesten.
- Den seneste BI2test har stadig den egne DOL, den oprindelige ticket, `common_key_index = 151` og TMDsystemversion IOS 21.
- Den oprindelige basisfil findes stadig i destinationen eller i en sikkerhedskopi under `wbfs/kontrol-backup-*` med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`.
- Destinationsfilen er 6.291.456 byte. Størrelsen kontrolleres før kontrolsumberegning.
- Referenceapploaderen har SHA256 `b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3`, og referenceBI2 har SHA256 `e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c`.
- Linux x86_64 med `bash`, `cat`, `cmp`, `cp`, `curl`, `find`, `mkdir`, `mktemp`, `mv`, `rm`, `sha256sum`, `stat`, `sync`, `tar`, `python3` og `uname`.
- Der er netadgang til den fastlåste WIThentning. Arkivet kontrolleres med SHA256 `df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f`.
- Ingen WADinstallation, cIOSændring, formatering, ændring af loaderens indstillinger eller brug af en separat USBlagerpind.

Hvis en forudsætning ikke er opfyldt, stopper scriptet uden at ændre destinationsfilen. Hele den sidste meddelelse skal rapporteres. De ældre scripts til BI2 og apploader skal ikke køres igen for at omgå en stopmeddelelse.

## Kør forberedelsen som én kommando

Når USBlagerpindens rod er monteret som `/run/media/cric/WII`, køres:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/88563c96deb5fe2c77406fd3fb9139911fd29108/scripts/klargor_tmd_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Hvis monteringsstien er en anden, erstattes kun det sidste argument med den faktiske rodsti. Rodstien skal indeholde mappen `wbfs`.

Kommandoen kører scriptet i en separat proces med `bash`, så en scriptfejl ikke kan lukke den interaktive terminal. Scriptcommit `88563c96deb5fe2c77406fd3fb9139911fd29108` er fastlåst i rawURLen.

## Hvad scriptet automatiserer

1. Kontrollerer destinationsfilens størrelse før dens SHA256 beregnes.
2. Finder den oprindelige basisfil med den fastlåste kontrolsum i destinationen eller en sikkerhedskopi.
3. Henter og kontrollerer den fastlåste WITversion.
4. Kontrollerer, at destinationen er den seneste BI2test med det forventede referencepar, den kontrollerede DOL og den oprindelige ticket.
5. Ændrer kun TMDsystemversion fra `0000000100000015` til `0000000100000035` i en midlertidig kopi. Scriptet stopper, hvis udgangsværdien ikke er IOS 21.
6. Bygger og verificerer testfilen med WIT og pakker den ud til en ny kontrol.
7. Sammenligner original, seneste BI2test og ny TMDtest. Fra BI2testen til TMDtesten tillades kun TMDbyte `0x18b` samt WITs afledte byte `0x19a` og `0x19b`. TMDens indholdskontrolsum ved `0x1f4` til `0x207` skal forblive uændret.
8. Kontrollerer, at DOL, apploader, BI2, `boot.bin`, FST, ticket, certifikat, `h3.bin`, DiscID, region, DATAoffset og `common_key_index = 151` er bevaret som krævet.
9. Opretter en entydig sikkerhedskopi med `tmd-base.sha256`, `tmd-test.sha256` og `gendan.sh`, placerer testfilen som `wbfs/konceptbevis [KBPP01].wbfs` og kontrollerer den endelige kontrolsum.

Scriptet søger ikke efter kommercielle donorfiler og kontrolsummerer ingen hele kommercielle WBFSfiler. Donorens filnavn, spiltitel og DiscID vises ikke. Den lokale testfil og donorindholdet versionsstyres ikke.

## Start kontrollen på Wii

1. Afmonter USBlagerpinden sikkert fra computeren.
2. Sæt den i Nintendo Wii.
3. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
4. Vælg `konceptbevis [KBPP01].wbfs`, og tryk på START. Åbn ikke Homebrew Launcher.
5. Tryk ikke på HOME. Notér den sidste synlige linje, og om `Sekunder` stiger. Hvis skærmen forbliver sort, skal det også rapporteres.

## Tolkning af resultatet

| Observeret resultat | Teknisk betydning |
| --- | --- |
| `Sekunder` stiger | TMDsystemversion IOS 53 sammen med det beholdte apploader/BI2par tillader discstart. TMDens IOSfelt bliver hovedsporet, men resultatet er ikke en fuldt uafhængig åben startkæde. |
| Ingen tekst | Heller ikke TMDændringen er tilstrækkelig. Ticket og signering, cIOS samt DOLens discmiljø skal derefter undersøges ét isoleret spor ad gangen. |
| Stop ved `TRIN 2: WPAD VENTER` | Fejlen peger på `WPAD_Init()` i discmiljøet. |
| `TRIN 2: WPAD OK` vises, men `Sekunder` står stille | Fejlen peger på den efterfølgende løkke i discmiljøet. |

## Valideringsgrænse

Scriptcommit `88563c96deb5fe2c77406fd3fb9139911fd29108` er kontrolleret byteidentisk gennem rawURLen. Rawscriptet gennemførte en frisk åben syntetisk TMDtest og genoprettelse med almindelig WIThentning og syntetiske referencekontrolsummer som ekstra argumenter. Ingen testdublet blev brugt. Standardkommandoen med de kommercielle standardværdier er ikke kørt mod en kommerciel fil under valideringen.

Den åbne syntetiske BI2test havde SHA256 `e29dbf148e1bc0fa1f51198eb0fd7c8e4835ef8b726380f03a5991f8d77eac7f`, og den afledte syntetiske TMDtest havde SHA256 `1d248187783fc08d38fb028fb00e8a1d6c1efc873c40ddb7ac721710d4ddb108`. Disse værdier er ikke kontrolsummer for den nonstokastiske instans’ kommercielle testfiler.

Testene dækker kun den tilladte TMDændring, bevarelse af de øvrige uddragne filer, sikkerhedskopi, genoprettelse og gentagen genoprettelse. Fejltest dækker allerede IOS 53, forkerte referencekontrolsummer, oprindelig destinationsfil, manglende originalkopi, for stor destinationsfil samt ændret destination og ændret testkopi. Alle negative tests stoppede uden destinationsændring.

Den kommercielle TMDtest afventer stadig destinationsprøve på Wii. Dens faktiske SHA256 kendes først fra scriptets uddata og må ikke erstattes af de syntetiske værdier. Den tekniske validering findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).

## Genopret tilstanden før TMDtesten

Genoprettelse er ikke en del af den næste destinationsprøve og skal ikke køres før testen. Den præcise kommando står i scriptets uddata og har denne form, hvor `XXXXXX` erstattes af sikkerhedskopimappens faktiske suffiks:

```bash
bash "/run/media/cric/WII/wbfs/kontrol-backup-XXXXXX/gendan.sh"
```

Hvis kommandoen ikke længere er synlig, findes TMDsikkerhedskopien med:

```bash
find /run/media/cric/WII -maxdepth 3 -type f -name tmd-base.sha256 -print
```

Brug den tilhørende mappe og kør `bash "MAPPESTI/gendan.sh"`. Genoprettelsen kontrollerer kontrolsummerne, bevarer den afprøvede WBFSfil som `tmd-test [KBPP01].wbfs` og returnerer til BI2testen umiddelbart før TMDtesten. Sikkerhedskopien bevares, og en allerede genoprettet destination meldes uden ny ændring. En destination eller testkopi, som er ændret siden testen, overskrives ikke.

De ældre sikkerhedskopier bevares uændret og kan bruges separat til tidligere tilstande.
