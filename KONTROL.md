# Selvstændig vejledning til den isolerede videokontrol

## Formål

Den tidligere `konceptbevis [KBPP01].wbfs` gav sort skærm og frysning fra USBLoader GXs spiloversigt. Den nye kontrol ændrer kun DOLens initialiseringsrækkefølge, så videobilledet og en trinmarkør vises før `WPAD_Init()` kaldes.

WBFSgeometrien, apploaderen, BI2, FST, ticket, DiscID, region, common key, IOS21 og loaderindstillinger er uændrede. Testen skal afgøre, om fejlen opstår før video, i `WPAD_Init()` eller i den efterfølgende løkke.

## Forudsætninger

- USBlagerpinden er monteret på computeren, og roden indeholder mappen `wbfs`.
- `wbfs/konceptbevis [KBPP01].wbfs` findes med den tidligere SHA256 `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec`.
- Linux med `bash`, `cat`, `curl`, `sha256sum`, `mktemp`, `mv`, `rm` og `sync`. Scriptet kontrollerer selv kommandoerne.
- Ingen WADinstallation, cIOSændring, formatering eller ændring af loaderens indstillinger.

Hvis den nuværende fil har en anden kontrolsum, stopper scriptet uden at overskrive den. Loaderens cachefiler og de øvrige WBFSfiler berøres ikke.

## Kør forberedelsen som én kommando

Når USBlagerpindens rod er monteret som `/run/media/cric/WII`, køres:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/75b03737cc6df6740e1c3024877b65eaac6f1f16/scripts/klargor_video_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Hvis monteringsstien er en anden, erstattes kun det sidste argument med den faktiske rodsti. Rodstien skal pege på mappen, som indeholder `wbfs`, ikke på selve `wbfs`mappen.

Scriptet udfører automatisk følgende:

1. Kontrollerer den eksisterende fils SHA256 og afviser ukendt indhold.
2. Henter den nye WBFS fra artefaktcommit `edf0dc16a74f1e2e74105393fbf124cd1a289941` og kontrollerer SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`.
3. Flytter den tidligere fil til en entydig mappe med navnet `kontrol-backup-XXXXXX`.
4. Placerer videokontrollen under det samme filnavn, så DiscID og loaderens visning forbliver uændrede.
5. Lægger `gendan.sh` i mappen med sikkerhedskopien og viser den præcise genoprettelseskommando.

Scriptcommit `75b03737cc6df6740e1c3024877b65eaac6f1f16` er fastlåst i rawURLen. Den præcise fjernkommando er testet mod en midlertidig USBefterligning, inklusive genoprettelse.

## Start kontrollen på Wii

1. Afmonter USBlagerpinden sikkert fra computeren.
2. Sæt den i Nintendo Wii.
3. Start USBLoader GX, og åbn spiloversigten med WBFSfiler.
4. Vælg `konceptbevis [KBPP01].wbfs`, og tryk START. Åbn ikke Homebrew Launcher.
5. Tryk ikke på HOME under denne test. Notér den sidste synlige linje, og om `Sekunder` stiger.

## Tolkning af resultatet

| Observeret resultat | Teknisk betydning |
| --- | --- |
| Ingen tekst | Fejlen opstår før videomarkøren. |
| Stop ved `TRIN 2: WPAD VENTER` | Fejlen peger på `WPAD_Init()`. |
| `TRIN 2: WPAD OK` vises, men `Sekunder` står stille | Fejlen peger på den efterfølgende løkke. |
| `Sekunder` stiger | WBFSstarten og den isolerede videoinitialisering virker. |

HOMEfejlen fra den løse DOL er et separat spor og skal ikke blandes ind i denne aflæsning.

## Genopret den tidligere fil

Den præcise kommando står i scriptets uddata. Den har denne form, hvor `XXXXXX` erstattes af sikkerhedskopimappens faktiske suffiks:

```bash
bash "/run/media/cric/WII/wbfs/kontrol-backup-XXXXXX/gendan.sh"
```

Hvis kommandoen ikke længere er synlig, findes den med:

```bash
find /run/media/cric/WII/wbfs -maxdepth 2 -name gendan.sh -print
```

Genoprettelsen kontrollerer begge kontrolsummer, flytter den afprøvede fil til `video-test [KBPP01].wbfs` i mappen med sikkerhedskopien og genetablerer den tidligere konceptfil. En destination, som er ændret siden testen, overskrives ikke.

Den tekniske afgrænsning findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).
