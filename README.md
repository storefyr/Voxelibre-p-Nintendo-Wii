# Konceptbevis for WBFS på Wii PAL

## Formål

Dette depot undersøger hypotesen om, at et egenudviklet program til Wii kan fremstilles som en WBFSfil og startes på en Nintendo Wii PAL med USBLoader GX fra en USBlagerpind.

Det endelige sigte er stadig `Voxelibre.wbfs`, men Voxelibre bygges først videre på, når konceptbeviset har vist det ønskede fænomen på destinationsmaskinellen.

## Status

`konceptbevis [KBPP01].wbfs` kunne vælges i USBLoader GX, men START gav sort skærm og frysning. USBkopiens SHA256 matchede artefakten.

Den løse `/konceptbevis/boot.dol` på 315.008 byte virkede gennem USBLoader GX’ Homebrew Launcher med tekst og sekunderæller. Det dokumenterer DOLfilen og PALvideoinitialiseringen, men ikke WBFSstarten. Efter HOME opstod sort skærm med en bred rød kant uden tekst og frysning. Årsagen til HOMEfejlen er ikke fastlagt.

Også `kontrol [KBCP01].wbfs` med skabelonens originale `main.dol` gav sort skærm og frysning fra spiloversigten. Den efterfølgende `original [TMPLTP].wbfs` gav samme resultat.

Inspektion af den sidstnævnte fil viste imidlertid, at den ikke var en direkte kopi af HackMiis ISO. WIT havde genskabt den fra en FSTmappe, ændret regionen til Japan og flyttet datapartitionen til `0xf800000`. Resultatet dokumenterer derfor fejlen for den FSTgenskabte variant, ikke for den oprindelige HackMii ISO.

Den efterfølgende direkte `direkte-pal [TMPLTP].wbfs` blev også startet fra spiloversigten og gav sort skærm og frysning. Den var dannet direkte fra HackMiis ISO med region `EUROPE` og datapartition ved `0x50000`. Dermed fejler både FSTgenskabelsen og den direkte ISOkonvertering. Region eller FSTgenskabelse alene er ikke årsagen.

Referencekontrollen er gennemført med **USBLoader GX 3.0 revision 1272**: kommercielle WBFSspil starter normalt på samme Wii og USBdrev. En generel fejl i USBdrevet er derfor usandsynlig. Begge aflæste spil bruger `Use global`, så den viste IOSindstilling forklarer ikke forskellen.

Den nuværende `konceptbevis [KBPP01].wbfs` har SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765`. Den er bygget og valideret lokalt, men endnu ikke startet på Wii. Den tidligere version med SHA256 `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec` er den version, som gav sort skærm.

## Næste isolerede destinationsprøve

Den nye DOL viser video og `TRIN 1: VIDEO OK` før `WPAD_Init()` kaldes. Derefter vises `TRIN 2: WPAD VENTER`, som skiftes til `TRIN 2: WPAD OK`. Apploader, ticket, DiscID, region, common key, IOS21 og WBFSgeometri er uændrede. TMD er kun ændret i DOLens indholdskontrolsum og `fake_sign`.

Når USBlagerpinden er monteret som `/run/media/cric/WII`, forberedes testen med én kommando:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/75b03737cc6df6740e1c3024877b65eaac6f1f16/scripts/klargor_video_kontrol_usb.sh' | bash -s -- /run/media/cric/WII
```

Scriptet kontrollerer den gamle kontrolsum, henter og verificerer den nye artefakt, laver en entydig sikkerhedskopi og viser en genoprettelseskommando. En ukendt eller ændret destinationsfil overskrives ikke. Loaderens cachefiler berøres ikke.

Efter sikker afmontering startes `konceptbevis [KBPP01].wbfs` fra USBLoader GXs **spiloversigt med WBFSfiler**, ikke fra Homebrew Launcher. Der trykkes ikke på HOME under testen. Den sidste synlige linje og om `Sekunder` stiger, er det nødvendige resultat.

- Ingen tekst peger på en fejl før videomarkøren.
- Stop ved `TRIN 2: WPAD VENTER` peger på `WPAD_Init()`.
- `TRIN 2: WPAD OK` med en stillestående tæller peger på den efterfølgende løkke.
- En stigende tæller beviser den ønskede WBFSstart.

Den selvstændige vejledning med genoprettelse findes i [KONTROL.md](KONTROL.md), den fulde validering i [VALIDERING.md](VALIDERING.md), og kildefundene er samlet i [ANALYSE.md](ANALYSE.md).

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
