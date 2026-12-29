# Aktuel status efter vellykket apploadertest

## Observeret destinationsresultat

Common keytesten med SHA256 `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a` var udgangspunktet for scriptcommit `fe95b8f890e0a3da5a9953506114f97697014807`. Scriptet udskiftede kun referenceapploaderen med den egne version med SHA256 `85cfe6cc33dbab76baa3164efa14c125a820c6f4de5332fd1a5f5cd6cba4dea4`. ReferenceBI2, IOS 53, nøgleindeks `0`, egen DOL, ticket og øvrige kontrollerede metadata blev bevaret.

Den nonstokastiske instans rapporterede efterfølgende **Stigende** `Sekunder`. Den egne apploader og DOLens tælleløkke virkede dermed i discmiljøet med referenceBI2, IOS 53 og nøgleindeks `0`. Den kommercielle apploaderafhængighed er fjernet for denne kombination.

Resultatet er stadig ikke en fuldt uafhængig åben startkæde, fordi referenceBI2 indgår. Den installerede cIOSopførsel er ikke målt. Den syntetiske testsum `88fc62c6e7b8544f71bf3f6341a0a9d3938bceb9f3da9e8e24cde94fdf357981` er ikke den kommercielle apploadertests kontrolsum.

## Bevar den aktuelle tilstand

- `wbfs/konceptbevis [KBPP01].wbfs` skal forblive den vellykkede test med egen apploader. Den må ikke genoprettes, overskrives eller erstattes med en ældre test.
- Apploaderscriptet, common keyscriptet og de ældre scripts til apploader, BI2 og TMD skal ikke køres igen.
- Den aktuelle tests faktiske SHA256 og stien til `Mappe med sikkerhedskopi` er endnu ikke rapporteret. Begge værdier skal aflæses fra scriptets uddata.
- Den præcise sidste skærmlinje skal også rapporteres. Den registrerede observation er **Stigende** `Sekunder`.
- Common keytesten med SHA256 `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a` skal forblive bevaret i den nye apploadersikkerhedskopi. Common keysikkerhedskopien `wbfs/kontrol-backup-2RJi65` og ældre sikkerhedskopier bevares uændret.
- Der skal ikke trykkes på HOME. HOMEfejlen fra den løse DOL holdes adskilt fra WBFSstarterne.

Ingen kommerciel donorfil eller genereret WBFStestfil skal versionsstyres. Donorens filnavn, spiltitel og DiscID skal ikke vises.

## Næste arbejdsgang

1. Identificér den vellykkede apploadertest med dens faktiske SHA256 og sikkerhedskopisti.
2. Fastlås derefter en kontrol med egen BI2, som udskifter kun referenceBI2 med SHA256 `e43ff23c01e65a86f82488345ca8aadabd8357d0dbeb83cf915c7d11b114dd9c` med den egne BI2 med SHA256 `681f04e354ca7a27c2f0ca4f05e51764d7224a5738a76122badef65cbd3b11d6`.
3. Den egne apploader, IOS 53, nøgleindeks `0`, egen DOL, ticket og øvrige kontrollerede metadata skal bevares. Apploader og BI2 må ikke ændres samtidigt.

Ingen ny destinationskommando er udstedt endnu. Den aktuelle fil skal først identificeres entydigt. Den fulde testhistorik findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).
