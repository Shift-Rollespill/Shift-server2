# shiftrp_discord_bridge

Envei-bro fra hovedserveren til **SHIFT RP | BOT** (Spaceify). Ressursen **leser og logger**. Den tar ikke imot kommandoer fra Discord: ingen kick, ban eller skriving til Qbox.

Den erstatter ingenting. qbx_core, txAdmin, luxu_admin og de eksisterende Discord-webhookene fungerer som før.

## Installasjon

1. Mappen ligger i `resources/[shiftrp]/shiftrp_discord_bridge`, og `server.cfg` har `ensure shiftrp_discord_bridge`.
2. Start ressursen (eller restart serveren): `ensure shiftrp_discord_bridge`.
3. Uten videre oppsett logger broen bare lokalt. Den fører spilletid i `shiftrp_bridge_sessions`, og med `Config.Debug = true` skriver den hendelsene til konsollen.
4. Skriv `bridgeinfo` i server-konsollen for å se status og hvilke tabeller og kolonner den fant.

### Koble på boten senere

1. Lag et endepunkt i boten som tar imot `POST` med JSON. Bruk HTTPS.
2. Sett adressen i `config.lua` → `Config.Bot.Url`.
3. Legg hemmeligheten i `instans.cfg` (ligger ikke i git). Bruk `set`, ikke `setr`/`sets`:
   ```
   set shiftrp_bridge_secret "lang-tilfeldig-streng"
   ```
4. Restart ressursen. Boten må sjekke `Authorization: Bearer <hemmelighet>` på hver forespørsel.

## Hva som sendes

Hver POST ser slik ut: `{ source, version, server, boot, sent_at, events: [ { id, seq, type, ts, data } ] }`.
`id` er unik per hendelse og kan brukes til å fjerne duplikater. Hendelser som feiler sendes på nytt med økende pause. Køen holder maks 500.

| type | når | innhold (data) |
|---|---|---|
| `bridge_started` / `server_status` | oppstart / hvert 60. s | online, max, hostname, uptime_seconds, spillerliste |
| `player_join` | spiller kobler til | src, name, ids (license, license2, discord, fivem), discord_id |
| `player_profile` | rett etter join | karakterer, jobber, spilletid, bans og warnings fra databasen |
| `player_leave` | spiller forlater | grunn, sekunder på serveren |
| `character_load` / `character_unload` | karakter valgt / logget ut / byttet | citizenid, navn, fødselsdato, jobb, gjeng, sekunder |
| `job_update` | jobb, grad eller tjeneste endres | ny og forrige jobb |
| `group_update` | multijob/gjeng legges til eller fjernes | group, grade (`nil` = fjernet) |
| `moderation` | kick/warn/ban/revoke | action, origin (`txadmin` / `qbx_core` / `luxu_admin`), author, reason, target |
| `server_restart_scheduled` / `server_shutdown` | txAdmin | sekunder / melding |

**Sendes aldri:** IP, HWID/tokens, penger, inventar, posisjon og telefonnummer.

## Lese-API (valgfritt, av som standard)

Med `Config.HttpApi.Enabled = true` og botens IP i `AllowedIps` kan boten slå opp spillere, også de som er offline:

```
GET http://<server>:30120/shiftrp_discord_bridge/player?discord=<id>
GET http://<server>:30120/shiftrp_discord_bridge/player?license=license2:<hex>
GET http://<server>:30120/shiftrp_discord_bridge/player?citizenid=<cid>
GET http://<server>:30120/shiftrp_discord_bridge/status
```

Disse krever samme `Authorization`-header. Port 30120 bruker vanlig HTTP. Slå derfor bare på API-et bak en kryptert tunnel eller proxy. Push via `player_profile` dekker det meste uten å åpne noe.

## Fjerne / rulle tilbake

1. Fjern `ensure shiftrp_discord_bridge` fra `server.cfg` og stopp ressursen.
2. Slett mappen `resources/[shiftrp]/shiftrp_discord_bridge`.
3. Hvis du vil fjerne spilletidsloggen også: `DROP TABLE shiftrp_bridge_sessions;`
4. Hvis du la den inn: fjern `shiftrp_bridge_secret` fra `instans.cfg`.

Ingen andre tabeller eller filer blir endret.
