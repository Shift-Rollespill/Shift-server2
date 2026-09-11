# Automatisk fotografering

Start `/appearancephotos` og velg **Automatisk opptak / fortsett**.
Velg hele biblioteket eller fordel arbeidsgruppene mellom tilkoblede spillere.
Hver spiller bruker sitt private studio. Serveren reserverer bilder under opptak,
slik at automatiske jobber ikke fotograferer samme fil samtidig.

`/appearancephotospause` pauser eller fortsetter. `/appearancephotosstop` stopper.
Ved feil eller frakobling: start samme gruppe igjen. Lagrede PNG-filer hoppes over.
En fil blir først en ferdig kontrollpost når bildebehandlingen og lagringen er fullført.
Hvis en annen spiller avbryter et reservert bilde, kan en ny kjøring ta det som mangler.

Eksisterende bilder regnes som ferdige, også eldre bilder med feil kamera eller farger.
Bruk de vanlige opptakene eller «Review / retake clothing images» for å erstatte dem.
Nye plagg med nye ID-er tas ved neste automatiske kjøring. Endret innhold med samme
ID må tas på nytt manuelt. Teksturer inngår fortsatt i klesopptakene.

Originale tatoveringer uten teksturkobling kan fortsatt ikke eksporteres; manglene
rapporteres separat. Ingen kroppsbilder eller vannmerkede erstatninger brukes.

Overføringen bruker bekreftede, latente pakker på 64 KiB, opptil åtte samtidige
opplastinger og som standard 512 KB/s per fotograf. Grensen kan justeres med
`Customize.UploadBytesPerSecond`. Lastetidene for modeller og teksturer er beholdt.
En spillklient må være tilkoblet under hele jobben.
