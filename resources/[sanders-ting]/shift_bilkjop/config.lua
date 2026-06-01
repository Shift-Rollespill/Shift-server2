Config = {}

-- Hvert kjøretøy peker direkte på en tilgang med `perms`.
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
        mode = "buy",
        minGrade = 1,
        assignable = false
    },
    sivil = {
        order = 2,
        label = "Sivil",
        mode = "buy",
        assignable = true
    },
    innsatsleder = {
        order = 3,
        label = "Innsatsleder",
        mode = "buy",
        assignable = true
    },
    spesial = {
        order = 4,
        label = "Spesialkjøretøy",
        mode = "buy",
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

-- Legg til en ny bedrift ved å kopiere én laptopblokk.
-- `interfaceMode = "nui"` åpner vanlig NUI. Politilaptopen bruker world DUI.
Config.Laptops = {
    politi = {
        label = "Politiets kjøretøyutsalg",
        job = "police",
        society = "police",
        interfaceMode = "world_dui",
        coords = vec4(-577.07800292969, -609.85900878906, 27.38503074646, 184.81),
        target = {
            type = "zone",
            size = vec3(1.3, 1.3, 1.0)
        },
        spawnCoords = vec4(-556.54, -614.65, 26.33, 272.18),
        vehicles = {
            -- Politihøgskulen: kun grad 0 og alltid leie.
            { vehicle = "odysseypolphs", label = "Odyssey PHS", price = 500, perms = "phs", type = "SUV" },
            { vehicle = "rhinehartpolphs", label = "Rhinehart PHS", price = 500, perms = "phs", type = "Stasjonsvogn" },
            { vehicle = "helapolphs", label = "Hela PHS", price = 500, perms = "phs", type = "SUV" },

            -- Ordenstjenesten: automatisk tilgang for alle over grad 0.
            { vehicle = "odysseypol", label = "Odyssey", price = 7000, perms = "ot" },
            { vehicle = "rhinehart", label = "Rhinehart", price = 10000, perms = "ot" },
            { vehicle = "scoutpol", label = "Scout", price = 20000, perms = "ot" },
            { vehicle = "helapol", label = "Hela", price = 15000, perms = "ot" },
            { vehicle = "imperialpol", label = "Imperial", price = 7000, perms = "ot" },
            { vehicle = "reblapol", label = "Rebla", price = 20000, perms = "ot" },
            { vehicle = "streiterpol", label = "Streiter", price = 15000, perms = "ot" },
            { vehicle = "imperialpolw3", label = "Imperial W3", price = 7000, perms = "ot" },
            { vehicle = "everonpol", label = "Everon", price = 30000, perms = "ot" },

            -- Tilgangene under deles ut manuelt fra adminpanelet.
            { vehicle = "vsstreiters", label = "Streiter Sivil", price = 30000, perms = "sivil" },
            { vehicle = "vsdrafters", label = "Drafter Sivil", price = 40000, perms = "sivil" },
            { vehicle = "xlspol", label = "XLS Innsatsleder", price = 25000, perms = "innsatsleder" },
            { vehicle = "xlspol", label = "XLS Innsatsleder", price = 25000, perms = "innsatsleder" },
            { vehicle = "vseveron", label = "Everon", price = 30000, perms = "spesial" },
            { vehicle = "vsgauntlets", label = "Gauntlet Sivil", price = 65000, perms = "spesial" }
        }
    },

    -- Eksempel på en ekstra bedrift. Kopier blokken for flere bedrifter.
    helse = {
        label = "Helsevesenets kjøretøyutsalg",
        job = "ambulance",
        society = "ambulance",
        interfaceMode = "nui",
        coords = vec4(-293.42, -588.69, 26.78, 4.42),
        target = {
            type = "ped",
            model = "s_m_m_doctor_01"
        },
        spawnCoords = vec4(-307.71, -565.31, 27.63, 97.06),
        vehicles = {
            { vehicle = "casmbu", label = "Castigator ambulanse", price = 73000, perms = "ansatt" },
            { vehicle = "vsimperialh", label = "Benefactor Imperial Ambulanse", price = 40000, perms = "ansatt" },
            { vehicle = "vsreblah", label = "Übermacht Rebla legevakt", price = 25000, perms = "ansatt" },
            { vehicle = "vsrhineharth", label = "Übermacht Rhinehart akuttbil", price = 25000, perms = "ansatt" },
            { vehicle = "vsxlsh", label = "XLS Innsatsleder", price = 45000, perms = "ansatt" },
            { vehicle = "vsiwagen", label = "Iwagen Akuttbil", price = 30000, perms = "ansatt" }
        }
    }
}

Config.PaymentMethod = "bank"
Config.AllowDuiCalibration = true
Config.AdminMinGrade = 4

Config.Interface = {
    mode = "world_dui",
    duiWidth = 1280,
    duiHeight = 720,
    screen = {
        x = 0.518,
        y = 0.592,
        width = 0.44,
        height = 0.43
    },
    worldScreen = {
        corners = {
            vec3(-577.1690673828125, -609.700927734375, 27.61692428588867),
            vec3(-576.8987426757813, -609.8701782226563, 27.6226692199707),
            vec3(-576.923095703125, -609.914794921875, 27.43321990966797),
            vec3(-577.1978759765625, -609.7420654296875, 27.42979049682617)
        }
    },
    camera = {
        coords = vec3(-577.328, -610.229, 27.61),
        target = vec3(-577.07800292969, -609.85900878906, 27.78),
        offset = vec3(0.56, -0.9, 0.4),
        heading = 328.16,
        pitch = -6.0,
        roll = 0.0,
        fov = 42.0,
        transition = 900
    }
}

-- Legg bilder i html/assets/vehicles og pek modellnavnet til filen her.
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
    local target = laptop.target or {}
    local spawnType = target.type or "zone"

    Config.Dealers[#Config.Dealers + 1] = {
        key = laptopKey,
        name = laptop.label,
        group = laptop.job,
        groupType = "job",
        society = laptop.society,
        interfaceMode = laptop.interfaceMode,
        model = target.model or "",
        coords = laptop.coords,
        spawnType = spawnType == "zone" and "none" or spawnType,
        targetSize = target.size,
        spawnCoords = laptop.spawnCoords
    }

    Config.Vehicles[laptopKey] = {
        group = laptop.job,
        groupType = "job",
        society = laptop.society,
        interfaceMode = laptop.interfaceMode,
        vehicles = laptop.vehicles
    }

    for _, vehicle in ipairs(laptop.vehicles or {}) do
        local permission = Config.Permissions[vehicle.perms]
        vehicle.rank = permission and permission.order or 999
    end
end
