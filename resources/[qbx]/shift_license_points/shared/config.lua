Config = {}

-- Maks antall gyldige prikker en lisens kan ha for den automatisk inndras.
-- MA holdes i sync med Config.MDT.MaxLicensePoints i resources/[lb]/lb-tablet/config/config.lua
Config.MaxLicensePoints = {
    forerkort = 7,
}

-- Hvor mange dager et enkelt prikk-poeng teller med for det automatisk faller bort
-- (speiler det norske prikksystemet, hvor prikker utloper etter 3 ar).
Config.PointsExpiryDays = 1095

-- Hvor ofte (ms) systemet ser etter nye MDT-forelegg som skal gi prikker eller inndra forerkortet.
Config.PollIntervalMs = 20000

-- Hvor ofte (ms) systemet regner ut prikker pa nytt for alle spillere,
-- slik at utlopte prikker faller bort selv om spilleren ikke far nye forelegg eller ikke er palogget.
Config.RecalculateIntervalMs = 30 * 60000

-- Skal spilleren varsles nar de far prikker eller mister forerkortet?
Config.NotifyPlayer = true
