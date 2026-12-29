# Kilder og licenser

## Apploader

Diskskabelonen indeholder en åben apploader oprindeligt fremstillet af bushing og marcan med grundlag i GameCube Linux Team.

- Kildearkiv: [wii-apploader.tar.gz](wii-apploader.tar.gz)
- Arkivet er uændret og indeholder både kildekode og de oprindelige byggefiler.
- SHA256: `6f3ee1e6fb25f709511f78615ac79794fd02a9ab8a6f6abdb32258aa3a3335a7`
- Kildehenvisning: [HackMii, Open-Source Apploader, ISO template](https://hackmii.com/2008/08/open-source-apploader-iso-template/)
- Licens: GNU GPL version 2 ifølge licensheaderen i `apploader.c`; `dol.h` og `gcm.h` tillader version 2 eller senere.
- Licenstekst: [GPL-2.0.txt](GPL-2.0.txt)

Den tilsvarende kildekode medfølger derfor sammen med det versionsstyrede WBFSartefakt.

## Diskskabelon

Byggescriptet henter `composing-template.zip` fra WITs dokumenterede skabelon til sammensætning af Wii disc images.

- Skabelon: [WIT, Composing Wii ISO Images](https://wit.wiimm.de/info/composing.html)
- Hentning: [composing-template.zip](https://wit.wiimm.de/download/composing-template.zip)
- SHA256: `625c83e694202048076a9f70c44bd12b95f827969ebd008b3e3c5c4763183745`
- Ophavsnote i arkivet: bushing og HackMiiskabelonen ovenfor.
- HackMii beskriver skabelonen som et grundlag til egne projekter med den åbne apploader.

## Byggeværktøjer

- devkitPPC, libogc, newlib og tilhørende værktøjer hentes fra det officielle devkitPro pakkearkiv i de versioner og med de SHA256værdier, som er angivet i `scripts/byg_konceptbevis.sh`.
- WIT version 3.05a r8638 hentes fra [wit.wiimm.de](https://wit.wiimm.de/download.html) og er licenseret under GNU GPL version 2.
- Værktøjerne versionsstyres ikke i dette depot. Kun den åbne apploaders kildearkiv og licenstekst medfølger under `tredjepart/`.

## HackMii ISO-skabelon

Den direkte PALkontrol henter HackMiis oprindelige skabelon fra:

- [iso_template.iso.bz2](https://static.hackmii.com/iso_template.iso.bz2)
- Komprimeret SHA256: `343fdf001de68807da1b925c952b9209a638ffec5494c87e34125c215a6a3afa`
- Udpakket ISO SHA256: `afdbbaad54dcfc86bc08bcda496932422ad5a15371e032577757fb5442473ff2`
- Kildehenvisning: [HackMii, Open-Source Apploader, ISO template](https://hackmii.com/2008/08/open-source-apploader-iso-template/)

HackMii beskriver skabelonen som et lovligt redistribuerbart grundlag for egne projekter. Byggescriptet kontrollerer både den komprimerede fil og den udpakkede ISO før konvertering. PALvarianten dannes direkte fra ISOfilen med kun regionspatch til `EUROPE`.

Depotets eget programmel er dækket af rodlicensen i [LICENSE](../LICENSE). Tredjepartskomponenter beholder deres egne licenser.
