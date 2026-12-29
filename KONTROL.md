# Selvstændig vejledning til apploaderkontrol fra spiloversigten

## Formål og aktuelt resultat

Den nye `konceptbevis [KBPP01].wbfs` med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` gav sort skærm og frysning fra USBLoader GXs spiloversigt. Ingen trinmarkører blev synlige.

Den præcise nye DOL på 315.072 byte med SHA256 `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e` virkede derimod som løs fil gennem Homebrew Launcher og meldtes med `Sekunder stiger.` Det udelukker ikke en fejl i discmiljøet, men gør led før DOLens første markør til hovedsporet.

Næste kontrol udskifter derfor kun apploaderen. HackMiiapploaderen erstattes med referenceapploaderen fra en allerede virkende kommerciel WBFSfil. Egen DOL og de øvrige discmetadata skal bevares. Dette er en isoleret A/Btest, ikke et færdigt åbent apploaderbevis.

HOMEfejlen med sort skærm og bred rød kant fra den tidligere løse DOL holdes adskilt. Der skal ikke trykkes på HOME under denne test.

## Forudsætninger

- USBlagerpinden er monteret på computeren, og roden indeholder `wbfs/konceptbevis [KBPP01].wbfs`.
- Den eksisterende WBFSfil har SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`.
- En kommerciel WBFSfil med referenceapploaderens SHA256 `b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3` findes under `wbfs` på samme USBlagerpind.
- Linux x86_64 med `bash`, `cat`, `cp`, `curl`, `find`, `mktemp`, `mv`, `rm`, `sha256sum`, `sync`, `tar`, `python3` og `uname`. Scriptet kontrollerer selv kommandoerne.
- Der er netadgang til den fastlåste WIThentning. Arkivet kontrolleres med SHA256 `df95a14f1b4b2bd95d3111b70c6304e91d4ed3e4c7f72b1ad5306c3616d8933f`.
- Ingen WADinstallation, cIOSændring, formatering, ændring af loaderens indstillinger eller brug af en separat USBlagerpind.

Hvis basisfilen har en anden kontrolsum, eller hvis referenceapploaderen ikke findes, stopper scriptet uden at ændre destinationsfilen. Loaderens cachefiler og eksisterende sikkerhedskopier berøres ikke.

## Kør forberedelsen som én kommando

Når USBlagerpindens rod er monteret som `/run/media/cric/WII`, køres:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/f5aef46fa7fff1cb351915b6d0bbd1041edffc2d/scripts/klargor_apploader_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Hvis monteringsstien er en anden, erstattes kun det sidste argument med den faktiske rodsti. Rodstien skal indeholde mappen `wbfs`.

Kommandoen kører scriptet i en separat `bash`-proces, så en scriptfejl ikke kan lukke den interaktive terminal. Scriptcommit `f5aef46fa7fff1cb351915b6d0bbd1041edffc2d` er fastlåst i rawURLen.

## Hvad scriptet automatiserer

1. Kontrollerer basisfilens SHA256 og afviser ukendt indhold.
2. Henter og kontrollerer den fastlåste WITversion.
3. Udpakker den egne basis-WBFS til sammenligning.
4. Søger under `wbfs` efter donorapploaderen uden at vise donorens filnavn, spiltitel eller DiscID. Mapper med navnet `kontrol-backup-*` springes over. Kun `sys/apploader.img` uddrages, og hele kommercielle WBFSfiler kontrolsummeres ikke.
5. Erstatter kun apploaderen i en midlertidig kopi og bygger testfilen med WIT.
6. Verificerer testfilen og kontrollerer efter udpakning, at egen DOL har den forventede SHA256, og at BI2, FST, ticket, certifikat, DiscID og region er uændrede. Placeringer og kontrolsumsdata må kun afvige som følge af den nye apploader. DATAoffset, `common_key_index` og TMDsystemversion skal være uændrede.
7. Opretter en entydig mappe `wbfs/kontrol-backup-XXXXXX` med basisfilen, testens SHA256 og `gendan.sh`.
8. Placerer testfilen som `wbfs/konceptbevis [KBPP01].wbfs` og kontrollerer den endelige kontrolsum.

Donorfilen ændres ikke. Donorapploaderen findes kun i den lokale testfil og versionsstyres ikke.

## Start kontrollen på Wii

1. Afmonter USBlagerpinden sikkert fra computeren.
2. Sæt den i Nintendo Wii.
3. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
4. Vælg `konceptbevis [KBPP01].wbfs`, og tryk på START. Åbn ikke Homebrew Launcher.
5. Tryk ikke på HOME. Notér den sidste synlige linje, og om `Sekunder` stiger.

## Tolkning af resultatet

| Observeret resultat | Teknisk betydning |
| --- | --- |
| `Sekunder` stiger | Donorapploaderen tillader discstart. HackMiiapploaderens kompatibilitet bliver hovedsporet, men en fuldt uafhængig åben erstatning skal stadig fremstilles. |
| Ingen tekst | Apploaderen alene er ikke tilstrækkelig. Samspillet mellem apploader og BI2 samt tidligere led i startkæden skal undersøges. |
| Stop ved `TRIN 2: WPAD VENTER` | Fejlen peger på `WPAD_Init()` i discmiljøet. |
| `TRIN 2: WPAD OK` vises, men `Sekunder` står stille | Fejlen peger på den efterfølgende løkke i discmiljøet. |

En vellykket destinationsprøve med donorapploader beviser ikke, at WBFSstarten er løst med åbent programmel alene.

## Valideringsgrænse

Scriptcommit `f5aef46fa7fff1cb351915b6d0bbd1041edffc2d` er kontrolleret byteidentisk gennem rawURLen. Den præcise fjernkommando er kørt mod en midlertidig USBefterligning med åben A/A og efterfølgende genoprettelse.

Lokale kontroller omfatter også en åben syntetisk donor med større apploader, ændrede placeringer og kontrolsummer, bevarelse af testfilen ved genoprettelse samt sikre stop ved ukendt basisfil, forkert donorkontrolsum og manglende donor. Den kommercielle donor har ikke været tilgængelig lokalt. Standardforløbet med den kommercielle donor og selve destinationsprøven er derfor endnu ikke dokumenteret som bestået.

## Genopret den tidligere WBFSfil

Den præcise kommando står i scriptets uddata. Den har denne form, hvor `XXXXXX` erstattes af sikkerhedskopimappens faktiske suffiks:

```bash
bash "/run/media/cric/WII/wbfs/kontrol-backup-XXXXXX/gendan.sh"
```

Hvis kommandoen ikke længere er synlig, findes kontrolsumfilen for apploadertesten med:

```bash
find /run/media/cric/WII -maxdepth 3 -type f -name test.sha256 -print
```

Brug den tilhørende mappe og kør `bash "MAPPESTI/gendan.sh"`. Ældre sikkerhedskopier med andre testnavne skal ikke bruges til denne genoprettelse.

Genoprettelsen kontrollerer begge kontrolsummer, bevarer den afprøvede WBFSfil som `apploader-test [KBPP01].wbfs` i sikkerhedskopimappen og genetablerer basisfilen. En destination, som er ændret siden testen, overskrives ikke.

Den tekniske validering findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).
