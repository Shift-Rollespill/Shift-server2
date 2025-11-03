---------------------------------------------------------------------------
-----------------------------FOR SETUP ------------------------------------
---https://docs.0resmon.org/0resmon/kibra-resources/kibra-smartpad---------
---------------------------------------------------------------------------

Shared = {}

Shared.Tablets = {}

Shared.Lang = 'no' -- Script Local Language

Shared.LangData = {} -- Language File

Shared.MetaDataSystem = true
-- Metadata is the ability for players to give their tablets to each other. 
-- To use this feature, you must have one of the following inventory list. See the documentation for more: https://docs.0resmon.org/0resmon/kibra-resources/kibra-smartpad

-- @Inventory List 
-- qb-inventory
-- ox_inventory
-- origen_inventory
-- qs-inventory
-- ls-inventory
-- lj-inventory
-- ps-inventory

Shared.ChargeDrainInterval = 1200000
-- Determines how often the tablet's battery level decreases (in milliseconds).
-- Example: 60000 = battery drops by 1% every 60 seconds.

Shared.MaxNoteNumber = 10 
-- Maximum number of notes players can create on the tablet.

Shared.DispatchSystem = 'ps-dispatch'
-- || ps-dispatch || kibra-dispatch 

Shared.OpenTabletCommand = 'opentablet'
-- If Shared.MetaDataSystem is false, you can access the tablet using this command.

Shared.TabletItemName = 'smartpad'
-- This item name must be added to your server's item list. You can check the codes by checking the document.

Shared.WeaponLicenseItemName = 'weaponlicense'
-- This item name must be added to your server's item list. You can check the codes by checking the document.

Shared.TabletNotificationLocationInCloseTablet = 'top-right'
-- top-right
-- top-left
-- top-center
-- bottom-center
-- bottom-left
-- bottom-right

Shared.JudicialMode = "POLICE" -- "DOJ" or "POLICE"
-- If Judicial Mode is set to ‘POLICE’, dojapp will not work. 
-- All offences and decisions are made by the police. 
-- But if it is set as ‘DOJ’, the police cannot decide alone. The offence records created are forwarded to the DOJ and reviewed by them.

Shared.CourtRooms = {
    [1] = {
        RoomName = 'Saloon 1',
        Coords = vec3(100.0, 200.0, 30.0)
    },
    [2] = {
        RoomName = 'Saloon 2',
        Coords = vec3(120.0, 300.0, 40.0)
    },
    [3] = {
        RoomName = 'Saloon 3',
        Coords = vec3(80.0, 150.0, 25.0)
    }
}

Shared.DojAppJobs = {
    lawyers = {
        ["lawyer"] = {0,1,2},
        ["police"] = {0,1,2,3,4}
    },

    prosecutors = {
        ["prosecutor"] = {0,1,2},
        ["police"] = {0,1,2,3,4}
    },

    judges = {
        ["judge"] = {0,1,2},
        ["police"] = {0,1,2,3,4}
    },
}

Shared.Domain = 'shiftrp.no'
-- The server name of the e-mail addresses of the players. You can give any name you want.

Shared.MDTMail = {
    Mail = 'politiet@shiftrp.no',
    AccountName = 'Politiet'
}

Shared.DOJAppMail = {
    Mail = 'domstolen@shiftrp.no',
    AccountName = 'Domstolen'
}

Shared.WeazelAppMail = {
    Mail = 'weazelnyheter@shiftrp.no',
    AccountName = 'Weazel Nyheter'
}

Shared.BillingCompanies = {
    ["police"] = {AccountName = 'Politiet', Mail = 'politiet@shiftrp.no'},
    ["ambulance"] = {AccountName = 'Helse', Mail = 'ambulanse@shiftrp.no'},
    ["mechanic"] = {AccountName = 'Auto exotic', Mail = 'autoexotic@shiftrp.no'}
}

Shared.PoliceFinesDueDate = 5
-- The fines issued by the police officers via the MDT will be considered unpaid if they are not paid after the day specified here.

Shared.TabletProp = 'prop_cs_tablet'

Shared.GiveTabletCommandName = 'givetablet' -- Usage: /givetablet ID

Shared.PowerBankItemName = 'powerbank'
-- A device that functions as a portable charger for charging the tablet.

Shared.PowerBankChargeValue = 90
-- When using Powerbank, it is the value that determines how much the tablet will charge.

Shared.TabletChargeUsageTime = 10
-- 

Shared.TemperatureUnit = 'C' 
-- 'C' indicates °C, 'F' indicates °F

Shared.Backgrounds = {
    { label = "default", url = "/web/build/default-background.jpg" },
    { label = "res", url = "/web/build/res-background.jpg" },
    { label = "blue", url = "/web/build/blue-background.jpg" },
    { label = "city", url = "/web/build/city-background.jpg" },
    { label = "colorful", url = "/web/build/colorful-background.jpg" },
    { label = 'lspd', url = "/web/build/lspd-background.jpg", job = Shared.MDTOfficers}
}

Shared.Languages = {
    ["en"] = "English",
    ["tr"] = "Türkçe",
    ["ru"] = 'Русский',
    ["plk"] = 'Polski',
    ["es"] = 'Español',
    ["fr"] = 'French'
}

Shared.InvoiceAllowedJobs = {
    ["mechanic"] = {0},
    ["police"] = {0},
    ["ambulance"] = {0},
    ["mechanic2"] = {0},
    ["mechanic3"] = {0},
    ["lienlink"] = {0},
}

Shared.ShownOnMDTMap = {
    ["police"] = true
}

Shared.ShownOnEMSMap = {
    ["ambulance"] = true
}

Shared.MDTAppBossGradeLevels = {4}

Shared.EMSAppBossGradeLevels = {4}

Shared.EMSParamedics = {
    'ambulance'
}

Shared.SalesmanData = {
    PedCoords = vec4(185.1938, -176.2726, 54.1470, 157.6674),
    PedHash = `a_m_m_business_01`,
    Name = 'Tablet Maker Adez',
    TabletPrice = 100
}

Shared.UnemployedJobData = {
    name = 'unemployed',
    grade = 0
}

Shared.MDTOfficers = {
    'police',
}

Shared.JournalistJob = 'reporter'
