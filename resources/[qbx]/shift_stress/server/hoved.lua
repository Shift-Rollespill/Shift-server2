--[[
    shift_stress - server/hoved.lua

    Eneste server-fil i ressursen. Inneholder:
    - Lagring/lesing av stress via qbx_core sin innebygde metadata.stress
      (klemmes og statebag-synkes allerede av qbx_core selv).
    - All validering/rate-limiting av eksterne kall (nettverks-events, eksporter).
    - Deteksjons-dispatcher for hendelser rapportert fra klienten.
    - Midlertidige modifikatorer (f.eks. fra shift_drugs).
    - Naturlig reduksjon + vedlikeholds-tikk.
    - Admin-kommandoer.
]]

-- ============================================================
-- TILSTAND (kun i minne - stress selv lever i qbx-metadata)
-- ============================================================

local SisteKampAktivitet = {}   -- [src] = GetGameTimer() for siste kamp-kategori hendelse
local SisteFarligHendelse = {}  -- [src] = GetGameTimer() for siste hendelse som skal blokkere naturlig reduksjon
local KategoriVindu = {}        -- [src] = { [kategori] = { start = ms, brukt = number } }
local Modifikatorer = {}        -- [src] = { [kilde] = { okning, reduksjon, effektStyrke, utlopMs } }
local SoneStatus = {}           -- [src] = referanse til en Config.TryggeOmrader-rad (eller ekstern sone)
local SisteNettverksKall = {}   -- [src] = { leggTil = ms, fjern = ms }

local TryggeOmraderPerNavn = {}
for _, sone in ipairs(Config.TryggeOmrader) do
    TryggeOmraderPerNavn[sone.navn] = sone
end

local KategoriForType = {
    skudd = 'kamp',
    skade = 'kamp',
    naerkamp = 'kamp',
    flereAngripere = 'kamp',
    kjoring_hastighet = 'kjoring',
    kjoring_kollisjon = 'kjoring',
    kjoring_travel = 'kjoring',
    kjoring_nestenulykke = 'kjoring',
    fall = 'valgfritt',
    lavHelse = 'valgfritt',
    langSprint = 'valgfritt',
    omringet = 'valgfritt',
}

local GrunnForType = {
    skudd = 'Skyting',
    skade = 'Tok skade i kamp',
    naerkamp = 'Nærkamp',
    flereAngripere = 'Flere angripere',
    kjoring_hastighet = 'Høy hastighet over tid',
    kjoring_kollisjon = 'Kraftig kollisjon',
    kjoring_travel = 'Kjøring mot trafikken',
    kjoring_nestenulykke = 'Nestenulykker på kort tid',
    fall = 'Fallskade',
    lavHelse = 'Lav helse over tid',
    langSprint = 'Langvarig sprint i kamp',
    omringet = 'Omringet av fiender',
}

-- ============================================================
-- SMÅ HJELPEFUNKSJONER
-- ============================================================

local function DebugPrint(format, ...)
    if not Config.Feilsoking.aktivert then return end
    print(('[shift_stress] ' .. format):format(...))
end

local function ErShiftDrugsAktiv()
    if not Config.ShiftDrugs.aktivert then return false end
    return GetResourceState(Config.ShiftDrugs.ressursnavn) == 'started'
end

--- "grunn" er en fri tekststreng valgt av den som kaller (se README - eksemplene
--- i oppgaven bruker både 'shift_drugs' og lengre beskrivelser som 'Effekt fra
--- shift_drugs'), så vi ser etter ressursnavnet som en delstreng i stedet for
--- eksakt match når vi avgjør om noe skal logges som shift_drugs-aktivitet.
local function GrunnNevnerShiftDrugs(grunn)
    return type(grunn) == 'string' and grunn:find(Config.ShiftDrugs.ressursnavn, 1, true) ~= nil
end

local function MaksPerMinuttForKategori(kategori)
    if kategori == 'kamp' then return Config.Kamp.maksStressPerMinutt end
    if kategori == 'kjoring' then return Config.FarligKjoring.maksStressPerMinutt end
    if kategori == 'valgfritt' then return Config.Valgfritt.maksStressPerMinutt end
    return nil
end

--- Klipper ønsket mengde ned til det som er igjen av kategoriens minutt-tak.
local function TillattMengdeForKategori(src, kategori, onsketMengde)
    local maksPerMinutt = MaksPerMinuttForKategori(kategori)
    if not maksPerMinutt then return onsketMengde end

    local vinduer = KategoriVindu[src]
    if not vinduer then
        vinduer = {}
        KategoriVindu[src] = vinduer
    end

    local naa = GetGameTimer()
    local vindu = vinduer[kategori]

    if not vindu or (naa - vindu.start) >= 60000 then
        vindu = { start = naa, brukt = 0 }
        vinduer[kategori] = vindu
    end

    local tilgjengelig = maksPerMinutt - vindu.brukt
    if tilgjengelig <= 0 then return 0 end

    local faktisk = math.min(onsketMengde, tilgjengelig)
    vindu.brukt = vindu.brukt + faktisk

    return faktisk
end

local function RenskModifikatorer(src)
    local mods = Modifikatorer[src]
    if not mods then return end

    local naa = GetGameTimer()

    for kilde, data in pairs(mods) do
        if naa >= data.utlopMs then
            mods[kilde] = nil
        end
    end
end

local function HentMultiplikator(src, felt)
    local mods = Modifikatorer[src]
    if not mods then return 1.0 end

    RenskModifikatorer(src)

    local multiplikator = 1.0
    for _, data in pairs(mods) do
        if data[felt] then
            multiplikator = multiplikator * data[felt]
        end
    end

    return multiplikator
end

local function OppdaterEffektStyrkeStatebag(src)
    local ply = Player(src)
    if not ply then return end

    ply.state:set('shift_stress_effektstyrke', HentMultiplikator(src, 'effektStyrke'), false)
end

local function ErSpillerIKamp(src)
    local sist = SisteKampAktivitet[src]
    if not sist then return false end

    return (GetGameTimer() - sist) < (Config.Kamp.kampSluttEtter * 1000)
end

-- ============================================================
-- KJERNEN: LES/SKRIV STRESS (via qbx_core sin metadata)
-- ============================================================

--- Leser stress fra qbx-metadata. Runder og klemmer defensivt - metadata.stress
--- er et delt Qbox-felt, så vi kan ikke garantere at KUN shift_stress noensinne
--- skriver til det (og all %d-formatering lenger ned krever et rent heltall).
local function HentStressServer(src)
    local verdi = exports.qbx_core:GetMetadata(src, 'stress')
    if not Funksjoner.ErGyldigTall(verdi) then return 0 end
    return Funksjoner.Avrund(Funksjoner.Clamp(verdi, 0, Config.MaksStress))
end

--- Setter en eksakt, ferdig utregnet verdi. Klemmer 0-100 og lagrer via qbx_core.
--- qbx_core synker selv verdien til spillerens statebag (playerState.stress),
--- som klienten vår (og shift_hud) lytter på - vi trenger ikke sende noe eget event her.
local function SettEksaktStress(src, nyVerdi, grunn)
    nyVerdi = Funksjoner.Avrund(Funksjoner.Clamp(nyVerdi, 0, Config.MaksStress))

    local gammel = HentStressServer(src)
    if nyVerdi == gammel then return gammel end

    exports.qbx_core:SetMetadata(src, 'stress', nyVerdi)

    DebugPrint('%s: stress %d -> %d (%s)', GetPlayerName(src) or tostring(src), gammel, nyVerdi, grunn or 'ukjent')

    return nyVerdi
end

--- Offentlig API - eksakt mengde, INGEN modifikatorer. Brukes av eksporter,
--- nettverks-events og adminkommandoer, som alle allerede har bestemt nøyaktig
--- hvor mye som skal endres.
local function LeggTilStress(src, mengde, grunn)
    if not Funksjoner.ErGyldigTall(mengde) or mengde < 0 then return HentStressServer(src) end

    SisteFarligHendelse[src] = GetGameTimer()

    return SettEksaktStress(src, HentStressServer(src) + mengde, grunn)
end

local function FjernStress(src, mengde, grunn)
    if not Funksjoner.ErGyldigTall(mengde) or mengde < 0 then return HentStressServer(src) end

    return SettEksaktStress(src, HentStressServer(src) - mengde, grunn)
end

local function SettStress(src, mengde, grunn)
    if not Funksjoner.ErGyldigTall(mengde) then return HentStressServer(src) end

    return SettEksaktStress(src, mengde, grunn)
end

--- Intern vei for hendelser oppdaget av klienten (skyting, kjøring, osv).
--- Her gjelder kategoriens minutt-tak, et absolutt pr-hendelse-tak, og
--- "økning"-modifikatoren fra ev. aktive modifikatorer (f.eks. shift_drugs).
local function LeggTilStressFraDeteksjon(src, mengde, grunn, kategori)
    if not Funksjoner.ErGyldigTall(mengde) or mengde <= 0 then return end

    -- Merk: "spilleren er i en farlig situasjon" oppdateres uansett om
    -- minutt-taket under gjør at selve stress-tillegget blir 0 - situasjonen
    -- er fortsatt like farlig selv om spilleren midlertidig er "utladet" for
    -- denne kategorien. Uten dette ville naturlig reduksjon kunne starte
    -- midt i en pågående kamp bare fordi kamp-taket var nådd.
    SisteFarligHendelse[src] = GetGameTimer()

    mengde = math.min(mengde, Config.Sikkerhet.maksPerHendelse)
    mengde = TillattMengdeForKategori(src, kategori, mengde)
    if mengde <= 0 then return end

    mengde = mengde * HentMultiplikator(src, 'okning')

    SettEksaktStress(src, HentStressServer(src) + mengde, grunn)
end

--- Naturlig reduksjon - egen vei siden denne SKAL bruke "reduksjon"-modifikatoren
--- og en ev. sone-multiplikator, i motsetning til det offentlige FjernStress-kallet.
local function KjorNaturligReduksjon(src)
    local mengde = Config.NaturligReduksjon.mengde * HentMultiplikator(src, 'reduksjon')

    local sone = SoneStatus[src]
    if sone and sone.raskereReduksjon and sone.reduksjonMultiplikator then
        mengde = mengde * sone.reduksjonMultiplikator
    end

    SettEksaktStress(src, HentStressServer(src) - mengde, 'Naturlig reduksjon')
end

-- ============================================================
-- MODIFIKATORER (f.eks. fra shift_drugs)
-- ============================================================

local function SettStressModifikator(src, kilde, data)
    if not Funksjoner.ErGyldigTall(src) or type(kilde) ~= 'string' or type(data) ~= 'table' then return false end

    Modifikatorer[src] = Modifikatorer[src] or {}
    Modifikatorer[src][kilde] = {
        okning = Funksjoner.ErGyldigTall(data.okning) and data.okning or 1.0,
        reduksjon = Funksjoner.ErGyldigTall(data.reduksjon) and data.reduksjon or 1.0,
        effektStyrke = Funksjoner.ErGyldigTall(data.effektStyrke) and data.effektStyrke or 1.0,
        utlopMs = GetGameTimer() + (Funksjoner.ErGyldigTall(data.varighet) and data.varighet or 60000),
    }

    OppdaterEffektStyrkeStatebag(src)

    if Config.ShiftDrugs.loggEndringer and kilde == Config.ShiftDrugs.ressursnavn then
        DebugPrint('Modifikator satt fra %s for %s', kilde, GetPlayerName(src) or tostring(src))
    end

    return true
end

local function FjernStressModifikator(src, kilde)
    local mods = Modifikatorer[src]
    if not mods then return end

    mods[kilde] = nil
    OppdaterEffektStyrkeStatebag(src)
end

local function SettRaskereReduksjon(src, aktiv, multiplikator)
    if aktiv then
        SoneStatus[src] = {
            navn = 'ekstern',
            raskereReduksjon = true,
            reduksjonMultiplikator = Funksjoner.ErGyldigTall(multiplikator) and multiplikator or 2.0,
        }
    else
        local gjeldende = SoneStatus[src]
        if gjeldende and gjeldende.navn == 'ekstern' then
            SoneStatus[src] = nil
        end
    end
end

-- ============================================================
-- EKSPORTER (server)
-- Merk: server-siden trenger en eksplisitt mottaker (source), i motsetning
-- til klient-eksportene som alltid gjelder "seg selv". Se README.
-- ============================================================

exports('LeggTilStress', function(source, mengde, grunn)
    return LeggTilStress(source, mengde, grunn)
end)

exports('FjernStress', function(source, mengde, grunn)
    return FjernStress(source, mengde, grunn)
end)

exports('HentStress', function(source)
    return HentStressServer(source)
end)

exports('SettStress', function(source, mengde, grunn)
    return SettStress(source, mengde, grunn)
end)

exports('SettStressModifikator', function(source, kilde, data)
    return SettStressModifikator(source, kilde, data)
end)

exports('FjernStressModifikator', function(source, kilde)
    return FjernStressModifikator(source, kilde)
end)

exports('SettRaskereReduksjon', function(source, aktiv, multiplikator)
    return SettRaskereReduksjon(source, aktiv, multiplikator)
end)

-- ============================================================
-- NETTVERKS-EVENTS - DEN OFFENTLIGE VEIEN (klient -> server)
-- Disse er nettverkssynlige og MÅ validere alt selv - en klient kan i
-- prinsippet kalle dem direkte uansett hva som skjer på klientsiden.
-- ============================================================

local function SjekkNettverksCooldown(src, nokkel)
    local tabell = SisteNettverksKall[src]
    if not tabell then
        tabell = {}
        SisteNettverksKall[src] = tabell
    end

    local naa = GetGameTimer()
    local sist = tabell[nokkel]

    if sist and (naa - sist) < Config.Sikkerhet.nettverkCooldownMs then
        return false
    end

    tabell[nokkel] = naa
    return true
end

RegisterNetEvent('shift_stress:server:leggTilStress', function(mengde, grunn)
    local src = source

    if not Funksjoner.ErGyldigTall(mengde) or mengde <= 0 then return end
    if type(grunn) ~= 'string' then grunn = 'Ukjent (nettverk)' end
    if not SjekkNettverksCooldown(src, 'leggTil') then return end

    mengde = math.min(mengde, Config.ShiftDrugs.maksEndringPerKall)

    LeggTilStress(src, mengde, grunn)

    if Config.ShiftDrugs.loggEndringer and GrunnNevnerShiftDrugs(grunn) then
        DebugPrint('Nettverkskall leggTilStress fra %s: %.2f (%s)', GetPlayerName(src) or tostring(src), mengde, grunn)
    end
end)

RegisterNetEvent('shift_stress:server:fjernStress', function(mengde, grunn)
    local src = source

    if not Funksjoner.ErGyldigTall(mengde) or mengde <= 0 then return end
    if type(grunn) ~= 'string' then grunn = 'Ukjent (nettverk)' end
    if not SjekkNettverksCooldown(src, 'fjern') then return end

    mengde = math.min(mengde, Config.ShiftDrugs.maksEndringPerKall)

    FjernStress(src, mengde, grunn)

    if Config.ShiftDrugs.loggEndringer and GrunnNevnerShiftDrugs(grunn) then
        DebugPrint('Nettverkskall fjernStress fra %s: %.2f (%s)', GetPlayerName(src) or tostring(src), mengde, grunn)
    end
end)

-- Gamle qb/qbx-HUD-event (hud:server:GainStress / RelieveStress). shift_vehiclekeys, shift_sit,
-- qbx_consumables, ps-buffs og wasabi_ambulance sender fortsatt disse; uten lytter ble
-- stresset fra dem aldri registrert. Samme validering og cooldown som de egne eventene.
RegisterNetEvent('hud:server:GainStress', function(mengde)
    local src = source

    if not Funksjoner.ErGyldigTall(mengde) or mengde <= 0 then return end
    if not SjekkNettverksCooldown(src, 'leggTilHud') then return end

    LeggTilStress(src, math.min(mengde, Config.ShiftDrugs.maksEndringPerKall), 'hud:server:GainStress')
end)

RegisterNetEvent('hud:server:RelieveStress', function(mengde)
    local src = source

    if not Funksjoner.ErGyldigTall(mengde) or mengde <= 0 then return end
    if not SjekkNettverksCooldown(src, 'fjernHud') then return end

    FjernStress(src, math.min(mengde, 100), 'hud:server:RelieveStress')
end)

-- ============================================================
-- INTERN DETEKSJON (rapportert av client/registrering.lua)
-- ============================================================

RegisterNetEvent('shift_stress:server:rapporterHendelse', function(hendelseType, mengde)
    local src = source

    local kategori = KategoriForType[hendelseType]
    if not kategori then return end
    if not Funksjoner.ErGyldigTall(mengde) or mengde <= 0 then return end

    -- Server stoler aldri blindt på at klienten selv sjekket konfigen.
    if kategori == 'kamp' and not Config.Kamp.aktivert then return end
    if kategori == 'kjoring' and not Config.FarligKjoring.aktivert then return end
    if hendelseType == 'lavHelse' and not Config.LavHelse.aktivert then return end
    if hendelseType == 'fall' and not Config.FallSkade.aktivert then return end
    if hendelseType == 'langSprint' and not Config.LangvarigSprint.aktivert then return end
    if hendelseType == 'omringet' and not Config.OmringetAvFiender.aktivert then return end

    if kategori == 'kamp' then
        SisteKampAktivitet[src] = GetGameTimer()
    end

    LeggTilStressFraDeteksjon(src, mengde, GrunnForType[hendelseType] or hendelseType, kategori)

    DebugPrint('Deteksjon "%s" fra %s: ønsket %.2f (kategori %s)', hendelseType, GetPlayerName(src) or tostring(src), mengde, kategori)
end)

RegisterNetEvent('shift_stress:server:settISone', function(sonenavn, aktiv)
    local src = source
    if type(sonenavn) ~= 'string' then return end

    local sone = TryggeOmraderPerNavn[sonenavn]
    if not sone then return end

    if aktiv then
        SoneStatus[src] = sone
    elseif SoneStatus[src] == sone then
        SoneStatus[src] = nil
    end
end)

-- ============================================================
-- SPILLER-LIVSSYKLUS
-- ============================================================

AddEventHandler('QBCore:Server:PlayerLoaded', function(player)
    local src = player.PlayerData.source
    SisteFarligHendelse[src] = nil
    SisteKampAktivitet[src] = nil

    DebugPrint('%s lastet inn med stress %d', GetPlayerName(src) or tostring(src), HentStressServer(src))
end)

AddEventHandler('playerDropped', function()
    local src = source

    SisteKampAktivitet[src] = nil
    SisteFarligHendelse[src] = nil
    KategoriVindu[src] = nil
    Modifikatorer[src] = nil
    SoneStatus[src] = nil
    SisteNettverksKall[src] = nil
end)

-- ============================================================
-- NATURLIG REDUKSJON + VEDLIKEHOLD (én delt tråd for alle spillere)
-- ============================================================

CreateThread(function()
    while true do
        local ventetid = math.max(Config.NaturligReduksjon.intervall * 1000, Config.Ytelse.minimumServerTickMs)
        Wait(ventetid)

        local naa = GetGameTimer()

        for _, playerId in ipairs(GetPlayers()) do
            local src = tonumber(playerId)
            if src then
                if Modifikatorer[src] then
                    RenskModifikatorer(src)
                    OppdaterEffektStyrkeStatebag(src) -- fanger opp modifikatorer som nettopp utløp av seg selv
                end

                local sisteFarlig = SisteFarligHendelse[src]
                local trygtLengeNok = (not sisteFarlig) or (naa - sisteFarlig) >= (Config.NaturligReduksjon.tryggTidForReduksjon * 1000)

                if trygtLengeNok and HentStressServer(src) > 0 then
                    KjorNaturligReduksjon(src)
                end
            end
        end
    end
end)

-- ============================================================
-- ADMINKOMMANDOER
-- ============================================================

local function HarAceTilgang(src, kommando)
    if src == 0 then return true end -- server-konsollen
    if IsPlayerAceAllowed(src, 'command.' .. kommando) then return true end

    TriggerClientEvent('ox_lib:notify', src, {
        title = locale('stress_tittel'),
        description = locale('admin_ingen_tilgang'),
        type = 'error',
    })

    return false
end

local function TilbakemeldingTilKonsollOgSpiller(src, tekst, type)
    print(('[shift_stress] %s'):format(tekst))

    if src ~= 0 then
        TriggerClientEvent('ox_lib:notify', src, {
            title = locale('stress_tittel'),
            description = tekst,
            type = type or 'inform',
        })
    end
end

local function HentGyldigMaal(src, args, kommando)
    local maal = tonumber(args[1])

    if not maal then
        TilbakemeldingTilKonsollOgSpiller(src, locale('admin_bruk_id_mengde', kommando), 'error')
        return nil
    end

    if not GetPlayerName(maal) then
        TilbakemeldingTilKonsollOgSpiller(src, locale('admin_fant_ikke_spiller', maal), 'error')
        return nil
    end

    return maal
end

RegisterCommand('settstress', function(src, args)
    if not HarAceTilgang(src, 'settstress') then return end

    local maal = HentGyldigMaal(src, args, 'settstress')
    if not maal then return end

    local mengde = tonumber(args[2])
    if not mengde then
        TilbakemeldingTilKonsollOgSpiller(src, locale('admin_bruk_settstress'), 'error')
        return
    end

    local ny = SettStress(maal, mengde, ('Admin (%s)'):format(GetPlayerName(src) or 'konsoll'))
    TilbakemeldingTilKonsollOgSpiller(src, locale('admin_satt', GetPlayerName(maal), ny), 'success')
end, false)

RegisterCommand('leggtilstress', function(src, args)
    if not HarAceTilgang(src, 'leggtilstress') then return end

    local maal = HentGyldigMaal(src, args, 'leggtilstress')
    if not maal then return end

    local mengde = tonumber(args[2])
    if not mengde or mengde < 0 then
        TilbakemeldingTilKonsollOgSpiller(src, locale('admin_bruk_leggtilstress'), 'error')
        return
    end

    local ny = LeggTilStress(maal, mengde, ('Admin (%s)'):format(GetPlayerName(src) or 'konsoll'))
    TilbakemeldingTilKonsollOgSpiller(src, locale('admin_lagt_til', GetPlayerName(maal), ny), 'success')
end, false)

RegisterCommand('fjernstress', function(src, args)
    if not HarAceTilgang(src, 'fjernstress') then return end

    local maal = HentGyldigMaal(src, args, 'fjernstress')
    if not maal then return end

    local mengde = tonumber(args[2])
    if not mengde or mengde < 0 then
        TilbakemeldingTilKonsollOgSpiller(src, locale('admin_bruk_fjernstress'), 'error')
        return
    end

    local ny = FjernStress(maal, mengde, ('Admin (%s)'):format(GetPlayerName(src) or 'konsoll'))
    TilbakemeldingTilKonsollOgSpiller(src, locale('admin_fjernet', GetPlayerName(maal), ny), 'success')
end, false)

RegisterCommand('sjekkstress', function(src, args)
    if not HarAceTilgang(src, 'sjekkstress') then return end

    local maal = tonumber(args[1]) or (src ~= 0 and src or nil)
    if not maal then
        TilbakemeldingTilKonsollOgSpiller(src, locale('admin_bruk_sjekkstress'), 'error')
        return
    end

    if not GetPlayerName(maal) then
        TilbakemeldingTilKonsollOgSpiller(src, locale('admin_fant_ikke_spiller', maal), 'error')
        return
    end

    print(('--- shift_stress: %s (%d) ---'):format(GetPlayerName(maal), maal))
    print(('Stress: %d / %d'):format(HentStressServer(maal), Config.MaksStress))
    print(('I aktiv kamp: %s'):format(tostring(ErSpillerIKamp(maal))))

    local sone = SoneStatus[maal]
    print(('Sone-status: %s'):format(sone and sone.navn or 'ingen'))

    local vinduer = KategoriVindu[maal]
    if vinduer then
        for kategori, vindu in pairs(vinduer) do
            print(('Kategori-vindu "%s": brukt %.1f siste minutt'):format(kategori, vindu.brukt))
        end
    end

    local mods = Modifikatorer[maal]
    if mods and next(mods) then
        for kilde, data in pairs(mods) do
            print(('Modifikator fra "%s": økning=%.2f reduksjon=%.2f effektstyrke=%.2f'):format(kilde, data.okning, data.reduksjon, data.effektStyrke))
        end
    else
        print('Ingen aktive modifikatorer')
    end

    print(('shift_drugs startet: %s'):format(tostring(ErShiftDrugsAktiv())))

    if src ~= 0 then
        TriggerClientEvent('ox_lib:notify', src, {
            title = locale('stress_tittel'),
            description = locale('admin_sjekk_resultat', GetPlayerName(maal), HentStressServer(maal)),
            type = 'inform',
        })
    end
end, false)
