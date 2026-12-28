# Konceptbevis for WBFS på Wii PAL

## Formål

Dette depot undersøger hypotesen om, at et egenudviklet program til Wii kan fremstilles som en WBFSfil og startes på en Nintendo Wii PAL med USBLoader GX fra en USBlagerpind.

Det endelige sigte er stadig `Voxelibre.wbfs`, men Voxelibre bygges først videre på, når konceptbeviset har vist det ønskede fænomen på destinationsmaskinellen.

## Status

`konceptbevis [KBPP01].wbfs` kunne vælges i USBLoader GX, men START gav sort skærm og frysning. USBkopiens SHA256 matchede artefakten.

Den løse `/konceptbevis/boot.dol` på 315.008 byte virkede gennem USBLoader GX’ Homebrew Launcher med tekst og sekunderæller. Det dokumenterer DOLfilen og PALvideoinitialiseringen, men ikke WBFSstarten. Efter HOME opstod sort skærm med en bred rød kant uden tekst og frysning. Årsagen til HOMEfejlen er ikke fastlagt.

Også `kontrol [KBCP01].wbfs` med skabelonens originale `main.dol` gav sort skærm og frysning fra spiloversigten. Da begge patchede WBFSfiler fejler, mens den løse DOL virker, er den fælles discstart, apploaderen, discskabelonen eller cIOSkombinationen nu hovedmistænkt.

## Næste fysiske kontrol

`original [TMPLTP].wbfs` er fremstillet uden ændringer af ID, titel eller region. Den beholder skabelonens originale `main.dol`, titlen `Sample Template ISO` og regionen `JAPAN`.

Læg filen direkte i mappen `wbfs`, og start den fra USBLoader GX’ **spiloversigt med WBFSfiler**, ikke fra Homebrew Launcher.

- `Loading The Homebrew Channel...` og en efterfølgende Homebrew Channelmenu viser, at den upatchet discstart kan fungere. Forskellene mellem den upatchet original og den patchede kontrol skal derefter undersøges.
- Sort skærm og frysning viser, at også den upatchet grundskabelon fejler. Apploaderen, grundskabelonen og cIOSkombinationen bliver derefter hovedmistænkt.

Der skal ikke installeres WADfiler eller ændres cIOS under kontrollen. Den selvstændige vejledning findes i [KONTROL.md](KONTROL.md), og den fulde dokumentation findes i [VALIDERING.md](VALIDERING.md).

## Bygning

Krav er Linux x86_64 samt `curl`, `tar`, `zstd`, `python3`, `make` og `sha256sum`. Rodrettigheder er ikke nødvendige.

```bash
./scripts/byg_konceptbevis.sh
```

Byggescriptet henter fastlåste værktøjer ved første kørsel, kontrollerer alle hentede filer med SHA256, bygger alle tre WBFSfiler og validerer resultaterne. Værktøjer og mellemfiler lægges under `.bygning/`.

Resultater:

- `artefakter/konceptbevis.dol`
- `artefakter/konceptbevis [KBPP01].wbfs`
- `artefakter/kontrol [KBCP01].wbfs`
- `artefakter/original [TMPLTP].wbfs`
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
```

En eksisterende og afvigende destinationsfil overskrives ikke. Kopierne sammenlignes bagefter med de validerede artefakter.

## Senere succeskriterium for konceptbeviset

Når discstarten er isoleret, skal konceptbeviset vise:

```text
KONCEPTBEVIS.WBFS
PAL 50 HZ - WBFS START ER OK
Den stokastiske symbolsyntetisator
```

Tælleren `Sekunder` skal stige omtrent én gang i sekundet. Programmet vælger udtrykkeligt `TVPal576IntDfScale` for PAL med 50 Hz.

## Realiseret kæde

1. `program/source/main.c` kompileres med devkitPPC og libogc.
2. `elf2dol` frembringer det selvstændige program til Wii som DOL.
3. Konceptbevisets DOL lægges som `sys/main.dol` i den åbne diskskabelon fra HackMii.
4. Den patchede kontrol og originalkontrollen beholder skabelonens originale `sys/main.dol`.
5. WIT patcher ID, titel og region for de to første WBFSfiler. Originalkontrollen dannes uden disse patchinger.
6. WIT skriver alle tre WBFSfiler, verificerer partitionskontrolsummer og pakker filerne ud igen.
7. `scripts/valider_artefakter.py` kontrollerer DOLafsnit, startpunkter, diskmetadata og byteidentitet efter udpakning.

Kilder og licenser for den medfølgende apploader er beskrevet i [tredjepart/KILDE.md](tredjepart/KILDE.md).
