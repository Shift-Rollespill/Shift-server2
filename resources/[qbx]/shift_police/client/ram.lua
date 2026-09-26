-- Rambukk (WEAPON_BATTERINGRAM). Bryter opp ox_doorlock-dører uansett dørens egne
-- characters/groups/items/passcode-krav - se server/ram.lua for hvorfor det er trygt
-- (samme mønster som ox_doorlock-hooken i shift_accesscard, men her SKAL vi overstyre
-- fordi dette er tvungen inntrenging, ikke legitim tilgang).

local DICT <const> = 'anim@batteringram'
local WEAPON_HASH <const> = `WEAPON_BATTERINGRAM`
local ENTER_EXIT_MS <const> = 420 -- lengden på breach_enter/breach_exit, se README til Epixx1337/Battering-Ram

CreateThread(function()
    AddTextEntry('WT_BATRAM', 'Rambukk')
end)

local function loadDict(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do Wait(10) end
    return HasAnimDictLoaded(dict)
end

--- Spiller av breach_enter -> breach_loop (i `loopDuration` ms) -> breach_exit, nøyaktig som
--- README-en til Epixx1337/Battering-Ram anbefaler. `loopDuration` bør være et helt multiplum
--- av 1000ms slik at loopen ender pa rekylen istedenfor midt i et slag.
--- `token` sjekkes mellom hvert steg - avbrytes progressbaren (spilleren trykker X) mens denne
--- fremdeles venter, skal den ALDRI tvinge på flere anim-segmenter senere. Uten dette ville
--- f.eks. breach_exit kunne dukke opp flere sekunder etter avbrytelse, mens spilleren allerede
--- har gått videre til noe annet - en frakoblet, umotivert animasjon som ødelegger rollespillet.
local function playBreach(loopDuration, token)
    if not loadDict(DICT) then return end

    local ped = cache.ped
    TaskPlayAnim(ped, DICT, 'breach_enter', 8.0, -8.0, -1, 0, 0.0, false, false, false)
    Wait(ENTER_EXIT_MS)
    if token.cancelled then return end

    TaskPlayAnim(ped, DICT, 'breach_loop', 8.0, -8.0, -1, 1, 0.0, false, false, false)
    Wait(loopDuration)
    if token.cancelled then return end

    TaskPlayAnim(ped, DICT, 'breach_exit', 8.0, -8.0, -1, 0, 0.0, false, false, false)
    Wait(ENTER_EXIT_MS)
end

-- Lyd hentet fra et kjent battering ram-script (az_beranidlo) - ekte heist-DLC-lyd laget
-- nettopp for å knuse en lås/port, istedenfor å gjette på et tilfeldig native-lydnavn selv.
local RAM_SOUND_SET <const> = 'DLC_HEISTS_ORNATE_BANK_FINALE_SOUNDS'
local RAM_SOUND_NAME <const> = 'Gate_Lock_Break'

--- Lyd + partikkeleffekt når døren faktisk ryker opp. Kjøres for alle i nærheten (server
--- broadcaster til alle, naturlig avstandsfall via de posisjonerte nativene) - ikke bare
--- den som svinger rambukken.
local function playBreachEffects(coords)
    UseParticleFxAssetNextCall('core')
    StartParticleFxNonLoopedAtCoord('ent_dst_wood_board', coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 1.2, false, false, false)
    PlaySoundFromCoord(-1, RAM_SOUND_NAME, coords.x, coords.y, coords.z, RAM_SOUND_SET, true, 50, false)
end

-- Døren tvinges IKKE lenger fysisk vidåpen - kun låst opp (som en vanlig ulåst dør, dyttbar for
-- hånd). Forsøk med DoorSystemSetOpenRatio/SetAutomaticRate/state-4 ga upålitelig oppførsel
-- (svingte bare opp ved fysisk kollisjon, ikke med en gang), så det er fjernet igjen.
RegisterNetEvent('shift_police:ram:breached', function(data)
    playBreachEffects(vector3(data.coords.x, data.coords.y, data.coords.z))
end)

--- Snur spilleren 90° på dørens retning før slaget - anim@batteringram er laget for at ramme-
--- laget skal stå på TVERS av døren og svinge inn fra siden, ikke rett forfra.
--- Retning->heading-formelen er samme verifiserte formel som server/main.lua (spikermatte-
--- rotasjonen) allerede bruker - GetHeadingFromVector_2D finnes ikke som native, det var feil.
local function faceDoorSideways(doorCoords)
    local ped = cache.ped
    local pedCoords = GetEntityCoords(ped)
    local dir = doorCoords - pedCoords
    local headingToDoor = math.deg(math.atan(dir.y, dir.x)) + 90.0

    SetEntityHeading(ped, (headingToDoor + 90.0) % 360.0)
end

local busy = false

local function attemptBreach(door)
    if busy or cache.vehicle then return end
    busy = true

    if door.coords then
        faceDoorSideways(vector3(door.coords.x, door.coords.y, door.coords.z))
    end

    local loopDuration = Config.BatteringRam.hitDuration
    -- progressbaren MÅ vare like lenge som hele enter+loop+exit-sekvensen, ellers kutter
    -- ClearPedTasks animasjonen midt i loopen før breach_exit rekker å spille.
    local totalDuration = loopDuration + (ENTER_EXIT_MS * 2)
    local token = { cancelled = false }

    CreateThread(function() playBreach(loopDuration, token) end)

    local completed = lib.progressBar({
        duration = totalDuration,
        label = 'Bryter opp døren',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true, sprint = true, mouse = false },
    })

    token.cancelled = not completed
    ClearPedTasks(cache.ped)

    if completed then
        TriggerServerEvent('shift_police:ram:hit', door.id)
    end

    busy = false
end

-- addGlobalObject uten noen entity/statebag-avhengighet (inspirert av et delt qbx_stormram-
-- utdrag) - canInteract bryr seg ikke om HVILKET objekt som faktisk ble truffet av sikte-
-- strålen, den sjekker bare exports.ox_doorlock:getClosestDoor() (ren avstandsbasert, samme
-- som ox_doorlock selv bruker til sin E-tast). Så lenge spilleren ser på ET ELLER ANNET objekt
-- (typisk selve døren) mens en låst dør er nærmest, dukker alternativet opp. Ingen sone/sirkel,
-- og ingen avhengighet av at ox_doorlock klarer å knytte en entity til akkurat denne døren.
exports.ox_target:addGlobalObject({
    {
        name = 'shift_police:ram',
        icon = 'fa-solid fa-hammer',
        label = 'Bryt opp',
        distance = Config.BatteringRam.maxReach,
        canInteract = function()
            if busy or cache.vehicle or cache.weapon ~= WEAPON_HASH then return false end

            local door = exports.ox_doorlock:getClosestDoor()
            return door ~= nil and door.state == 1 and door.distance and door.distance <= Config.BatteringRam.maxReach
        end,
        onSelect = function()
            local door = exports.ox_doorlock:getClosestDoor()
            if door then attemptBreach(door) end
        end
    }
})
