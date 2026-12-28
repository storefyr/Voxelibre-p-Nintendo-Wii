# Selvstændig vejledning til kontrolWBFS

## Formål

Denne kontrol skal afgøre, om fejlen ligger i det nye konceptbevisprogram eller i den fælles metode til at starte en WBFSfil på Nintendo Wii PAL.

Kontrolfilen bruger samme apploader og WBFSmetode som konceptbeviset, men skabelonens originale `main.dol`. Det originale program er beregnet til at indlæse Homebrew Channel.

## Det skal bruges

- En computer med Linux og kommandoen `curl`.
- Et monteret USB-drev med en mappe, der hedder `wbfs`.
- En Nintendo Wii PAL med USBLoader GX.
- Homebrew Channel installeret på Wiien, så et positivt kontrolresultat kan vises.

Scriptet ændrer ikke Wiiens firmware, NAND, cIOS eller WADfiler. Det opretter kun én fil på USB-drevet og overskriver ikke en afvigende, eksisterende fil.

## Udfør klargøringen på computeren

Hent [klargor_kontrol_usb.sh](scripts/klargor_kontrol_usb.sh), og gem scriptet i den mappe, hvor terminalen åbnes.

Kør derefter:

```bash
chmod +x klargor_kontrol_usb.sh
./klargor_kontrol_usb.sh /mnt/usb
```

Erstat `/mnt/usb` med det aktuelle monteringspunkt for USB-drevet. Monteringspunktet skal være roden af drevet, altså den mappe som indeholder `wbfs`. Det skal ikke være selve `wbfs`-mappen.

Scriptet udfører disse handlinger:

1. Kontrollerer at den angivne mappe findes, og at den indeholder `wbfs`.
2. Kontrollerer om `wbfs/kontrol [KBCP01].wbfs` allerede findes.
3. Accepterer en eksisterende fil kun, hvis dens SHA256 er korrekt.
4. Nægter at overskrive en afvigende fil.
5. Henter kontrolfilen fra en fastlåst commit på GitHub, hvis den ikke findes.
6. Kontrollerer downloadens SHA256 før filen flyttes til det endelige navn.
7. Kontrollerer den færdige USBfils SHA256 igen.

Den forventede SHA256 er:

```text
ff3c749f9c9a6117998b956eca36baa18b335c7745903f0e5fb5771a2b1c00d7
```

## Udfør kontrollen på Wiien

Når scriptet melder succes, skal kun disse fysiske trin udføres:

1. Afmonter USB-drevet sikkert fra computeren.
2. Sæt USB-drevet i Nintendo Wii.
3. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
4. Vælg `kontrol [KBCP01].wbfs` i spiloversigten, og tryk START.

**Åbn ikke Homebrew Launcher.** Homebrew Launcher bruges til løse DOL- og ELFfiler som `/konceptbevis/boot.dol`, ikke til denne WBFSkontrol.

Der skal ikke installeres WADfiler eller ændres cIOS.

## Tolkning af resultatet

| Observeret resultat | Betydning for det næste fejlspor |
| --- | --- |
| En menu fra Homebrew Channel vises | Den fælles discstart kan fungere. Da den løse konceptbevisDOL også virker, skal forskellene mellem kontrollens og konceptbevisets WBFSfiler, DOLhukommelseslayout og discmetadata undersøges. |
| Sort skærm og frysning opstår | Også skabelonens originale program fejler. Det næste fejlspor er apploaderen, discskabelonen eller cIOSkombinationen. |
| En fejlmeddelelse vises | Meddelelsen skal noteres ordret sammen med versionerne af USBLoader GX og cIOS. |

Kontrolfilens fysiske resultat er ikke kendt, før denne prøve er udført.
