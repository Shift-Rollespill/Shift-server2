Config = {}

Config.Language = 'no'
Config.Framework = 'QBCore' --'QBCore' --'ESX' --nil
Config.MaxPlayers = GetConvarInt('sv_maxclients', 256)

Config.TurnBarsOn = true
Config.TurnCommandsOn = false

Config.ConsumeCommand = 'consume'
Config.BreathalyzerCommand = 'breathalyzer'

Config.UsePlayerNames = true -- if true then you'll see player names when choosing the player to give item/ask to take a test. If false, you'll see server IDs instead
Config.BarUseWeaveMenu = true -- if true then weave_menu will be used for the bar menu, regardless of the framework
Config.DieOnSecondBlackout = true -- Set the value to false if you don't want the characters to die when they pass out from intoxication a second time.

Config.Translation = {

    en = {
        -- give item menu and notification
        choose_player = 'Choose player',
        no_players_near = "There's no one around",
        -- actions
        take_a_bite = 'Take a bite',
        eat = 'Eat',
        drink = 'Drink',
        drink1 = 'Drink 1',
        smoke = 'Smoke',
        smoke1 = 'Smoke 1',
        smoke_stand = 'Stand and smoke',
        drop = 'Drop',
        give = 'Give',
        throw = 'Throw',
        pour = 'Pour into a glass',
        shake = 'Shake',
        putback = 'Put back',
        -- bars
        no_money = "You don't have enough cash..",
        locale_digit_grouping_symbol = ',',
        open_bar_menu = '[E] Bar',
        --alcotester
        test_myself = "Test myself",
        test_someone = "Test someone",
        exit = "Exit",
        alcotester = "Alcotester",
        blow = "Blow",
        back = "Go Back",
        player_rejection = "Player rejected the test",
        --chat command suggestions
        consume_helptxt = "Eat or drink",
        itemName_helptxt = "Item name",
        breathalyzer_helptxt = "Use breathalyzer",
        --other
        inv_full = "Inventory is full",
    },

    ru = {
        -- give item menu and notification
        choose_player = 'Выбери игрока', 
        no_players_near = "Рядом никого нет",
        -- actions
        take_a_bite = 'Откусить',
        eat = 'Eat',
        drink = 'Пить',
        drink1 = 'Пить 1',
        smoke = 'Курить',
        smoke1 = 'Курить 1',
        smoke_stand = 'Стоять и курить',
        drop = 'Выбросить',
        give = 'Отдать',
        throw = 'Бросить',
        pour = 'Налить в бокал',
        shake = 'Трясти',
        putback = 'Убрать',
        --bar notification
        no_money = "Не хватает денег",
        locale_digit_grouping_symbol = ' ',
        open_bar_menu = '[E] Бар',
        --alcotester
        test_myself = "Проверить себя",
        test_someone = "Проверить другого",
        exit = "Выйти",
        alcotester = "Алкотестер",
        blow = "Дунуть",
        back = "Назад",
        player_rejection = "Отказался делать тест",
        consume_helptxt = "Съесть/выпить",
        itemName_helptxt = "Название предмета",
        breathalyzer_helptxt = "Применить алкотестер",
        --other
        inv_full = "Нет места в инвентаре",
    },

    de = {
        -- give item menu and notification
        choose_player = 'Spieler auswählen',
        no_players_near = "Es ist niemand in der Nähe",
        -- actions
        take_a_bite = 'Abbeißen',
        eat = 'Essen',
        drink = 'Trinken',
        drink1 = 'Trinken 1',
        smoke_stand = 'Stehen und rauchen',
        drop = 'Wegwerfen',
        give = 'Weggeben',
        throw = 'Werfen',
        pour = 'In ein Glas gießen',
        shake = 'Schütteln',
        putback = 'Zurücklegen',
        --bar notification
        no_money = "Sie haben nicht genug Bargeld",
        locale_digit_grouping_symbol = ' ',
        open_bar_menu = '[E] Bar',
        --alcotester
        test_myself = "Teste mich selbst",
        test_someone = "Jemanden testen",
        exit = "Beenden",
        alcotester = "Alkotester",
        blow = "Blasen",
        back = "Zurück",
        player_rejection = "Spieler lehnte den Test ab",
        --chat command suggestions
        consume_helptxt = "Essen oder trinken",
        itemName_helptxt = "Elementnamen",
        breathalyzer_helptxt = "Alkoholtester verwenden",
        --other
        inv_full = "Inventar ist voll",
    },

    fr = {
        -- menu pour donner un objet et notification
        choose_player = 'Choisir un joueur',
        no_players_near = "Il n'y a personne aux alentours",
        -- actions
        take_a_bite = 'Prendre une bouchée',
        eat = 'Manger',
        drink = 'Boire',
        drink1 = 'Boire 1',
        smoke = 'Fumer',
        smoke1 = 'Fumer 1',
        smoke_stand = 'Fumer debout',
        drop = 'Jeter',
        give = 'Donner',
        throw = 'Lancer',
        pour = 'Verser dans un verre',
        shake = 'Secouer',
        putback = 'Remettre',
        -- barres
        no_money = "Tu n'as pas assez d'argent liquide..",
        locale_digit_grouping_symbol = ',',
        open_bar_menu = '[E] Bar',
        -- éthylotest
        test_myself = "Me tester",
        test_someone = "Tester quelqu'un",
        exit = "Quitter",
        alcotester = "Éthylotest",
        blow = "Souffler",
        back = "Retour",
        player_rejection = "Le joueur a refusé le test",
        -- suggestions de commande dans le chat
        consume_helptxt = "Manger ou boire",
        itemName_helptxt = "Nom de l'objet",
        breathalyzer_helptxt = "Utiliser l'éthylotest",
        --other
        inv_full = "L'inventaire est plein",
    },

    no = {
        -- gi gjenstand-meny og varsling
        choose_player = 'Velg spiller',
        no_players_near = "Det er ingen i nærheten",
        -- handlinger
        take_a_bite = 'Ta en bit',
        eat = 'Spis',
        drink = 'Drikk',
        drink1 = 'Drikk sakte',
        smoke = 'Røyk',
        smoke1 = 'Røyk 1',
        smoke_stand = 'Stå og røyk',
        drop = 'Kast',
        give = 'Gi',
        throw = 'Kast',
        pour = 'Hell i glass',
        shake = 'Rist',
        putback = 'Legg tilbake',
        -- bar
        no_money = "Du har ikke nok penger..",
        locale_digit_grouping_symbol = ' ',
        open_bar_menu = '[E] Bar',
        -- alkotester
        test_myself = "Test meg selv",
        test_someone = "Test noen",
        exit = "Avslutt",
        alcotester = "Alkotester",
        blow = "Blås",
        back = "Gå tilbake",
        player_rejection = "Spilleren avslo testen",
        -- chat-kommandoforslag
        consume_helptxt = "Spis eller drikk",
        itemName_helptxt = "Gjenstandsnavn",
        breathalyzer_helptxt = "Bruk alkotester",
        -- annet
        inv_full = "Inventaret er fullt",
    }

}

Config.Bars = {
    {
        enable = false, 
        coords = vector3(1984.23, 3054.46, 46.22), 
        heading = 240.87, 
        bartender = "ig_janet",         
        idle = {lib = "anim@amb@clubhouse@bar@drink@base", anim = "idle_a_bartender"}, 
        pour = {lib = "anim@amb@clubhouse@bar@drink@two", anim = "two_bartender", attach = 'bar_b_attach', attachtime = 2000, duration = 5000}, 
        blip = 442, 
        color = 46, 
        name = 'YJ', 
        label = 'Yellow Jack'
    },
    
    {
        enable = false, 
        coords = vector3(129.03, -1283.20, 28.27), 
        heading = 129.57, 
        bartender = "s_f_y_bartender_01",         
        idle = {lib = "mini@strip_club@drink@idle_a", anim = "idle_a_bartender"}, 
        pour = {lib = "mini@strip_club@drink@one", anim = "one_bartender", attach = 'b_attach', attachtime = 1500, duration = 4500}, 
        blip = 121, 
        color = 8, 
        name = 'VU', 
        label = 'Vanilla Unicorn'
    }, 

    {
        enable = false, 
        coords = vector3(-561.82, 286.42, 81.18), 
        heading = 270.91, 
        bartender = "s_m_y_barman_01",         
        idle = {lib = "mini@strip_club@drink@idle_a", anim = "idle_a_bartender"}, 
        pour = {lib = "mini@strip_club@drink@one", anim = "one_bartender", attach = 'b_attach', attachtime = 1500, duration = 4500}, 
        blip = 208, 
        color = 6, 
        name = 'TLL', 
        label = 'Tequi-la-la'
    },

    -- Pre-configured bartenders for kiiya Interiors (https://kiiya.tebex.io/). If you use any of them, change "enable" to true.

    {
        enable = false, 
        coords = vector3(-570.06, 219.24, 81.4), 
        heading = 356.24, 
        bartender = "s_f_y_clubbar_01",         
        idle = {lib = "mini@strip_club@drink@idle_a", anim = "idle_a_bartender"}, 
        pour = {lib = "mini@strip_club@drink@one", anim = "one_bartender", attach = 'b_attach', attachtime = 1500, duration = 4500}, 
        blip = 121, 
        color = 8, 
        name = 'LR', 
        label = 'Lust Resort'
    },

    {
        enable = false, 
        coords = vector3(-855.47, -1130.73, 6.09), 
        heading = 208.58, 
        bartender = "s_f_y_shop_low", 
        idle = {lib = "anim@amb@clubhouse@bar@drink@base", anim = "idle_a_bartender"}, 
        pour = {lib = "anim@amb@clubhouse@bar@drink@two", anim = "two_bartender", attach = 'bar_b_attach', attachtime = 2000, duration = 5000}, 
        blip = 417, 
        color = 44, 
        name = 'WW', 
        label = 'Wigwam'
    },

    {
        enable = false, 
        coords = vector3(-1387.66, -682.78, 23.79), 
        heading = 180.17,
        bartender = "s_m_y_waiter_01",          
        idle = {lib = "anim@amb@clubhouse@bar@drink@base", anim = "idle_a_bartender"}, 
        pour = {lib = "anim@amb@clubhouse@bar@drink@two", anim = "two_bartender", attach = 'bar_b_attach', attachtime = 2000, duration = 5000}, 
        blip = 208, 
        color = 5, 
        name = 'THB', 
        label = 'Three Hawker Boys'
    },

    {
        enable = false, 
        coords = vector3(-3124.55, 548.1, 2.83), 
        heading = 276.02, 
        bartender = "a_m_y_beach_01",         
        idle = {lib = "anim@amb@clubhouse@bar@drink@base", anim = "idle_a_bartender"}, 
        pour = {lib = "anim@amb@clubhouse@bar@drink@two", anim = "two_bartender", attach = 'bar_b_attach', attachtime = 2000, duration = 5000}, 
        blip = 836, 
        color = 24, 
        name = 'OR', 
        label = 'Oasis Resort'
    },    

    {
        enable = false, 
        coords = vector3(-687.22, 5798.32, 16.33),
        heading = 63.69,  
        bartender = "a_f_o_salton_01",         
        idle = {lib = "anim@amb@clubhouse@bar@drink@base", anim = "idle_a_bartender"}, 
        pour = {lib = "anim@amb@clubhouse@bar@drink@two", anim = "two_bartender", attach = 'bar_b_attach', attachtime = 2000, duration = 5000}, 
        blip = 106, 
        color = 31, 
        name = 'BL', 
        label = 'Bayview Lodge'
    },
}

-- You can add your own buttons. All the input indexes that you add to array 
-- will be disabled to avoid using default GTA bindings when eating or drinking.

Config.Buttons = {
    left_mouse = { 24, 257, 69, 92, 346, 106, 142 },
    g_key = { 47, 58, 113, 183 },
    q_key = { 44 },
    k_key = { 311 },
    tilda = { 243 },
    one_key = { 157 },
    num7 = { 117 },
    f7 = { 168 }
}

Config.CancelScenarioButton = 289 -- F2 key

-- Change it, if you aren't satisfied with drunk screen effect.
-- There are three types of drunk effect - "realistic", "gta5" and "none"
-- If you'll set it to "none", there will be no screen effect or camera movement
-- when your character is drunk. 

Config.DrunkEffect = "realistic"

