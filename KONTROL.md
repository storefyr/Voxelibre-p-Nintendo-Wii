# Kontrol af den vellykkede BI2start og standardkandidaten

## Dokumenteret destinationsresultat

Den nonstokastiske instans rapporterede **Stigende sekunder** efter start af `konceptbevis [KBPP01].wbfs` fra USBLoader GXs spiloversigt med WBFSfiler. Testen brugte den egne apploader, den egne BI2, den egne DOL, IOS 53 og `common_key_index = 0`.

Resultatet viser, at netop denne kombination kan starte i discmiljøet og køre DOLens tælleløkke. De to kommercielle referencekomponenter, apploader og BI2, er dermed fjernet for den testede konfiguration. Den installerede cIOSopførsel er stadig ikke målt. HOMEfejlen med den røde kant er et separat spor.

Den efterfølgende skrivebeskyttede aflæsning bekræftede testfilens SHA256 som `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3` og sikkerhedskopien som `wbfs/kontrol-backup-VIUQ2B`. Mappens basis SHA256 er `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e`, og testmetadata matcher den aktuelle fil. Den præcise sidste skærmlinje er ikke oplyst. Den gamle BI2kommando, apploaderscriptet, common keyscriptet og ældre tests skal ikke køres igen. Den vellykkede fil skal bevares.

## Åben oprindelse og standardkandidat

Scriptkontrollen viser, at ticket og TMD stammer fra den åbne original. De kommercielle referencefiler blev kun brugt til de isolerede tests af apploader og BI2. Standardbygningen kan derfor genskabe den vellykkede konfiguration uden kommercielle referencefiler ved at ændre:

- TMDsystemversion fra IOS 21 til IOS 53.
- `common_key_index` fra `151` til `0` samt WITs to afledte maskebyte.

Den egne DOL, apploader, BI2, FST, certifikat, DiscID og region bevares. DATAoffset forbliver `0xf800000`.

| Fil | SHA256 | IOS | Nøgleindeks |
| --- | --- | --- | --- |
| Tidligere åben basis | `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` | 21 | 151 |
| Bekræftet standardartefakt | `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3` | 53 | 0 |

Standardkandidaten fylder 6.291.456 byte og afviger kun fra den tidligere basis ved disse seks byte:

- `ticket.bin`: `0x1f1`, `0x24c..0x24d`.
- `tmd.bin`: `0x18b`, `0x19a..0x19b`.

Samme slutsum fremkom i den tidligere syntetiske BI2validering, fordi begge forløb ender med de samme åbne komponenter og metadata. Destinationsaflæsningen har nu bekræftet, at netop denne standardartefakt er byteidentisk med den vellykkede fil.

## Gennemført skrivebeskyttet aflæsning

`scripts/aflaes_egen_bi2_resultat_usb.sh` blev kørt mod `/run/media/cric/WII` fra rawURLen ved commit `9624c3a1b8c8b26f652e82af2af87552715e3293`. Det relevante resultat var:

```text
Aktuel SHA256: aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3
Standardkandidatens SHA256: aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3
Sammenligning: Den aktuelle fil er byteidentisk med standardkandidaten.
BI2sikkerhedskopi: /run/media/cric/WII/wbfs/kontrol-backup-VIUQ2B
  Basis SHA256: 741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e
  Test SHA256: aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3
  Metadata matcher den aktuelle fil.
```

Standardgengivelsen er dermed bekræftet uden en ny destinationsprøve. WBFShypotesen er teknisk realiseret, og den åbne standardartefakt kan bruges som basis for den videre Voxelibreplanlægning. Aflæsningen ændrede ingen filer.

## Valideringsgrænse

To uafhængige artefaktbygninger uden kompilering gav byteidentiske resultater med den fastlåste WITversion og de officielle skabeloner. Den versionsstyrede DOL blev brugt uændret. IOS 21basis og de tre kontrolartefakter var byteidentiske med de tidligere artefakter. WITverifikation, udpakning, metadatakontrol og fire negative validatorkontroller bestod.

Den tidligere lokale bygning inklusive kompilering stoppede før artefaktændring, fordi `pkg.devkitpro.org` gav HTTP 403 for den første pakke fra devkitPro. Den hændelse er kun historik og ikke en del af den nuværende arbejdsgang. Shellcheck er ikke installeret og blev ikke kørt.

## Bygning på GitHub Actions

Alle nye bygninger køres på GitHub Actions med [.github/workflows/byg.yml](.github/workflows/byg.yml). Workflowen startes ved PRændringer, push til `main` og manuel start. Der skal ikke køres byggekommandoer på den nonstokastiske instans’ maskinel.

Før bygningen bevarer workflowen de versionsstyrede kontrolsummer. Den kører derefter `./scripts/byg_konceptbevis.sh` i det officielle og digestfastlåste image `devkitpro/devkitppc:20260127` som byggemiljø. Workflowen sætter midlertidigt `VOXELIBRE_PACKAGE_ARCHIVE=1`, så de ni pakker hentes fra `scripts/pakkearkiv.tsv` på det godkendte tredjepartsarkiv `wii.leseratte10.de`. Alle SHA256krav er uændrede. Uden variablen bruges de officielle URLer. Arkivløsningen skal fjernes, når en officiel forsyningsvej igen er mulig. `zstd` installeres fra Debians officielle lager. Alle fem artefakter sammenlignes bagefter med de bevarede kontrolsummer. En afvigende artefakt eller gitdiff stopper workflowen med fejl. Der uploades eller offentliggøres ingen pakker.

Den direkte pakkehentning fra devkitPro gav HTTP 403 både på runnerværten og inde i containeren. Den fulde bygning med det verificerede midlertidige arkiv bestod derefter i GitHub Actionskørsel `52613895442` på commit `62495e24bbbf3aba0804ac671b5b7f33b30df5b4`. Alle fem artefakter matchede de versionsstyrede kontrolsummer, herunder DOL `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e` og WBFS `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3`. Arkivløsningen er stadig midlertidig og skal fjernes, når en officiel forsyningsvej igen er mulig. Den fulde validering findes i [VALIDERING.md](VALIDERING.md), og kildeanalysen findes i [ANALYSE.md](ANALYSE.md).
