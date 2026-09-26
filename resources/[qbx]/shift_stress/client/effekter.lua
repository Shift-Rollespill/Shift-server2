--[[
    shift_stress - client/effekter.lua

    Korte, tilfeldige og sjeldne effekter basert på gjeldende stressnivå.
    Ingenting her skal kunne ta kontrollen fra spilleren eller gjøre spillet
    vanskelig å spille - kun lyd, en anelse kamerarysting og en mild post-fx.

    Merk om lyd-/post-fx-navn: disse er valgt med rimelig, men ikke 100 %
    bekreftet, sikkerhet (ingen live spillklient tilgjengelig for å teste i
    denne økten). Feiler et lyd- eller effektnavn er det trygt - natives for
    lyd/post-fx feiler stille i FiveM i stedet for å krasje - men se README
    for hvordan man bytter dem ut i config.lua om noe ikke høres/ser riktig ut.
]]

local nesteEffektTid = {}

local function SpillEffekt(terskel)
    local styrke = HentEffektStyrke()

    if terskel.lyd then
        PlaySoundFrontend(-1, terskel.lydNavn, terskel.lydSett, true)
    end

    if terskel.kameraSkjelv then
        ShakeGameplayCam(terskel.skjelvType, terskel.skjelvStyrke * styrke)
        SetTimeout(terskel.skjelvVarighetMs, function()
            StopGameplayCamShaking(false)
        end)
    end

    if terskel.postFx then
        AnimpostfxPlay(terskel.postFxNavn, 0, false)
        SetTimeout(terskel.postFxVarighetMs, function()
            AnimpostfxStop(terskel.postFxNavn)
        end)
    end

    if Config.Feilsoking.aktivert then
        print(('[shift_stress] Spilte effekt for terskel %d-%d (effektstyrke %.2f)'):format(terskel.min, terskel.maks, styrke))
    end
end

CreateThread(function()
    while true do
        local stress = HentGjeldendeStress()
        local terskel = Funksjoner.HentTerskel(stress)

        if not terskel then
            Wait(2000)
            goto neste
        end

        do
            local naa = GetGameTimer()
            local neste = nesteEffektTid[terskel]

            if not neste then
                neste = naa + Funksjoner.TilfeldigMellom(terskel.intervallMinMs, terskel.intervallMaksMs)
                nesteEffektTid[terskel] = neste
            elseif naa >= neste then
                SpillEffekt(terskel)
                nesteEffektTid[terskel] = naa + Funksjoner.TilfeldigMellom(terskel.intervallMinMs, terskel.intervallMaksMs)
            end
        end

        Wait(1000)

        ::neste::
    end
end)
