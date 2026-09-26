Config = {}

Config.debug = false

-- Skjermoppløsning for cr-3dnui-panelene (katalog-skjerm og ansatt-dashbord)
Config.screen = {
    resW = 1024,
    resH = 768,
    interactionMode = 'uv', -- spilleren sikter med kamera/reticle, ikke fri musepeker
    maxDist = 2.5,
}

-- Hvor stor andel av nypris en ansatt tjener i provisjon på et assistert salg (dashbord -> selg til kunde)
Config.sellCommissionPercent = 4

-- Hvor mye forhandleren betaler tilbake av nypris når en spiller selger/bytter inn en bil de eier
Config.buyBackPercent = 50

-- Kostnad per lagerenhet ved bestilling av nytt lager fra dashbordet, som andel av kjøretøyets nypris
Config.restockCostPercent = 60
Config.restockDeliveryMs = 45000 -- forsinkelse før lastebilen "leverer" og lageret oppdateres

-- Lagerbeholdning en modell "har" før noen ansatt har bestilt/solgt den (se server/stock.lua)
Config.defaultStock = 3
Config.useStock = true

Config.testDrive = {
    defaultTimeSeconds = 90,
    routingBucketPerPlayer = true,
}

Config.keys = {
    resource = 'shift_vehiclekeys',
}

-- Grad (job.grade.level) som kreves for ymse ansatt-handlinger, per forhandler kan overstyres i dealerships.lua
Config.permissions = {
    viewDashboard = 0, -- alle ansatte kan se lagerstatus
    sellAssisted = 0, -- alle ansatte kan selge til kunder på stedet
    restock = 1, -- "Erfaren bilselger" og oppover kan bestille nytt lager
    boss = 3, -- Daglig leder / Eier -> boss-meny, se salgslogg, sett lagerpriser
}
