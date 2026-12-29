# Konceptbevis for WBFS på Wii PAL

## Formål

Dette depot undersøger hypotesen om, at et egenudviklet program til Wii kan fremstilles som en WBFSfil og startes på en Nintendo Wii PAL med USBLoader GX fra en USBlagerpind.

Det endelige sigte er stadig `Voxelibre.wbfs`, men Voxelibre bygges først videre på, når konceptbeviset har vist det ønskede fænomen på destinationsmaskinellen.

## Status

`konceptbevis [KBPP01].wbfs` kunne vælges i USBLoader GX, men START gav sort skærm og frysning. USBkopiens SHA256 matchede artefakten.

Den løse `/konceptbevis/boot.dol` på 315.008 byte virkede gennem USBLoader GX’ Homebrew Launcher med tekst og sekunderæller. Det dokumenterer DOLfilen og PALvideoinitialiseringen, men ikke WBFSstarten. Efter HOME opstod sort skærm med en bred rød kant uden tekst og frysning. Årsagen til HOMEfejlen er ikke fastlagt.

Den præcise nye DOL på 315.072 byte med SHA256 `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e` er efterfølgende startet gennem Homebrew Launcher og meldtes med `Sekunder stiger.` Videoinitialiseringen, `WPAD_Init()` og tælleløkken virker dermed i miljøet i Homebrew Launcher. Det beviser ikke deres funktion i discmiljøet, men flytter hovedmistanken til led i discstartkæden før DOLens første synlige markør.

Også `kontrol [KBCP01].wbfs` med skabelonens originale `main.dol` gav sort skærm og frysning fra spiloversigten. Den efterfølgende `original [TMPLTP].wbfs` gav samme resultat.

Inspektion af den sidstnævnte fil viste imidlertid, at den ikke var en direkte kopi af HackMiis ISO. WIT havde genskabt den fra en FSTmappe, ændret regionen til Japan og flyttet datapartitionen til `0xf800000`. Resultatet dokumenterer derfor fejlen for den FSTgenskabte variant, ikke for den oprindelige HackMii ISO.

Den efterfølgende direkte `direkte-pal [TMPLTP].wbfs` blev også startet fra spiloversigten og gav sort skærm og frysning. Den var dannet direkte fra HackMiis ISO med region `EUROPE` og datapartition ved `0x50000`. Dermed fejler både FSTgenskabelsen og den direkte ISOkonvertering. Region eller FSTgenskabelse alene er ikke årsagen.

Referencekontrollen er gennemført med **USBLoader GX 3.0 revision 1272**: kommercielle WBFSspil starter normalt på samme Wii og USBdrev. En generel fejl i USBdrevet er derfor usandsynlig. Begge aflæste spil bruger `Use global`, så den viste IOSindstilling forklarer ikke forskellen.

Den nuværende `konceptbevis [KBPP01].wbfs` har SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`. Den er nu også startet på Wii fra spiloversigten og gav sort skærm og frysning uden synlige trinmarkører. Den tidligere version med SHA256 `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec` gav samme hovedresultat.

## Næste kontrol af apploaderen i discstartkæden

Den nye løse DOL virker, men den nye WBFSfil gav sort skærm uden trinmarkører. Næste enkeltvariable kontrol udskifter derfor kun HackMiiapploaderen med referenceapploaderen fra en allerede virkende kommerciel WBFSfil. Egen DOL, BI2, FST, ticket, certifikat, DiscID, region, `common_key_index` og IOS skal forblive uændrede.

Når USBlagerpinden er monteret som `/run/media/cric/WII`, forberedes kontrollen med én kommando:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/f5aef46fa7fff1cb351915b6d0bbd1041edffc2d/scripts/klargor_apploader_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Kommandoen kører scriptet i en separat `bash`-proces. Scriptet kræver basisfilens kendte SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`, henter den fastlåste WITversion og leder efter donorapploaderen med SHA256 `b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3`. Kun apploaderen uddrages; hele kommercielle WBFSfiler kontrolsummeres ikke. Donorens filnavn, spiltitel og DiscID vises ikke.

Testfilen bygges og verificeres lokalt, før den lægges under det kendte filnavn. En entydig sikkerhedskopi og et genoprettelsesscript oprettes under `wbfs/kontrol-backup-XXXXXX`. Donorapploaderen forbliver kun på den lokale USBlagerpind og versionsstyres ikke.

Efter sikker afmontering skal testen startes fra USBLoader GXs **spiloversigt med WBFSfiler**, ikke fra Homebrew Launcher. Vælg `konceptbevis [KBPP01].wbfs`, tryk på START og undlad HOME. Den sidste synlige linje og om `Sekunder` stiger, er det nødvendige resultat.

- Stigende `Sekunder` viser, at donorapploaderen tillader discstart. Det er ikke et bevis for en fuldt uafhængig åben apploader.
- Ingen tekst betyder, at apploaderen alene ikke er tilstrækkelig; samspillet med BI2 og tidligere led skal derefter undersøges.
- Stop ved `TRIN 2: WPAD VENTER` peger på `WPAD_Init()` i discmiljøet.
- `TRIN 2: WPAD OK` med stillestående `Sekunder` peger på den efterfølgende løkke i discmiljøet.

Scriptet er valideret med åben A/A, en åben syntetisk A/B med større apploader, genoprettelse, sikre fejlstop og den præcise fjernkommando. Den kommercielle donor har ikke været tilgængelig lokalt, så standarddonorforløbet og den kommercielle destinationsprøve er endnu ikke dokumenteret som bestået. Den selvstændige vejledning findes i [KONTROL.md](KONTROL.md), den fulde validering i [VALIDERING.md](VALIDERING.md), og kildefundene er samlet i [ANALYSE.md](ANALYSE.md).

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
