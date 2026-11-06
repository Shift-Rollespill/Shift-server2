# shift_airdrop

Burner-telefon -> fly -> fallskjermkasse med SMG/maskinpistol. Kun i DEV (port 30121). Ikke i prod.

## Slik fungerer det

1. `broken_phone` finnes ved skrap-soek i `shift_chop` (2 %).
2. På våpenbenken (Våpencrafting) lages `burner_phone`: 1 broken_phone + 15 weaponpart2 + 10 cable + 10 plastic + 5 copper.
3. Bruk burneren i inventaret: 6 sekunders ringing. Krever minst 3 politi (leo) paa vakt.
4. Alle faar vite om dropen. Den som ringte faar en roed sirkel (150 m) paa kartet i 15 min. Politiet faar et dempet varsel «Mistenkelig fly i omradet».
5. Etter ca. 100 sek er kassen paa bakken med flare. Hvem som helst kan bryte den opp (50 sek progress). Da faar politiet full varsling.
6. Kassen inneholder SMG eller maskinpistol, 60 x ammo-9 og 25 % sjanse for combat_pistol_blueprint. Alle som staar der kan se i den. Den forsvinner etter 25 min.
7. Burneren har 3 bruk. Cooldown: 90 min globalt, 12 t per spiller.

Startpistol: `WEAPON_SNSPISTOL` paa samme benk (50 weaponpart1 + 30 weaponpart2 + 30 iron, ingen blueprint).

## Kommandoer (admin, `group.admin`)

| Kommando | Hva |
| --- | --- |
| `/airdrop` | Tving frem et drop i en tilfeldig sone (hopper over politi/cooldown) |
| `/airdrop <1-8>` | Tving frem et drop i valgt sone |
| `/airdroptp <1-8>` | Teleporter til en sone (sjekk at stedet er aapent) |

## Nyttige kommandoer for testing

| Kommando | Hva |
| --- | --- |
| `/giveitem <id> broken_phone 1` | Gi ødelagt telefon |
| `/giveitem <id> burner_phone 1` | Gi ferdig burner direkte |
| `/giveitem <id> weaponpart1 100` og `weaponpart2 100`, `iron 100` | Deler til crafting |
| `restart shift_airdrop` | Last ressursen paa nytt (txAdmin/F8-konsoll dev) |
| `restart ox_inventory` | Maa gjøres etter endring i items.lua / crafting.lua |
| `lua tests/server_test.lua` | Kjør serverlogikk-testen (76 sjekker, ren Lua med falske exports) |

Hurtigtest uten 3 politi: sett `Config.minPolice = 0` i `config.lua` og `restart shift_airdrop`. Sett den tilbake til 3 etterpaa.

## Test med flere

1. Spiller A bestiller (eller admin `/airdrop 1`). Spiller B staar i naerheten og skal se flyet fra samme retning som A.
2. A og B staar ved kassen. A starter oppbryting; B skal ikke kunne se i kassen før den er aapnet. Etter at A er ferdig skal begge kunne se i den.
3. B kommer tilbake etter at kassen er aapnet: kassen skal stå der og vise «Se i kassen».
4. En spiller som logger inn mens et drop ligger paa bakken skal se kassen innen 250 m.

## Konfig (`config.lua`)

`interactRange` (hvor nær kassen man må stå, serveren sjekker), `revealDistance` (hvor nær man må være for å få vite om en landet drop), `minPolice`, `globalCooldown`, `playerCooldown`, `burnerUses`, `callerRadius`, `landAfter`, `crateLifetime`, `openTime`, `viewDistance`, `planeHeight`, `zones` (8 soner, koordinater ikke testet), `loot`.

## Ytelse

- Ingen tråder kjører mens det ikke finnes drops (klient sover 10 sek).
- Mens et drop ligger paa bakken: ett lett loop-kall hvert 2. sek per klient.
- Fly og fallskjerm er lokale (ikke nettverks-entiteter) og lages kun for spillere innen 1500 m av sonen. Kassen lages kun innen 250 m og fjernes utenfor 320 m.
- Fall-loopen (Wait(0)) kjører kun ca. 45 sek, kun for de som ser den.
- Serveren har en lett loop (hver 8. sek, kun mens drops finnes) som gir koordinatene til spillere som kommer innen revealDistance. Koordinatene sendes ikke til alle. Ingen database-tabeller.

## Kjente begrensninger / ikke testet in-game

Sonekoordinatene, flyets bane, fallskjerm-feste og flare-effekten er ikke sett i spillet.
