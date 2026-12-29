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

## Næste kontrol af BI2 i apploaderstartkæden

Den kommercielle apploader med den oprindelige BI2 gav sort skærm og frysning. Næste kontrol beholder derfor netop denne apploader og udskifter kun BI2 med referenceBI2 fra en virkende kommerciel WBFSfil. Dermed er BI2 den eneste ændrede startfil i forhold til den netop fejlede test.

Kilden til den almindelige apploader viser, at BI2 bruges til debugmonitor, simuleret hukommelse, FSTplacering og DOLgrænse. Den oprindelige BI2 har SHA256 `681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6`, `simulated_memory_size = 0` og `dol_limit = 0`. Scriptet viser både de oprindelige og donerede BI2felter før installationen.

Når USBlagerpinden er monteret som `/run/media/cric/WII`, forberedes kontrollen med én kommando:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/9316fa1a46e6ba7950636cbb093613a2050cb475/scripts/klargor_bi2_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Destinationsfilen skal stadig være den forrige apploadertest med referenceapploaderen og den oprindelige BI2. Den oprindelige basisfil skal findes i dens sikkerhedskopi med SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`. Scriptet stopper uden ændringer, hvis disse forudsætninger ikke er opfyldt. Filstørrelsen kontrolleres før kontrolsumberegning, så en stor fremmed fil ikke kontrolsummeres.

Scriptet leder efter donorparret med SHA256 for apploaderen `b755f9ddd60d749f0b32146264d453023b0f6109fcb5cd6b6b06268ee32cacb3` og SHA256 for BI2 `e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c`. Kun disse to filer uddrages. Hele kommercielle WBFSfiler kontrolsummeres ikke, og donorens filnavn, spiltitel og DiscID vises ikke.

En trevejs sammenligning kontrollerer original, forrige apploadertest og ny BI2test. Egen DOL, apploader, `boot.bin`, FST, ticket, certifikat, DiscID, region, `common_key_index` og IOS skal forblive uændrede under BI2testen. Kun BI2 og afledte kontrolsummer må afvige. Sikkerhedskopien returnerer til tilstanden umiddelbart før BI2testen, mens den ældre apploadersikkerhedskopi bevares til separat genoprettelse.

Efter sikker afmontering skal testen startes fra USBLoader GXs **spiloversigt med WBFSfiler**, ikke fra Homebrew Launcher. Vælg `konceptbevis [KBPP01].wbfs`, tryk på START og undlad HOME.

- Stigende `Sekunder` viser, at kombinationen af donorapploader og donorBI2 tillader discstart.
- Ingen tekst betyder, at heller ikke dette par er tilstrækkeligt. Ticket, `common_key_index`, cIOS og tidligere discmetadata skal derefter undersøges isoleret.
- Stop ved `TRIN 2: WPAD VENTER` peger på `WPAD_Init()` i discmiljøet.
- `TRIN 2: WPAD OK` med stillestående `Sekunder` peger på den efterfølgende løkke i discmiljøet.

Scriptet er valideret med åbne syntetiske donorpar, automatisk donorsøgning, anonymisering, kædet genoprettelse og sikre fejlstop. RawURLen er byteidentisk med scriptfilen. Den præcise rawkommando gennemførte åben syntetisk BI2test og genoprettelse med kun WIThentningen erstattet af det verificerede lokale arkiv. Almindelig WIThentning gav HTTP 502 og er ikke dokumenteret som bestået. Testdubletten er fjernet. Den kommercielle BI2test afventer destinationsprøve. Den selvstændige vejledning findes i [KONTROL.md](KONTROL.md), den fulde validering i [VALIDERING.md](VALIDERING.md), og kildefundene er samlet i [ANALYSE.md](ANALYSE.md).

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
