# Selvstændig vejledning til IOSsammenligning

## Formål

Referencekontrollen er bestået: kommercielle WBFSspil starter normalt med **USBLoader GX 3.0** på samme Wii og USBdrev. Alle de egne WBFSvarianter har derimod givet sort skærm og frysning, inklusive den direkte `direkte-pal [TMPLTP].wbfs`.

Næste kontrol skal afgøre, om loaderen bruger forskellige IOSindstillinger for et virkende kommercielt spil og den fejlede direkte PALvariant.

## Det skal bruges

- Den samme Nintendo Wii PAL og det samme USBdrev.
- USBLoader GX 3.0.
- `direkte-pal [TMPLTP].wbfs` og et kommercielt spil, som starter normalt.
- Ingen filændringer, WADfiler eller cIOSændringer.

## Aflæs Game IOS uden at ændre indstillinger

1. Åbn USBLoader GX’ **spiloversigt med WBFSfiler**.
2. Vælg `direkte-pal`.
3. Åbn **Settings**, og vælg **Game Load**.
4. Find **Game IOS**, og notér den viste værdi.
5. Gå tilbage uden at ændre eller gemme noget.
6. Vælg derefter et kommercielt spil, som starter normalt. Åbn **Settings**, vælg **Game Load**, og notér **Game IOS**. Gå tilbage uden at ændre eller gemme noget.
7. Notér også loaderens fulde revisionsnummer, for eksempel `r1271`, `r1272` eller `r1280`, hvis det vises.

Start ikke `direkte-pal` under denne aflæsning. Der skal ikke åbnes Homebrew Launcher, installeres WADfiler eller ændres cIOS.

## Registrér resultatet

Send kun disse oplysninger:

```text
USBLoader GX revision:
Game IOS for direkte-pal:
Game IOS for det virkende kommercielle spil:
```

Spillets titel og andre filnavne er ikke nødvendige.

## Tolkning

| Observation | Næste fejlspor |
| --- | --- |
| Begge spil bruger samme Game IOS | IOSindstillingen er ikke forskellen. TMD, apploader og partitionslayout skal sammenlignes. |
| Spillene bruger forskellige Game IOS | IOSforskellen kan isoleres med én reversibel ændring efter en ny udtrykkelig plan. |
| Værdien ikke kan findes | Notér de synlige menupunkter ordret, så vejledningen kan tilpasses den præcise revision. |

Alle de hidtidige HackMiibaserede varianter har TMDsystemversion IOS 21. Det er et spor, ikke en fastlagt årsag.
