Config = {}

-- Hvert kjøretøy peker direkte på en tilgang med `perms`.
-- mode = "rent": prisen på kjøretøyet er leie per døgn. Politiets kjøretøy er kun leie
-- (Trello 2026-10-23: 5 % av den gamle kjøpsprisen per døgn); helse kjøper fortsatt.
-- `assignable = true` betyr at politimesteren kan dele ut tilgangen i adminpanelet.
Config.Permissions = {
    phs = {
        order = 0,
        label = "Politihøgskulen",
        mode = "rent",
        exactGrade = 0,
        assignable = false
    },
    ot = {
        order = 1,
        label = "Ordenstjenesten",
        mode = "rent",
        minGrade = 1,
        assignable = false
    },
    sivil = {
        order = 2,
        label = "Sivil",
        mode = "rent",
        assignable = true
    },
    classic = {
        order = 3,
        label = "Classic",
        mode = "rent",
        assignable = true
    },
    hund = {
        order = 4,
        label = "Hundepatrulje",
        mode = "rent",
        assignable = true
    },
    innsatsleder = {
        order = 5,
        label = "Innsatsleder",
        mode = "rent",
        assignable = true
    },
    spesial = {
        order = 6,
        label = "Spesialkjøretøy",
        mode = "rent",
        assignable = true
    },
    ansatt = {
        order = 10,
        label = "Tjenestekjøretøy",
        mode = "buy",
        default = true,
        assignable = false
    }
}

-- Forhandlere. Bilkjøpet er en app i FruitOS (shift_fruitos): legg
-- { id = 'bilkjop', params = { dealer = '<nøkkel>' } } på maskinoppsettet der
-- forhandleren skal være tilgjengelig. Kopier en blokk for en ny bedrift.
-- `garage` må være identisk med navnet på ansattparkeringen i shift_garages.
Config.Laptops = {
    politi = {
        label = "Politiets kjøretøyutsalg",
        job = "police",
        society = "police",
        garage = "Oslo politistasjon ansattparkering",
        vehicles = {
            -- Politihøgskulen: kun grad 0 og alltid leie.
            { vehicle = "odysseypolphs", label = "Odyssey PHS", price = 500, perms = "phs", type = "SUV" },
            { vehicle = "rhinehartpolphs", label = "Rhinehart PHS", price = 500, perms = "phs", type = "Stasjonsvogn" },
            { vehicle = "helapolphs", label = "Hela PHS", price = 500, perms = "phs", type = "SUV" },

            -- Ordenstjenesten: automatisk tilgang for alle over grad 0.
            { vehicle = "odysseypol", label = "Odyssey", price = 350, perms = "ot" },
            { vehicle = "rhinehartpol", label = "Rhinehart", price = 500, perms = "ot" },
            { vehicle = "scoutpol", label = "Scout", price = 1000, perms = "ot" },
            { vehicle = "helapol", label = "Hela", price = 750, perms = "ot" },
            { vehicle = "imperialpol", label = "Imperial", price = 350, perms = "ot" },
            { vehicle = "reblapol", label = "Rebla", price = 1000, perms = "ot" },
            { vehicle = "streiterpol", label = "Streiter", price = 750, perms = "ot" },
            { vehicle = "imperialpolw3", label = "Imperial W3", price = 350, perms = "ot" },
            { vehicle = "everonpol", label = "Everon", price = 1500, perms = "ot" },
            
            -- HUNDEPATRULJE: deler tilgang med ordenstjenesten
            { vehicle = "streiterpolh", label = "Streiter Hundepatrulje", price = 1500, perms = "hund" },

            -- innsatsleder: automatisk tilgang for alle over grad 1.
            { vehicle = "xlspol", label = "XLS Innsatsleder", price = 1250, perms = "innsatsleder" },
            { vehicle = "reblapolil", label = "Rebla Innsatsleder", price = 1250, perms = "innsatsleder" },
           -- { vehicle = "vsvors", label = "Vorschlaghammer Innsatsleder", price = 1750, perms = "innsatsleder" },

            -- Tilgangene under deles ut manuelt fra adminpanelet.
            { vehicle = "vsstreiters", label = "Streiter Sivil", price = 1500, perms = "sivil" },
            { vehicle = "vsdrafters", label = "Drafter Sivil", price = 2000, perms = "sivil" },
            { vehicle = "vsgauntlets", label = "Gauntlet Sivil", price = 3250, perms = "sivil" },
            { vehicle = "vsxlss", label = "XLS Sivil", price = 1500, perms = "sivil" },
            { vehicle = "vsreblas", label = "Rebla Sivil", price = 1500, perms = "sivil" },
            { vehicle = "rhinehartpols", label = "Rhinehart Sivil", price = 1500, perms = "sivil" },
            { vehicle = "vssentinels", label = "Sentinel Sivil", price = 1750, perms = "sivil" },
            { vehicle = "scoutpols", label = "Scout Sivil", price = 1750, perms = "sivil" },
            
           -- { vehicle = "vsnebula2", label = "Nebula 2 Classic", price = 1250, perms = "classic" },
           -- { vehicle = "vsuranus", label = "Uranus Classic", price = 1250, perms = "classic" },

            { vehicle = "vsdelta", label = "Delta Beredskap", price = 2500, perms = "spesial" },
            { vehicle = "vsinsurgent", label = "Insurgent Beredskap", price = 3750, perms = "spesial" },
            { vehicle = "vsdubsta", label = "Dubsta Beredskap", price = 2500, perms = "spesial" },
            { vehicle = "vsgranger", label = "Granger Beredskap", price = 2500, perms = "spesial" }
        }
    },

    helse = {
        label = "Helsevesenets kjøretøyutsalg",
        job = "ambulance",
        society = "ambulance",
        garage = "Oslo sykehus ansattparkering",
        vehicles = {
            { vehicle = "casmbu", label = "Castigator ambulanse", price = 73000, perms = "ansatt" },
            { vehicle = "lauferhelse", label = "Benefactor laufer IL", price = 40000, perms = "ansatt" },
            { vehicle = "scouthelseil", label = "Scout IL", price = 25000, perms = "ansatt" },
            { vehicle = "scouthelse", label = "Scout Lege", price = 25000, perms = "ansatt" },
            { vehicle = "streiterh", label = "Streiter akuttbil", price = 25000, perms = "ansatt" },
            { vehicle = "iwagenhelse", label = "I-wagen Akuttbil", price = 30000, perms = "ansatt" }
        }
    }
}

-- Gratis lånebiler: hvor mange av hver modell som kan være utlånt samtidig. Lånet koster
-- ingenting og varer til bilen parkeres i en garasje; da går den tilbake hit (slettes fra
-- spillerens biler) i stedet for å bli stående i garasjen. Kun for den som har tilgang
-- til modellen. Ingen automatisk innlevering (brukerens valg).
Config.Loans = {
    politi = {
        imperialpol = 5,
        imperialpolw3 = 5,
        rhinehartpol = 5,
        odysseypol = 5
    }
}
Config.MaxLoansPerPlayer = 1

-- Felles tjenestebiler (flåten). Sjefen kjøper biler til etaten i bilkjøp-appen (fra etatens
-- konto). De står i garasjen under, og alle på vakt med tilgang til modellen kan ta dem ut. En
-- bil som er ute kan ingen andre ta før den er parkert igjen. Ved restart er alle inne igjen.
-- Garasjen erstatter jg-menyen på disse stedene og viser også egne biler (leie/lån/kjøpt) under «Mine».
-- `garage` må være samme navn som i Config.Laptops (der egne biler lagres).
-- Punktene og spawnene er hentet fra shift_garages (Config.GarageLocations/GarageAccessPoints).
Config.Fleet = {
    politi = {
        label = "MRPD-garasjen",
        subtitle = "Tjenestebiler for politiet",
        garage = "Oslo politistasjon ansattparkering",
        points = {
            { -- Sør
                coords = vec3(442.181, -995.218, 25.705),
                spawns = { vec4(438.59, -991.546, 25.314, 269.315), vec4(445.289, -991.67, 25.315, 268.745), vec4(438.971, -995.467, 25.314, 88.487), vec4(446.416, -995.255, 25.314, 89.534), vec4(438.873, -998.854, 25.314, 90.772), vec4(446.208, -998.734, 25.314, 90.482) }
            },
            { -- Nord
                coords = vec3(442.412, -972.898, 25.705),
                spawns = { vec4(446.113, -976.764, 25.445, 90.485), vec4(438.634, -976.473, 25.446, 91.092), vec4(438.564, -973.373, 25.445, 88.384), vec4(438.529, -969.535, 25.446, 89.043) }
            }
        }
    },
    helse = {
        label = "Sykehusgarasjen",
        subtitle = "Tjenestebiler for helse",
        garage = "Oslo sykehus ansattparkering",
        points = {
            { coords = vec3(329.384, -541.82, 28.581), spawns = { vec4(329.384, -541.82, 28.581, 180.167) } }
        }
    }
}
Config.FleetOpenDistance = 2.5   -- til fots: så nær punktet for å åpne garasjen
Config.FleetParkDistance = 14.0  -- i bil: så nær punktet for å parkere
-- Flåtepris: leiebiler (mode "rent") koster leieprisen × dette (= den gamle kjøpsprisen),
-- kjøpebiler koster prisen sin. `fleetPrice` på et kjøretøy overstyrer.
Config.FleetRentMultiplier = 20

Config.PaymentMethod = "bank"
Config.AdminMinGrade = 4

-- Kjøretøybilder hentes automatisk fra uz_AutoShot når ressursen kjører.
-- En verdi i VehicleImages overstyrer AutoShot-bildet. Sett verdien til false for
-- å vise plassholderen for én bestemt modell.
Config.VehicleImageProvider = {
    enabled = true,
    resource = "uz_AutoShot"
}

-- Automatisk fotografering av nye kjøretøy.
-- Når et kjøretøy legges inn i en laptop over og ikke har bilde, får admins
-- (ACE command.bilkjopfoto) beskjed når de logger inn. /bilkjopfoto tar alle
-- som mangler, /bilkjopfoto alle tar alle på nytt, /bilkjopfoto <modell> én.
-- autoStart = true starter studioet automatisk for admin ved innlogging.
Config.AutoPhotos = {
    enabled = true,
    autoStart = false
}

-- Legg eventuelle manuelle bilder i html/assets/vehicles og pek modellnavnet til filen her.
Config.VehicleImages = {
    -- vsodysseyw3 = "assets/vehicles/vsodysseyw3.png"
}

-- Interne kompatibilitetstabeller. Disse skal normalt ikke redigeres.
Config.Dealers = {}
Config.Vehicles = {}
Config.AccessCategories = {}
Config.DepartmentAdminGroups = {}

for permissionKey, permission in pairs(Config.Permissions) do
    Config.AccessCategories[permissionKey] = {
        label = permission.label,
        rank = permission.order,
        mode = permission.mode,
        assignable = permission.assignable,
        default = permission.default,
        exactGrade = permission.exactGrade,
        minGrade = permission.minGrade
    }
end

for laptopKey, laptop in pairs(Config.Laptops) do
    Config.Dealers[#Config.Dealers + 1] = {
        key = laptopKey,
        name = laptop.label,
        group = laptop.job,
        groupType = "job",
        society = laptop.society,
        garage = laptop.garage
    }

    Config.Vehicles[laptopKey] = {
        group = laptop.job,
        groupType = "job",
        society = laptop.society,
        garage = laptop.garage,
        vehicles = laptop.vehicles
    }

    for _, vehicle in ipairs(laptop.vehicles or {}) do
        local permission = Config.Permissions[vehicle.perms]
        vehicle.rank = permission and permission.order or 999
    end
end

-- Fyller den faktiske settet av administrerbare bedrifter fra Dealers/Laptops over. Denne stod
-- tidligere som en tom tabell som ALDRI ble fylt ut - det gjorde at getAdminDepartments (sv_main.lua)
-- alltid returnerte en tom liste for en full adgangsadministrator, som igjen gjorde at
-- shift_bilkjop:searchPlayers alltid fikk null tillatte jobbfiltre og dermed ALDRI viste noen
-- spillere i søket, uansett hvem som søkte eller hvilken bedrift de tilhørte.
for _, dealer in ipairs(Config.Dealers) do
    if dealer.groupType == "job" and dealer.group and dealer.group ~= "" then
        Config.DepartmentAdminGroups[dealer.group] = true
    end
end
