# Fotostudio: beskyttelse og kroppsskjuling

## Aktivering

Ta en full serverrestart for å laste endringene i uz_AutoShot, Qbox og wasabi_ambulance. Ikke restart qbx_core alene med spillere pålogget.

Studioet beskytter spilleren mot vanlig skade og holder helsen oppe mens det er aktivt, også under pause. Sult og tørste reduseres ikke av Qbox mens studiosesjonen er aktiv. Qbox sin sultskade og Wasabi sin skade-/blødningseffekt settes på pause. Eksisterende skader og statusverdier slettes ikke. Ingen aktiv stress-effektkode ble funnet i serverens HUD; stressverdien endres ikke av studioet. Andre ressurser som direkte dreper spilleren eller påfører egne effekter må respektere `LocalPlayer.state.uzPhotoStudio` på klienten eller `Player(source).state.uzPhotoStudio` på serveren.

Original helse, maksimal helse, rustning, skadeflagg, ragdoll og udødelighet gjenopprettes ved avslutning. Studioet avviser inngang mens spilleren er død eller i Qbox sin laststand. Sessionflagget ryddes på serveren når ressursen stopper.

## Klær og hår

`Customize.GhostCapture = true` er standard. Klær/props fotograferes på en ny modell uten ansiktsblanding. Alle kroppskomponenter fjernes før det aktuelle plagget settes på. Tatoveringer og overlay-opptak beholder støttekroppen.

FiveM-innstillingen `allowEmptyHeadDrawable` leses bare. Scriptet forsøker ikke å endre denne beskyttede klientinnstillingen. Er den deaktivert, åpnes studioet med tidligere bildeisolering og full skadebeskyttelse. Tomme kroppskomponenter brukes bare når innstillingen allerede er aktivert. Dersom klienten avviser tom hodekomponent, avbrytes opptaket og spilleren gjenopprettes. Native-returverdien bekrefter ikke alene at alle spillklienter faktisk gjengir hodet usynlig; dette må kontrolleres ingame.

Hud som inngår i selve plaggets mesh, særlig noen arm-/hanskevarianter, fjernes ikke ved å skjule separate kroppskomponenter. Dette er en gjenstående begrensning og kan kreve egne plaggmodeller eller materialmasker. Den nye modusen lover derfor ikke perfekt isolering av alle egendefinerte plagg.

Hudmatte og hår-subtraksjon er slått av i ghost-modusen slik at de ikke feilaktig kutter i plagget. Sett `Customize.GhostCapture = false` for å bruke den tidligere bildeisoleringen igjen.

Kilder: [FiveM-klientkommandoer](https://docs.fivem.net/docs/client-manual/console-commands/#allowemptyheaddrawable), [rapport om ansiktsblanding og tom hodekomponent](https://github.com/citizenfx/fivem/issues/3648).

### Image isolation update
Empty-head mode is disabled regardless of the client convar. The supporting head stays intact; hair uses a bald reference and clothing uses skin-tone masking. Final PNGs erase RGB beneath fully transparent pixels. Freemode hair drawable 0 produces an empty transparent image instead of eye-animation remnants. Tattoos retain their body region. Existing images need recapturing. This is output compositing, not per-material camera invisibility; intersecting geometry and animated facial remnants still require in-game validation.
