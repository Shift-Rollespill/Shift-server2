# Magasiner og ammunisjonsbokser

## Bruk

1. Kjøp ammunisjonsbokser og tomme magasiner i Politiets Utstyrslager. Varene har samme tilgangskrav som den tidligere 9 mm-ammunisjonen: polititilgang og grad 1.
2. Bruk en boks. Etter 2 sekunder erstattes den av 35 løse patroner. Ved avbrytelse beholdes boksen.
3. Dra løse patroner over et passende magasin i spillerens eget inventar. Blå fremdriftssirkler vises over begge gjenstandene. Antall patroner vises som for eksempel `3/12`.
4. Fylling tar 0,45 sekunder per patron som mangler. Serveren overfører én patron per intervall. Klikk på sirkelen eller lukk inventaret for å avbryte; allerede innlagte patroner beholdes. Fremdriftslinjen kan også avbrytes med den vanlige avbryt-tasten når spillet har tastaturfokus.
5. Hold våpenet og trykk **R**. Det passende magasinet med flest patroner velges. Omladingen bruker GTA sin egen omladings-animasjon (som standard ox_inventory), med minst 1 sekund per bytte. Det gamle magasinet kommer tilbake med gjenværende patroner. Et bestemt magasin kan velges ved å bruke det i inventaret.

Bokser koster foreløpig 700 kr. Pistolmagasiner, SMG-magasiner og hurtigladeren koster 150 kr; riflemagasiner koster 300 kr. Nye bokser og magasiner selges kun i politiets eksisterende utstyrslager.

## Våpen og eksisterende gjenstander

Det er konfigurert 21 våpentilpassede magasiner/hurtigladere i `data/magazines.lua`. Hver våpenmodell har en egen magasintype. Kalibertilknytningen følger den eksisterende `ammoname`-verdien i `data/weapons.lua`.

Revolveren bruker en hurtiglader med 6 patroner. Hagler med fast magasin bruker fortsatt løse patroner, med GTA sin vanlige omladings-animasjon. Eksisterende utvidede våpenkomponenter øker ikke kapasiteten til de nye, separate standardmagasinene.

Eksisterende løse patroner beholdes. Patroner som allerede ligger i et våpen uten magasinmetadata, returneres i et magasin ved første magasinbytte. «Ta ut magasin» i høyreklikk-menyen på våpenet tar ut det innsatte magasinet med patronene som er igjen i det (også et tomt magasin). Krever én ledig plass. Hvis et gammelt våpen inneholder mer enn standardmagasinets kapasitet, kommer overskuddet ut som løse patroner. Patronene slettes ikke.

Magasinets innhold lagres i gjenstandens metadata. Et innsatt magasin lagres på våpenet, mens `weapon.metadata.ammo` er eneste teller for patronene i våpenet. Løse patroner, magasiner og våpenvekten oppdateres samlet. Ingen databaseendring kreves.

## Animasjon

Fylling bruker GTA-animasjonen `amb@prop_human_parking_meter@male@idle_a` / `idle_a`, med magasinmodellen `w_pi_pistol_mag1` i venstre hånd. Dette er en tilnærming med en eksisterende håndbevegelse. Modellens plassering og animasjonen må kontrolleres på en spiller i FiveM; dette kan ikke verifiseres i nettlesertesten.

## Aktivering og kontroll

Webgrensesnittet er ferdig bygget i `web/build`. Lua-modulene lastes automatisk av ox_inventory. Endringene tas i bruk når serveren starter på nytt; det er ikke utført omstart av den kjørende serveren under dette arbeidet.

Etter omstart: prøv Combat Pistol og MP5 fra politilageret, åpne en boks, fyll delvis og avbryt, fyll ferdig, skyt noen patroner og bytt magasin. Kontroller også at antallet bevares etter at våpenet legges bort og spilleren kobler til igjen. Se særlig på håndanimasjonen og magasinmodellen.

Automatiserte kontroller, kjørt fra ox_inventory-mappen:

```text
lua tests/magazines.lua
lua tests/magazines-client.lua
```

Produksjonsvisningen testes med `tests/magazines-ui.cjs` og Playwright. Testen bruker simulerte FiveM-meldinger og kontrollerer dra-og-slipp, patronantall, to blå sirkler og avbrytelse. `PLAYWRIGHT_MODULE` og `CHROME_PATH` kan angi lokal Playwright-installasjon og nettleser. `MAGAZINE_SCREENSHOT` angir valgfri bildefil for forhåndsvisning.

Webgrensesnittet bygges med `npm run build` fra `web`-mappen. Kapasitet og tider ligger i `data/magazines.lua`; priser og tilgang ligger nederst i `data/shops.lua`.
