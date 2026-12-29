# Selvstændig vejledning til kontrol med egen BI2

## Formål og kendt udgangspunkt

Den vellykkede apploadertest har SHA256 `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e`. Aflæsningen viste samme kontrolsum for den aktuelle fil og for apploadertesten i `wbfs/kontrol-backup-vVFGAo`. Mappens common keybasis er `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`.

Apploadertesten startede med **Stigende** `Sekunder`. Den egne apploader virkede dermed med referenceBI2, IOS 53 og nøgleindeks `0`.

Næste kontrol udskifter kun referenceBI2 med den egne BI2. Den vellykkede egne apploader, IOS 53, `common_key_index = 0`, egen DOL, ticket og øvrige kontrollerede metadata bevares. Testen undersøger, om begge kommercielle referencekomponenter kan fjernes uden at miste WBFSstarten.

## Forudsætninger

- USBlagerpinden er monteret på computeren.
- `wbfs/konceptbevis [KBPP01].wbfs` er stadig apploadertesten med SHA256 `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e` og størrelsen 6.291.456 byte.
- Den aktuelle fil må ikke genoprettes, overskrives eller erstattes før BI2testen.
- Den oprindelige basisfil med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` findes stadig i en sikkerhedskopi under `wbfs/kontrol-backup-*`.
- Apploadersikkerhedskopien `wbfs/kontrol-backup-vVFGAo`, common keysikkerhedskopien `wbfs/kontrol-backup-2RJi65` og ældre sikkerhedskopier bevares uændret.
- Apploaderscriptet, common keyscriptet og de ældre scripts til apploader, BI2 og TMD skal ikke køres igen.
- Ingen WADinstallation, cIOSændring, NANDændring, formatering, ændring af loaderens indstillinger eller brug af en separat USBlagerpind.

Scriptet kontrollerer destinationens størrelse og SHA256 før WIT hentes. Hvis en forudsætning ikke er opfyldt, stopper det uden destinationsændring. Hele den sidste meddelelse skal rapporteres. Et stop må ikke omgås med ældre scripts eller valgfri syntetiske kontrolsummer.

## Kør forberedelsen som én kommando

Når USBlagerpindens rod er monteret som `/run/media/cric/WII`, køres:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/73ea96873d95a404fa60261c66436e8f1e2f8eb3/scripts/klargor_egen_bi2_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Hvis monteringsstien er en anden, erstattes kun det sidste argument med den faktiske rodsti. Rodstien skal indeholde mappen `wbfs`. Der må ikke tilføjes valgfri kontrolsummer ved destinationskørslen.

## Hvad scriptet automatiserer

1. Kræver destinationsstørrelsen 6.291.456 byte og den præcise apploaderkontrolsum før andre handlinger.
2. Finder den oprindelige basisfil med den fastlåste kontrolsum uden at kontrolsummere store fremmede filer.
3. Henter og kontrollerer den fastlåste WITversion.
4. Kontrollerer egen apploader, referenceBI2, egen DOL, ticket med nøgleindeks `0`, IOS 53, title IDer og DATAoffset.
5. Udskifter kun `sys/bi2.bin` med den egne version med SHA256 `681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6`.
6. Bygger med WIT, verificerer og pakker testfilen ud til en ny kontrol.
7. Tillader kun BI2ændringen samt afledte felter i `boot.bin`, `tmd.bin` og `h3.bin`. Apploader, DOL, ticket, FST, certifikat, DiscID og region skal være byteidentiske med apploadertesten.
8. Kræver fortsat DATAoffset `0xf800000`, nøgleindeks `0`, IOS 53 og teststørrelsen 6.291.456 byte.
9. Opretter en entydig sikkerhedskopi med kontrolsummer og `gendan.sh`, placerer testfilen som `wbfs/konceptbevis [KBPP01].wbfs` og kontrollerer den endelige kontrolsum.

Donorens filnavn, spiltitel og DiscID vises ikke. Den lokale testfil og donorindholdet versionsstyres ikke.

## Start kontrollen på Wii

1. Notér `Egen BI2testens SHA256` og `Mappe med sikkerhedskopi` fra scriptets uddata.
2. Afmonter USBlagerpinden sikkert fra computeren.
3. Sæt den i Nintendo Wii.
4. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
5. Vælg `konceptbevis [KBPP01].wbfs`, og tryk på START. Åbn ikke Homebrew Launcher.
6. Tryk ikke på HOME. Notér den sidste synlige linje, og om `Sekunder` stiger.

Rapportér den sidste synlige linje, om `Sekunder` stiger, testens SHA256 og sikkerhedskopistien. Hvis skærmen forbliver sort og Wii fryser, kan maskinen slukkes ved at holde tænd/slukknappen inde.

## Tolkning af resultatet

| Observeret resultat | Teknisk betydning og næste spor |
| --- | --- |
| `Sekunder` stiger | Den egne apploader og den egne BI2 fungerer med IOS 53 og nøgleindeks `0`. Begge kommercielle referencekomponenter er fjernet. Resultatet skal registreres, før standardbygningen og det videre Voxelibrearbejde planlægges. |
| Ingen tekst eller sort skærm | Den egne BI2 er ikke tilstrækkelig i denne kombination. Apploadertesten skal genoprettes før en ny kontrol, så ændringerne ikke stables. |
| Stop ved `TRIN 2: WPAD VENTER` | Fejlen peger på `WPAD_Init()` i discmiljøet. |
| `TRIN 2: WPAD OK` vises, men `Sekunder` står stille | Fejlen peger på den efterfølgende løkke i discmiljøet. |

Den faktiske cIOSopførsel er stadig ikke målt. Et vellykket resultat skal registreres, før en standardbygning uden kommercielle referencefiler og Voxelibre vurderes.

## Valideringsgrænse

Scriptcommit `73ea96873d95a404fa60261c66436e8f1e2f8eb3` er kontrolleret byteidentisk gennem rawURLen. Rawscriptet gennemførte en frisk åben syntetisk test og genoprettelse med almindelig WIThentning, syntetiske ekstra argumenter og ingen testdublet.

Den syntetiske apploaderbasis havde SHA256 `88fc62c6e7b8544f71bf3f6341a0a9d3938bceb9f3da9e8e24cde94fdf357981`, og BI2testen gav SHA256 `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3`. Begge værdier er udelukkende syntetiske.

Gentagelsesstop, forkert referenceBI2, manglende original, forkert størrelse, allerede egen BI2, ændret destination, ændret testkopi og to genoprettelser bestod. `bash -n`, begge Pythonblokke, artefakternes SHA256SUMS og sprogkontroller bestod. Shellcheck er ikke installeret og blev ikke kørt.

Standardkommandoen med de kommercielle standardværdier er ikke kørt mod en kommerciel fil under den lokale validering. Den kommercielle BI2test afventer destinationsprøve på Wii. Dens faktiske SHA256 skal aflæses fra scriptets uddata og må ikke erstattes af den syntetiske værdi. Den fulde validering findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).

## Genopret den vellykkede apploadertest

Genoprettelse er ikke en del af den næste destinationsprøve og skal ikke køres før testen. Den præcise kommando står i scriptets uddata og har denne form, hvor `XXXXXX` erstattes af den nye sikkerhedskopimappes suffiks:

```bash
bash "/run/media/cric/WII/wbfs/kontrol-backup-XXXXXX/gendan.sh"
```

Genoprettelsen returnerer til apploadertesten med SHA256 `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e`. Den afprøvede fil bevares som `egen-bi2-test [KBPP01].wbfs`. Ændrede destinationer og testkopier overskrives ikke, og gentagen genoprettelse er kontrolleret. Sikkerhedskopierne `wbfs/kontrol-backup-vVFGAo`, `wbfs/kontrol-backup-2RJi65` og ældre mapper bevares uændret.
