# Selvstændig vejledning til referencekontrol

## Formål

Alle de hidtidige WBFSvarianter har givet sort skærm og frysning:

- `konceptbevis [KBPP01].wbfs`
- `kontrol [KBCP01].wbfs`
- den FSTgenskabte `original [TMPLTP].wbfs`
- den direkte `direkte-pal [TMPLTP].wbfs` med region `EUROPE`

Den direkte PALkontrol er nu også afprøvet. Den skal ikke gentages. Næste kontrol skal afgøre, om USBLoader GX og cIOS overhovedet kan starte et kendt fungerende kommercielt WBFSspil på den aktuelle Wii.

## Det skal bruges

- Den samme Nintendo Wii PAL og det samme USB-drev som ved de tidligere prøver.
- USBLoader GX.
- Et kommercielt WBFSspil, som tidligere har virket på denne Wii.
- Ingen nye filer, WADfiler eller cIOSændringer.

Hvis intet kommercielt spil har virket på Wiien, findes der ingen kendt reference. Det skal oplyses, så en skrivebeskyttet systemdiagnose kan bruges i stedet.

## Udfør referencekontrollen på Wiien

1. Lad alle filer ligge uændret på USB-drevet.
2. Start USBLoader GX, og åbn **spiloversigten med WBFSfiler**.
3. Vælg et **kommercielt spil**, som tidligere har virket på denne Wii. Vælg ikke `konceptbevis`, `kontrol`, `original` eller `direkte-pal`.
4. Tryk START, og vent på spillets normale startbillede.

Der skal ikke åbnes Homebrew Launcher, installeres WADfiler eller ændres cIOS.

## Registrér resultatet

| Observeret resultat | Betydning for det næste fejlspor |
| --- | --- |
| Det kommercielle spil starter normalt | USBdrev, USBLoader GX og cIOS kan starte WBFS. Det næste spor er HackMiis apploader, ticket, TMD og discstruktur. |
| Sort skærm, frysning eller en fejlmeddelelse opstår | Også referencekontrollen fejler. Loaderkonfiguration og cIOS skal undersøges før flere egne artefakter fremstilles. |
| Intet kommercielt spil har virket på Wiien | Der findes ingen kendt reference. En skrivebeskyttet systemdiagnose skal bruges i stedet for flere WBFSprøver. |

Notér også de versioner af USBLoader GX og cIOS, som vises i loaderen, hvis de er tilgængelige. Ved en fejlmeddelelse skal teksten noteres ordret.

## Teknisk spor til senere

Alle de hidtidige HackMiibaserede varianter har TMDsystemversion IOS 21. USBLoader GX’ `AutoIOS` kan læse den ønskede IOS fra TMD og vælge en installeret d2x-cIOS. Det er et spor, ikke en fastlagt årsag. Den faktiske loaderversion og spillets IOSindstilling er endnu ikke kendt.
