# Oversikt

Denne ressursen lar spillere selge narkotika til NPC-er i konfigurerte salgssoner eller overalt. Alle priser vises i norske kroner.

# Eldre forhåndsvisning

[![Se video](https://user-images.githubusercontent.com/72443203/169163591-d4956c2d-436d-4a42-8c75-71398fc2c273.png)](https://www.youtube.com/watch?v=0EmvAfaEDzE)

# Funksjoner

- Konfigurerbare salgssoner, varer og priser i norske kroner
- Gatesalg til NPC-er gjennom target-systemet
- Støtte for så mange varer og soner som ønskelig
- Egne varer og priser for hver sone
- Flere varer kan selges i samme sone
- Tilfeldig antall varer per handel
- Mulighet for gatesalg uten faste soner
- Prisforhandling og synlig overlevering av penger og varer

# Avhengigheter

- ox_lib
- ox_inventory, qb-inventory, lj-inventory eller ps-inventory

# Utviklereksporter

Disse brukes bare ved egendefinerte integrasjoner.

```lua
-- Tillat eller sperr target på NPC-er, også inne i en salgssone.
exports["cad-drugsales"]:ToggleTarget(bool)

-- Opprett target manuelt.
exports["cad-drugsales"]:CreateTarget()

-- Fjern target manuelt.
exports["cad-drugsales"]:RemoveTarget()
```

# Installasjon

- Legg ressursen i serverens resources-mappe.
- Start den fra `server.cfg`.
- Tilpass `config.lua` etter behov.

# Brukerstøtte

- Opprett en sak i kodelageret dersom du trenger hjelp.
- Discord: https://discord.gg/qxGPARNwNP
