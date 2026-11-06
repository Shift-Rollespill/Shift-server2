Config = {}

-- Hvor lang tid porten bruker på å gå opp/ned (ms)
-- Lyden er 6,8 sek. Lavere tall = raskere port
Config.moveTime = 5900

-- Modeller fra samy_shutters_pack (bla mellom dem med scrollhjulet under plassering)
Config.models = {
    'shutter_247', 'shutter_247_2', 'shutter_247_3', 'shutter_247_4',
    'shutter_ltd', 'shutter_ltd_2', 'shutter_ltd_3', 'shutter_ltd_4',
    'shutter_ltd_5', 'shutter_ltd_6', 'shutter_ltd_7', 'shutter_ltd_8',
    'shutter_liquorstore',
    'shutter_fleeca', 'shutter_fleeca_2', 'shutter_fleeca_3', 'shutter_fleeca_4',
    'shutter_bank_paleto', 'shutter_bank_paleto_2',
    'shutter_tattooshops', 'shutter_tattooshops_2', 'shutter_tattooshops_3',
}

-- Butikker med lik planløsning (nummer = rekkefølgen i shift_storerobbery/data/default.lua)
-- /shuttercopy <nr> kopierer portene fra én butikk til resten i samme gruppe
Config.storeGroups = {
    ['24/7'] = { 1, 2, 3, 4, 6, 7, 8, 9, 10 },
    ['LTD']  = { 5, 11, 12, 13, 14 },
}

-- Lyd (egen kopi i audiodirectory/)
Config.sound = {
    enabled = true,
    bank = 'audiodirectory/shutter',
    set = 'shift_shutters',
    name = 'shutters',
    range = 30.0,   -- hvor langt unna lyden høres (meter)
    onOpen = true,  -- sett til true for lyd også når porten går opp
}
