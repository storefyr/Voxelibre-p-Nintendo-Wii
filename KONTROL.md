# Selvstændig vejledning til referencemetadata

## Formål

Den aktuelle fejlsøgning gælder egne WBFSfiler, som giver sort skærm og frysning fra USBLoader GXs spiloversigt. Et kommercielt WBFSspil starter normalt på samme Wii PAL og USBlagerpind med USBLoader GX 3.0 revision 1272.

Begge spil er allerede aflæst med **Game IOS: Use global**. Den aflæsning skal ikke gentages. I r1272 arver begge spil samme globale `Settings.cios`, og den nyere enhancedgrens TMDbaserede IOSvalg gælder ikke for denne revision.

Næste kontrol skal sammenligne apploaderheader og WBFSgeometri uden at starte et spil eller ændre indstillinger.

## Det skal bruges

- En computer med den monterede USBlagerpind.
- Stien til det kommercielle WBFSspil, som starter normalt.
- Linux med `curl`, `tar`, `sha256sum`, `mktemp`, `python3`, `rm`, `dirname` og `basename`.
- Ingen WADfiler, ingen cIOSændringer og ingen ændring af loaderens indstillinger.

## Kør metadataaflæsningen

Fra en lokal klon af projektet:

```bash
./scripts/aflaes_reference_metadata.sh "/sti/til/virkende-spil.wbfs"
```

Erstat hele stien med den faktiske sti til WBFSfilen. Filnavnet kan indeholde mellemrum og skal derfor stå i anførselstegn. Scriptet skal ikke have roden af USBdrevet som argument, men selve WBFSfilen.

Uden en lokal klon kan aflæsningen køres som én kommando:

```bash
curl -fsSL 'https://raw.githubusercontent.com/storefyr/Voxelibre-p-Nintendo-Wii/c5f50ded19cfa007f08aa3e69b6bb0c2e906f815/scripts/aflaes_reference_metadata.sh' | bash -s -- "/sti/til/virkende-spil.wbfs"
```

Commit-SHAen er fastlåst, så rawURLen ikke ændrer indhold ved senere overførsler. Erstat kun stiargumentet med den faktiske WBFSfil.

Scriptet udfører automatisk følgende:

1. Opretter en entydig midlertidig mappe under `/tmp`.
2. Henter WIT v3.05a r8638 og kontrollerer arkivets fastlåste SHA256.
3. Udtrækker kun `sys/apploader.img`, `sys/boot.bin`, `sys/bi2.bin`, `sys/fst.bin`, `ticket.bin` og `tmd.bin` fra DATApartitionen.
4. Viser en dansksproget og nummereret referenceaflæsning med apploader, ticket, TMD, IOS, WBFSgeometri, placeringer i bootmetadata og kontrolsummer. Danske feltnavne har de tekniske identifikatorer i parentes.
5. Sletter den midlertidige mappe.

Hele det kommercielle spil udtrækkes ikke. Uddata indeholder ikke spiltitel, filnavn, DiscID, titel- eller partitionsnøgler eller hele WBFSfilens kontrolsum.

## Registrér resultatet

Send hele uddatablokken, som begynder med:

```text
VOXELIBRE_REFERENCE_METADATA
```

Send ikke skærmbilleder af spiloversigten, hele filnavne eller WITs rå dump. Rå dump kan indeholde titler og nøgler.

## Tolkning

Sammenlign især følgende felter med de egne artefakter:

- Apploaderens startadresse (`entry`), kodestørrelse (`size`), trailerfeltets størrelse (`trailer`) og filstørrelse.
- Nøgleindeks (`common_key_index`), signaturfelterne og IOSversion (`IOS`).
- WBFSfilens sektorantal (`n_hd_sec`), sektorstørrelser (`hd_sektor_shift` og `wbfs_sektor_shift`) og første discplads (`disc_table_slot_0`).
- DOLoffset (`dol_offset_ord`), FSToffset (`fst_offset_ord`) og FSTstørrelse (`fst_størrelse_ord`).

De lange kontrolsummer står samlet til sidst og kan bruges til teknisk sammenligning. Forklaringen under outputtet præciserer, at et ikke nulstillet signaturfelt ikke er kryptografisk verificeret af scriptet.

Disse observationer vælger den næste enkeltvariable prøve. Der må ikke ændres common key, IOS, apploader, PALtilstand og WBFSgeometri samtidigt. Ingen ny WBFSfil skal startes, før sammenligningen er vurderet.

Den tekniske baggrund og de fastlåste kilder findes i [ANALYSE.md](ANALYSE.md).
