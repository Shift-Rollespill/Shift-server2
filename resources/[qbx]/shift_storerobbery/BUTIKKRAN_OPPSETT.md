# Butikkran (shift_storerobbery)

## Slik fungerer ranet
1. Dirk opp en kasse (ubegrenset antall forsøk). Når første kasse er dirket opp, går portene ned. Kassa åpner seg og sedlene spruter ut.
2. Tøm kassa (30 s). Den andre kassa i butikken kan også ranes.
3. Knekk safekoden i Tresor Service på butikk-PC-en (FruitOS). Du får en kodelapp.
4. Åpne safen med koden.
5. Portene blir stående nede, og en portnøkkel dukker opp i butikken. Finn nøkkelen for å komme ut. Politiet kan skru opp porten med skrutrekker.
6. Feiler du hackingen tre ganger, blir PC-en sperret. Portene blir også da stående nede, og nøkkelen dukker opp.

Butikken kan ranes igjen 30 min etter at porten er åpnet. Raneren må vente 3 timer mellom hvert ran.

## Avhengigheter
- `ox_lib`, `ox_target`, `ox_inventory`, `oxmysql`, `qbx_core`
- `shift_fruitos` (butikk-PC-en med Tresor Service)
- `shift_shutters` og `samy_shutters_pack` (portene)
- Gjenstandene `store_safe_note` og `store_shutter_key` i `ox_inventory/data/items.lua`

## Admin-kommandoer
- `/ranreset`: nullstiller din egen ventetid og butikken du står i. Brukes til testing.
- `/butikkpc eksport`: lagrer alle butikk-PC-ene i `data/butikkpcs.json`.
- `/butikkpc import`: legger PC-ene fra `data/butikkpcs.json` inn i databasen. Kjør `restart shift_fruitos` etterpå.
- `/butikkpc <butikknr>`: kopierer PC-en i én butikk til alle like butikker.

## Data
- `data/default.lua`: kasser, PC-er og safer per butikk. 15/16 er Kiiya Route 68.
- `data/keyspots.json`: stedene der portnøkkelen kan dukke opp.
- `data/butikkpcs.json`: butikk-PC-ene. Lages med `/butikkpc eksport`.
