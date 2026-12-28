# Konceptbevis for WBFS på Wii PAL

## Formål

Dette depot undersøger hypotesen om, at et egenudviklet program til Wii kan fremstilles som en WBFSfil og startes på en Nintendo Wii PAL med USBLoader GX fra en USBlagerpind.

Det første konkrete artefakt er `artefakter/konceptbevis.wbfs`. Det endelige sigte er stadig `Voxelibre.wbfs`, men Voxelibre bygges først videre på, når konceptbeviset har vist det ønskede fænomen på destinationsmaskinellen.

## Status

Den automatiserede kæde fra Ckilde til valideret WBFS er realiseret. DiscID er `KBPP01`, diskregionen er `EUROPE`, og programmet vælger udtrykkeligt `TVPal576IntDfScale` for PAL med 50 Hz.

En fysisk start på Wii PAL med USBLoader GX er ikke udført. Den automatiserede validering beviser filstruktur, partitionskontrolsummer og programidentitet, men ikke hele hypotesekæden på destinationsmaskinellen. Se [VALIDERING.md](VALIDERING.md).

## Bygning

Krav er Linux x86_64 samt `curl`, `tar`, `zstd`, `python3`, `make` og `sha256sum`. Rodrettigheder er ikke nødvendige.

```bash
./scripts/byg_konceptbevis.sh
```

Byggescriptet henter fastlåste værktøjer ved første kørsel, kontrollerer alle hentede filer med SHA256, bygger programmet, danner WBFSfilen og validerer resultatet. Værktøjer og mellemfiler lægges under `.bygning/`.

Resultater:

- `artefakter/konceptbevis.dol`
- `artefakter/konceptbevis.wbfs`
- `artefakter/SHA256SUMS`

Artefakterne er også versionsstyret, så en færdig WBFSfil kan hentes uden en lokal bygning.

## Automatisk USBkopiering

Efter montering af USBlagerpinden kan bygning og kopiering samles i én kommando:

```bash
./scripts/byg_konceptbevis.sh --usb-sti /mnt/usb
```

Destinationsstien bliver:

```text
wbfs/konceptbevis [KBPP01]/KBPP01.wbfs
```

En eksisterende og afvigende destinationsfil overskrives ikke. Kopien sammenlignes bagefter med det validerede artefakt.

## Observerbart succeskriterium

Efter fysisk afmontering og tilslutning til Wii skal USBLoader GX vise `konceptbevis`. Start skal give en skærm med:

```text
KONCEPTBEVIS.WBFS
PAL 50 HZ - WBFS START ER OK
Den stokastiske symbolsyntetisator
```

Tælleren `Sekunder` skal stige omtrent én gang i sekundet. HOME forsøger at afslutte programmet. Kun fysisk indsættelse, opstart og observation står tilbage som manuelle handlinger.

## Realiseret kæde

1. `program/source/main.c` kompileres med devkitPPC og libogc.
2. `elf2dol` frembringer det selvstændige program til Wii som DOL.
3. DOLfilen lægges som `sys/main.dol` i den åbne diskskabelon fra HackMii.
4. WIT ændrer ID, titel og europaregion, opdaterer kontrolsummer og laver falske signaturer for ticket og TMD.
5. WIT skriver WBFS, verificerer partitionskontrolsummer og pakker filen ud igen.
6. `scripts/valider_artefakter.py` kontrollerer DOLafsnit, startpunkt, diskmetadata og byteidentitet efter udpakning.

Kilder og licenser for den medfølgende apploader er beskrevet i [tredjepart/KILDE.md](tredjepart/KILDE.md).
