# React-grensesnitt for illenium-appearance

Engelsk er standard. React-kilden ligger i `web/src`, og den ferdigbygde NUI-en ligger i `web/react-dist`. Ressursens `fxmanifest.lua` peker på den nye UI-en. Den opprinnelige standard-UI-en i `web/dist` er beholdt.

## Ta i bruk

Bygget er allerede laget. Når serveren kan laste inn endringene, kjør disse kommandoene i serverkonsollen:

```text
add_ace group.admin command.shotmaker allow
add_ace group.admin command.wardrobe allow
restart uz_AutoShot
restart illenium-appearance
```

Rettighetene er også lagt inn i `server.cfg` for neste serverstart. Utvikleren må tilhøre `group.admin`, eller få `command.shotmaker` og `command.wardrobe` på sin eksisterende ACE-gruppe.

Åpne appearance som før. UI-en respekterer hvilke deler butikken eller karakterskaperen tillater. Q/E hopper over utilgjengelige faner. Tastehintene Q/E er ikke knapper og kan ikke klikkes. Hovedfanene kan også velges direkte. Piltastene flytter fokus, Enter velger, Escape går tilbake og Tab åpner bekreftelse. Ny karakter med `enableExit = false` kan ikke forkastes.

Venstre musedrag roterer figuren, høyre musedrag flytter kameraet vertikalt, rullehjulet zoomer og dobbeltklikk fokuserer.

Klesbutikken og `/pedmenu` åpner React-editoren direkte med `Config.ReactDirectEntry = true`. Sett dette til `false` dersom den gamle mellomliggende menyen for blant annet import og sletting av antrekk skal vises først. Eksisterende garderober og antrekkshendelser er beholdt. `/pedmenu` følger serverens eksisterende kommandorettigheter, også når en administrator åpner menyen for en annen spiller.

Ved bekreftelse kan spilleren oppgi et valgfritt antrekksnavn. Betalingen bruker fortsatt butikkens faste pris. Serveren bekrefter kjøpet etter en samlet databaseoppdatering av utseendet og eventuelt antrekket. Manglende penger, navnekollisjon eller lagringsfeil lar editoren stå åpen. Ved databasefeil forsøkes tilbakebetaling automatisk; hvis den feiler, logges `REFUND REQUIRED` med spiller-ID og beløp i serverkonsollen.

## Bilder av klær og tatoveringer

Det lå **ingen genererte bilder** i `uz_AutoShot/shots` ved implementering. UI-en viser derfor `PHOTO PENDING` til de faktiske bildene er tatt. Den bruker ikke tilfeldige produktbilder eller feil farge som erstatning.

1. Koble til FiveM med alle klesressursene lastet inn og åpne `/appearancephotos`.
2. Start med «Clothing, accessories, hair & overlays». Velg noen plagg og kontroller kameravinkelen og resultatet før et stort opptak.
3. «Capture the full clothing library» tar alle drawable- og teksturvarianter for både mann og kvinne. Dette kan ta mange timer på en server med mye klær.
4. «Capture tattoos» fotograferer valgt kroppsdel for begge kjønn. Fire vinkler sammenlignes med en ren kroppsdel; vinkelen med mest synlig tatovering lagres. Kroppsdelen beholdes i bildet.
5. Kontroller klærne med `/wardrobe`. Ta dårlige bilder på nytt der. Tatoveringsbilder kan kontrolleres i appearance-menyen eller i `shots`-mappen.
6. Når opptaket er ferdig, last `uz_AutoShot` på nytt for å oppdatere ressursens filoversikt, og åpne appearance-menyen på nytt.

`/appearancephotospause` setter opptaket på pause / fortsetter. `/appearancephotosstop` stopper det etter pågående bilde. Kommandoene kan også kjøres i F8-konsollen uten `/` hvis spillkontrollene er låst under opptaket.

Bildene lagres automatisk med samme navn som UI-en forventer:

```text
uz_AutoShot/shots/male/11/5.png                         # overdel 5, tekstur 0
uz_AutoShot/shots/male/11/5_3.png                       # overdel 5, tekstur 3
uz_AutoShot/shots/female/prop_0/12.png                  # hodeplagg 12
uz_AutoShot/shots/male/overlay_1/3.png                  # skjegg 3
uz_AutoShot/shots/female/tattoo_ZONE_TORSO/TAT_AR_000.png
```

Fotoverktøyet venter på bekreftet lagring fra serveren for hvert bilde. Feil stopper opptaket med en melding i konsollen. Utseende, posisjon, kamera og tidligere routing bucket gjenopprettes ved normal avslutning og håndterte feil.

### Viktig kvalitetsgrense

Klær, tilbehør og hår bruker to identiske kamerabilder med forskjellig hudtone for å fjerne synlig hud. Ansiktsoverlays sammenlignes med et bilde uten det aktuelle laget for å fjerne ansiktet rundt detaljen. Bare tatoveringer beholder kroppsdelen. Dette er implementert, men **ikke validert med denne serverens modeller i FiveM**. Hud som er malt direkte inn i en modifisert klestekstur, sterke skygger og gjennomsiktige materialer kan kreve justering eller et manuelt etterbehandlet bilde.

Innstillingene ligger i `uz_AutoShot/Customize.lua`: `SkinMatte`, kameravinkler, lys og bakgrunnsfarge. Magentafargede klær kan kreve grønn bakgrunn. Ikke regn et helt bildebibliotek som godkjent før representative klær, ringer, briller, sko, hår og tatoveringer er kontrollert i spillet. Det gis ingen garanti for helt kroppsløse bilder av alle modifiserte modeller uten denne kontrollen.

## Språk

Både engelsk og norsk bokmål følger med. Endre bare følgende convar, last appearance på nytt og åpne menyen igjen:

```cfg
setr illenium-appearance:uiLocale "nb"
```

Bruk `en` for engelsk. Tekstene ligger samlet i `web/src/locales/en.js` og `nb.js`. Ved redigering av tekstene må UI-en bygges på nytt.

## Plaggnavn og varianter

Vanilla illenium gir drawable- og tekstur-ID-er, men ikke referansevideoenes egendefinerte plaggnavn, sokkekombinasjoner, slipsgrupper eller regler for hvilke overdeler som passer sammen. Alle tilgjengelige komponent- og prop-slots vises. Overdeler har egne faner for teksturer, undertrøyer og halstilbehør.

Navn og eksplisitte varianter kan registreres i `web/public/catalog.json`. Nøkkelen er `kjønn/type/slot/drawable`, eventuelt med `/texture` til slutt. `variants` viser en egen variantgruppe i tilpasningspanelet. Eksempel på formatet — erstatt ID-ene med de riktige for serverens klespakke:

```json
{
  "male/component/11/5": { "label": "Leather jacket", "variants": [5, 6] },
  "male/component/11/5/3": { "label": "Brown leather jacket" }
}
```

Generiske `ITEM`/`TEXTURE`-etiketter brukes når navn ikke er registrert. Spesialkombinasjonene fra videoene kan ikke identifiseres automatisk ut fra et bilde; disse krever en faktisk kobling til serverens klær.

## Priser og referanselikhet

UI-en følger referansenes seks faner, kantete gjennomsiktige bokser, trekolonners bildegalleri, hvite aktive felt og turkise/grønne aksenter. Kamerabakgrunnen er den faktiske spillverdenen.

Prisen som vises er illeniums eksisterende butikkpris. Videoenes separate priser per plagg og `+ TAX` er ikke innført som en ny betalingsmodell. Tatoveringer følger `Config.ChargePerTattoo` og betales ved påføring, som tidligere; UI-en opplyser om dette før kjøpet. Avbryt refunderer ikke allerede kjøpte tatoveringer.

Dette er derfor ikke en verifisert 100 % kopi av videoenes komplette ressurs eller kleskatalog. Fonten er Barlow Condensed med OFL-lisens; den originale referansefonten fulgte ikke med. Den endelige visuelle kontrollen og fotograferingen i FiveM gjenstår.

## Utvikling og verifikasjon

Fra `web`:

```text
npm ci
npm run dev -- --port 5177
npm run build
npm test
npx playwright test
```

Nettleserforhåndsvisningen åpnes på `http://127.0.0.1:5177/?preview`. Den har demonstrasjonsdata og en nøytral bakgrunn; den styrer ikke en FiveM-figur. Uten `?preview` er UI-en skjult til FiveM sender åpne-meldingen.

React-bygget, automatiserte nettlesertester, katalogtester, norsk språkdekning, Lua-syntaks og isolerte tester av bildebehandlingen er kontrollert lokalt. Spillmotorens rendering, ekte betaling / lagring og hele fotograferingsrunden kan bare verifiseres med en tilkoblet FiveM-klient.

## Rettelser etter ingame-rapporten

Kameraet eies nå av én menyøkt og oppdateres direkte uten forsinkede kameraoverganger. Det plasseres før aktivering, sikter mot den aktive karakteren og beholder retningen når karakteren roteres. Detaljfokus følger karakteren under redigering og ryddes ved lukking. Avbryt erstatter ikke spillermodellen dersom den er uendret. Modellbytte bevarer posisjon, retning og synlighet og bruker den nye spillerfiguren direkte, uten å vente på en foreldet ped-cache.

Midlertidig deaktiverte knapper beholder normal synlighet. Manglende produktbilder skal ikke fjerne klesvalg. Åpne `APPAREL → CLOTHING → TOPS` for overdeler. Et manglende komponentfelt i utseendedataene skjuler heller ikke hele kategorien når spillet har tilgjengelige varianter.

Rettelsene er kontrollert med Lua-tester og nettlesertester, men må fortsatt bekreftes i FiveM. Last inn med `restart illenium-appearance` i serverkonsollen.
