# Bilder på FiveManage

Originalene ligger fortsatt i `shots`. Denne mappen pakkes ikke lenger i
ressursnedlastingen. Klesmenyen og studioets bildevisning bruker HTTPS-lenkene
i `image-index.json`. Klienten får bare denne oversikten, aldri API-nøkkelen.

Nøkkelen ligger i `server/fivemanage.key`, utenfor manifestets klientfiler og
utelatt fra Git. Filen må beholdes på serveren for nye opplastinger.

Nye opptak lagres først lokalt. Deretter lastes de opp i en serverkø.
Ved oppstart sjekkes også lokale filer mot `server/image-upload-state.json`.
Uendrede filer som allerede er lastet opp, hoppes over. Feilopplastinger beholdes
lokalt og forsøkes igjen. Dermed krever ikke en opplastingsfeil et nytt opptak.

Menyen henter oppdatert bildeoversikt ved åpning. Etter et nytt opptak kan det
gå litt tid før bildet er tilgjengelig. Åpne menyen på nytt etter opplastingen.

For en manuell engangsmigrering når ressursen er stoppet:
`node server/fivemanage.cjs` fra ressursmappen. Kommandoen fortsetter fra lagret
kontrollpunkt og endrer ikke originalbildene. Ikke kjør migreringen samtidig
med serverens opplastingskø.

Restart `uz_AutoShot` og `illenium-appearance` etter installasjon. Ingen nye
porter, domener eller ekstra maskiner er nødvendige.
