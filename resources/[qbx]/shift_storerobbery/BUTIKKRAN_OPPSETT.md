# Butikkran

1. Dirk og tøm kassen.
2. Hack PC-en i samme butikk. Vellykket hacking gir én fysisk kodelapp i ox_inventory.
3. Åpne lappen i inventaret for å se den firesifrede safekoden.
4. Bruk koden på safen i samme butikk og tøm den.

Kassen gir ikke lenger kodelapper. Ved fullt inventar kan du frigjøre plass og prøve PC-en igjen. Samme ran gir maksimalt én lapp. Antall mislykkede hackeforsøk styres av `computers.maxAttempts`.

Gitter, alarm, keypad, nøkler og oppsettverktøyet er fjernet. Eksisterende butikkposisjoner brukes. Politivarslingen ved kasseran beholdes.

Kjør `restart shift_storerobbery` for å laste endringene. Inventory-gjenstanden `store_safe_note` og bildet dens må fortsatt være installert. Hvis gjenstanden ikke allerede er lastet, bruk en planlagt serveromstart.
