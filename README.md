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

Den oprindelige nye `konceptbevis [KBPP01].wbfs` havde SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` og gav sort skærm og frysning uden synlige trinmarkører. Den tidligere version med SHA256 `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec` gav samme hovedresultat.

Den efterfølgende A/Btest udskiftede kun apploaderen med den kommercielle referenceapploader og beholdt den oprindelige BI2. Også denne test gav sort skærm og en frosset Wii fra spiloversigten. Apploaderen alene er dermed ikke tilstrækkelig, og netop denne test skal ikke gentages.

Den efterfølgende BI2test beholdt referenceapploaderen og udskiftede kun BI2 med den kommercielle referenceBI2. Resultatet var `Sort skærm igen, frosset Wii`. Heller ikke referenceparret for apploader og BI2 er derfor tilstrækkeligt, og denne test skal heller ikke gentages.

## Næste kontrol af common_key_index

TMDtesten beholdte referenceapploader, referenceBI2, egen DOL og den oprindelige ticket, men ændrede TMDsystemversion fra IOS 21 til IOS 53. Destinationsresultatet var `Sort skærm igen, frosset Wii`. TMDsystemversion IOS 53 er derfor ikke tilstrækkelig alene, og testen skal ikke gentages.

Næste kontrol bygger videre på TMDtesten og ændrer kun `common_key_index` fra `151` til `0` samt WITs to afledte maskebyte. WIT viser `151` som ukendt (`?`), mens den kommercielle reference bruger `0`. d2x’ faste fællesnøgle forklarer kun partitionsdekrypteringen, ikke den underliggende ESkontrol af ticket og signering. Nøgleindekset er derfor det aktuelle isolerede spor, men rodårsagen er ikke bevist.

Når USBlagerpinden er monteret som `/run/media/cric/WII`, forberedes kontrollen med én kommando:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/a669e8c9734f3030e0324e9990d3b3f35a7fd237/scripts/klargor_common_key_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Destinationsfilen skal stadig være TMDtesten med referenceapploader, referenceBI2, IOS 53, egen DOL og original ticket med nøgleindeks `151`. Den må ikke genoprettes eller erstattes før common keytesten. Den oprindelige basisfil skal stadig findes i destinationen eller en sikkerhedskopi med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`. Scriptet stopper uden ændringer, hvis forudsætningerne ikke er opfyldt. De ældre tests skal ikke gentages for at omgå et stop.

Scriptet tillader kun tre ticketændringer: `0x1f1: 0x97 → 0x00`, `0x24c: 0x62 → 0x35` og `0x24d: 0x04 → 0x00`. TMD, DOL, apploader, BI2, `boot.bin`, FST, certifikat, `h3.bin`, DiscID, region, title key, signaturfelter og DATAoffset kontrolleres uændrede. IOS skal stadig være `53`.

Efter sikker afmontering skal testen startes fra USBLoader GXs **spiloversigt med WBFSfiler**, ikke fra Homebrew Launcher. Vælg `konceptbevis [KBPP01].wbfs`, tryk på START og undlad HOME.

- Stigende `Sekunder` viser, at nøgleindeks `0` sammen med det beholdte IOS 53 og referencepar tillader discstart. Det er stadig ikke en fuldt uafhængig åben startkæde.
- Ingen tekst betyder, at heller ikke nøgleindeksændringen er tilstrækkelig. Ticket og TMDsignering, cIOS samt DOLens discmiljø skal derefter undersøges ét isoleret spor ad gangen.
- Stop ved `TRIN 2: WPAD VENTER` peger på `WPAD_Init()` i discmiljøet.
- `TRIN 2: WPAD OK` med stillestående `Sekunder` peger på den efterfølgende løkke i discmiljøet.

Scriptcommit `a669e8c9734f3030e0324e9990d3b3f35a7fd237` er valideret med åbne syntetiske filer, negative stop og gentagen genoprettelse. RawURLen er byteidentisk. Rawscriptet gennemførte en frisk åben common keytest og genoprettelse med almindelig WIThentning og syntetiske referencekontrolsummer som ekstra argumenter. Standardkommandoen med de kommercielle standardværdier er ikke kørt mod en kommerciel fil under valideringen. Den kommercielle common keytest afventer destinationsprøve; dens faktiske SHA256 skal aflæses fra scriptets uddata. Den selvstændige vejledning findes i [KONTROL.md](KONTROL.md), den fulde validering i [VALIDERING.md](VALIDERING.md), og kildefundene er samlet i [ANALYSE.md](ANALYSE.md).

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
