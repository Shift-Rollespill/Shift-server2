Config = {}

-- Slå av hele broen uten å fjerne ensure fra server.cfg.
Config.Enabled = true

-- Skriver hver hendelse til serverkonsollen. Nyttig for å se hva som ville blitt sendt
-- før boten er koblet på.
Config.Debug = false

-- Navn på denne serveren i alt som sendes, så boten kan skille hoved fra dev senere.
Config.ServerId = '1371920092564164698'

-- ===================================================================================
-- Kobling til SHIFT RP | BOT (push: FiveM -> bot over HTTPS)
-- ===================================================================================
-- Ingenting sendes før BÅDE Url er byttet ut med en ekte https-adresse OG hemmeligheten
-- er satt. Frem til da logger broen bare lokalt (konsoll + egen spilletid-tabell).
--
-- Hemmeligheten skal ALDRI stå i denne filen. Legg den i instans.cfg (ligger ikke i git):
--     set shiftrp_bridge_secret "lang-tilfeldig-streng"
-- Bruk `set`, ikke `setr` eller `sets` - de to sistnevnte gjør verdien synlig for klienter
-- eller serverlista.
Config.Bot = {
    Url = 'https://BOT-URL-PLASSHOLDER.example/api/fivem/events',
    SecretConvar = 'shiftrp_bridge_secret',

    BatchSize = 25,        -- maks hendelser per POST
    FlushInterval = 3000,  -- ms mellom sendinger
    MaxQueue = 500,        -- eldste hendelser kastes hvis boten er nede lenge

    -- Send spillerens karakterliste (fra databasen) når de kobler til, så boten kan
    -- bygge spillerarkivet uten å spørre selv.
    SendProfileOnJoin = true,
}

-- ===================================================================================
-- Serverstatus
-- ===================================================================================
Config.Status = {
    Interval = 60,              -- sekunder mellom server_status-hendelser
    IncludePlayerList = true,   -- ta med navn, citizenid, jobb og discord-id per spiller
}

-- ===================================================================================
-- Spilletid
-- ===================================================================================
-- Qbox lagrer ikke spilletid i MySQL (bare last_updated/last_logged_out). Broen fører derfor
-- egen logg i tabellen `shiftrp_bridge_sessions` (én rad per karakterøkt). Tabellen lages
-- automatisk. Slå av her og kjør `DROP TABLE shiftrp_bridge_sessions;` for å fjerne den.
Config.Playtime = {
    Enabled = true,
    UpdateInterval = 300,  -- sekunder mellom hver mellomlagring (tåler krasj)
}

-- ===================================================================================
-- Moderering (kun lesing)
-- ===================================================================================
-- txAdmin sine kick/ban/warn fanges via txAdmin:events:*. Qbox og luxu_admin sender ingen
-- events for dette, så broen leser nye rader fra tabellene under (id > sist sett).
Config.Moderation = {
    PollInterval = 30,  -- sekunder
    Tables = {
        bans = true,                 -- qbx_core
        luxu_admin_bans = true,      -- luxu_admin
        luxu_admin_warnings = true,  -- luxu_admin
    },
}

-- ===================================================================================
-- Lese-API for boten (pull) - AV som standard
-- ===================================================================================
-- Gir boten mulighet til å slå opp en spiller (også offline) via
--     GET http://<server>:30120/shiftrp_discord_bridge/player?discord=<id>
--     GET http://<server>:30120/shiftrp_discord_bridge/status
-- NB: Port 30120 er vanlig HTTP, ikke HTTPS. Slå bare på dette hvis boten når serveren via
-- en kryptert tunnel/proxy, og fyll inn botens faste IP under. Krever samme hemmelighet
-- som over (Authorization: Bearer <hemmelighet>).
Config.HttpApi = {
    Enabled = false,
    AllowedIps = {
        -- 'x.x.x.x',  -- Spaceify sin utgående IP
    },
}
