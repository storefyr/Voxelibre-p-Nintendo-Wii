# Aktuel analysestatus efter TMDkontrol

## Gennemført destinationsresultat

TMDtesten beholdte den kommercielle referenceapploader, den kommercielle referenceBI2, den egne DOL, den oprindelige ticket og `common_key_index = 151`. Kun TMDsystemversion blev ændret fra IOS 21 til IOS 53 med de dokumenterede WITafledte byte.

Testen blev startet fra USBLoader GXs spiloversigt med WBFSfiler. Resultatet var `Sort skærm igen, frosset Wii`. TMDsystemversion IOS 53 er derfor ikke tilstrækkelig alene. Testen skal ikke gentages.

Den kommercielle TMDfils faktiske SHA256 er ikke oplyst og registreres ikke som en gættet værdi. De åbne syntetiske kontrolsummer i [VALIDERING.md](VALIDERING.md) tilhører ikke denne destinationsfil.

## Aktuel afgrænsning

Næste handling er en kildebaseret undersøgelse af ticket og signering, den faktiske cIOSstartkæde samt DOLens discmiljø. Der skal vælges én isoleret variabel ad gangen. Der er endnu ikke valgt eller valideret en ny destinationskontrol.

De tidligere scripts til apploader, BI2 og TMD skal ikke køres igen. Den aktuelle fil skal forblive TMDtesten, indtil en ny vejledning udtrykkeligt angiver et andet udgangspunkt. Der skal ikke genoprettes ældre tilstande for at omgå dette.

Ingen WADinstallation, cIOSændring, NANDændring, formatering eller brug af en separat USBlagerpind er en del af analysen. HOMEfejlen fra den tidligere løse DOL holdes adskilt.

Den fulde testhistorik findes i [VALIDERING.md](VALIDERING.md), og de fastlåste kilder findes i [ANALYSE.md](ANALYSE.md).
