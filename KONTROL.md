# Selvstændig vejledning til kontrol af den løse DOL

## Formål og aktuelt resultat

Den nye `konceptbevis [KBPP01].wbfs` med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` gav sort skærm og frysning fra USBLoader GXs spiloversigt. Ingen trinmarkører blev synlige.

Resultatet kan ikke skelne mellem fejl i den nye DOLs initialisering og fejl tidligere i discstartkæden. Den præcise nye DOL skal derfor først kontrolleres som løs fil gennem Homebrew Launcher. Dette er ikke et WBFSbevis, og apploaderen eller TMD skal ikke ændres endnu.

Den seneste filkontrol viste, at `apps/konceptbevis/boot.dol` stadig har den gamle SHA256 `7b8390443f48255f09493263ee011c034f8646ec6222743f7ce37c0ff60dc596`. Der er ikke oprettet en ny DOLbackup, så ingen genoprettelse er nødvendig før den nye kontrol.

## Forudsætninger

- USBlagerpinden er monteret på computeren, og roden indeholder `apps/konceptbevis/boot.dol`.
- Den eksisterende DOL har SHA256 `7b8390443f48255f09493263ee011c034f8646ec6222743f7ce37c0ff60dc596`.
- Linux med `bash`, `cat`, `cp`, `curl`, `mktemp`, `mv`, `rm`, `sha256sum` og `sync`. Scriptet kontrollerer selv kommandoerne.
- Ingen WADinstallation, cIOSændring, formatering eller ændring af loaderens indstillinger.

Hvis DOLfilen har en anden kontrolsum, stopper scriptet uden at overskrive den. WBFSfilen og loaderens cachefiler berøres ikke.

## Kør forberedelsen som én kommando

Når USBlagerpindens rod er monteret som `/run/media/cric/WII`, køres:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/36c6f3c361c5f45180ed8acff6c031ce6f449023/scripts/klargor_video_dol_usb.sh' | bash -s -- /run/media/cric/WII
```

Hvis monteringsstien er en anden, erstattes kun det sidste argument med den faktiske rodsti.

Kommandoen kører scriptet i en separat `bash`-proces. En scriptfejl kan derfor ikke lukke den interaktive terminal. Scriptcommit `36c6f3c361c5f45180ed8acff6c031ce6f449023` er fastlåst i rawURLen.

Scriptet udfører automatisk følgende:

1. Kontrollerer den eksisterende DOLs SHA256 og afviser ukendt indhold.
2. Henter den nye DOL fra artefaktcommit `edf0dc16a74f1e2e74105393fbf124cd1a289941` og kontrollerer SHA256 `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e`.
3. Laver en entydig mappe med navnet `kontrol-backup-XXXXXX`, den gamle DOL og et genoprettelsesscript.
4. Installerer den kontrollerede DOL som `apps/konceptbevis/boot.dol`.
5. Viser den præcise genoprettelseskommando.

Den præcise fjernkommando er testet mod en midlertidig USBefterligning, inklusive genoprettelse og fejlstatus uden terminallukning.

## Start kontrollen på Wii

1. Afmonter USBlagerpinden sikkert fra computeren.
2. Sæt den i Nintendo Wii.
3. Start USBLoader GX, og åbn **Homebrew Launcher**.
4. Vælg `/konceptbevis/...`, derefter `boot.dol` og **Load**.
5. Tryk ikke på HOME under testen. Notér den sidste synlige linje, og om `Sekunder` stiger.

## Tolkning af resultatet

| Observeret resultat | Teknisk betydning |
| --- | --- |
| Ingen tekst | Den nye DOL når heller ikke videomarkøren som løs fil. DOLinitialiseringen skal undersøges før flere discændringer. |
| Stop ved `TRIN 2: WPAD VENTER` | Fejlen peger på `WPAD_Init()`. |
| `TRIN 2: WPAD OK` vises, men `Sekunder` står stille | Fejlen peger på den efterfølgende løkke. |
| `Sekunder` stiger | Den løse DOL virker. WBFSfejlen skal derefter findes før videomarkøren i discstartkæden. |

HOMEfejlen fra den tidligere løse DOL er et separat spor og skal ikke blandes ind i denne aflæsning.

## Genopret den tidligere DOL

Den præcise kommando står i scriptets uddata. Den har denne form, hvor `XXXXXX` erstattes af sikkerhedskopimappens faktiske suffiks:

```bash
bash "/run/media/cric/WII/kontrol-backup-XXXXXX/gendan.sh"
```

Hvis kommandoen ikke længere er synlig, findes den med:

```bash
find /run/media/cric/WII -maxdepth 2 -name gendan.sh -print
```

Genoprettelsen kontrollerer begge kontrolsummer, bevarer den afprøvede DOL som `video-test.dol` i mappen med sikkerhedskopien og genetablerer den tidligere DOL. En destination, som er ændret siden testen, overskrives ikke.

Den tekniske afgrænsning findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).
