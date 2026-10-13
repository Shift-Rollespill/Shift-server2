# Kjøretøybilder

Her ligger miniatyrbildene garasjemenyen viser.

## Hvorfor de ligger her

Bundelen leter etter bilder i tre steg, i denne rekkefølgen:

1. `cfx-nui-shift_garages/vehicle_images/<modell>.png` — denne mappa
2. `cfx-nui-jg-dealerships/vehicle_images/<modell>.png` — **den ressursen er ikke installert hos oss**
3. `https://docs.fivem.net/vehicles/<modell>.webp` — hentes fra internett

Så lenge mappa var tom, falt hvert eneste bilde ned til steg 3 og ble lastet
ned fra nettet hver gang en spiller åpnet garasjen — etter to bomtreff først.
Det var derfor bildene «poppet inn» i stedet for å være der med én gang.

Nå treffer steg 1, og bildene leses lokalt fra ressursen.

## Om filformatet

Filene er **WebP**, men lagret med `.png`-navn. Det er med vilje: bundelen slår
opp `<modell>.png`, mens docs.fivem.net bare serverer `.webp`. Chromium — som
NUI kjører på — gjenkjenner bildeformatet på innholdet og ikke på filendelsen,
så de rendrer helt normalt. Dette er verifisert i nettleseren før bildene ble
lastet ned.

Det betyr at du ikke skal stole på endelsen hvis du åpner dem i et bildeverktøy.

## Legge til egne bilder

Legg fila som `<spawnnavn>.png` i denne mappa, så overstyrer den alt annet.
Ekte PNG virker like godt som WebP. Ideelt sett et lite filformat i 16:9.

Modeller som ikke finnes hos docs.fivem.net — typisk addon-biler fra
`resources/[biler]` — har ingen bilde noe sted, og viser en tom flate. For
dem må bildet lages og legges inn her manuelt.

JG sin egen dokumentasjon: https://docs.jgscripts.com/advanced-garages/vehicle-images
