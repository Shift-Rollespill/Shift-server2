Config = {}

-- Logoen øverst til høyre (to linjer).
Config.Brand = 'Escalera'
Config.BrandSub = 'RENT-A-CAR'

-- Tekstene i appen. Bytt til engelsk her om dere vil (VEHICLE / RENTALS osv.).
Config.Text = {
    titleSmall = 'Kjøretøy',
    title = 'Utleie',
    search = 'Søk',
    section = 'Ledige kjøretøy',
    perDay = '/døgn',
    rent = 'Lei nå',
    move = 'Flytt',
    select = 'Velg',
    close = 'Lukk',
    days = 'Antall døgn',
    total = 'Totalt',
    cancel = 'Avbryt',
    empty = 'Ingen kjøretøy passer søket.',
    rentCost = 'Leie',
    deposit = 'Depositum',
    payment = 'Betaling',
    bank = 'Bank',
    cash = 'Kontant',
    myRentals = 'Mine leiebiler',
    left = 'igjen',
    fetch = 'Hent bilen',
    locate = 'Vis på kart',
    inGarage = 'I garasjen',
    impounded = 'Tauet inn'
}

-- Maskinoppsettene i shift_fruitos/config.lua som er utleietabletter. Katalogen
-- hentes allerede mens man setter seg ved dem, så den vises raskere.
Config.TabletProfiles = { bilutleie = true }

-- Pris: %s byttes med beløpet.
Config.PriceFormat = '%s kr'

-- Bilene som kan leies. model = spawnnavn, price = kroner per døgn.
-- Rekkefølgen her er rekkefølgen i appen. image = egen bilde-URL (valgfri).
Config.Vehicles = {
    { model = 'prairie',  label = 'Prairie',  price = 500 },
    { model = 'seminole', label = 'Seminole', price = 300 },
    { model = 'oracle',   label = 'Oracle',   price = 500 },
    { model = 'blista',   label = 'Blista',   price = 200 },
    { model = 'ingot',    label = 'Ingot',    price = 200 }
}

-- Hvor mange døgn man kan leie om gangen. Ett døgn = 24 timer i virkeligheten.
Config.MaxDays = 7
Config.DaySeconds = 24 * 60 * 60

-- Depositum (kr) som betales i tillegg og kommer tilbake når bilen leveres.
-- Skader trekkes fra. Leveres ikke bilen før tiden er ute, eller blir den
-- ødelagt, beholdes depositumet. En bil kan ha eget depositum (deposit = …).
Config.Deposit = 1000

-- Hvor mange leiebiler en spiller kan ha samtidig.
Config.MaxActiveRentals = 1

-- Skiltet på leiebilene, som et norsk skilt: «LI 12345» (bokstaver, mellomrom,
-- tall; maks 8 tegn totalt). Eldre leiebiler med «LEIE1234» virker fortsatt.
Config.PlatePrefix = 'LI'

-- Varsel før leietiden er ute (sekunder før).
Config.WarnBefore = { 30 * 60, 5 * 60 }

-- Parkeringsplassene der leiebilene settes ut lagres med /utleieplass i
-- spillet (admin). Bilen settes på den ledige plassen nærmest tabletten,
-- innenfor denne avstanden (meter).
Config.SpotRadius = 150.0

-- Ingen andre biler innenfor denne avstanden (meter) = plassen er ledig.
Config.SpotClearance = 2.5

-- Blips på kartet for utleiekontorene. sprite/color: se
-- https://docs.fivem.net/docs/game-references/blips/
Config.Blips = {
    { label = 'Escalera Rent-A-Car', coords = vec3(-899.382, -2335.23, 6.708), sprite = 225, color = 5, scale = 0.8 }
}

-- Velkomstboksen som vises første gang man setter seg bak rattet i leiebilen.
-- {label}, {plate}, {deposit}, {time} byttes ut. Seconds = hvor lenge den vises.
Config.Welcome = {
    enabled = true,
    seconds = 16,
    title = 'Velkommen!',
    intro = 'Takk for at du leier hos oss. Her er det viktigste:',
    points = {
        { icon = 'clock', title = 'Leietid', text = 'Bilen må leveres innen {time}. Du får varsel 30 og 5 minutter før.' },
        { icon = 'key', title = 'Lever hvor som helst', text = 'Gå ut av bilen og velg «Lever leiebil» på den. Du trenger ikke kjøre tilbake hit.' },
        { icon = 'shield', title = 'Depositum {deposit}', text = 'Du får det tilbake når bilen leveres. Skader trekkes fra.' },
        { icon = 'alert', title = 'Ikke levert eller ødelagt', text = 'Leveres ikke bilen i tide, eller blir den ødelagt, beholdes depositumet.' }
    },
    footer = 'God tur!'
}

-- Bilbilder: først uz_AutoShot (samme som shift_bilkjop), så FiveM sine
-- bilder av GTA-bilene (%s = modellnavn). Sett FallbackImageUrl = false for å slå av.
Config.VehicleImageProvider = { enabled = true, resource = 'uz_AutoShot' }
Config.FallbackImageUrl = false -- bare bilder fra Vehicle Studio
