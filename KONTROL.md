# Selvstændig vejledning til originalkontrol

## Formål

Den løse konceptbevisDOL virker, men både `konceptbevis [KBPP01].wbfs` og den patchede `kontrol [KBCP01].wbfs` har givet sort skærm og frysning.

Denne nye kontrol skal skelne mellem to mulige årsager:

- Fejl i de ID-, titel- og regionspatchinger, som WIT har lavet.
- Fejl i den fælles grundskabelon, apploader eller cIOSkombination.

`original [TMPLTP].wbfs` er dannet uden patching af ID, titel eller region. Den beholder titlen `Sample Template ISO`, regionen `JAPAN` og skabelonens originale `main.dol`. Det originale program viser `Loading The Homebrew Channel...` og er beregnet til at indlæse Homebrew Channel.

## Det skal bruges

- En computer med Linux samt kommandoerne `git` og `curl`.
- Et monteret USB-drev med en mappe, der hedder `wbfs`.
- En Nintendo Wii PAL med USBLoader GX.
- Homebrew Channel installeret på Wiien, så et positivt kontrolresultat kan vises.

Scriptet ændrer ikke Wiiens firmware, NAND, cIOS eller WADfiler. Det opretter kun én fil på USB-drevet og overskriver ikke en afvigende, eksisterende fil.

## Udfør klargøringen på computeren

Åbn en terminal i en tom mappe, og kør:

```bash
git clone --depth 1 --branch vibe/konceptbevis-wbfs-006756 https://github.com/storefyr/Voxelibre-p-Nintendo-Wii.git
cd Voxelibre-p-Nintendo-Wii
./scripts/klargor_kontrol_usb.sh /mnt/usb
```

Erstat `/mnt/usb` med det aktuelle monteringspunkt for USB-drevet. Monteringspunktet skal være roden af drevet, altså den mappe som indeholder `wbfs`. Det skal ikke være selve `wbfs`-mappen.

Kloningen henter scriptet automatisk. Der skal ikke hentes eller ændres nogen scriptfil manuelt.

Scriptet udfører disse handlinger:

1. Kontrollerer at den angivne mappe findes, og at den indeholder `wbfs`.
2. Kontrollerer om `wbfs/original [TMPLTP].wbfs` allerede findes.
3. Accepterer en eksisterende fil kun, hvis dens SHA256 er korrekt.
4. Nægter at overskrive en afvigende fil.
5. Henter originalkontrollen fra en fastlåst commit på GitHub, hvis den ikke findes.
6. Kontrollerer downloadens SHA256 før filen flyttes til det endelige navn.
7. Kontrollerer den færdige USBfils SHA256 igen.

Den forventede SHA256 er:

```text
5e961d8255cd4bedaed0f31ab01f5162121a05d9fe55e9abe4b0a42711a97ca4
```

## Udfør kontrollen på Wiien

Når scriptet melder succes, skal kun disse fysiske trin udføres:

1. Afmonter USB-drevet sikkert fra computeren.
2. Sæt USB-drevet i Nintendo Wii.
3. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
4. Vælg `original [TMPLTP].wbfs` i spiloversigten, og tryk START.

**Åbn ikke Homebrew Launcher.** Homebrew Launcher bruges til løse DOL- og ELFfiler som `/konceptbevis/boot.dol`, ikke til denne WBFSkontrol.

Der skal ikke installeres WADfiler eller ændres cIOS.

## Tolkning af resultatet

| Observeret resultat | Betydning for det næste fejlspor |
| --- | --- |
| `Loading The Homebrew Channel...` og derefter en Homebrew Channelmenu | Den upatchet discstart kan fungere. Forskellene mellem originalkontrollen og den patchede kontrol, herunder ID, titel, region og WITpatching, skal undersøges. |
| Sort skærm og frysning opstår | Også den upatchet grundskabelon fejler. Apploaderen, grundskabelonen og cIOSkombinationen skal undersøges. Notér versionerne af USBLoader GX og cIOS. |
| En fejlmeddelelse vises | Meddelelsen skal noteres ordret sammen med versionerne af USBLoader GX og cIOS. |

Originalkontrollens fysiske resultat er ikke kendt, før denne prøve er udført.
