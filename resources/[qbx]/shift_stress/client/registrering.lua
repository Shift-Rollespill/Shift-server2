--[[
    shift_stress - client/registrering.lua

    All situasjons-deteksjon: skyting, nærkamp, det å ta skade, farlig
    kjøring, og de valgfrie ekstra-kildene. Sender bare SMÅ, ferdig
    utregnede mengder til serveren - serveren har uansett siste ord
    (minutt-tak, absolutt pr-hendelse-tak, klemming 0-100).
]]

-- ============================================================
-- TILSTAND
-- ============================================================

local suppresjonsTeller = { skyting = 0, naerkamp = 0 }
local aktivRaskSone = nil

local skuddGruppeStart = nil
local skuddGruppeSisteSkudd = nil
local skuddGruppeSliceTeller = 0

local sisteLokaltKampTidspunkt = 0
local omringetSisteTick = 0
local flereAngripereSisteTick = 0

local lavHelseStart = nil
local lavHelseSisteTick = 0

local sprintStart = nil
local sprintSisteTick = 0

local fallerNaa = false
local helseVedFallStart = nil

local hastighetOverGrenseStart = nil
local hastighetSliceTeller = 0
local motTrafikkStart = nil
local sisteHastighet = 0.0
local sisteKarosseriHelse = nil
local nestenulykkeTidspunkter = {}

local unarmedHash = GetHashKey('WEAPON_UNARMED')
local meleeGroupHash = GetHashKey('GROUP_MELEE')

-- ============================================================
-- SMÅ HJELPEFUNKSJONER
-- ============================================================

local function RapporterHendelse(hendelseType, mengde)
    if not mengde or mengde <= 0 then return end
    TriggerServerEvent('shift_stress:server:rapporterHendelse', hendelseType, mengde)
end

local function MarkerLokalKampAktivitet()
    sisteLokaltKampTidspunkt = GetGameTimer()
end

local function ErLokaltIKamp()
    return (GetGameTimer() - sisteLokaltKampTidspunkt) < (Config.Kamp.kampSluttEtter * 1000)
end

local function ErNaerkampVaapen(vaapenHash)
    return GetWeapontypeGroup(vaapenHash) == meleeGroupHash
end

--- Grov, bevisst enkel teller: det finnes ikke noe fiende/venn-system å bygge
--- videre på her, så vi teller alle personer i nærheten. Brukes kun mens
--- spilleren allerede er i (eller nylig var i) en farlig situasjon.
local function TellNaerePersoner(radius)
    local spillerKoord = GetEntityCoords(cache.ped)
    local antall = 0

    for _, ped in ipairs(GetGamePool('CPed')) do
        if ped ~= cache.ped and DoesEntityExist(ped) and not IsPedDeadOrDying(ped, true) then
            if #(spillerKoord - GetEntityCoords(ped)) <= radius then
                antall = antall + 1
            end
        end
    end

    return antall
end

--- Den minst sikre sjekken i hele ressursen (uvanlig native, få gode
--- referanser å bekrefte parameterrekkefølgen mot) - pakket i pcall slik at
--- en ev. feil bare deaktiverer akkurat denne funksjonen, ikke hele tråden.
local function SjekkKjorerMotTrafikk(veh)
    local koord = GetEntityCoords(veh)
    local heading = GetEntityHeading(veh)

    local ok, funnet, _, nodeHeading = pcall(GetClosestVehicleNodeWithHeading, koord.x, koord.y, koord.z, 1, 3.0, 0)
    if not ok or not funnet then return false end

    local diff = math.abs(((heading - nodeHeading + 180) % 360) - 180)
    return diff > 120
end

local function RegistrerSkudd()
    local naa = GetGameTimer()

    if not skuddGruppeStart or (naa - (skuddGruppeSisteSkudd or 0)) > (Config.Kamp.skuddCooldown * 1000) then
        skuddGruppeStart = naa
        skuddGruppeSisteSkudd = naa
        skuddGruppeSliceTeller = 0
        MarkerLokalKampAktivitet()
        RapporterHendelse('skudd', Config.Kamp.stressForsteSkudd)
        return
    end

    skuddGruppeSisteSkudd = naa
    MarkerLokalKampAktivitet()

    local forventedeSlices = math.floor((naa - skuddGruppeStart) / (Config.Kamp.skuddCooldown * 1000))
    if forventedeSlices > skuddGruppeSliceTeller then
        local nySlices = forventedeSlices - skuddGruppeSliceTeller
        skuddGruppeSliceTeller = forventedeSlices
        RapporterHendelse('skudd', Config.Kamp.stressPerSkuddgruppe * nySlices)
    end
end

-- ============================================================
-- TRYGGE OMRÅDER (ox_lib zones)
-- ============================================================

CreateThread(function()
    for _, sone in ipairs(Config.TryggeOmrader) do
        local function OnEnter()
            if sone.deaktiverSkyting then
                suppresjonsTeller.skyting = suppresjonsTeller.skyting + 1
            end

            if sone.deaktiverNaerkamp then
                suppresjonsTeller.naerkamp = suppresjonsTeller.naerkamp + 1
            end

            if sone.raskereReduksjon then
                aktivRaskSone = sone.navn
                TriggerServerEvent('shift_stress:server:settISone', sone.navn, true)
            end
        end

        local function OnExit()
            if sone.deaktiverSkyting then
                suppresjonsTeller.skyting = math.max(0, suppresjonsTeller.skyting - 1)
            end

            if sone.deaktiverNaerkamp then
                suppresjonsTeller.naerkamp = math.max(0, suppresjonsTeller.naerkamp - 1)
            end

            if sone.raskereReduksjon and aktivRaskSone == sone.navn then
                aktivRaskSone = nil
                TriggerServerEvent('shift_stress:server:settISone', sone.navn, false)
            end
        end

        if sone.type == 'boks' then
            lib.zones.box({
                coords = sone.koordinater,
                size = sone.storrelse or vector3(10.0, 10.0, 4.0),
                rotation = sone.rotasjon or 0.0,
                onEnter = OnEnter,
                onExit = OnExit,
            })
        elseif sone.type == 'poly' then
            lib.zones.poly({
                points = sone.punkter,
                thickness = sone.tykkelse or 4,
                onEnter = OnEnter,
                onExit = OnExit,
            })
        else -- 'sfaere' er standard
            lib.zones.sphere({
                coords = sone.koordinater,
                radius = sone.radius or 10.0,
                onEnter = OnEnter,
                onExit = OnExit,
            })
        end
    end
end)

-- ============================================================
-- SKADE (gameEventTriggered)
-- ============================================================

local sisteSkadeTid = 0

AddEventHandler('gameEventTriggered', function(navn, args)
    if navn ~= 'CEventNetworkEntityDamage' then return end
    if not Config.Kamp.aktivert then return end

    local offer, angriper = args[1], args[2]

    if offer ~= cache.ped then return end
    if not angriper or angriper == 0 or angriper == cache.ped then return end
    if not IsEntityAPed(angriper) then return end

    local naa = GetGameTimer()
    if (naa - sisteSkadeTid) < 500 then return end -- debounce mot fler-tick-treff fra samme smell
    sisteSkadeTid = naa

    MarkerLokalKampAktivitet()
    RapporterHendelse('skade', Config.Kamp.stressVedSkade)
end)

-- ============================================================
-- SKYTING + NÆRKAMP (én delt, adaptiv sløyfe)
-- ============================================================

CreateThread(function()
    while true do
        local sleep = Config.Ytelse.skytingTickInaktiv

        if Config.Kamp.aktivert and cache.ped and not IsPedDeadOrDying(cache.ped, true) and not cache.vehicle then
            local vaapen = GetSelectedPedWeapon(cache.ped)

            if vaapen and vaapen ~= unarmedHash then
                sleep = Config.Ytelse.skytingTickAktiv

                if suppresjonsTeller.skyting == 0 and IsPedShooting(cache.ped) then
                    RegistrerSkudd()
                end
            end

            if (vaapen == unarmedHash or (vaapen and ErNaerkampVaapen(vaapen))) then
                sleep = math.min(sleep, Config.Ytelse.skytingTickAktiv)

                if suppresjonsTeller.naerkamp == 0 and (IsControlJustPressed(0, 140) or IsControlJustPressed(0, 141) or IsControlJustPressed(0, 142)) then
                    MarkerLokalKampAktivitet()
                    RapporterHendelse('naerkamp', Config.Kamp.stressPerNaerkampTreff)
                end
            end
        end

        Wait(sleep)
    end
end)

-- ============================================================
-- VANLIGE SITUASJONSSJEKKER (helse, sprint, fall, angripere/omringet)
-- ============================================================

CreateThread(function()
    while true do
        Wait(Config.Ytelse.sjekkIntervall)

        if not cache.ped or IsPedDeadOrDying(cache.ped, true) then goto neste end

        -- Flere angripere (del av kamp-systemet, kun mens spilleren nylig var i kamp)
        if Config.Kamp.aktivert and ErLokaltIKamp() then
            local naaFlere = GetGameTimer()

            if (naaFlere - flereAngripereSisteTick) >= (Config.Kamp.flereAngripereIntervallSekunder * 1000) then
                if TellNaerePersoner(Config.Kamp.fiendtligAvstand) > 1 then
                    flereAngripereSisteTick = naaFlere
                    RapporterHendelse('flereAngripere', Config.Kamp.stressEkstraPerAngriper)
                end
            end
        end

        -- Omringet av fiender (helt uavhengig valgfri kilde)
        if Config.OmringetAvFiender.aktivert then
            local naa = GetGameTimer()

            if (naa - omringetSisteTick) >= (Config.OmringetAvFiender.intervallSekunder * 1000) then
                if TellNaerePersoner(Config.OmringetAvFiender.radius) >= Config.OmringetAvFiender.antallForTrigger then
                    omringetSisteTick = naa
                    RapporterHendelse('omringet', Config.OmringetAvFiender.stressPerIntervall)
                end
            end
        end

        -- Lav helse over tid
        if Config.LavHelse.aktivert then
            local helse = GetEntityHealth(cache.ped) - 100
            local naa = GetGameTimer()

            if helse > 0 and helse <= Config.LavHelse.helseterskel then
                if not lavHelseStart then lavHelseStart = naa end

                if (naa - lavHelseStart) >= (Config.LavHelse.tidForStress * 1000) and (naa - lavHelseSisteTick) >= (Config.LavHelse.tidForStress * 1000) then
                    lavHelseSisteTick = naa
                    RapporterHendelse('lavHelse', Config.LavHelse.stressPerIntervall)
                end
            else
                lavHelseStart = nil
            end
        end

        -- Langvarig sprint MENS spilleren er i kamp
        if Config.LangvarigSprint.aktivert then
            local naa = GetGameTimer()

            if ErLokaltIKamp() and IsPedSprinting(cache.ped) then
                if not sprintStart then sprintStart = naa end

                if (naa - sprintStart) >= (Config.LangvarigSprint.minimumTidSekunder * 1000) and (naa - sprintSisteTick) >= (Config.LangvarigSprint.intervallSekunder * 1000) then
                    sprintSisteTick = naa
                    RapporterHendelse('langSprint', Config.LangvarigSprint.stressPerIntervall)
                end
            else
                sprintStart = nil
            end
        end

        -- Fallskade
        if Config.FallSkade.aktivert then
            local fallerNaaSjekk = IsPedFalling(cache.ped) or IsPedRagdoll(cache.ped)

            if fallerNaaSjekk and not fallerNaa then
                fallerNaa = true
                helseVedFallStart = GetEntityHealth(cache.ped)
            elseif not fallerNaaSjekk and fallerNaa then
                fallerNaa = false
                local tapt = (helseVedFallStart or 0) - GetEntityHealth(cache.ped)

                if tapt >= Config.FallSkade.minimumSkade then
                    local mengde = Funksjoner.Clamp((tapt / 20) * Config.FallSkade.stressPerFall, 0, Config.FallSkade.stressMaksPerFall)
                    RapporterHendelse('fall', mengde)
                end
            end
        end

        ::neste::
    end
end)

-- ============================================================
-- FARLIG KJØRING (kun mens spilleren selv kjører)
-- ============================================================

CreateThread(function()
    while true do
        Wait(Config.Ytelse.sjekkIntervall)

        if not (Config.FarligKjoring.aktivert and cache.vehicle and cache.seat == -1) then
            hastighetOverGrenseStart = nil
            hastighetSliceTeller = 0
            motTrafikkStart = nil
            sisteHastighet = 0.0
            sisteKarosseriHelse = nil
            nestenulykkeTidspunkter = {}
            goto neste
        end

        do
            local veh = cache.vehicle
            local naa = GetGameTimer()
            local hastighet = GetEntitySpeed(veh) * 3.6
            local karosseriHelse = GetVehicleBodyHealth(veh)

            -- Høy hastighet over tid
            if Config.FarligKjoring.hastighetAktivert then
                if hastighet >= Config.FarligKjoring.minimumHastighet then
                    if not hastighetOverGrenseStart then hastighetOverGrenseStart = naa end

                    local forventet = math.floor((naa - hastighetOverGrenseStart) / (Config.FarligKjoring.tidForStress * 1000))
                    if forventet > hastighetSliceTeller then
                        hastighetSliceTeller = forventet
                        RapporterHendelse('kjoring_hastighet', Config.FarligKjoring.stressPerIntervall)
                    end
                else
                    hastighetOverGrenseStart = nil
                    hastighetSliceTeller = 0
                end
            end

            -- Kraftig kollisjon (stort fall i karosseri-helse i høy fart)
            if Config.FarligKjoring.kollisjonAktivert and sisteKarosseriHelse then
                if (sisteKarosseriHelse - karosseriHelse) >= Config.FarligKjoring.kollisjonHelseterskel
                    and sisteHastighet >= Config.FarligKjoring.kollisjonMinimumHastighet then
                    local mengde = Funksjoner.TilfeldigMellom(Config.FarligKjoring.stressMinKollisjon, Config.FarligKjoring.stressMaksKollisjon)
                    RapporterHendelse('kjoring_kollisjon', mengde)
                end
            end

            -- Nestenulykker: brått fartsfall siden forrige sjekk, uten at karosseriet tok stryk
            if Config.FarligKjoring.nestenulykkerAktivert then
                local fartsfall = sisteHastighet - hastighet
                local karosseriUendret = (not sisteKarosseriHelse) or (sisteKarosseriHelse - karosseriHelse) < 5

                if fartsfall >= Config.FarligKjoring.nestenulykkeFartsfallKmt and karosseriUendret then
                    table.insert(nestenulykkeTidspunkter, naa)

                    for i = #nestenulykkeTidspunkter, 1, -1 do
                        if (naa - nestenulykkeTidspunkter[i]) > (Config.FarligKjoring.nestenulykkerVindu * 1000) then
                            table.remove(nestenulykkeTidspunkter, i)
                        end
                    end

                    if #nestenulykkeTidspunkter >= Config.FarligKjoring.nestenulykkerForStress then
                        nestenulykkeTidspunkter = {}
                        RapporterHendelse('kjoring_nestenulykke', Config.FarligKjoring.stressPerNestenulykkeSerie)
                    end
                end
            end

            -- Kjøring mot trafikken
            if Config.FarligKjoring.motTrafikkAktivert and hastighet > 20.0 then
                if SjekkKjorerMotTrafikk(veh) then
                    if not motTrafikkStart then motTrafikkStart = naa end

                    if (naa - motTrafikkStart) >= (Config.FarligKjoring.tidMotTrafikkForStress * 1000) then
                        motTrafikkStart = naa
                        RapporterHendelse('kjoring_travel', Config.FarligKjoring.stressMotTrafikk)
                    end
                else
                    motTrafikkStart = nil
                end
            end

            sisteHastighet = hastighet
            sisteKarosseriHelse = karosseriHelse
        end

        ::neste::
    end
end)
