# Selvstændig vejledning til direkte PALkontrol

## Formål

Den løse konceptbevisDOL virker, men `konceptbevis [KBPP01].wbfs`, `kontrol [KBCP01].wbfs` og den FSTgenskabte `original [TMPLTP].wbfs` har givet sort skærm og frysning.

Den nye kontrol bruger HackMiis oprindelige ISO som direkte kilde. WIT konverterer ISOfilen til WBFS og ændrer kun regionen til `EUROPE`, fordi destinationsmaskinellen er en Wii PAL. Der er ingen FSTgenskabelse og ingen ændring af ID, titel, DOL, apploader eller partitionslayout.

Formålet er at afgøre, om den direkte PALvariant kan starte, eller om fejlen også findes uden den tidligere FSTgenskabelse.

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
./scripts/klargor_kontrol_usb.sh /run/media/cric/WII
```

`/run/media/cric/WII` er monteringspunktet på den aktuelle Fedora-computer. Hvis USB-drevet monteres et andet sted, skal hele stien erstattes med det aktuelle monteringspunkt. Den angivne mappe skal være roden af drevet og indeholde `wbfs`; det skal ikke være selve `wbfs`-mappen.

Kloningen henter scriptet automatisk. Der skal ikke hentes eller ændres nogen scriptfil manuelt.

Scriptet udfører disse handlinger:

1. Kontrollerer at den angivne mappe findes, og at den indeholder `wbfs`.
2. Kontrollerer om `wbfs/direkte-pal [TMPLTP].wbfs` allerede findes.
3. Accepterer en eksisterende fil kun, hvis dens SHA256 er korrekt.
4. Nægter at overskrive en afvigende fil.
5. Henter PALkontrollen fra en fastlåst commit på GitHub, hvis den ikke findes.
6. Kontrollerer downloadens SHA256 før filen flyttes til det endelige navn.
7. Kontrollerer den færdige USBfils SHA256 igen.

Den forventede SHA256 er:

```text
bc1e28520c1e51b40cb4fe6791b181b945b86d1c3d673210276926b8245c1374
```

## Udfør kontrollen på Wiien

Når scriptet melder succes, skal kun disse fysiske trin udføres:

1. Afmonter USB-drevet sikkert fra computeren.
2. Sæt USB-drevet i Nintendo Wii.
3. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
4. Vælg `direkte-pal [TMPLTP].wbfs` i spiloversigten, og tryk START.

**Åbn ikke Homebrew Launcher.** Homebrew Launcher bruges til løse DOL- og ELFfiler som `/konceptbevis/boot.dol`, ikke til denne WBFSkontrol.

Der skal ikke installeres WADfiler eller ændres cIOS.

## Tolkning af resultatet

| Observeret resultat | Betydning for det næste fejlspor |
| --- | --- |
| `Loading The Homebrew Channel...` og derefter en Homebrew Channelmenu | Den direkte PALdiscstart kan fungere. Forskellen mellem direkte ISOkonvertering og FSTgenskabelse skal undersøges, før konceptbeviset ændres. |
| Sort skærm og frysning opstår | Også den direkte PALvariant fejler. Apploaderen, HackMiis gamle disclayout og cIOSkombinationen skal undersøges. Notér versionerne af USBLoader GX og cIOS. |
| En fejlmeddelelse vises | Meddelelsen skal noteres ordret sammen med versionerne af USBLoader GX og cIOS. |

Den direkte PALkontrols fysiske resultat er ikke kendt, før denne prøve er udført.
