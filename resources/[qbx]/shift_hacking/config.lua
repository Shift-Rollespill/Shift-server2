Config = {}

-- FruitOS-appen (maskinoppsettet `privat` i shift_fruitos har den).
Config.AppId = 'breach'

-- Antall USB-porter på laptopen (samme som Config.Portable.ports i shift_fruitos).
Config.Ports = 2

-- Breach-USB: hackeverktøyet. Én ladning brukes hver gang man bryter inn i et mål.
Config.Breach = {
    item = 'usb_breach',
    maxCharges = 5
}

-- VPN-nøkkel: mens den står i en port, gir hackingen mindre varme. Slites litt
-- for hver hack og er utbrent på 0 %.
Config.Vpn = {
    item = 'usb_vpn',
    heatFactor = 0.4,      -- varmen ganges med dette (0,4 = 60 % mindre)
    wearPerHack = 10       -- prosentpoeng levetid per hack
}

-- Varme (spor) per laptop, 0–100. Ligger i laptopens metadata, så den følger
-- laptopen (også om den blir stjålet). Faller av seg selv over tid.
Config.Heat = {
    max = 100,
    decayPerHour = 10,
    defaultGain = 15,      -- når et mål ikke sier noe annet
    failExtra = 10,        -- ekstra varme når en hack mislykkes
    alertAt = 70,          -- politiet varsles når varmen når hit
    alertCooldown = 600    -- sekunder mellom varsler for samme laptop
}

-- Politivarsel (ps-dispatch) ved laptopen.
Config.Dispatch = {
    jobs = { 'police' },
    code = '10-90',
    codeName = 'hacking',
    message = 'Mistenkelig nettverkstrafikk',
    description = 'Uvanlig datatrafikk sporet til en bærbar PC i området.',
    sprite = 521,
    color = 1,
    scale = 1.0,
    radius = 60.0,         -- varselet viser et område, ikke nøyaktig punkt
    length = 3
}

-- Logglinjer som lagres per laptop (vises i Logg-fanen).
Config.LogLength = 12
