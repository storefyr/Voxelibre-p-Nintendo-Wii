# Konceptbevis for WBFS på Wii PAL

## Formål

Dette depot undersøger hypotesen om, at et egenudviklet program til Wii kan fremstilles som en WBFSfil og startes på en Nintendo Wii PAL med USBLoader GX fra en USBlagerpind.

Det endelige sigte er stadig `Voxelibre.wbfs`. Konceptbeviset har nu vist det ønskede fænomen på destinationsmaskinellen, og standardartefakten er bekræftet byteidentisk med den afprøvede fil. Voxelibre kan derfor planlægges på den bekræftede basis.

## Status

De tidlige udgaver af `konceptbevis [KBPP01].wbfs` kunne vælges i USBLoader GX, men START gav sort skærm og frysning. USBkopiens SHA256 matchede artefakten. Den seneste test med både egen apploader og egen BI2 meldtes derimod med **Stigende sekunder**, som dokumenteret nedenfor.

Den løse `/konceptbevis/boot.dol` på 315.008 byte virkede gennem USBLoader GX’ Homebrew Launcher med tekst og sekunderæller. Det dokumenterer DOLfilen og PALvideoinitialiseringen, men ikke WBFSstarten. Efter HOME opstod sort skærm med en bred rød kant uden tekst og frysning. Årsagen til HOMEfejlen er ikke fastlagt.

Den præcise nye DOL på 315.072 byte med SHA256 `7167a28d8936b344215c51d620793dfd119d55bb1ed497211be86210f204261e` startede først gennem Homebrew Launcher og meldtes med `Sekunder stiger.` Common keytesten, apploadertesten og den efterfølgende BI2test har senere vist tælleløkken i discmiljøet. Den seneste test bruger både egen apploader og egen BI2 med nøgleindeks `0` og IOS 53.

Også `kontrol [KBCP01].wbfs` med skabelonens originale `main.dol` gav sort skærm og frysning fra spiloversigten. Den efterfølgende `original [TMPLTP].wbfs` gav samme resultat.

Inspektion af den sidstnævnte fil viste imidlertid, at den ikke var en direkte kopi af HackMiis ISO. WIT havde genskabt den fra en FSTmappe, ændret regionen til Japan og flyttet datapartitionen til `0xf800000`. Resultatet dokumenterer derfor fejlen for den FSTgenskabte variant, ikke for den oprindelige HackMii ISO.

Den efterfølgende direkte `direkte-pal [TMPLTP].wbfs` blev også startet fra spiloversigten og gav sort skærm og frysning. Den var dannet direkte fra HackMiis ISO med region `EUROPE` og datapartition ved `0x50000`. Dermed fejler både FSTgenskabelsen og den direkte ISOkonvertering. Region eller FSTgenskabelse alene er ikke årsagen.

Referencekontrollen er gennemført med **USBLoader GX 3.0 revision 1272**: kommercielle WBFSspil starter normalt på samme Wii og USBdrev. En generel fejl i USBdrevet er derfor usandsynlig. Begge aflæste spil bruger `Use global`, så den viste IOSindstilling forklarer ikke forskellen.

Den oprindelige nye `konceptbevis [KBPP01].wbfs` havde SHA256 `0f046be7cbeca598242de114d93c862b3081a2cec91c3f444e6a1d5ffcdd2765` og gav sort skærm og frysning uden synlige trinmarkører. Den tidligere version med SHA256 `e85333102b0aa6bb7ab574ba1df26932e8e49282ee77a2a97cf9eeb63ce2c8ec` gav samme hovedresultat.

Den efterfølgende A/Btest udskiftede kun apploaderen med den kommercielle referenceapploader og beholdt den oprindelige BI2. Også denne test gav sort skærm og en frosset Wii fra spiloversigten. Apploaderen alene er dermed ikke tilstrækkelig, og netop denne test skal ikke gentages.

Den efterfølgende BI2test beholdt referenceapploaderen og udskiftede kun BI2 med den kommercielle referenceBI2. Resultatet var `Sort skærm igen, frosset Wii`. Heller ikke referenceparret for apploader og BI2 er derfor tilstrækkeligt, og denne test skal heller ikke gentages.

## Gennemført common keykontrol

TMDtesten med SHA256 `685c1ab1efa2ac7597eb02869f7b3fd57f3ebc1e9df5112ab99490c7d2628dd1` beholdte referenceapploader, referenceBI2, egen DOL og den oprindelige ticket, men ændrede TMDsystemversion fra IOS 21 til IOS 53. Destinationsresultatet var `Sort skærm igen, frosset Wii`.

Common keytesten byggede videre på TMDtesten og ændrede kun `common_key_index` fra `151` til `0` samt WITs to afledte maskebyte. Den faktiske testfil har SHA256 `392c603b0f817ce5345e36c5e52979c5f471fce0bfd3cf2d8054f83b4d44621a`, og sikkerhedskopien ligger i `wbfs/kontrol-backup-2RJi65`. Den rapporterede stigende sekundtæller viser WBFSstart for netop kombinationen af nøgleindeks `0`, IOS 53, referenceapploader, referenceBI2 og egen DOL.

## Gennemført kontrol med egen apploader

Scriptcommit `fe95b8f890e0a3da5a9953506114f97697014807` udskiftede kun common keytestens referenceapploader med den egne version. Den faktiske apploadertest har SHA256 `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e`, og sikkerhedskopien ligger i `wbfs/kontrol-backup-vVFGAo`. Den rapporterede **Stigende** `Sekunder` viser, at den egne apploader virkede med referenceBI2, IOS 53 og nøgleindeks `0`.

## Gennemført kontrol med egen BI2

Scriptcommit `73ea96873d95a404fa60261c66436e8f1e2f8eb3` udskiftede kun apploadertestens referenceBI2 med den egne version og bevarede den egne apploader, IOS 53, nøgleindeks `0`, DOL, ticket og øvrige kontrollerede metadata. Den nonstokastiske instans rapporterede efterfølgende **Stigende sekunder** fra spiloversigten. Den egne apploader og den egne BI2 fungerer dermed sammen i discmiljøet for netop denne kombination.

Den efterfølgende skrivebeskyttede aflæsning bekræftede testfilens SHA256 som `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3` og sikkerhedskopien som `wbfs/kontrol-backup-VIUQ2B`. Mappens basis er apploadertesten med SHA256 `741c32fce31e824d91f73f0165a71e2f92af834ace2a8ca04d2dd0fe455e376e`, og testmetadata matcher den aktuelle fil. Den præcise sidste skærmlinje er ikke oplyst. Den vellykkede fil skal bevares, og de gamle testscripts skal ikke køres igen.

## Standardbygning uden kommercielle referencefiler

Scriptkontrollen viser, at ticket og TMD stammer fra den åbne original. Standardbygningen genskaber derfor den vellykkede konfiguration ved at ændre IOS 21 til IOS 53 og `common_key_index` fra `151` til `0`. Den egne DOL, apploader, BI2, FST, certifikat, DiscID og region bevares.

Den nye standardartefakt har SHA256 `aafa4046578456163ed8760bca4b59e29f19d7314a79d5a14d9df1edc1d0c1e3`. Den afviger kun fra den tidligere åbne basis ved seks byte i `ticket.bin` og `tmd.bin`. Samme slutsum fremkom i den tidligere syntetiske validering, fordi slutindholdet er det samme. Den skrivebeskyttede destinationsaflæsning har nu bekræftet, at standardartefakten er byteidentisk med den vellykkede fil.

Det skrivebeskyttede script `scripts/aflaes_egen_bi2_resultat_usb.sh` sammenligner USBfilen med standardkandidaten og viser BI2sikkerhedskopiens metadata uden at ændre noget. Vejledningen findes i [KONTROL.md](KONTROL.md), den fulde validering i [VALIDERING.md](VALIDERING.md), og kildefundene er samlet i [ANALYSE.md](ANALYSE.md).

## Bygning på GitHub Actions

Alle bygninger køres på GitHub Actions med [.github/workflows/byg.yml](.github/workflows/byg.yml). Workflowen startes ved PRændringer, push til `main` og manuel start. Der skal ikke køres en bygning på den nonstokastiske instans’ maskinel.

Workflowen bevarer de versionsstyrede kontrolsummer og udfører derefter:

```bash
./scripts/byg_konceptbevis.sh
```

Byggescriptet henter fastlåste værktøjer, kontrollerer alle hentede filer med SHA256, bygger alle fire WBFSfiler og validerer resultaterne. Konceptfilen bygges først som den åbne IOS 21basis og derefter med IOS 53 og nøgleindeks `0`. Validatoren kræver, at DOL, apploader, BI2, FST, certifikat, DiscID og region bevares, og at kun de dokumenterede metadatafelter ændres.

Bygningen køres i det officielle og digestfastlåste image `devkitpro/devkitppc:20260127` som byggemiljø. Workflowen sætter midlertidigt `VOXELIBRE_PACKAGE_ARCHIVE=1`, så de ni devkitPropakker hentes fra de verificerede adresser i `scripts/pakkearkiv.tsv` på `wii.leseratte10.de`. Alle filer kontrolleres stadig mod de oprindelige SHA256krav. Uden variablen bruger byggescriptet de officielle URLer uændret. Tredjepartsarkivet er en midlertidig løsning, som skal fjernes, når en officiel forsyningsvej igen er mulig. `zstd` installeres fra Debians officielle lager, og den anvendte DEVKITPROsti og GCCversion logges. Efter bygningen sammenligner workflowen alle fremstillede artefakter med de bevarede kontrolsummer og kræver en tom gitdiff for `artefakter`.

Resultater:

- `artefakter/konceptbevis.dol`
- `artefakter/konceptbevis [KBPP01].wbfs`
- `artefakter/kontrol [KBCP01].wbfs`
- `artefakter/original [TMPLTP].wbfs`
- `artefakter/direkte-pal [TMPLTP].wbfs`
- `artefakter/SHA256SUMS`

Artefakterne er også versionsstyrede, så færdige WBFSfiler kan hentes fra GitHub uden en lokal bygning. Den fulde kompilering og artefaktsammenligning bestod i GitHub Actionskørsel `52613895442` på commit `62495e24bbbf3aba0804ac671b5b7f33b30df5b4`. DOL og konceptWBFS blev byteidentiske med den allerede afprøvede fil, så ingen ny Wii-test er nødvendig for dette resultat. Den midlertidige tredjepartspakkekilde er stadig markeret i byggevejledningen og skal fjernes, når en officiel forsyningsvej igen er mulig.

## Succeskriterium for det fulde konceptbevis

Discstarten og tælleløkken er nu observeret. Det fulde konceptbevis skal vise:

```text
KONCEPTBEVIS.WBFS
TRIN 1: VIDEO OK
TRIN 2: WPAD OK
PAL 50 HZ - WBFS START ER OK
Den stokastiske symbolsyntetisator
```

Tælleren `Sekunder` skal stige omtrent én gang i sekundet. Programmet vælger udtrykkeligt `TVPal576IntDfScale` for PAL med 50 Hz.

## Realiseret kæde

1. `program/source/main.c` kompileres med devkitPPC og libogc.
2. `elf2dol` frembringer det selvstændige program til Wii som DOL.
3. Konceptbevisets DOL lægges som `sys/main.dol` i den åbne diskskabelon fra HackMii. Videoinitialiseringen og den første trinmarkør udføres før `WPAD_Init()`.
4. Den rettede kontrol og den FSTgenskabte originalkontrol beholder skabelonens originale `sys/main.dol`.
5. WIT ændrer ID, titel og region for de to første WBFSfiler. Den FSTgenskabte original dannes uden disse udtrykkelige ændringer, men WIT ændrer alligevel partitionsplacering og region under kompositionen.
6. `direkte-pal [TMPLTP].wbfs` dannes direkte fra HackMiis ISO med kun `--region EUROPE`; den gennemgår ikke FSTgenskabelse.
7. WIT skriver WBFSfilerne, verificerer partitionskontrolsummer og pakker filerne ud igen.
8. Standardkonceptet ændrer derefter TMDsystemversion fra IOS 21 til IOS 53 og `common_key_index` fra `151` til `0` gennem to kontrollerede WITkompositioner.
9. `scripts/valider_artefakter.py` kontrollerer DOLafsnit, startpunkter, diskmetadata, IOS, nøgleindeks, title IDer, byteidentitet efter udpakning og den direkte PALvariants referencefiler. For standardkonceptet sammenlignes også alle udpakkede filer med IOS 21basis.

Kilder og licenser for den medfølgende apploader og HackMii ISO er beskrevet i [tredjepart/KILDE.md](tredjepart/KILDE.md).
