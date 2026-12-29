# Selvstændig vejledning til kontrol med egen apploader

## Formål og kendt udgangspunkt

Common keytesten startede fra USBLoader GXs spiloversigt med stigende sekundtæller. Den faktiske testfil har SHA256 `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`. Den foregående TMDtest har SHA256 `685c1ab1efa2ac7597eb02869f7b3fd57f3ebc1e9df5112ab99490c7d2628dd1`. Common keysikkerhedskopien ligger i `wbfs/kontrol-backup-2RJi65`.

Næste kontrol udskifter kun den kommercielle referenceapploader med den egne apploader. ReferenceBI2, IOS 53, `common_key_index = 0`, egen DOL, ticket og øvrige kontrollerede metadata bevares. Testen undersøger, om den tidligere apploaderfejl forsvinder, når nøgleblokeringen er fjernet. Det er ikke en gentagelse af den gamle apploadertest, fordi IOS og nøgleindeks nu er ændret.

## Forudsætninger

- USBlagerpinden er monteret på computeren.
- `wbfs/konceptbevis [KBPP01].wbfs` er stadig den vellykkede common keytest med SHA256 `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a` og størrelsen 6.291.456 byte.
- Den aktuelle fil må ikke genoprettes, overskrives eller erstattes før den nye test.
- Den oprindelige basisfil med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` findes stadig i en sikkerhedskopi under `wbfs/kontrol-backup-*`.
- Common keysikkerhedskopien `wbfs/kontrol-backup-2RJi65` og alle ældre sikkerhedskopier bevares uændret.
- Common keyscriptet og de ældre scripts til apploader, BI2 og TMD skal ikke køres igen.
- Ingen WADinstallation, cIOSændring, NANDændring, formatering, ændring af loaderens indstillinger eller brug af en separat USBlagerpind.

Scriptet kontrollerer destinationens størrelse og SHA256 før WIT hentes. Hvis en forudsætning ikke er opfyldt, stopper det uden destinationsændring. Hele den sidste meddelelse skal rapporteres. Et stop må ikke omgås med ældre scripts eller valgfri syntetiske kontrolsummer.

## Kør forberedelsen som én kommando

Når USBlagerpindens rod er monteret som `/run/media/cric/WII`, køres:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/fe95b8f890e0a3da5a9953506114f97697014807/scripts/klargor_egen_apploader_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Hvis monteringsstien er en anden, erstattes kun det sidste argument med den faktiske rodsti. Rodstien skal indeholde mappen `wbfs`. Der må ikke tilføjes valgfri kontrolsummer ved destinationskørslen.

## Hvad scriptet automatiserer

1. Kræver destinationsstørrelsen 6.291.456 byte og den præcise common keykontrolsum før andre handlinger.
2. Finder den oprindelige basisfil med den fastlåste kontrolsum uden at kontrolsummere store fremmede filer.
3. Henter og kontrollerer den fastlåste WITversion.
4. Kontrollerer referenceapploader, referenceBI2, egen DOL, ticket med nøgleindeks `0`, IOS 53, title IDer og DATAoffset.
5. Udskifter kun `sys/apploader.img` med den egne version med SHA256 `85cfe6cc33dbab76baa3164efa14c125a820c6f4de5332fd1a5f5cd6cba4dea4`.
6. Bygger med WIT, verificerer og pakker testfilen ud til en ny kontrol.
7. Tillader kun apploaderændringen samt afledte felter i `boot.bin`, `tmd.bin` og `h3.bin`. BI2, DOL, ticket, FST, certifikat, DiscID og region skal være byteidentiske med common keytesten.
8. Kræver fortsat DATAoffset `0xf800000`, nøgleindeks `0`, IOS 53 og teststørrelsen 6.291.456 byte.
9. Opretter en entydig sikkerhedskopi med kontrolsummer og `gendan.sh`, placerer testfilen som `wbfs/konceptbevis [KBPP01].wbfs` og kontrollerer den endelige kontrolsum.

Donorens filnavn, spiltitel og DiscID vises ikke. Den lokale testfil og donorindholdet versionsstyres ikke.

## Start kontrollen på Wii

1. Notér `Egen apploadertestens SHA256` og `Mappe med sikkerhedskopi` fra scriptets uddata.
2. Afmonter USBlagerpinden sikkert fra computeren.
3. Sæt den i Nintendo Wii.
4. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
5. Vælg `konceptbevis [KBPP01].wbfs`, og tryk på START. Åbn ikke Homebrew Launcher.
6. Tryk ikke på HOME. Notér den sidste synlige linje, og om `Sekunder` stiger.

Rapportér den sidste synlige linje, om `Sekunder` stiger, testens SHA256 og sikkerhedskopistien. Hvis skærmen forbliver sort og Wii fryser, kan maskinen slukkes ved at holde tænd/slukknappen inde.

## Tolkning af resultatet

| Observeret resultat | Teknisk betydning og næste spor |
| --- | --- |
| `Sekunder` stiger | Den egne apploader fungerer med referenceBI2, IOS 53 og nøgleindeks `0`. Kun apploaderafhængigheden er fjernet. Næste isolerede spor er den egne BI2. |
| Ingen tekst eller sort skærm | Den egne apploader er ikke tilstrækkelig i denne kombination. Common keytesten skal genoprettes før en ny kontrol, så ændringerne ikke stables. |
| Stop ved `TRIN 2: WPAD VENTER` | Fejlen peger på `WPAD_Init()` i discmiljøet. |
| `TRIN 2: WPAD OK` vises, men `Sekunder` står stille | Fejlen peger på den efterfølgende løkke i discmiljøet. |

ReferenceBI2 indgår stadig. Selv et vellykket resultat er derfor ikke en fuldt uafhængig åben startkæde.

## Valideringsgrænse

Scriptcommit `fe95b8f890e0a3da5a9953506114f97697014807` er kontrolleret byteidentisk gennem rawURLen. Rawscriptet gennemførte en frisk åben syntetisk test og genoprettelse med almindelig WIThentning, syntetiske ekstra argumenter og ingen testdublet.

Den syntetiske common keybasis havde SHA256 `83ae5335f8b2fe40632710da10f5135babdae3aaf68f995ab675a5baad5ca243`, og testen med egen apploader gav SHA256 `88fc62c6e7b8544f71bf3f6341a0a9d3938bceb9f3da9e8e24cde94fdf357981`. Begge værdier er udelukkende syntetiske. En yderligere syntetisk placeringsvariant gav samme slutsum og kontrollerede ændringer i `boot.bin` ved `0x422` og `0x426`.

Gentagelsesstop, forkert reference, manglende original, forkert størrelse, ændret destination, ændret testkopi og to genoprettelser bestod. `bash -n`, begge Pythonblokke, artefakternes SHA256SUMS og sprogkontroller bestod. Shellcheck er ikke installeret og blev ikke kørt.

Standardkommandoen med de kommercielle standardværdier er ikke kørt mod en kommerciel fil under den lokale validering. Den kommercielle apploadertest afventer destinationsprøve på Wii. Dens faktiske SHA256 skal aflæses fra scriptets uddata og må ikke erstattes af den syntetiske værdi. Den fulde validering findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).

## Genopret den vellykkede common keytest

Genoprettelse er ikke en del af den næste destinationsprøve og skal ikke køres før testen. Den præcise kommando står i scriptets uddata og har denne form, hvor `XXXXXX` erstattes af den nye sikkerhedskopimappes suffiks:

```bash
bash "/run/media/cric/WII/wbfs/kontrol-backup-XXXXXX/gendan.sh"
```

Genoprettelsen returnerer til common keytesten med SHA256 `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`. Den afprøvede fil bevares som `egen-apploader-test [KBPP01].wbfs`. Ændrede destinationer og testkopier overskrives ikke, og gentagen genoprettelse er kontrolleret. Common keysikkerhedskopien `wbfs/kontrol-backup-2RJi65` og ældre sikkerhedskopier bevares uændret.
