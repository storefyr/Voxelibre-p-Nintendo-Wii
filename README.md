# Konceptbevis for WBFS på Wii PAL

## Formål

Dette depot undersøger hypotesen om, at et egenudviklet program til Wii kan fremstilles som en WBFSfil og startes på en Nintendo Wii PAL med USBLoader GX fra en USBlagerpind.

Det endelige sigte er stadig `Voxelibre.wbfs`, men Voxelibre bygges først videre på, når konceptbeviset har vist det ønskede fænomen på destinationsmaskinellen.

## Status

`konceptbevis [KBPP01].wbfs` er afprøvet på Wii PAL. USBLoader GX kunne vise og vælge filen. Efter START opstod sort skærm og en frosset Wii, som kunne genstartes med tænd/slukknappen. USBkopiens SHA256 matchede det versionsstyrede artefakt.

Den løse fil `/konceptbevis/boot.dol` på 315.008 byte er startet gennem USBLoader GX’ Homebrew Launcher. Programmets tekst og sekunderæller virkede. Det dokumenterer DOLfilen og PALvideoinitialiseringen, men ikke WBFSstarten. Efter HOME opstod et sort skærmbillede med en bred rød kant uden tekst og en frosset Wii. Årsagen til HOMEfejlen er ikke fastlagt.

En ny `kontrol [KBCP01].wbfs` er fremstillet for at isolere fejlen uden Homebrew Channels filvisning. Dens fysiske prøve er ikke udført endnu. Se [VALIDERING.md](VALIDERING.md).

## Næste fysiske kontrol

Læg `kontrol [KBCP01].wbfs` direkte i mappen `wbfs` på USBlagerpinden. Start filen fra USBLoader GX’ **spiloversigt med WBFSfiler**, ikke fra Homebrew Launcher.

Kontrollen bruger samme apploader og WBFSmetode som konceptbeviset, men skabelonens originale `main.dol`. Det originale program viser `Loading The Homebrew Channel...` og er beregnet til at indlæse Homebrew Channel, som er installeret.

- En Homebrew Channelmenu viser, at discstarten kan fungere. Da den løse konceptbevisDOL også virker, skal forskellene mellem WBFSfilerne, DOLhukommelseslayoutet og discmetadata undersøges.
- Sort skærm og frysning viser, at fejlen også rammer skabelonens originale program. Apploaderen, discskabelonen og cIOSkombinationen bliver derefter hovedmistænkt.

Der skal ikke installeres WADfiler eller ændres cIOS under kontrollen.

En selvstændig vejledning og ét script til download, kontrolsum og USBplacering findes i [KONTROL.md](KONTROL.md). Vejledningen kan læses uden kendskab til de øvrige dokumenter.

## Bygning

Krav er Linux x86_64 samt `curl`, `tar`, `zstd`, `python3`, `make` og `sha256sum`. Rodrettigheder er ikke nødvendige.

```bash
./scripts/byg_konceptbevis.sh
```

Byggescriptet henter fastlåste værktøjer ved første kørsel, kontrollerer alle hentede filer med SHA256, bygger begge WBFSfiler og validerer resultaterne. Værktøjer og mellemfiler lægges under `.bygning/`.

Resultater:

- `artefakter/konceptbevis.dol`
- `artefakter/konceptbevis [KBPP01].wbfs`
- `artefakter/kontrol [KBCP01].wbfs`
- `artefakter/SHA256SUMS`

Artefakterne er også versionsstyret, så færdige WBFSfiler kan hentes uden en lokal bygning.

## Automatisk USBkopiering

Efter montering af USBlagerpinden kan bygning og kopiering samles i én kommando:

```bash
./scripts/byg_konceptbevis.sh --usb-sti /mnt/usb
```

Destinationsstierne bliver:

```text
wbfs/konceptbevis [KBPP01].wbfs
wbfs/kontrol [KBCP01].wbfs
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
4. Kontrollen beholder skabelonens originale `sys/main.dol`.
5. WIT ændrer ID, titel og europaregion, opdaterer kontrolsummer og laver falske signaturer for ticket og TMD.
6. WIT skriver begge WBFSfiler, verificerer partitionskontrolsummer og pakker filerne ud igen.
7. `scripts/valider_artefakter.py` kontrollerer DOLafsnit, startpunkter, diskmetadata og byteidentitet efter udpakning.

Kilder og licenser for den medfølgende apploader er beskrevet i [tredjepart/KILDE.md](tredjepart/KILDE.md).
