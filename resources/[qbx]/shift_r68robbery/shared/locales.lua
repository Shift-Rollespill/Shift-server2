function Text(key, ...)
    local translation = Config.Locales[Config.Lang][key]
    if translation then
        return (translation):format(...)
    else
        return 'Not locale: ' .. key
    end
end

Config.title = "Route 68 Bank Robbery"

Config.Locales = {
    ['EN'] = {
        nocops = "Ikke nok politifolk",
        plantthermite = "Plasser thermitt",
        hackvaultpc = "Hack bankhvelv-PC",
        hackpanel = "Hack panel",
        drill = "Bor opp boksen",
        placedrill = "Plasser bor",
        grab = "Ta",
        cutglass = "Kutt glass",
        bankrobbery = "Route 68 Bank blir ranet!",
        doorlockmelted = "Dørlås har smeltet, døren er åpen!",
        vaultrobbery = "Banken kan ransakes igjen om: ",
        minutes = " minutter",
        overheated = "Boret overopphetet",
        nodrill = "Du har ikke med deg bor!",
        nousb = "Du har ikke USB til å hacke PC-en med!",
        nocutter = "Du har ikke plasmaskjærer!",
        nothermite = "Du har ikke thermitt med deg!",
        busy = "Du gjør noe annet!",
        cantdo = "Du kan ikke gjøre dette akkurat nå!",
        guards = "Vaktene laster noen av varene på lastebilen sin inne i garasjen, stopp dem!",
        cantcarry = "Du kan ikke bære mer!",
        noc4 = "Du har ikke C4",
        plantc4 = "Plasser C4",
        plantingc4 = "Plasserer C4",
        c4timer = "Tid til eksplosjon",
        inputfailed = "Du lukket input eller tid ikke valgt!",
        c4planted = "C4 plassert, tid til eksplosjon: ",
        countdown = "Sett tid til detonasjon",
        seconds = " sekunder",
        drillingvault = "Borer hvelvdør",
        vaultopen = "Dørlåssystem brutt, døren åpnes!",
        nothermal = "Du har ikke termisk bor!",
        --- Nytt
        doorunlocked = "Dør(er) låst opp",
        enablepanel3 = "Hack PC",
        enablingpanel3 = "Hacker sjefens PC",
        panel3enabled = "Panel 3 er aktivert, celle-døren til hvelvet er låst opp!",
        panel3notenabled = "Panel 3 er ikke aktivert",
        --- Discord webhook oversettelser
        hasstarted = "Har startet Route 68 Bank-ranet",
        safetydepositbox = "Fikk fra bankboks: ",
        goldtrolly = "Tok fra gulltralle: ",
        dirtymoney = "Stjal svart penger i beløp: ",
        cleanmoney = "Stjal hvite penger i beløp: ",
        Citizenid = "Borger-ID: ",
        Name = "Navn: ",
        vitrinereward = "Stjal fra utstillingsvindu: ",
    },
}
