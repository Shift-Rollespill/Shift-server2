Config = {}

-- Jobben til tauefirmaet (qbx_core shared/jobs.lua).
Config.Job = 'bergning'
Config.CompanyName = 'Trygg Berging'

-- Hvem som kan bestille inntauing for politiet. Jobbnavn eller jobbtype.
Config.PoliceJobs = { police = true, leo = true }

-- Inntauingsplassen bilene leveres på. Navnet må være det samme som i shift_garages
-- (Config.ImpoundLocations), ellers dukker ikke bilen opp der.
Config.Yard = {
    impound = 'Bergning Inntauing',
    coords = vec3(410.8, -1626.26, 29.29),
    radius = 30.0,
}

-- /iv for politiet: er noen fra tauefirmaet på vakt, blir det en bestilling i stedet for
-- inntauing på stedet. Er ingen på vakt, åpnes shift_garages sitt eget skjema (kommandoen
-- er flyttet til JgCommand i shift_garages/config/config.lua).
Config.Command = 'iv'
Config.JgCommand = 'iv_jg'

-- Står en politibestilling ubesvart så lenge, kan politiet taue inn selv med /iv igjen.
Config.FallbackMinutes = 10
-- Ubesvarte oppdrag forsvinner etter så mange minutter.
Config.OpenMinutes = 45

-- Betaling til firmaet for et politioppdrag. Trekkes fra politiets konto (staten betaler
-- resten hvis den er tom).
Config.PolicePayout = 3000
Config.PolicePayer = 'police'

-- Valg i politiets skjema.
Config.ImpoundHours = { 0, 1, 4, 12, 24, 72, 168 }
Config.DefaultHours = 24
Config.DefaultFee = 2500
Config.MaxFee = 50000

-- Hva kunden kan velge når de bestiller.
Config.Reasons = { 'Motorstopp', 'Punktering', 'Kollisjon', 'Står fast', 'Tomt for drivstoff', 'Annet' }

-- Hvor langt unna kjøretøyet kan være når du bestiller.
Config.VehicleRange = 8.0

-- Dispatch-varsel (ps-dispatch) til de som er på vakt.
Config.Dispatch = {
    code = '10-50',
    icon = 'fas fa-truck-pickup',
    blip = { radius = 0, sprite = 68, color = 5, scale = 1.2, length = 2, sound = 'Lose_1st', sound2 = 'GTAO_FM_Events_Soundset', offset = false, flash = false },
}

-- Sikring mot misbruk: bilen må stå minst så langt fra inntauingsplassens kant når den bestilles,
-- bergeren må være så nær bilen ved levering, og politiet kan ha så mange åpne bestillinger.
Config.MinTowDistance = 80.0
Config.DeliverRange = 40.0
Config.MaxOpenPoliceOrders = 5
