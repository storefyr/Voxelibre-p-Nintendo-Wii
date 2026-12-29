# Konceptbevis for WBFS på Wii PAL

## Formål

Dette depot undersøger hypotesen om, at et egenudviklet program til Wii kan fremstilles som en WBFSfil og startes på en Nintendo Wii PAL med USBLoader GX fra en USBlagerpind.

Det endelige sigte er stadig `Voxelibre.wbfs`, men Voxelibre bygges først videre på, når konceptbeviset har vist det ønskede fænomen på destinationsmaskinellen.

## Status

De tidlige udgaver af `konceptbevis [KBPP01].wbfs` kunne vælges i USBLoader GX, men START gav sort skærm og frysning. USBkopiens SHA256 matchede artefakten. Den seneste test med egen apploader meldtes derimod med **Stigende** `Sekunder`, som dokumenteret nedenfor.

Den løse `/konceptbevis/boot.dol` på 315.008 byte virkede gennem USBLoader GX’ Homebrew Launcher med tekst og sekunderæller. Det dokumenterer DOLfilen og PALvideoinitialiseringen, men ikke WBFSstarten. Efter HOME opstod sort skærm med en bred rød kant uden tekst og frysning. Årsagen til HOMEfejlen er ikke fastlagt.

Den præcise nye DOL på 315.072 byte med SHA256 `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e` startede først gennem Homebrew Launcher og meldtes med `Sekunder stiger.` Common keytesten og den efterfølgende apploadertest har senere vist tælleløkken i discmiljøet. Den seneste test bruger egen apploader og stadig kommerciel referenceBI2 med nøgleindeks `0` og IOS 53.

Også `kontrol [KBCP01].wbfs` med skabelonens originale `main.dol` gav sort skærm og frysning fra spiloversigten. Den efterfølgende `original [TMPLTP].wbfs` gav samme resultat.

Inspektion af den sidstnævnte fil viste imidlertid, at den ikke var en direkte kopi af HackMiis ISO. WIT havde genskabt den fra en FSTmappe, ændret regionen til Japan og flyttet datapartitionen til `0xf800000`. Resultatet dokumenterer derfor fejlen for den FSTgenskabte variant, ikke for den oprindelige HackMii ISO.

Den efterfølgende direkte `direkte-pal [TMPLTP].wbfs` blev også startet fra spiloversigten og gav sort skærm og frysning. Den var dannet direkte fra HackMiis ISO med region `EUROPE` og datapartition ved `0x50000`. Dermed fejler både FSTgenskabelsen og den direkte ISOkonvertering. Region eller FSTgenskabelse alene er ikke årsagen.

Referencekontrollen er gennemført med **USBLoader GX 3.0 revision 1272**: kommercielle WBFSspil starter normalt på samme Wii og USBdrev. En generel fejl i USBdrevet er derfor usandsynlig. Begge aflæste spil bruger `Use global`, så den viste IOSindstilling forklarer ikke forskellen.

Den oprindelige nye `konceptbevis [KBPP01].wbfs` havde SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` og gav sort skærm og frysning uden synlige trinmarkører. Den tidligere version med SHA256 `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec` gav samme hovedresultat.

Den efterfølgende A/Btest udskiftede kun apploaderen med den kommercielle referenceapploader og beholdt den oprindelige BI2. Også denne test gav sort skærm og en frosset Wii fra spiloversigten. Apploaderen alene er dermed ikke tilstrækkelig, og netop denne test skal ikke gentages.

Den efterfølgende BI2test beholdt referenceapploaderen og udskiftede kun BI2 med den kommercielle referenceBI2. Resultatet var `Sort skærm igen, frosset Wii`. Heller ikke referenceparret for apploader og BI2 er derfor tilstrækkeligt, og denne test skal heller ikke gentages.

## Gennemført common keykontrol

TMDtesten med SHA256 `685c1ab1efa2ac7597eb02869f7b3fd57f3ebc1e9df5112ab99490c7d2628dd1` beholdte referenceapploader, referenceBI2, egen DOL og den oprindelige ticket, men ændrede TMDsystemversion fra IOS 21 til IOS 53. Destinationsresultatet var `Sort skærm igen, frosset Wii`.

Common keytesten byggede videre på TMDtesten og ændrede kun `common_key_index` fra `151` til `0` samt WITs to afledte maskebyte. Den faktiske testfil har SHA256 `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`, og sikkerhedskopien ligger i `wbfs/kontrol-backup-2RJi65`. Den rapporterede stigende sekundtæller viser WBFSstart for netop kombinationen af nøgleindeks `0`, IOS 53, referenceapploader, referenceBI2 og egen DOL.

## Gennemført kontrol med egen apploader

Scriptcommit `fe95b8f890e0a3da5a9953506114f97697014807` udskiftede kun common keytestens referenceapploader med den egne version. Den faktiske apploadertest har SHA256 `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e`, og sikkerhedskopien ligger i `wbfs/kontrol-backup-vVFGAo`. Den rapporterede **Stigende** `Sekunder` viser, at den egne apploader virkede med referenceBI2, IOS 53 og nøgleindeks `0`.

## Næste kontrol med egen BI2

Næste test udskifter kun referenceBI2 med den egne version og bevarer den vellykkede egne apploader, IOS 53, nøgleindeks `0`, DOL, ticket og øvrige kontrollerede metadata. Når USBlagerpinden er monteret som `/run/media/cric/WII`, køres:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/73ea96873d95a404fa60261c66436e8f1e2f8eb3/scripts/klargor_egen_bi2_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Destinationsfilen skal stadig have apploaderkontrolsummen `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e`. Den må ikke genoprettes eller erstattes, og apploaderscriptet, common keyscriptet eller ældre tests skal ikke køres igen. Der må ikke tilføjes syntetiske kontrolsummer.

Efter sikker afmontering startes `konceptbevis [KBPP01].wbfs` fra USBLoader GXs **spiloversigt med WBFSfiler**, ikke fra Homebrew Launcher. Tryk på START og undlad HOME. Rapportér den sidste synlige linje, om `Sekunder` stiger, `Egen BI2testens SHA256` og sikkerhedskopistien.

Stigende `Sekunder` viser, at den egne apploader og den egne BI2 fungerer med IOS 53 og nøgleindeks `0`. Begge kommercielle referencekomponenter er dermed fjernet. Resultatet skal registreres, før standardbygningen og det videre Voxelibrearbejde planlægges. Ingen tekst betyder, at apploadertesten skal genoprettes før en ny isoleret kontrol.

Scriptcommit `73ea96873d95a404fa60261c66436e8f1e2f8eb3` er valideret med åbne syntetiske filer, negative stop og genoprettelse. Den syntetiske testsum `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3` er ikke den kommercielle testfils kontrolsum. Standardkommandoen er ikke kørt mod en kommerciel fil under den lokale validering. Den selvstændige vejledning findes i [KONTROL.md](KONTROL.md), den fulde validering i [VALIDERING.md](VALIDERING.md), og kildefundene er samlet i [ANALYSE.md](ANALYSE.md).

## Bygning

Krav er Linux x86_64 samt `curl`, `tar`, `zstd`, `python3`, `make` og `sha256sum`. Rodrettigheder er ikke nødvendige.

```bash
./scripts/byg_konceptbevis.sh
```

Byggescriptet henter fastlåste værktøjer ved første kørsel, kontrollerer alle hentede filer med SHA256, bygger alle fire WBFSfiler og validerer resultaterne. Værktøjer og mellemfiler lægges under `.bygning/`.

Resultater:

- `artefakter/konceptbevis.dol`
- `artefakter/konceptbevis [KBPP01].wbfs`
- `artefakter/kontrol [KBCP01].wbfs`
- `artefakter/original [TMPLTP].wbfs`
- `artefakter/direkte-pal [TMPLTP].wbfs`
- `artefakter/SHA256SUMS`

Artefakterne er også versionsstyrede, så færdige WBFSfiler kan hentes uden en lokal bygning.

## Automatisk USBkopiering

Efter montering af USBlagerpinden kan bygning og kopiering samles i én kommando:

```bash
./scripts/byg_konceptbevis.sh --usb-sti /mnt/usb
```

Destinationsstierne bliver:

```text
wbfs/konceptbevis [KBPP01].wbfs
wbfs/kontrol [KBCP01].wbfs
wbfs/original [TMPLTP].wbfs
wbfs/direkte-pal [TMPLTP].wbfs
```

En eksisterende og afvigende destinationsfil overskrives ikke. Kopierne sammenlignes bagefter med de validerede artefakter. Til den aktuelle enkeltvariable test bruges i stedet kommandoen ovenfor, som kun udskifter konceptfilen efter en kontrolleret sikkerhedskopi.

## Senere succeskriterium for konceptbeviset

Når discstarten er isoleret, skal konceptbeviset vise:

```text
KONCEPTBEVIS.WBFS
TRIN 1: VIDEO OK
TRIN 2: WPAD OK
PAL 50 HZ - WBFS START ER OK
Den stokastiske symbolsyntetisator
```

Tælleren `Sekunder` skal stige omtrent én gang i sekundet. Programmet vælger udtrykkeligt `TVPal576IntDfScale` for PAL med 50 Hz.

## Realiseret kæde

1. `program/source/main.c` kompileres med devkitPPC og libogc.
2. `elf2dol` frembringer det selvstændige program til Wii som DOL.
3. Konceptbevisets DOL lægges som `sys/main.dol` i den åbne diskskabelon fra HackMii. Videoinitialiseringen og den første trinmarkør udføres før `WPAD_Init()`.
4. Den rettede kontrol og den FSTgenskabte originalkontrol beholder skabelonens originale `sys/main.dol`.
5. WIT ændrer ID, titel og region for de to første WBFSfiler. Den FSTgenskabte original dannes uden disse udtrykkelige ændringer, men WIT ændrer alligevel partitionsplacering og region under kompositionen.
6. `direkte-pal [TMPLTP].wbfs` dannes direkte fra HackMiis ISO med kun `--region EUROPE`; den gennemgår ikke FSTgenskabelse.
7. WIT skriver WBFSfilerne, verificerer partitionskontrolsummer og pakker filerne ud igen.
8. `scripts/valider_artefakter.py` kontrollerer DOLafsnit, startpunkter, diskmetadata, byteidentitet efter udpakning og den direkte PALvariants referencefiler.

Kilder og licenser for den medfølgende apploader og HackMii ISO er beskrevet i [tredjepart/KILDE.md](tredjepart/KILDE.md).
