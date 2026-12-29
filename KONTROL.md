# Aktuel status efter common keygennembrud

## Observeret destinationsresultat

TMDtesten beholdte den kommercielle referenceapploader, den kommercielle referenceBI2, den egne DOL og den oprindelige ticket, men ændrede TMDsystemversion fra IOS 21 til IOS 53. Resultatet var `Sort skærm igen, frosset Wii`.

Common keytesten byggede videre på netop denne TMDtest. Kun `common_key_index` blev ændret fra `151` til `0` samt WITs to afledte maskebyte. De eneste tilladte ændringer var `0x1f1: 0x97 → 0x00`, `0x24c: 0x62 → 0x35` og `0x24d: 0x04 → 0x00` i `ticket.bin`.

Den nonstokastiske instans rapporterede efterfølgende `ekunder` stiger. Meldingen fortolkes som `Sekunder` stiger. WBFSstart fra USBLoader GXs spiloversigt virkede dermed for kombinationen af nøgleindeks `0`, IOS 53, referenceapploader, referenceBI2 og egen DOL. Den foregående TMDtest med nøgleindeks `151` fejlede, så nøgleindeksændringen er den observerede forskel i dette A/Bforløb.

Resultatet er ikke en fuldt uafhængig åben startkæde, fordi den kommercielle referenceapploader og referenceBI2 stadig indgår. Den installerede cIOSopførsel er heller ikke målt.

## Bevar den vellykkede tilstand

- `wbfs/konceptbevis [KBPP01].wbfs` skal forblive common keytesten. Den må ikke genoprettes, overskrives eller erstattes med en ældre test.
- Common keytestens faktiske SHA256 og stien til `Mappe med sikkerhedskopi` er endnu ikke rapporteret. Begge værdier skal aflæses fra scriptets uddata og rapporteres før en ny test.
- Den præcise sidste skærmlinje skal også rapporteres. Den registrerede observation er, at sekundtælleren steg.
- De ældre scripts til apploader, BI2, TMD og common key skal ikke køres igen.
- Der skal ikke trykkes på HOME. HOMEfejlen fra den løse DOL holdes adskilt fra WBFSstarterne.

Ingen kommerciel donorfil eller genereret WBFStestfil skal versionsstyres. Donorens filnavn, spiltitel og DiscID skal ikke vises.

## Næste arbejdsgang

1. Identificér den vellykkede common keytest med dens faktiske SHA256 og sikkerhedskopisti.
2. Fastlås derefter en ny kontrol, som udskifter kun én kommerciel referencekomponent med den egne version.
3. Referenceapploader og referenceBI2 må ikke begge udskiftes i samme test. Nøgleindeks `0`, IOS 53, egen DOL og øvrige kontrollerede metadata skal bevares.

Ingen ny destinationskommando er udstedt endnu. Den vellykkede fil skal først identificeres entydigt, så en fejl ikke kan forveksles med en fejl i den nye isolerede ændring. Den fulde testhistorik findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).
