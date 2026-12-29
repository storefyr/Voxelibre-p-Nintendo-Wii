# Kontrol af den vellykkede BI2start og standardkandidaten

## Dokumenteret destinationsresultat

Den nonstokastiske instans rapporterede **Stigende sekunder** efter start af `konceptbevis [KBPP01].wbfs` fra USBLoader GXs spiloversigt med WBFSfiler. Testen brugte den egne apploader, den egne BI2, den egne DOL, IOS 53 og `common_key_index = 0`.

Resultatet viser, at netop denne kombination kan starte i discmiljøet og køre DOLens tælleløkke. De to kommercielle referencekomponenter, apploader og BI2, er dermed fjernet for den testede konfiguration. Den installerede cIOSopførsel er stadig ikke målt. HOMEfejlen med den røde kant er et separat spor.

Destinationsmeldingen indeholdt ikke testfilens faktiske SHA256, sikkerhedskopistien eller den præcise sidste skærmlinje. Disse værdier registreres ikke som gættede oplysninger. Den gamle BI2kommando, apploaderscriptet, common keyscriptet og ældre tests skal ikke køres igen. Den vellykkede fil skal ikke genoprettes eller overskrives før den skrivebeskyttede aflæsning.

## Åben oprindelse og standardkandidat

Scriptkontrollen viser, at ticket og TMD stammer fra den åbne original. De kommercielle referencefiler blev kun brugt til de isolerede tests af apploader og BI2. Standardbygningen kan derfor genskabe den vellykkede konfiguration uden kommercielle referencefiler ved at ændre:

- TMDsystemversion fra IOS 21 til IOS 53.
- `common_key_index` fra `151` til `0` samt WITs to afledte maskebyte.

Den egne DOL, apploader, BI2, FST, certifikat, DiscID og region bevares. DATAoffset forbliver `0xf800000`.

| Fil | SHA256 | IOS | Nøgleindeks |
| --- | --- | --- | --- |
| Tidligere åben basis | `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` | 21 | 151 |
| Ny standardkandidat | `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3` | 53 | 0 |

Standardkandidaten fylder 6.291.456 byte og afviger kun fra den tidligere basis ved disse seks byte:

- `ticket.bin`: `0x1f1`, `0x24c..0x24d`.
- `tmd.bin`: `0x18b`, `0x19a..0x19b`.

Samme slutsum fremkom i den tidligere syntetiske BI2validering, fordi begge forløb ender med de samme åbne komponenter og metadata. Summen er stadig ikke registreret som destinationsfilens faktiske værdi, før aflæsningen bekræfter byteidentiteten.

## Skrivebeskyttet aflæsning

Montér USBlagerpinden, og kør fra depotroden:

```bash
bash scripts/aflaes_egen_bi2_resultat_usb.sh /run/media/cric/WII
```

Hvis monteringsstien er en anden, erstattes kun det sidste argument med den faktiske rodsti. Scriptet:

1. Kræver den kendte filstørrelse på 6.291.456 byte før kontrolsumberegning.
2. Kontrolsummerer kun `wbfs/konceptbevis [KBPP01].wbfs` og de små metadatafiler.
3. Sammenligner den aktuelle fil med standardkandidaten.
4. Viser BI2sikkerhedskopisti samt basis- og testkontrolsummer.
5. Ændrer ingen filer og kontrolsummerer ingen store fremmede WBFSfiler.

Hvis uddata siger, at den aktuelle fil er byteidentisk med standardkandidaten, og at metadata matcher den aktuelle fil, er standardgengivelsen bekræftet uden en ny destinationsprøve. Resultatet og sikkerhedskopistien kan derefter registreres. Hvis filen afviger, eller metadata ikke matcher, skal hele uddata rapporteres før en installation eller ny destinationsprøve planlægges.

## Valideringsgrænse

To uafhængige artefaktbygninger uden kompilering gav byteidentiske resultater med den fastlåste WITversion og de officielle skabeloner. Den versionsstyrede DOL blev brugt uændret. IOS 21basis og de tre kontrolartefakter var byteidentiske med de tidligere artefakter. WITverifikation, udpakning, metadatakontrol og fire negative validatorkontroller bestod.

En fuld bygning inklusive kompilering stoppede før artefaktændring, fordi `pkg.devkitpro.org` gav HTTP 403 for den første pakke fra devkitPro. Den fulde bygning er derfor ikke dokumenteret som bestået for denne ændring. Shellcheck er ikke installeret og blev ikke kørt. Der er ingen konfigurerede GitHub Actionsworkflows.

Den fulde validering findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).
