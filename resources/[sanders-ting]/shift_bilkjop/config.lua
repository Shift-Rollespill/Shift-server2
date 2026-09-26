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
    classic = {
        order = 3,
        label = "Classic",
        mode = "buy",
        assignable = true
    },
    hund = {
        order = 4,
        label = "Hundepatrulje",
        mode = "buy",
        assignable = true
    },
    innsatsleder = {
        order = 5,
        label = "Innsatsleder",
        mode = "buy",
        assignable = true
    },
    spesial = {
        order = 6,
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
-- `garage` må være identisk med navnet på ansattparkeringen i shift_garages.
Config.Laptops = {
    politi = {
        label = "Politiets kjøretøyutsalg",
        job = "police",
        society = "police",
        garage = "Oslo politistasjon ansattparkering",
        interfaceMode = "replace_texture",
        duiProp = "lester_laptop",
        duiTexture = {
            origTxd = "prop_laptop_lester",
            -- Kandidatene prøves med /duitexnext. Valget lagres lokalt når
            -- DUI-en blir synlig på skjermen.
            candidates = {
                "prop_lester_screen",
                "prop_laptop_lester",
                "prop_screen",
                "screen",
                "laptop_screen",
                "prop_laptop_02",
                "prop_laptop_02_closed"
            }
        },
        dui = {
            id = "shift_bilkjop:politi",
            pos = vec3(-577.0472, -609.8070, 27.5257),
            normal = vec3(-0.5165, -0.8162, 0.2589),
            up = vec3(0.1487, 0.2123, 0.9658),
            width = 0.319,
            height = 0.194,
            resW = 2048,
            resH = 1024,
            maxDistance = 3.0,
            faceCamera = true
        },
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
            
            -- HUNDEPATRULJE: deler tilgang med ordenstjenesten
            { vehicle = "streiterpolh", label = "Streiter Hundepatrulje", price = 30000, perms = "hund" },

            -- innsatsleder: automatisk tilgang for alle over grad 1.
            { vehicle = "xlspol", label = "XLS Innsatsleder", price = 25000, perms = "innsatsleder" },
            { vehicle = "reblapolil", label = "Rebla Innsatsleder", price = 25000, perms = "innsatsleder" },
            { vehicle = "vsvors", label = "Vorschlaghammer Innsatsleder", price = 35000, perms = "innsatsleder" },

            -- Tilgangene under deles ut manuelt fra adminpanelet.
            { vehicle = "vsstreiters", label = "Streiter Sivil", price = 30000, perms = "sivil" },
            { vehicle = "vsdrafters", label = "Drafter Sivil", price = 40000, perms = "sivil" },
            { vehicle = "vsgauntlets", label = "Gauntlet Sivil", price = 65000, perms = "sivil" },
            { vehicle = "vsxlss", label = "XLS Sivil", price = 30000, perms = "sivil" },
            { vehicle = "vsreblas", label = "Rebla Sivil", price = 30000, perms = "sivil" },
            { vehicle = "vsrhineharts", label = "Rhinehart Sivil", price = 30000, perms = "sivil" },
            { vehicle = "vssentinels", label = "Sentinel Sivil", price = 35000, perms = "sivil" },

            --{ vehicle = "vsclub", label = "Club Classic", price = 25000, perms = "classic" },
            --{ vehicle = "vsfagaloa", label = "Fagaloa Classic", price = 25000, perms = "classic" },
            --{ vehicle = "vsnebula", label = "Nebula Classic", price = 25000, perms = "classic" },
            { vehicle = "vsnebula2", label = "Nebula 2 Classic", price = 25000, perms = "classic" },
            { vehicle = "vsuranus", label = "Uranus Classic", price = 25000, perms = "classic" },

            { vehicle = "vsdelta", label = "Delta Beredskap", price = 50000, perms = "spesial" },
            { vehicle = "vsinsurgent", label = "Insurgent Beredskap", price = 75000, perms = "spesial" },
            { vehicle = "vsdubsta", label = "Dubsta Beredskap", price = 50000, perms = "spesial" },
            { vehicle = "vsgranger", label = "Granger Beredskap", price = 50000, perms = "spesial" }
        }
    },

    -- Eksempel på en ekstra bedrift. Kopier blokken for flere bedrifter.
    helse = {
        label = "Helsevesenets kjøretøyutsalg",
        job = "ambulance",
        society = "ambulance",
        garage = "Oslo sykehus ansattparkering",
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
    mode = "cr3d",
    -- 2K 16:9-buffer. CSS skalerer arbeidsflaten til 1280x720 uten å
    -- rasterforstørre den, slik at tekst og ikoner forblir skarpe på propen.
    duiWidth = 2048,
    duiHeight = 1152,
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
        -- Kamera for prop_laptop_lester. Skjermen vender mot entity LEFT,
        -- tilsvarende cr-3dnui_laptopdemo.
        screenSide = 1.0,
        replaceDistance = 0.36,
        replaceHeight = 0.18,
        replaceTargetHeight = 0.16,
        replaceFov = 38.0,
        screenWidth = 0.405,
        screenHeight = 0.228,
        screenCenterZ = 0.165,
        screenFlipX = false,
        screenFlipY = false,
        transition = 900
    },
    -- Eldre, global prop-konfigurasjon. Bruk helst `duiProp` på laptop og
    -- Config.DuiProps under for nye steder.
    propDui = { enabled = false }
}

-- Prop-baserte DUI-steder fra verktøyet i tools/. Bygg propene og legg de
-- genererte .ydr/.ytyp/.ytd-filene i stream/ før en laptop settes til
-- interfaceMode = "prop_dui". Hver laptop kan velge `duiProp = "tablet"`
-- eller `duiProp = "booth"` og eventuelt overstyre koordinater med
-- `duiPropCoords = vec4(...)`.
Config.DuiProps = {
    lester_laptop = {
        enabled = true,
        model = "prop_laptop_lester"
    },
    as_laptop = {
        enabled = true,
        model = "as_prop_as_laptop_01a"
    },
    sf_monitor = {
        enabled = true,
        model = "sf_prop_sf_monitor_b_02b"
    },
    tablet = {
        enabled = true,
        model = "snipe_capsule_tablet_v1",
        textureDict = "snipe_capsule_txd_v1",
        textureName = "snipe_capsule_screen_d",
        screenPlane = { center = vec3(0.0, -0.081, 1.39), width = 0.56, height = 0.84 }
    },
    booth = {
        enabled = true,
        model = "snipe_capsule_booth_v1",
        textureDict = "snipe_capsule_txd_v1",
        textureName = "snipe_capsule_screen_d",
        screenPlane = { center = vec3(0.645, -0.326, 1.35), width = 0.42, height = 0.63 }
    }
}

-- Kjøretøybilder hentes automatisk fra uz_AutoShot når ressursen kjører.
-- En verdi i VehicleImages overstyrer AutoShot-bildet. Sett verdien til false for
-- å tvinge standardbildet for én bestemt modell.
Config.VehicleImageProvider = {
    enabled = true,
    resource = "uz_AutoShot",
    fallback = "assets/police-vehicle.png"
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
    local target = laptop.target or {}
    local spawnType = target.type or "zone"

    Config.Dealers[#Config.Dealers + 1] = {
        key = laptopKey,
        name = laptop.label,
        group = laptop.job,
        groupType = "job",
        society = laptop.society,
        garage = laptop.garage,
        interfaceMode = laptop.interfaceMode,
        dui = laptop.dui,
        duiTexture = laptop.duiTexture,
        duiProp = laptop.duiProp,
        duiPropCoords = laptop.duiPropCoords,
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
        garage = laptop.garage,
        interfaceMode = laptop.interfaceMode,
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
