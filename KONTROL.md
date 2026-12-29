# Selvstændig vejledning til common keykontrol fra spiloversigten

## Formål og aktuelt resultat

TMDtesten beholdte den kommercielle referenceapploader, den kommercielle referenceBI2, den egne DOL og den oprindelige ticket, men ændrede TMDsystemversion fra IOS 21 til IOS 53. Resultatet var `Sort skærm igen, frosset Wii`. TMDsystemversion IOS 53 er derfor ikke tilstrækkelig alene, og testen skal ikke gentages.

Næste kontrol bygger videre på netop den fejlede TMDtest. Kun `common_key_index` ændres fra `151` til `0` samt WITs to afledte maskebyte. TMDsystemversion IOS 53, referenceapploader, referenceBI2, egen DOL, title key, signaturfelter og øvrige discmetadata bevares.

WIT viser nøgleindeks `151` som et ukendt tegn (`?`), mens den kommercielle reference bruger `0`. d2x’ `_decrypt_title_key()` bruger en fast fællesnøgle uden at læse indekset. Det forklarer kun partitionsdekrypteringen, ikke den underliggende ESkontrol af ticket og signering. Den installerede cIOSopførsel er stadig ikke målt. Nøgleindekset er derfor en isoleret hypotese, ikke en bevist rodårsag.

De statiske title IDer i boot.bin, ticket og TMD er kontrolleret konsistente. DOLens `crt0` kalder også `PPCEarlyInit`, `SYS_Init` og `SYS_PreMain` før `main()`. Manglende title IDtilpasning eller manglende systeminitialisering er derfor ikke valgt som næste ændring.

HOMEfejlen fra den tidligere løse DOL holdes adskilt. Der skal ikke trykkes på HOME under denne test.

## Forudsætninger

- USBlagerpinden er monteret på computeren.
- `wbfs/konceptbevis [KBPP01].wbfs` er stadig den seneste TMDtest med den kommercielle referenceapploader, den kommercielle referenceBI2 og TMDsystemversion IOS 53. Den aktuelle fil må ikke genoprettes eller erstattes før common keytesten.
- TMDtesten har stadig den egne DOL, den oprindelige ticket og `common_key_index = 151`.
- Den oprindelige basisfil findes stadig i destinationen eller i en sikkerhedskopi under `wbfs/kontrol-backup-*` med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`.
- Destinationsfilen er 6.291.456 byte. Størrelsen kontrolleres før kontrolsumberegning.
- Referenceapploaderen har SHA256 `b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3`, og referenceBI2 har SHA256 `e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c`.
- Linux x86_64 med `bash`, `cat`, `cmp`, `cp`, `curl`, `find`, `mkdir`, `mktemp`, `mv`, `rm`, `sha256sum`, `stat`, `sync`, `tar`, `python3` og `uname`.
- Der er netadgang til den fastlåste WIThentning. Arkivet kontrolleres med SHA256 `df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f`.
- Ingen WADinstallation, cIOSændring, NANDændring, formatering, ændring af loaderens indstillinger eller brug af en separat USBlagerpind.

Hvis en forudsætning ikke er opfyldt, stopper scriptet uden at ændre destinationsfilen. Hele den sidste meddelelse skal rapporteres. De ældre scripts til apploader, BI2 og TMD skal ikke køres igen for at omgå en stopmeddelelse.

## Kør forberedelsen som én kommando

Når USBlagerpindens rod er monteret som `/run/media/cric/WII`, køres:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/a669e8c9734f3030e0324e9990d3b3f35a7fd237/scripts/klargor_common_key_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Hvis monteringsstien er en anden, erstattes kun det sidste argument med den faktiske rodsti. Rodstien skal indeholde mappen `wbfs`.

Kommandoen kører scriptet i en separat proces med `bash`, så en scriptfejl ikke kan lukke den interaktive terminal. Scriptcommit `a669e8c9734f3030e0324e9990d3b3f35a7fd237` er fastlåst i rawURLen.

## Hvad scriptet automatiserer

1. Kontrollerer destinationsfilens størrelse før dens SHA256 beregnes.
2. Finder den oprindelige basisfil med den fastlåste kontrolsum i destinationen eller en sikkerhedskopi.
3. Henter og kontrollerer den fastlåste WITversion.
4. Udpakker original og destination og kontrollerer referenceparret, den egne DOL, den oprindelige ticket, konsistente title IDer, IOS 53 og `common_key_index = 151`.
5. Bygger en midlertidig kopi med `wit copy --common-key 0`.
6. Verificerer testfilen med WIT og pakker den ud til en ny kontrol.
7. Tillader kun tre ændringer fra TMDtesten til common keytesten, alle i `ticket.bin`:
   - `0x1f1`: `0x97 → 0x00`.
   - `0x24c`: `0x62 → 0x35`.
   - `0x24d`: `0x04 → 0x00`.
8. Kontrollerer, at TMD, DOL, apploader, BI2, `boot.bin`, FST, certifikat, `h3.bin`, DiscID, region, title key, signaturfelter og DATAoffset er uændrede. `common_key_index` skal være `0`, og IOS skal stadig være `53`.
9. Opretter en entydig sikkerhedskopi med `key-base.sha256`, `key-test.sha256` og `gendan.sh`, placerer testfilen som `wbfs/konceptbevis [KBPP01].wbfs` og kontrollerer den endelige kontrolsum.

Scriptet søger ikke efter kommercielle donorfiler og kontrolsummerer ingen hele kommercielle WBFSfiler. Donorens filnavn, spiltitel og DiscID vises ikke. Den lokale testfil og donorindholdet versionsstyres ikke. Forventede stop vises som en kort dansk meddelelse, som begynder med `Stop:`, uden Pythontraceback.

## Start kontrollen på Wii

1. Notér værdierne for `Common keytestens SHA256` og `Mappe med sikkerhedskopi` fra scriptets uddata.
2. Afmonter USBlagerpinden sikkert fra computeren.
3. Sæt den i Nintendo Wii.
4. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
5. Vælg `konceptbevis [KBPP01].wbfs`, og tryk på START. Åbn ikke Homebrew Launcher.
6. Tryk ikke på HOME. Notér den sidste synlige linje, og om `Sekunder` stiger. Hvis skærmen forbliver sort, skal det også rapporteres.

## Tolkning af resultatet

| Observeret resultat | Teknisk betydning |
| --- | --- |
| `Sekunder` stiger | `common_key_index = 0` sammen med det beholdte IOS 53 og referencepar tillader discstart. Nøgleindekset bliver hovedsporet, men resultatet er ikke en fuldt uafhængig åben startkæde. |
| Ingen tekst | Heller ikke nøgleindeksændringen er tilstrækkelig. Ticket og TMDsignering, cIOS samt DOLens discmiljø skal derefter undersøges ét isoleret spor ad gangen. |
| Stop ved `TRIN 2: WPAD VENTER` | Fejlen peger på `WPAD_Init()` i discmiljøet. |
| `TRIN 2: WPAD OK` vises, men `Sekunder` står stille | Fejlen peger på den efterfølgende løkke i discmiljøet. |

## Valideringsgrænse

Scriptcommit `a669e8c9734f3030e0324e9990d3b3f35a7fd237` er kontrolleret byteidentisk gennem rawURLen. Rawscriptet gennemførte en frisk åben syntetisk common keytest og genoprettelse med almindelig WIThentning og syntetiske referencekontrolsummer som ekstra argumenter. Ingen testdublet blev brugt. Standardkommandoen med de kommercielle standardværdier er ikke kørt mod en kommerciel fil under valideringen.

Den åbne syntetiske TMDtest havde SHA256 `1d248187783fc08d38fb028fb00e8a1d6c1efc873c40ddb7ac721710d4ddb108`, og den afledte syntetiske common keytest havde SHA256 `83ae5335f8b2fe40632710da10f5135babdae3aaf68f995ab675a5baad5ca243`. Disse værdier er ikke kontrolsummer for den nonstokastiske instans’ kommercielle testfiler.

Både direkte WBFSkopiering og mappekomposition gav samme åbne testkontrolsum. Testene dækker de tre tilladte ticketændringer, bevarelse af alle øvrige uddragne filer, sikkerhedskopi og gentagen genoprettelse. Fejltest dækker allerede ændret ticket, forkerte referencekontrolsummer, IOS 21, oprindelig destinationsfil, manglende originalkopi, for stor destinationsfil samt ændret destination og ændret testkopi. Alle negative tests stoppede uden destinationsændring.

Den kommercielle common keytest afventer stadig destinationsprøve på Wii. Dens faktiske SHA256 kendes først fra scriptets uddata og må ikke erstattes af de syntetiske værdier. Den tekniske validering findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).

## Genopret tilstanden før common keytesten

Genoprettelse er ikke en del af den næste destinationsprøve og skal ikke køres før testen. Den præcise kommando står i scriptets uddata og har denne form, hvor `XXXXXX` erstattes af sikkerhedskopimappens faktiske suffiks:

```bash
bash "/run/media/cric/WII/wbfs/kontrol-backup-XXXXXX/gendan.sh"
```

Hvis kommandoen ikke længere er synlig, findes common keysikkerhedskopien med:

```bash
find /run/media/cric/WII -maxdepth 3 -type f -name key-base.sha256 -print
```

Brug den tilhørende mappe og kør `bash "MAPPESTI/gendan.sh"`. Genoprettelsen kontrollerer kontrolsummerne, bevarer den afprøvede WBFSfil som `common-key-test [KBPP01].wbfs` og returnerer til TMDtesten umiddelbart før common keytesten. Sikkerhedskopien bevares, og en allerede genoprettet destination meldes uden ny ændring. En destination eller testkopi, som er ændret siden testen, overskrives ikke.

De ældre sikkerhedskopier bevares uændret og kan bruges separat til tidligere tilstande.
