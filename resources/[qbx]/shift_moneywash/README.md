# shift_moneywash

Money wash-system for QBX/Qbox med ox_target, ox_inventory, lb-phone og ps-dispatch.

## Hva v1 gjør

- Bruker `black_money` som markerte/svarte penger.
- Fjerner dirty money server-side når vask starter.
- Lagrer heat, reputation og aktive vasker i database.
- Tåler restart: pending/ready washes ligger i SQL.
- Sender alle meldinger og statusoppdateringer via lb-phone.
- Bruker ekte norske 8-sifrede kontakt-numre som kan traces og brennes.
- Når en kontakt blir brent, roterer systemet til en ny plug uten å stoppe resten av flyten.
- Sender ps-dispatch-varsel basert på risiko/heat/config.
- Spawner skjulte washer-NPC-er og stash-props.
- Stash kan tas av andre spillere først.
- Har server-side exports for andre ran-script.

## Installasjon

1. Sørg for at disse starter før `shift_moneywash`:

```cfg
ensure qbx_core
ensure oxmysql
ensure ox_lib
ensure ox_inventory
ensure ox_target
ensure lb-phone
ensure ps-dispatch
ensure shift_moneywash
```

2. SQL-tabeller opprettes automatisk hvis `Config.Database.autoCreateTables = true`.

Du kan også importere manuelt:

```sql
resources/[qbx]/shift_moneywash/sql/install.sql
```

3. `black_money` finnes allerede i `ox_inventory/data/items.lua` som `Markerte sedler`.

## Test

Kommandoene er låst bak `Config.AdminAce` eller `Config.DebugAllowEveryone`.

```txt
/givedirty 50000
/moneywashcontact
```

Alternativt finn en starter-NPC og bruk ox_target: `Spør etter kontakt`.

## Exports

Bruk disse i ran-script etterpå:

```lua
exports['shift_moneywash']:GiveDirtyMoney(source, amount, 'storerobbery')
exports['shift_moneywash']:RemoveDirtyMoney(source, amount)
local count = exports['shift_moneywash']:GetDirtyMoney(source)
local traced = exports['shift_moneywash']:TraceContactNumber('41234567', true)
```

## Config.Mode: NPC-system eller faste maskiner

Ressursen kan kjøres i to modus, styrt av `Config.Mode` i `shared/config.lua`:

- `Config.Mode = 'npc'` (standard) — Fullt system: kontakt-NPCer, telefon-dialog, markerte sedler
  leveres til en plug, dead drops, og en bærbar vaskemaskin (item `portable_washer`) spilleren
  selv plasserer ut. Styres av `Config.PortableWasher`.
- `Config.Mode = 'machine'` — Enkel modus: ingen NPC, telefon eller kontaktsystem. I stedet
  spawnes faste, ikke-flyttbare vaskemaskiner (prop) automatisk på lokasjonene i
  `Config.FixedWashers.locations`. Spilleren går bort og bruker `ox_target` direkte
  ("Vask penger" → "Sjekk timer" → "Hent pengene"). Ingen item eller pickup er involvert.

De to modusene er gjensidig utelukkende — bytt `Config.Mode` og restart ressursen.

## Viktige config-punkter

- `Config.Mode`: `npc` eller `machine` (se over)
- `Config.CleanReward.type`: `item`, `cash` eller `bank`
- `Config.Washers`: tax, wait, maxAmount, risk, policeChance, scamChance (kun `npc`-modus)
- `Config.Heat`: heat decay og multipliers (kun `npc`-modus)
- `Config.Reputation`: rep gain/loss (kun `npc`-modus)
- `Config.StashLocations`: hvor stash kan spawne (kun `npc`-modus)
- `Config.WasherLocations`: hvor washer-NPC-er kan spawne (kun `npc`-modus)
- `Config.PortableWasher`: bærbar vaskemaskin-item (kun `npc`-modus)
- `Config.FixedWashers`: faste vaskemaskiner og lokasjoner (kun `machine`-modus)
- `Config.Phone.messages`: alle meldinger en kontakt kan sende (kun `npc`-modus)
- `Config.Phone.systemNumber`: avsendernummer brukt av systemet når det må sende en intern melding

## Legge til lokasjoner

Washer-lokasjon:

```lua
Config.WasherLocations[#Config.WasherLocations + 1] = vec4(x, y, z, heading)
```

Stash-lokasjon:

```lua
Config.StashLocations[#Config.StashLocations + 1] = vec4(x, y, z, heading)
```

Starter-NPC:

```lua
Config.StarterNPCs[#Config.StarterNPCs + 1] = {
    coords = vec4(x, y, z, heading),
    model = `g_m_m_chicold_01`,
    scenario = 'WORLD_HUMAN_SMOKING',
}
```

Fast vaskemaskin (kun `Config.Mode = 'machine'`):

```lua
Config.FixedWashers.locations[#Config.FixedWashers.locations + 1] = vec4(x, y, z, heading)
```
