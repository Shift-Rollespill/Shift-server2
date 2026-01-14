Config = Config or {}

Config.UsingPsHousing = false
Config.UsingDefaultQBApartments = false
Config.UsingNoLagProperties = false
Config.OnlyShowOnDuty = true

-- RECOMMENDED Fivemerr Images. DOES NOT EXPIRE. 
-- YOU NEED TO SET THIS UP FOLLOW INSTRUCTIONS BELOW.
-- Documents: https://docs.fivemerr.com/integrations/mdt-scripts/ps-mdt
Config.FivemerrMugShot = true

-- Discord webhook for images. NOT RECOMMENDED, IMAGES EXPIRE.
Config.MugShotWebhook = true
Config.UseCQCMugshot = true

-- Front, Back Side. Use 4 for both sides, we recommend leaving at 1 for default.
Config.MugPhotos = 1

-- If set to true = Fine gets automatically removed from bank automatically charging the player.
-- If set to false = The fine gets sent as an Invoice to their phone and it us to the player to pay for it, can remain unpaid and ignored.
Config.BillVariation = true

-- If set to false (default) = The fine amount is just being removed from the player's bank account
-- If set to true = The fine amount is beeing added to the society account after being removed from the player's bank account
Config.QBBankingUse = false

-- Set up your inventory to automatically retrieve images when a weapon is registered at a weapon shop or self-registered.
-- If you're utilizing lj-inventory's latest version from GitHub, no further modifications are necessary. 
-- However, if you're using a different inventory system, please refer to the "Inventory Edit | Automatic Add Weapons with images" section in ps-mdt's README.
Config.InventoryForWeaponsImages = "ox_inventory"

-- Only compatible with ox_inventory
Config.RegisterWeaponsAutomatically = true

-- Set to true to register all weapons that are added via AddItem in ox_inventory
Config.RegisterCreatedWeapons = true

-- "LegacyFuel", "lj-fuel", "ps-fuel"
Config.Fuel = "cdn-fuel"

-- Google Docs Link
Config.sopLink = {
    ['police'] = '',
    ['ambulance'] = '',
    ['bcso'] = '',
    ['doj'] = '',
    ['sast'] = '',
    ['sasp'] = '',
    ['doc'] = '',
    ['lssd'] = '',
    ['sapr'] = '',
}

-- Google Docs Link
Config.RosterLink = {
    ['police'] = '',
    ['ambulance'] = '',
    ['bcso'] = '',
    ['doj'] = '',
    ['sast'] = '',
    ['sasp'] = '',
    ['doc'] = '',
    ['lssd'] = '',
    ['sapr'] = '',	
}

Config.PoliceJobs = {
    ['police'] = true,
    ['lspd'] = false,
    ['bcso'] = false,
    ['sast'] = false,
    ['sasp'] = false,
    ['doc'] = false,
    ['lssd'] = false,
    ['sapr'] = false,
    ['pa'] = false
}

Config.AmbulanceJobs = {
    ['ambulance'] = true,
    ['doctor'] = false
}

Config.DojJobs = {
    ['lawyer'] = true,
    ['judge'] = false
}

-- This is a workaround solution because the qb-menu present in qb-policejob fills in an impound location and sends it to the event. 
-- If the impound locations are modified in qb-policejob, the changes must also be implemented here to ensure consistency.

Config.ImpoundLocations = {
    [1] = vector4(436.68, -1007.42, 27.32, 180.0),
    [2] = vector4(-436.14, 5982.63, 31.34, 136.0),
}

-- Support for Wraith ARS 2X. 

Config.UseWolfknightRadar = false
Config.WolfknightNotifyTime = 5000 -- How long the notification displays for in milliseconds (30000 = 30 seconds)
Config.PlateScanForDriversLicense = false -- If true, plate scanner will check if the owner of the scanned vehicle has a drivers license

-- IMPORTANT: To avoid making excessive database queries, modify this config to true 'CONFIG.use_sonorancad = true' setting in the configuration file located at 'wk_wars2x/config.lua'. 
-- Enabling this setting will limit plate checks to only those vehicles that have been used by a player.

Config.LogPerms = {
	['ambulance'] = {
		[8] = true,
	},
	['police'] = {
		[10] = true,
	},
    ['bcso'] = {
		[4] = false,
	},
    ['sast'] = {
		[4] = false,
	},
    ['sasp'] = {
		[4] = false,
	},
    ['sapr'] = {
		[4] = false,
	},
    ['doc'] = {
		[4] = false,
	},
    ['lssd'] = {
		[4] = false,
	},
}

Config.RemoveIncidentPerms = {
	['ambulance'] = {
		[8] = true,
	},
	['police'] = {
		[10] = true,
	},
    ['bcso'] = {
		[4] = false,
	},
    ['sast'] = {
		[4] = false,
	},
    ['sasp'] = {
		[4] = false,
	},
    ['sapr'] = {
		[4] = false,
	},
    ['doc'] = {
		[4] = false,
	},
    ['lssd'] = {
		[4] = false,
	},
}

Config.RemoveReportPerms = {
	['ambulance'] = {
		[8] = true,
	},
	['police'] = {
		[10] = true,
	},
    ['bcso'] = {
		[4] = false,
	},
    ['sast'] = {
		[4] = false,
	},
    ['sasp'] = {
		[4] = false,
	},
    ['sapr'] = {
		[4] = false,
	},
    ['doc'] = {
		[4] = false,
	},
    ['lssd'] = {
		[4] = false,
	},
}

Config.RemoveWeaponsPerms = {
	['ambulance'] = {
		[8] = true,
	},
	['police'] = {
		[10] = true,
	},
    ['bcso'] = {
		[4] = false,
	},
    ['sast'] = {
		[4] = false,
	},
    ['sasp'] = {
		[4] = false,
	},
    ['sapr'] = {
		[4] = false,
	},
    ['doc'] = {
		[4] = false,
	},
    ['lssd'] = {
		[4] = false,
	},
}

Config.PenalCodeTitles = {
    [1] = 'KAPITTEL 1 - VERN AV OFFENTLIG MYNDIGHET OG TILITTEN TIL DEN',
    [2] = 'KAPITTEL 2 - VERN AV DEN OFFENTLIGE RO OG, ORDEN OG SIKKERHET',
    [3] = 'KAPITTEL 3 - VERN AV INFORMASJON OG INFORMASJONSUTVEKSLING',
    [4] = 'KAPITTEL 4 - URIKTIG FORKLARING OG ANKLAGE',
    [5] = 'KAPITTEL 5 - VERN AV FOLKEHELSEN OG DET YTRE MILJØ',
    [6] = 'KAPITTEL 6 - VERN AV DEN PERSONLIGE FRIHET OG FRED',
    [7] = 'KAPITTEL 7 - VOLDSBRUDD',
    [8] = 'KAPITTEL 8 - VINNINGSLOVBRUDD OG LIKNENDE KRENKELSER AV EIENDOMSRETTEN',
    [9] = 'KAPITTEL 9 - SKADEVERK OG FREMKALLING AV FARE FOR ALLMENHETEN',
    [10] = 'KAPITTEL 10 - VERN AV TILITTEN TIL PENGER OG VISSE DOKUMENTER',
    [11] = 'KAPITTEL 11 - VEGTRAFIKKLOVEN',
    [12] = 'KAPITTEL 12 - GRUNNVILKÅR FOR STRAFFEANSVAR',
    [13] = 'KAPITTEL 13 - FELLESREGLER FOR REAKSJONSFASTSETTELSEN',
    [14] = 'KAPITTEL 14 - FORELDELSE',
    [15] = 'KAPITTEL 15 - TERRORHANDLINGER OG TERRORRELATERTE HANDLINGER',
}

Config.PenalCode = {
    [1] = {
        [1] = {title = '§ 1. Brudd på politiets beskjed', class = 'Lovbrudd', id = '§ 1.', months = 0, fine = 5000, color = 'green', description = 'Enhver plikter straks å rette seg etter de beskjeder, tegn eller øvrige signaler som politiet gir.'},
        [2] = {title = '§ 2. Brudd på politiets pålegg', class = 'Lovbrudd', id = '§ 2.', months = 10, fine = 10000, color = 'orange', description = 'Enhver plikter straks å rette seg etter de pålegg, tegn eller øvrige signaler som politiet gir. Med bot og fengsel straffes den som klart og tydelig har fått med seg påleggene men, ikke etterkommet dette. Eller den som ved gjentatte ganger unnlater dette. </br></br> Om lovbruddet ble begått med transportmiddel kan transportmiddelet bli midlertidig beslaglagt fra 2-4 timer, eller så kan kjøretøyet belastes med 1 prikk.'},
        [3] = {title = '§ 3. Grovt brudd på politiets pålegg', class = 'Grovt lovbrudd', id = '§ 3.', months = 25, fine = 25000, color = 'red', description = 'Enhver plikter straks å rette seg etter de pålegg, tegn eller øvrige signaler som politiet gir. Med bot og fengsel straffes den som klart og tydelig har fått med seg påleggene men, tatt et aktivt valg om ikke etterkomme dette. Om lovbruddet skal defineres som grovt skal det ha vært fare for liv og helse. Og gjentatte ganger over tid.</br></br> Om lovbruddet ble begått med transportmiddel kan transportmiddelet bli midlertidig beslaglagt fra 4-8 timer, eller så kan kjøretøyet belastes med 2 prikker.'},
        [4] = {title = '§ 4. Motsette seg arrest', class = 'Lovbrudd', id = '§ 4.', months = 10, fine = 10000, color = 'orange', description = 'Den eller de som med hensikt og intensjon prøver å unngå arrestasjon.</br></br> Paragrafen kan og skal brukes på de som nekter å stå i ro slik at håndjern kan plasseres eller de som prøver å unnvike håndjern. '},
        [5] = {title = '§ 5. Utilbørlig atferd mot offentlig tjenestemann', class = 'Lovbrudd', id = '§ 5.', months = 0, fine = 10000, color = 'orange', description = 'Den som ved skjellsord eller annen utilbørlig atferd forulemper en offentlig tjenestemann under eller på grunn av utføringen av tjenesten, straffes med bot.'},
        [6] = {title = '§ 6. Vold eller trusler mot offentlig tjenestemann', class = 'Lovbrudd', id = '§ 6.', months = 10, fine = 10000, color = 'orange', description = 'Den som ved vold eller trusler påvirker en offentlig tjenestemann til å foreta eller unnlate å foreta en tjenestehandling, eller søker å oppnå dette, straffes med bot og fengsel.</br></br> Med offentlig tjenestemann menes enhver som utøver offentlig myndighet på vegne av stat eller kommune, eller som har slik kompetanse i kraft av sin stilling. Som offentlig tjenestemann anses også vektere, enhver som pliktmessig eller etter oppfordring yter bistand til offentlig tjenestemann, eller sikrer dennes arbeidsplass.</br></br> Første ledd gjelder også for lovbrudd mot domstolenss tjenestemenn.</br></br> Om lovbruddet ble begått med transportmiddel kan transportmiddelet bli midlertidig beslaglagt fra 2-4 timer, eller så kan kjøretøyet belastes med 1 prikk.'},
        [7] = {title = '§ 7. Grov vold mot offentlig tjenestemann', class = 'Grovt lovbrudd', id = '§ 7.', months = 25, fine = 30000, color = 'red', description = 'Den som ved grov vold eller grove trusler påvirker en offentlig tjenestemann til å foreta eller unnlate å foreta en tjenestehandling, eller søker å oppnå dette, straffes med bot og fengsel.</br></br> Med offentlig tjenestemann menes enhver som utøver offentlig myndighet på vegne av stat eller kommune, eller som har slik kompetanse i kraft av sin stilling. Som offentlig tjenestemann anses også vektere, enhver som pliktmessig eller etter oppfordring yter bistand til offentlig tjenestemann, eller sikrer dennes arbeidsplass.</br></br> Ved avgjørelsen av om det er grovt skal det særlig legges vekt på varighet, om den har voldt ualminnelige lidelser, død eller hatt betydelig skade på kropp eller helse til følge.</br></br> Første ledd gjelder også for lovbrudd mot straffedomstolens tjenestemenn.</br></br> Om lovbruddet ble begått med transportmiddel kan transportmiddelet bli midlertidig beslaglagt fra 4-8 timer, eller så kan kjøretøyet belastes med 2 prikker.'},
        [8] = {title = '§ 8. Hindring av offentlig tjenestemann', class = 'Lovbrudd', id = '§ 8.', months = 10, fine = 10000, color = 'orange', description = 'Den som hindrer en offentlig tjenestemann i å utføre en tjenestehandling, for eksempel ved å nekte adgang til steder hvor han har berettiget tilgang, straffes med bot og fengsel.</br></br> Om lovbruddet ble begått med transportmiddel kan transportmiddelet bli midlertidig beslaglagt fra 2-4 timer, eller så kan kjøretøyet belastes med 1 prikk.'},
        [9] = {title = '§ 9. Grov hindring av offentlig tjenestemann', class = 'Grovt lovbrudd', id = '§ 9.', months = 25, fine = 25000, color = 'red', description = 'Den som hindrer en offentlig tjenestemann i å utføre en tjenestehandling, for eksempel ved å nekte adgang til steder hvor han har berettiget tilgang, straffes med bot og fengsel. Ved avgjørelsen om er grov skal det tas i betraktning om hindringen er gjort på en sånn måte at det har vært fare for skade og lidelser. Og om det er benyttet våpen.</br></br> Om lovbruddet ble begått med transportmiddel kan transportmiddelet bli midlertidig beslaglagt fra 4-8 timer, eller så kan kjøretøyet belastes med 2 prikker.'},
        [10] = {title = '§ 10. Frihetsberøvelse av offentlig tjenestemann', class = 'Grovt lovbrudd', id = '§ 10.', months = 40, fine = 40000, color = 'red', description = 'Den eller de som berøver offentlig tjenestemann sin frihet, enten ved kidnapping eller tar fra h*n fri vilje'},
        [11] = {title = '§ 11. Motarbeiding av rettsvesenet', class = 'Grovt lovbrudd', id = '§ 11.', months = 20, fine = 20000, color = 'red', description = 'Med bot og fengsel straffes den som ved vold, trusler, skadeverk eller annen rettsstridig atferd overfor en aktør i rettsvesenet eller noen av hans nærmeste </br> a)opptrer slik at det er egnet til å påvirke aktøren til å foreta eller unnlate en handling, et arbeid eller en tjeneste i forbindelse med en straffesak eller en sivil sak, eller </br> b)gjengjelder en handling, et arbeid eller en tjeneste som aktøren har utført i forbindelse med en straffesak eller en sivil sak. </br> c)unnlater ved feks forsøk på flukt, nekte avhør, ikke møte til domstol eller soning og prøver å unngå strafferettslig etterfølgelse </br></br> Med aktør i rettsvesenet menes den som </br> a)er fornærmet i en straffesak, har anmeldt et straffbart forhold eller anlagt søksmål i en sivil sak, </br> b)har avgitt forklaring for politiet, påtalemyndigheten, domstolen, kriminalomsorgen eller gjenopptakelseskommisjonen, </br> c)arbeider eller utfører tjeneste for et organ som nevnt i bokstav b, </br> d)er fast eller oppnevnt forsvarer, bistandsadvokat eller prosessfullmektig, eller </br> e)vurderer å foreta en slik handling eller å påta seg et slikt arbeid eller en slik tjeneste. </br></br> Første ledd gjelder tilsvarende overfor tjenestemenn i Den internasjonale straffedomstolen.'},
        [12] = {title = '§ 12. Grov motarbeiding av rettsvesenet', class = 'Grovt lovbrudd', id = '§ 12.', months = 30, fine = 30000, color = 'red', description = 'Grov motarbeiding av rettsvesenet straffes med fengsel og bot. Ved avgjørelsen av om motarbeidingen er grov, skal det særlig legges vekt på om overtredelsen har voldt fare for noens liv eller helse, er begått ved flere anledninger, av flere i fellesskap eller har et systematisk eller organisert preg. </br></br> Lovbruddet er begått som ledd i aktivitetene til en organisert kriminell gruppe, eller handlingen gjennomføres ved trusler om eller bruk av våpen'},
        [13] = {title = '§ 13. Bevisforspillelse og bevispåvirkning', class = 'Grovt lovbrudd', id = '§ 3.', months = 30, fine = 30000, color = 'red', description = 'Den som motarbeider en offentlig undersøkelse av et lovbrudd ved å bidra til at gjenstander som kan ha betydning som bevis tilintetgjøres, fjernes, ødelegges, endres, plantes eller fabrikkeres, eller på annen måte utsletter sporene etter handlingen, straffes med bot  og fengsel.</br></br> På samme måte straffes den som medvirker til at noen unndras fra strafforfølgning ved flukt, for eksempel ved å holde ham skjult eller ved å utgi ham for å være en annen person. </br></br> Den eller de som med hensikt og intensjon søker å fjerne/gjemme eller destruere bevis med den hensikt at straffeforfølgelse ikke kan utføres'},
        [14] = {title = '§ 14. a. Unndragning fra idømt straff og unndragning fra straffeforfølgning', class = 'Grovt lovbrudd', id = '§ 14 a.', months = 30, fine = 30000, color = 'red', description = 'Den som medvirker til at noen som er idømt frihetsstraff eller en særreaksjon, unndrar seg gjennomføringen av reaksjonen, straffes med bot og fengsel.</br></br> Den som unndrar seg gjennomføringen av idømt frihetsstraff, straffes med bot og fengsel. I tillegg til den orginale soningen i sin helhet i tillegg. </br></br> På samme måte straffes kan den som ulovlig setter seg i forbindelse med noen som er innsatt i fengsel eller ulovlig skaffer h*n gjenstander.'},
        [15] = {title = '§ 14. b. Unnlatt å møte til avtalt soning', class = 'Grovt lovbrudd', id = '§ 14 b.', months = 50, fine = 25000, color = 'red', description = 'Den som ikke møter opp til avtalt soning i samråd med kriminalomsorgen straffes med bot og fengsel.</br></br> Den orginale soningen vil komme i tillegg til ny soning pluss et tillegg i bot'},
        [16] = {title = '§ 15. Brudd på identifikasjonsplikten', class = 'Lovbrudd', id = '§ 15.', months = 5, fine = 10000, color = 'green', description = 'Den som ikke oppgir sitt navn, fødselsdato, fødselsår, stilling eller bopel til et stevnevitne, en polititjenestemann eller annen offentlig myndighet som ber om opplysningen som ledd i tjenesteutøvelsen, straffes med bot og fengsel. </br></br> På samme måte straffes den som oppgir uriktige slike opplysninger om seg selv eller andre. Ved mistanke om løgn kan dette medføre forvaring.'},
        [17] = {title = '§ 16. Ulovlig myndighetsutøving', class = 'Lovbrudd', id = '§ 16.', months = 15, fine = 15000, color = 'orange', description = 'Den som uhjemlet utøver offentlig myndighet, eller som foretar handlinger som bare kan utøves av offentlige tjenestemenn, straffes med bot og fengsel.'},
        [18] = {title = '§ 17. Misbruk av offentlig uniform, kjennetegn eller tittel', class = 'Grovt lovbrudd', id = '§ 17.', months = 20, fine = 50000, color = 'red', description = 'Med bot og fengsel straffes den som ved uhjemlet bruk av uniform eller på annen måte offentlig utgir seg for å ha offentlig myndighet på en slik måte at det er egnet til å skape uleilighet for noen eller svekke tilliten til den offentlige myndigheten,'},
        [19] = {title = '§ 18. Tjenestefeil', class = 'Lovbrudd', id = '§ 18.', months = 15, fine = 25000, color = 'orange', description = 'Med bot og fengsel inntil straffes den som utøver eller bistår ved utøving av offentlig myndighet, og grovt bryter sin tjenesteplikt. </br></br> Blir ikke det ikke terminering av arbeidsforhold vil det nedgradering av rang og inndragelse av passende kurs.'},
        [20] = {title = '§ 19. Uaktsom tjenestefeil - Mislighold av tjenesteutøvelse', class = 'Lovbrudd', id = '§ 19.', months = 0, fine = 15000, color = 'orange', description = 'Med bot straffes grovt uaktsom tjenestefeil eller Mislighold av tjenesteutøvelse er en unnlatelse av å oppfylle en forpliktelse i henhold til tjenesten som skal utføres'},
        [21] = {title = '§ 20. Misbruk av offentlig myndighet', class = 'Grovt lovbrudd', id = '§ 20.', months = 200, fine = 250000, color = 'red', description = 'Med fengsel og bot straffes den som ved utøving av offentlig myndighet </br> a)mot bedre vitende grovt bryter sin tjenesteplikt, </br> b)bryter sin tjenesteplikt med forsett om å oppnå vinning for seg eller andre, </br> c)bryter sin tjenesteplikt med alvorlig ulempe, skade eller urettmessig frihetsberøvelse som følge, eller </br> d)på andre måter misbruker offentlig myndighet.'},
    },
    [2] = {
        [1] = {title = '§ 1. Ordensforstyrrelse', class = 'Lovbrudd', id = '§ 1.', months = 0, fine = 10000, color = 'green', description = 'Med bot straffes den som ved slagsmål, støy eller annen utilbørlig atferd forstyrrer</br>a)den alminnelige fred og orden,</br>b)lovlig ferdsel,</br>c)omgivelsenes nattero, eller</br>d)omgivelsene på et sted hvor han uberettiget forblir tross pålegg om å fjerne seg.</br></br>På samme måte straffes den som i selvforskyldt rus forulemper eller volder fare for andre.'},
        [2] = {title = '§ 2. Opptøyer', class = 'Lovbrudd', id = '§ 2.', months = 5, fine = 10000, color = 'green', description = 'Med bot og fengsel straffes den som deltar i omfattende ordensforstyrrelser med forsett om å øve eller true med vold mot person eller skadeverk på eiendom, og som ikke etterkommer pålegg fra en offentlig myndighet om å fjerne seg fra et område.'},
        [3] = {title = '§ 3. Oppfordring til en straffbar handling', class = 'Lovbrudd', id = '§ 3.', months = 0, fine = 5000, color = 'orange', description = 'Den som offentlig oppfordrer noen til å iverksette en straffbar handling, straffes med bot.'},
        [4] = {title = '§ 4. Urettmessig forskjellsbehandling', class = 'Grovt lovbrudd', id = '§ 4.', months = 50, fine = 50000, color = 'red', description = 'Med bot og fengsel straffes den som i ervervsmessig eller liknende virksomhet nekter en person varer eller tjenester på grunn av personens</br>a)gjengtilhørelse,</br>b)yrke,</br>c)kjønn,</br>eller</br>d)omgangskrets og nære relasjoner</br></br>På samme måte straffes den som av en slik grunn nekter en person adgang til en offentlig forestilling, oppvisning eller annen sammenkomst på de vilkår som gjelder for andre'},
        [5] = {title = '§ 5. Falsk alarm', class = 'Lovbrudd', id = '§ 5.', months = 10, fine = 25000, color = 'orange', description = 'Den eller de som med hensikt og intensjon tilkaller nødetatene uten reelt behov eller forsøker å villede nødetatene.</br>Ved en uriktig melding, et ugrunnet rop om hjelp, misbruk av nødsignal eller liknende forsettlig eller grovt uaktsomt volder</br>a)utrykning av nødetater,</br>b)sammenstimling av eller skrekk blant et større antall mennesker.</br></br>På samme måte straffes den som gir falske opplysninger som er skikket til å fremkalle frykt for noens liv eller helse eller forstyrre den alminnelige ro og orden.'},
        [6] = {title = '§ 6 a. Ulovlig våpenhandel', class = 'Grovt lovbrudd', id = '§ 6 a.', months = 60, fine = 35000, color = 'red', description = 'Med fengsel og bot straffes den som forsettlig distruberer ulovlige våpen, og overtrer bestemmelsene om ulovlig innføring, produksjon, avhendelse, erverv eller besittelse av ammunisjon og eller eksplosiver.'},
        [7] = {title = '§ 6 b. Organisert ulovlig våpenhandel', class = 'Grovt lovbrudd', id = '§ 6 b.', months = 120, fine = 50000, color = 'red', description = 'Samme lovtekst som ulovligvåpenhandel</br>Der 3 eller fler fra samme gruppering/gjeng bedriver distribusjon eller oppevaring av 5 eller fler våpen kan samtlige medlemmer av gruppering/gjeng straffes som en organisasjon.'},
        [8] = {title = '§ 7 a. Ulovlig bevæpning', class = 'Lovbrudd', id = '§ 7 a.', months = 5, fine = 5000, color = 'orange', description = 'Med bot og fengsel straffes den som på et offentlig sted forsettlig eller grovt uaktsomt har med</br>a)slag eller stikkvåpen,</br>b)jaktrifle og/eller våpenreplika.</br></br>Forbudet i første og annet ledd gjelder ikke skytevåpen, kniv eller annet redskap som brukes til, bæres eller medbringes i forbindelse med arbeid, friluftsliv eller et annet aktverdig formål.'},
        [9] = {title = '§ 7 b. Ulovlig bevæpning med skytevåpen', class = 'Grovt lovbrudd', id = '§ 7 b.', months = 15, fine = 15000, color = 'red', description = 'Ulovlig bevæpning med skytevåpen på offentlig sted straffes med bot eller fengsel.</br></br>Ved avgjørelsen av om bevæpningen er grov, skal det særlig legges vekt på</br>a)hvilken type våpen overtredelsen gjelder (Den eller de som bruker klasse 2 i en kriminell handling.)</br>b)om våpenet er ladd og/eller lett kan lades, og</br>c)om bevæpningen av andre grunner er særlig farlig eller samfunnsskadelige og brukt under grove kriminelle handlinger'},
        [10] = {title = '§ 7 c. Grov ulovlig bevæpning med automatvåpen', class = 'Grovt lovbrudd', id = '§ 7 c.', months = 30, fine = 30000, color = 'red', description = 'Befatning med skytevåpen på offentlig sted straffes med bot og fengsel.</br></br>Ved avgjørelsen av om befattningen med skytevåpen  skal det særlig legges vekt på</br>a)hvilken type våpen overtredelsen gjelder (Den eller de som bruker klasse 3 i en kriminell handling.)</br>b)om våpenet er ladd og/eller lett kan lades, og</br>c)om bevæpningen av andre grunner er særlig farlig eller samfunnsskadelige og brukt under grove kriminelle handlinger'},
        [11] = {title = '§ 8. Tilleggsutstyr til ulovlig bevæpning med skytevåpen', class = 'Lovbrudd', id = '§ 8.', months = 10, fine = 15000, color = 'orange', description = 'Befattning med tilleggsutstyr og/eller produksjons matriell/instruksjoner til ulovlig bevæpning</br></br>Her spiller det ingen rolle hvor mye eller lite som er lagt til. Er et våpen modifisert så er det modifisert å skal straffes deretter.</br></br>Besittelse av plantegninger for våpen produksjon straffes med både bot og fengsel.'},
        [12] = {title = '§ 9 a. Ulovlig salg av skytevåpen', class = 'Grovt lovbrudd', id = '§ 9 a.', months = 45, fine = 60000, color = 'red', description = 'Den eller de som beviselige oppbevarer skytevåpen eller selger skytevåpen til person uten lisens. (1-5stk våpen)'},
        [13] = {title = '§ 9 b. Grovt ulovlig salg av automatvåpen', class = 'Grovt lovbrudd', id = '§ 9 b.', months = 80, fine = 50000, color = 'red', description = '-Den eller de som beviselige oppbevarer automatvåpen eller selger automatvåpen eller annet grovkalibret til person uten lisens.(1-5stk automatvåpen)'},
        [14] = {title = '§ 10 a. Import eller eksport av skytevåpen', class = 'Grovt lovbrudd', id = '§ 10 a.', months = 80, fine = 50000, color = 'red', description = 'Den eller de som beviselige oppbevarer, selger eller står bak salget av over 5 skytevåpen'},
        [15] = {title = '§ 10 b. Import eller eksport av automatvåpen', class = 'Grovt lovbrudd', id = '§ 10 b.', months = 110, fine = 50000, color = 'red', description = 'Den eller de som beviselig oppbevarer, selger eller står bak salget av over 5 automatvåpen'},
        [16] = {title = '§ 11. Anslag mot infrastrukturen', class = 'Grovt lovbrudd', id = '§ 11.', months = 15, fine = 15000, color = 'red', description = 'Med bot og fengselstraffes den som volder omfattende forstyrrelse i den offentlige forvaltning eller i samfunnslivet for øvrig ved å ødelegge, skade eller sette ut av virksomhet</br>a)en informasjonssamling, eller</br>b)et anlegg for energiforsyning, kringkasting, elektronisk kommunikasjon eller samferdsel'},
        [17] = {title = '§ 12. Likskjending', class = 'Grovt lovbrudd', id = '§ 12.', months = 25, fine = 15000, color = 'red', description = 'Med bot og fengsel straffes den som</br>a)mishandler et lik,</br>b)uberettiget fjerner et lik fra en annens varetekt, eller</br>c)uten hjemmel graver opp eller borttar et begravd lik.</br></br>Den som borttar et lik eller en gjenstand fra et lik, en grav eller et gravminne med forsett om vinning, straffes etter kapittel 27 uten hensyn til om liket eller gjenstanden er i noens eie'},
        [18] = {title = '§ 13. Plikt til å avverge et straffbart forhold', class = 'Lovbrudd', id = '§ 13.', months = 10, fine = 10000, color = 'orange', description = 'Plikt til å avverge et straffbart forhold med mindre det kan sette seg selv i fare'},
        [19] = {title = '§ 14 a. Organisert kriminalitet', class = 'Grovt lovbrudd', id = '§ 14 a.', months = 15, fine = 20000, color = 'red', description = 'Den som inngår forbund med noen om å begå en kriminell handling, og som skal begås som ledd i aktivitetene til en organisert kriminell gruppe, straffes med fengsel og bot, </br></br>Med organisert kriminell gruppe menes et samarbeid mellom fire eller flere personer som har som et hovedformål å begå en handling som kan straffes med bot og fengsel, eller som går ut på at en ikke ubetydelig del av aktivitetene består i å begå slike handlinger.'},
        [20] = {title = '§ 14 b. Dårlig organisert kriminalitet', class = 'Lovbrudd', id = '§ 14 b.', months = 3, fine = 999, color = 'green', description = 'Den som inngår forbund med noen om å begå en kriminell handling men er så teknisk inkompitente at de gjør mer skade for seg selv enn motparten.</br></br>Med dårlig organisert kriminell gruppe menes et samarbeid mellom fire eller flere personer som har som et hovedformål å begå en handling som kan straffes med bot og fengsel. Men alt de har prøvd på har de klønet til og ødelagt for seg selv '},
    },
    [3] = {
        [1] = {title = '§ 1. Uberettiget befatning med tilgangsdata, dataprogram mv.', class = 'Lovbrudd', id = '§ 1.', months = 0, fine = 10000, color = 'orange', description = 'Med bot straffes den som med forsett om å begå en straffbar handling uberettiget fremstiller, anskaffer, besitter eller gjør tilgjengelig for en annen</br>a)passord eller andre opplysninger som kan gi tilgang til databasert informasjon eller datasystem, eller</br>b)dataprogram eller annet som er særlig egnet som middel til å begå straffbare handlinger som retter seg mot databasert informasjon eller datasystem. På samme måte straffes den som uten forsett om å begå en straffbar handling besitter et selvspredende dataprogram, og besittelsen skyldes uberettiget fremstilling eller anskaffelse av programmet'},
        [2] = {title = '§ 2. Identitetskrenkelse', class = 'Lovbrudd', id = '§ 2.', months = 15, fine = 10000, color = 'orange', description = 'Med bot og  fengsel inntil straffes den som uberettiget setter seg i besittelse av en annens identitetsbevis, eller opptrer med en annens identitet eller med en identitet som er lett å forveksle med en annens identitet, med forsett om å</br>a)oppnå en uberettiget vinning for seg eller en annen, eller</br>b)påføre en annen tap eller ulempe'},
        [3] = {title = '§ 3. Identitetstyveri', class = 'Lovbrudd', id = '§ 3.', months = 10, fine = 10000, color = 'orange', description = 'For identitetstyveri straffes den eller de som utgir seg for å være noen andre, med eller uten dokumentasjon, personen må eksistere for at det skal være identitetstyveri.'},
        [4] = {title = '§ 4. Skjule identitet i offentlig rom', class = 'Lovbrudd', id = '§ 4.', months = 0, fine = 15000, color = 'green', description = 'Den eller de som med hensikt skuler sin identitet i det offentlige rom uten grunnlag'},
        [5] = {title = '§ 5. Brudd på taushetsplikt', class = 'Grovt lovbrudd', id = '§ 5.', months = 0, fine = 100000, color = 'red', description = 'Med bot straffes den som røper opplysning som han har taushetsplikt om i henhold til lovbestemmelse eller forskrift, eller utnytter en slik opplysning med forsett om å skaffe seg eller andre en uberettiget vinning.</br></br>Første ledd gjelder tilsvarende ved brudd på taushetsplikt som følger av gyldig instruks for tjeneste eller arbeid for statlig eller kommunalt organ.</br></br>For den som arbeider eller utfører tjeneste for et statlig eller kommunalt organ, rammer første og annet ledd også brudd på taushetsplikt etter at tjenesten eller arbeidet er avsluttet.</br></br>Grovt uaktsom overtredelse straffes på samme måte.</br></br>Medvirkning er ikke straffbar.</br></br>Med gjentagende hendelser kan boten dobbles og arbeidsforhold opphøre'},
    },
    [4] = {
        [1] = {title = '§ 1. Uriktig forklaring', class = 'Lovbrudd', id = '§ 1.', months = 5, fine = 7500, color = 'orange', description = 'Med bot og fengsel straffes den som skriftlig eller muntlig gir uriktig opplysning til</br>a)domstolen, eller</br>b)politiet.</br>c)offentlig myndighet under forklaringsplikt</br></br>Straff etter første ledd kommer ikke til anvendelse mot en mistenkt som forklarer seg uriktig om det forhold mistanken mot personen det gjelder. Det samme gjelder den som ikke kunne fortelle sannheten uten å utsette seg selv eller noen av sine nærmeste for straff eller fare for vesentlig tap av sosialt omdømme eller vesentlig velferdstap av annen art, med mindre vedkommende hadde plikt til å forklare seg'},
        [2] = {title = '§ 2. Uriktig anklage', class = 'Lovbrudd', id = '§ 2.', months = 10, fine = 10000, color = 'orange', description = 'Med bot og fengsel inntil straffes den som ved å gi uriktig opplysning til retten, politiet eller annen offentlig myndighet, ved å fabrikere bevis eller ved annen atferd skaper et uriktig grunnlag for straffansvar, og derved pådrar noen en siktelse eller domfellelse.'},
        [3] = {title = '§ 3. Anklage om oppdiktet straffbar handling', class = 'Lovbrudd', id = '§ 3.', months = 15, fine = 15000, color = 'orange', description = 'Med bot og fengsel straffes den som</br>a)for retten, påtalemyndigheten eller en annen offentlig myndighet anmelder en straffbar handling som ikke er begått, eller</br>b)foretar noe for å vekke mistanke om at en straffbar handling er begått, uten at den er det'},
    },
    [5] = {
        [1] = {title = '§ 1 a. Narkotikaovertredelse', class = 'Lovbrudd', id = '§ 1 a.', months = 0, fine = 5000, color = 'green', description = 'Med bot og fengsel straffes den som ulovlig tilvirker, innfører, utfører, erverver, oppbevarer, sender eller overdrar stoff som etter regler med hjemmel i lovverket er å anse som narkotika til eget bruk. Her også alkohol over 60% 1-10 doser beregnes til eget bruk'},
        [2] = {title = '§ 1 b. Grov narkotikaovertredelse', class = 'Lovbrudd', id = '§ 1 b.', months = 10, fine = 10000, color = 'orange', description = 'Med bot og fengsel straffes den som ulovlig tilvirker, innfører, utfører, erverver, oppbevarer, sender eller overdrar stoff som etter regler med hjemmel i lovverket er å anse som narkotika til eget bruk. Her også alkohol over 60% 11-49 doser beregnes til vidresalg'},
        [3] = {title = '§ 1 c. Svært grov narkotikaovertredelse', class = 'Grovt lovbrudd', id = '§ 1 c.', months = 20, fine = 20000, color = 'red', description = 'Med bot og fengsel straffes den som ulovlig tilvirker, innfører, utfører, erverver, oppbevarer, sender eller overdrar stoff som etter regler med hjemmel i lovverket er å anse som narkotika til eget bruk. Her også alkohol over 60% 50-119 doser beregnes til vidresalg'},
        [4] = {title = '§ 2. Import eller eksport av narkotika', class = 'Grovt lovbrudd', id = '§ 2.', months = 30, fine = 20000, color = 'red', description = 'Import eller eksport av narkotika</br>Den eller de som ulovlig tilvirker, innfører, erverver, oppbevarer selger eller kjøper narkotika.</br>Alkohol over 60 prosent går under denne paragrafen.</br></br>I dette tilfelle er det snakk om en kvote på mer enn 120 enheter'},
        [5] = {title = '§ 3 a. Produksjon av narkotiske stoffer', class = 'Grovt lovbrudd', id = '§ 3 a.', months = 15, fine = 10000, color = 'red', description = 'Den eller de som ulovlig produserer, dyrker, fremdriver eller oppevarer et uferdig produkt i form av et narkotisk stoff. Alkohol over 60 prosent går under denne paragrafen. </br></br>I dette tilfelle er det snakk om en kvote mellom 1-10 enheter'},
        [6] = {title = '§ 3 b. Grov produksjon av narkotiske stoffer', class = 'Grovt lovbrudd', id = '§ 3 b.', months = 25, fine = 30000, color = 'red', description = 'Den eller de som ulovlig produserer, dyrker, fremdriver eller oppevarer et uferdig produkt i form av et narkotisk stoff. Alkohol over 60 prosent går under denne paragrafen. </br></br>I dette tilfelle er det snakk om en kvote mellom 11-24 enheter'},
        [7] = {title = '§ 3 c. Svært grov produksjon av narkotiske stoffer', class = 'Grovt lovbrudd', id = '§ 3 c.', months = 40, fine = 45000, color = 'red', description = 'Den eller de som ulovlig produserer, dyrker, fremdriver eller oppevarer et uferdig produkt i form av et narkotisk stoff. Alkohol over 60 prosent går under denne paragrafen. </br></br>I dette tilfelle er det snakk om en kvote på mer enn 25 enheter'},
        [8] = {title = '§ 4. Organisert narkotikaovertredelse', class = 'Grovt lovbrudd', id = '§ 4.', months = 50, fine = 50000, color = 'red', description = 'Samme lovtekts som narkotikaovertredelse/Grov Narkotika overtredelse</br></br>Organisert narkotikaovertredelse</br></br>Der 3 eller fler fra samme gruppering eller gjeng bedriver distribusjon eller oppevaring av 50 brukedoser eller mer av narkotika, kan samtlige medlemmer av gruppering/gjeng straffes som en organisasjon'},
        [9] = {title = '§ 5. Alvorlig miljøkriminalitet', class = 'Lovbrudd', id = '§ 5.', months = 10, fine = 15000, color = 'orange', description = 'Med bot og fengsel straffes den som forsettlig eller grovt uaktsomt</br>a)forurenser luft, vann eller grunn slik at livsmiljøet i et område blir betydelig skadet eller trues av slik skade, eller</br>b)lagrer, etterlater eller tømmer avfall eller andre stoffer med nærliggende fare for følge som nevnt i bokstav a</br></br>Med bot og fengsel straffes den som forsettlig eller grovt uaktsomt</br>a)minsker en naturlig bestand av fredede organismer som nasjonalt eller internasjonalt er truet av utryddelse</br></br>Med bot straffes den som forsettelig eller grovt uaktsomt</br>a)minsker en bestand av hvilken som helst dyreart uten tilatelser og godkjent kompetanse eller på en måte som vil være til store lidelser for dyret'},
        [10] = {title = '§ 6. Hærverk mot offentlig eller privat eiendom', class = 'Lovbrudd', id = '§ 6.', months = 10, fine = 15000, color = 'orange', description = 'Med fengsel og bot straffes den som forsettlig eller grovt uaktsomt volder betydelig skadeverk eller hærverk mot offentlig eller privat eiendom'},
    },
    [6] = {
        [1] = {title = '§ 1 a. Tvang', class = 'Lovbrudd', id = '§ 1 a.', months = 0, fine = 10000, color = 'orange', description = 'Med bot og fengsel straffes den som ved straffbar eller annen urettmessig atferd eller ved å true med slik atferd tvinger noen til å gjøre, tåle eller unnlate noe</br></br>Den som ved å true med anklage eller anmeldelse for en straffbar handling eller med å sette frem en skadelig opplysning eller krenkende beskyldning rettsstridig tvinger noen til å gjøre, tåle eller unnlate noe, straffes med bot og soning'},
        [2] = {title = '§ 1 b. Grov tvang', class = 'Grovt lovbrudd', id = '§ 1 b.', months = 10, fine = 10000, color = 'red', description = 'Grov tvang straffes med bot og fengsel. Ved avgjørelsen av om tvangen er grov skal det særlig legges vekt på om den er begått mot en forsvarsløs person, om den er utøvd av flere i fellesskap, og om den har karakter av mishandling.'},
        [3] = {title = '§ 2 a. Frihetsberøvelse', class = 'Grovt lovbrudd', id = '§ 2 a.', months = 10, fine = 10000, color = 'red', description = 'Den som ved innesperring, bortføring eller på annen måte rettsstridig fratar noen friheten, straffes med bot og fengsel. Men alikevel gjør sitt ytterste at personen(e) frarøvet sin frihet ikke er i en direkte fare for eget liv og helse straffes med bot og fengsel'},
        [4] = {title = '§ 2 b. Grov frihetsberøvelse', class = 'Grovt lovbrudd', id = '§ 2 b.', months = 15, fine = 15000, color = 'red', description = 'Grov frihetsberøvelse straffes med fengsel og bot. Ved avgjørelsen av om frihetsberøvelsen er grov skal det særlig legges vekt på dens varighet, om den har voldt ualminnelige lidelser, død eller hatt betydelig skade på kropp eller helse til følge. Om det har vært 3 personer eller fler som har blitt frarøvet sin frihet.'},
        [5] = {title = '§ 3 a. Trusler', class = 'Lovbrudd', id = '§ 3 a.', months = 0, fine = 5000, color = 'green', description = 'Den som i ord eller handling truer med straffbar atferd under slike omstendigheter at trusselen er egnet til å fremkalle alvorlig frykt, straffes med bot'},
        [6] = {title = '§ 3 b. Grove trusler', class = 'Lovbrudd', id = '§ 3 b.', months = 10, fine = 10000, color = 'orange', description = 'Grove trusler straffes med fengsel og bot. Ved avgjørelsen av om trusselen er grov skal det særlig legges vekt på om den er rettet mot en forsvarsløs person, om den er fremsatt uprovosert eller av flere i fellesskap, og om den er motivert av fornærmedes hudfarge, nasjonale eller etniske opprinnelse, religion, gruppering, homofile orientering eller nedsatte funksjonsevne.'},
        [7] = {title = '§ 4. Hensynsløs atferd', class = 'Lovbrudd', id = '§ 4.', months = 5, fine = 5000, color = 'green', description = 'Den som ved skremmende eller plagsom opptreden eller annen hensynsløs atferd forfølger en person eller på annen måte krenker en annens fred, straffes med bot og fengsel</br>På samme måte straffes vedkommende som har en tilsvarende oppførsel ovenfor en arbeidsplass'},
        [8] = {title = '§ 5. Alvorlig personforfølgelse', class = 'Lovbrudd', id = '§ 5.', months = 12, fine = 12000, color = 'orange', description = 'Stalking er ikke kult. Er i definisjon det samme som hensynsløs atferd bare gjenntagende '},
        [9] = {title = '§ 6 a. Pengeutpressing', class = 'Lovbrudd', id = '§ 6 a.', months = 15, fine = 20000, color = 'orange', description = 'Den eller de som tvinger med vold eller trusler noen til å betale et beløp de skylder eller utpresser mener de skylder. intill  kr 150 000,-'},
        [10] = {title = '§ 6 b. Grov pengeutpressing', class = 'Grovt lovbrudd', id = '§ 6 b.', months = 25, fine = 25000, color = 'red', description = 'Den eller de som tvinger med vold eller trusler noen til å betale et beløp de skylder eller utpresser mener de skylder. over  kr 150 000,-'},
        [11] = {title = '§ 7. Uberettiget adgang eller opphold på privat eller offentlig eiendom', class = 'Lovbrudd', id = '§ 7.', months = 10, fine = 20000, color = 'orange', description = 'Den som uberettiget skaffer seg adgang til en annens hus eller et annet sted som ikke er fritt tilgjengelig, eller som uberettiget forblir på et slikt sted, straffes med bot.</br></br>Den som uberettiget oppholder seg på fremmed grunn til tross for oppfordring om å forlate stedet, straffes med bot og fengsel'},
    },
    [7] = {
        [1] = {title = '§ 1 a. Kroppskrenkelse', class = 'Lovbrudd', id = '§ 1 a.', months = 0, fine = 10000, color = 'green', description = 'Med bot og fengsel den som øver vold mot en annen person eller på annen måte krenker ham fysisk eller psykisk uten en gjenstand</br></br>En kroppskrenkelse kan gjøres straffri dersom</br>a)den gjengjelder en forutgående kroppskrenkelse, kroppsskade eller særlig provoserende ytring'},
        [2] = {title = '§ 1 b. Grov kroppskrenkelse', class = 'Lovbrudd', id = '§ 1 b.', months = 10, fine = 10000, color = 'orange', description = 'Grov kroppskrenkelse straffes med bot og fengsel. Ved avgjørelsen av om kroppskrenkelsen er grov skal det særlig legges vekt på om den har hatt til følge sterk smerte, skade eller død, og for øvrig om den</br>a)har skjedd uten foranledning og har karakter av overfall,</br>b)er begått mot en forsvarsløs person,</br>c)har karakter av mishandling,</br>d)er begått av flere i fellesskap,</br>e)er motivert av fornærmedes hudfarge, omgangskrets, nasjonale eller etniske opprinnelse, religion, livssyn, homofile orientering eller nedsatte funksjonsevne, eller</br>f)er forøvd ved bruk av kniv eller annet særlig farlig redskap'},
        [3] = {title = '§ 2 a. Kroppsskade', class = 'Lovbrudd', id = '§ 2 a.', months = 15, fine = 10000, color = 'orange', description = 'Med fengsel og bot straffes den som skader en annens kropp eller helse, gjør en annen fysisk maktesløs eller fremkaller bevisstløshet eller liknende tilstand hos en annen'},
        [4] = {title = '§ 2 b. Grov kroppsskade', class = 'Grovt lovbrudd', id = '§ 2 b.', months = 35, fine = 25000, color = 'red', description = 'Grov kroppsskade straffes med bot og fengsel. Ved avgjørelsen av om kroppsskaden er grov skal det særlig legges vekt på om den har hatt til følge uhelbredelig lyte eller skade, sykdom eller arbeidsudyktighet av noen varighet eller sterk smerte, betydelig skade eller død, og for øvrig om den</br>a)har skjedd uten foranledning og har karakter av overfall,</br>b)er begått mot en forsvarsløs person,</br>c)har karakter av mishandling,</br>d)er begått av flere i fellesskap,</br>e)er motivert av fornærmedes hudfarge, nasjonale eller etniske opprinnelse, religion, livssyn, homofile orientering eller nedsatte funksjonsevne, eller</br>f)er forøvd ved bruk av kniv eller annet særlig farlig redskap'},
        [5] = {title = '§ 3 a. Tortur', class = 'Grovt lovbrudd', id = '§ 3 a.', months = 40, fine = 30000, color = 'red', description = 'Med bot og fengsel straffes en som påfører en annen person skade eller fysisk eller psykisk smerte,</br>a)med forsett om å oppnå opplysninger eller en tilståelse,</br>b)med forsett om å avstraffe, true, eller tvinge noen, eller</br>c)er motivert av fornærmedes hudfarge, omgangskrets, nasjonale eller etniske opprinnelse, religion, livssyn, homofile orientering eller nedsatte funksjonsevne'},
        [6] = {title = '§ 3 b. Grov tortur', class = 'Grovt lovbrudd', id = '§ 3 b.', months = 60, fine = 50000, color = 'red', description = 'Med bot og fengsel straffes en som påfører en annen person grov skade eller alvorlig fysisk eller psykisk smerte,</br>a)med forsett om å oppnå opplysninger eller en tilståelse,</br>b)med forsett om å avstraffe, true, eller tvinge noen, eller</br>c)er motivert av fornærmedes hudfarge, omgangskrets, nasjonale eller etniske opprinnelse, religion, livssyn, homofile orientering eller nedsatte funksjonsevne.</br>d)med grov tortur menes det at følgende at skadeomfanget er av slik alvorlig grad at et menneskeliv er gått tapt eller lett kunne blitt følgende'},
        [7] = {title = '§ 4. Uaktsom forvoldelse av betydelig skade på kropp eller helse', class = 'Lovbrudd', id = '§ 4.', months = 25, fine = 25000, color = 'orange', description = 'Med bot og fengsel straffes den som uaktsomt volder betydelig skade på en annens kropp eller helse.'},
        [8] = {title = '§ 5. Uaktsom forvoldelse av død', class = 'Grovt lovbrudd', id = '§ 5.', months = 90, fine = 100000, color = 'red', description = 'Med bot og fengsel straffes den som uaktsomt forvolder en annens død.'},
        [9] = {title = '§ 6. Forsøk på drap', class = 'Grovt lovbrudd', id = '§ 6.', months = 150, fine = 125000, color = 'red', description = 'Den som forsettlig forsøker å drepe en annen, men mislykkes, straffes med fengsel fra 6 og intill 16 år.'},
        [10] = {title = '§ 7. Drap', class = 'Grovt lovbrudd', id = '§ 7.', months = 300, fine = 200000, color = 'red', description = 'Den som dreper en annen, straffes med fengsel fra 8 inntil 21 år. Ved særdeles grove situasjoner kan vedkommende straffes med permanent forvaring idømt fra domstolen. '},
        [11] = {title = '§ 8. Forsømmelse av hjelpeplikt', class = 'Lovbrudd', id = '§ 8.', months = 15, fine = 15000, color = 'orange', description = 'Med bot og fengsel straffes den som unnlater</br>a)etter evne å hjelpe en person som er i åpenbar fare for å miste livet eller bli påført betydelig skade på kropp eller helse, eller</br>b)ved anmeldelse eller på annen måte etter evne å avverge brann, oversvømmelse, sprengning eller lignende ulykke som medfører fare for menneskeliv eller betydelig skade på kropp og helse.</br></br>Brudd på hjelpeplikten etter første ledd straffes ikke når plikten ikke kunne oppfylles uten å utsette seg selv eller andre for særlig fare eller oppofrelse.'},
        [12] = {title = '§ 9. Hensettelse i hjelpeløs tilstand mv.', class = 'Grovt lovbrudd', id = '§ 9.', months = 25, fine = 25000, color = 'red', description = 'Med fengsel og bot straffes den som hensetter en annen i hjelpeløs tilstand med fare for liv, kropp eller helse. På samme måte straffes den som unnlater å gi hjelp til noen i hjelpeløs tilstand som vedkommende har en plikt til å dra omsorg for.'},
    },
    [8] = {
        [1] = {title = '§ 1 a. Tyveri', class = 'Lovbrudd', id = '§ 1 a.', months = 15, fine = 7000, color = 'orange', description = 'For tyveri straffes den som tar en gjenstand som tilhører en annen, med forsett om å skaffe seg eller andre en uberettiget vinning ved å selge, forbruke eller på annen måte tilegne seg den.'},
        [2] = {title = '§ 1 b. Grovt tyveri', class = 'Lovbrudd', id = '§ 1 b.', months = 15, fine = 10000, color = 'orange', description = 'Grovt tyveri straffes med bot og fengsel. Ved avgjørelsen av om tyveriet er grovt skal det særlig legges vekt på om</br>a)det gjaldt en betydelig verdi,</br>b)gjerningspersonen har tatt seg inn i bolig, fritidshus, lager eller klubbhus</br>c)stjålet eiendeler fra kjøretøy'},
        [3] = {title = '§ 2 a. Ran', class = 'Lovbrudd', id = '§ 2 a.', months = 15, fine = 15000, color = 'red', description = 'Ran straffes for verdiberøvelse fra kiosk, bensinstasjon, minibank eller småbedrifter.</br></br>Hvis et kjøretøy er benyttet kan kjøretøyet beslaglegges opptil 6 timer'},
        [4] = {title = '§ 2 b. Grovt ran', class = 'Grovt lovbrudd', id = '§ 2 b.', months = 45, fine = 35000, color = 'red', description = 'Grovt ran straffes for</br>a)juvelran</br>b)penge og verditransport</br>c)det er truet med skytevåpen eller annet særlig farlig redskap,</br>d)ranet er nøye planlagt eller bærer preg av profesjonalitet</br>e)det gjaldt en betydelig verdi</br></br>Straffen for grovt ran er fengsel og bot</br></br>Hvis et kjøretøy er benyttet kan kjøretøyet beslaglegges opptil 12 timer'},
        [5] = {title = '§ 2 c. Meget grovt ran', class = 'Grovt lovbrudd', id = '§ 2 c.', months = 50, fine = 45000, color = 'red', description = 'Meget grovt ran straffes for</br>a)juvelran</br>b)penge og verditransport</br>c)Fleeca eller større banker</br>d)det er truet med skytevåpen eller annet særlig farlig redskap,</br>e)ranet er nøye planlagt eller bærer preg av profesjonalitet</br>f)det gjaldt en betydelig verdi</br></br>Ved avgjørelsen om det er meget grovt skal det tas i betraktning om det har blitt utsett ualminlige lidelser og skadeverk</br></br>Straffen for meget grovt ran er fengsel og bot</br></br>Hvis et kjøretøy er benyttet kan kjøretøyet beslaglegges opptil 24timer'},
        [6] = {title = '§ 3 a. Underslag', class = 'Lovbrudd', id = '§ 3 a.', months = 15, fine = 8000, color = 'orange', description = 'For underslag straffes den som med forsett om en uberettiget vinning for seg selv eller andre rettsstridig</br>a)selger, forbruker eller på annen måte tilegner seg en løsøregjenstand eller pengefordring som han besitter, men som tilhører en annen, eller</br>b)forføyer over penger han har innfordret for en annen, eller som på annen måte er betrodd ham.</br>Straffen for underslag er bot og fengsel'},
        [7] = {title = '§ 3 b. Grovt underslag', class = 'Grovt lovbrudd', id = '§ 3 b.', months = 30, fine = 16000, color = 'red', description = 'Grovt underslag straffes med fengsel og bot. Ved avgjørelsen av om underslaget er grovt skal det særlig legges vekt på om</br>a) verdien av det underslåtte er betydelig,</br>b) underslaget har pågått over lengre tid,</br>c) det er begått ved brudd på en særlig tillit som følger med en stilling, et verv eller oppdrag, eller</br>d) det er ført eller utarbeidet uriktige regnskaper eller uriktig regnskapsdokumentasjon'},
        [8] = {title = '§ 4. Utpressing', class = 'Grovt lovbrudd', id = '§ 4.', months = 20, fine = 15000, color = 'red', description = 'For utpressing straffes det med fengsel og bot den med fengsel og bot, som med forsett om å skaffe seg eller andre en uberettiget vinning tvinger noen til å handle slik at det medfører tap eller fare for tap for ham eller den han handler for, ved</br>a)annen ulovlig atferd enn den som rammes av rans paragrafene, eller</br>b)utilbørlig å true med anklage eller anmeldelse for noe straffbart, eller med å sette frem en skadelig opplysning'},
        [9] = {title = '§ 5 a. Heleri', class = 'Grovt lovbrudd', id = '§ 5 a.', months = 60, fine = 30000, color = 'red', description = 'For heleri straffes den som mottar eller skaffer seg eller andre del i utbytte av en straffbar handling. Straffen for heleri er bot og fengsel'},
        [10] = {title = '§ 5 b. Organisert heleri', class = 'Grovt lovbrudd', id = '§ 5 b.', months = 120, fine = 50000, color = 'red', description = 'Organisert heleri med samme lovtekst som heleri men i tillegg der 3 eller fler fra samme gruppering/gjeng bedriver helleri av gjenstander og utbytte kan samtlige medlemmer av gruppering/gjeng straffes som en organisasjon.'},
        [11] = {title = '§ 6 a. Hvitvasking', class = 'Lovbrudd', id = '§ 6 a.', months = 15, fine = 20000, color = 'orange', description = 'For hvitvasking straffes den eller de som yter bistand til å sikre utbyttet av en straffbar handling for seg selv eller andre ved for eksempel å innkreve, oppbevare, skjule, transportere, sende, overføre eller investere. Dette gjelder også de som blir tatt med markerte sedler. Beløp mellom 30.000 -100.000k'},
        [12] = {title = '§ 6 b. Grov hvitvasking', class = 'Grovt lovbrudd', id = '§ 6 b.', months = 30, fine = 25000, color = 'red', description = 'Ved avgjørelsen av om overtredelsen er grov, skal det særlig legges vekt på følgende</br>100k+</br>a. mengden penger det blir gjort beslag i, og</br>b. hvilken handling pengene stammer fra'},
        [13] = {title = '§ 6 c. Organisert hvitvasking', class = 'Grovt lovbrudd', id = '§ 6 c.', months = 120, fine = 50000, color = 'red', description = 'Organisert hvitvasking med samme lovtekst som hvitvasking men i tillegg</br>Der 3 eller fler fra samme gruppering/gjeng bedriver hvitvasking av penger kan samtlige medlemmer av gruppering/gjeng straffes som en organisasjon.'},
        [14] = {title = '§ 7. Brukstyveri av motorvogn mv.', class = 'Lovbrudd', id = '§ 7.', months = 5, fine = 10000, color = 'orange', description = 'For brukstyveri av motorvogn straffes den med bot og fengsel som uten å ha rett til det tar en motorvogn og bruker eller forføyer over den. Den som tilhører husstanden til eller er i tjeneste hos den som har rett til bilen, straffes likevel ikke for slikt brukstyveri.</br></br>Med motorvogn menes kjøretøy som blir drevet frem med motor.</br></br>På samme måte straffes brukstyveri av fartøy som har motor til fremdrift, og av luftfartøy.'},
        [15] = {title = '§ 8. Brukstyveri av utrykningskjøretøy', class = 'Grovt lovbrudd', id = '§ 8.', months = 40, fine = 35000, color = 'red', description = 'For brukstyveri av utrykningskjøretøy straffes den med bot og fengsel som uten å ha rett til det tar et utrykningskjøretøy og bruker eller forføyer over den.</br></br>Med utrykkningskjøretøy menes kjøretøy som blir drevet frem med motor og tilhører ambulanse, brannvesen, forsvaret eller politi.'},
        [16] = {title = '§ 9 a. Skatteundragelse', class = 'Lovbrudd', id = '§ 9 a.', months = 48, fine = 75000, color = 'orange', description = 'For skatteunndragelse straffes den eller de som med forsett unnlater å betale skatt.'},
        [17] = {title = '§ 9 b. Grov skatteundragelse', class = 'Grovt lovbrudd', id = '§ 9 b.', months = 60, fine = 150000, color = 'red', description = 'Ved avgjørelsen av om overtredelsen er grov, skal det særlig legges vekt på følgende</br></br>a. mengden penger det er snakk om, og</br>b. alvorligheten av handlingen begått.'},
        [18] = {title = '§ 10. Bedrageri', class = 'Lovbrudd', id = '§ 10.', months = 25, fine = 25000, color = 'orange', description = ''},
        [19] = {title = '§ 11. Grov bedrageri', class = 'Grovt Lovbrudd', id = '§ 11.', months = 35, fine = 35000, color = 'red', description = ''},
    },
    [9] = {
        [1] = {title = '§ 1 a. Skadeverk', class = 'Lovbrudd', id = '§ 1 a.', months = 0, fine = 5000, color = 'green', description = 'Med bot straffes den som skader, ødelegger, gjør ubrukelig eller forspiller en gjenstand som helt eller delvis tilhører en annen. For skadeverk straffes også den som uberettiget endrer, gjør tilføyelser til, ødelegger, sletter eller skjuler andres data.'},
        [2] = {title = '§ 1 b. Grovt skadeverk', class = 'Lovbrudd', id = '§ 1 b.', months = 10, fine = 10000, color = 'orange', description = 'Grovt skadeverk straffes med bot og fengsel. Ved avgjørelsen av om skadeverket er grovt skal det særlig legges vekt på</br></br>a)skadeverkets art og objekt, for eksempel om det er rettet mot gjenstander til alminnelig nytte eller pryd, eller som har historisk, nasjonal eller religiøs verdi,</br>b)om skaden er av et stort omfang,</br>c)om det var motivert av fornærmedes hudfarge, nasjonale eller etniske opprinnelse, religion, livssyn, homofile orientering eller nedsatte funksjonsevne, og</br>d)om det er begått ved flere anledninger, av flere i fellesskap eller har et systematisk eller organisert preg.</br></br>Skadeverk som innebærer ødeleggelse av gjenstand som har en betydelig historisk, nasjonal eller religiøs verdi, eller som innebærer en svært omfattende ødeleggelse av eiendom, regnes som særlig grovt skadeverk. Det samme gjelder skadeverk som har til følge slik ødeleggelse, tap av menneskeliv eller betydelig skade på kropp eller helse, eller nærliggende fare for slike følger.'},
        [3] = {title = '§ 2. Fremkalling av fare for allmennheten', class = 'Grovt lovbrudd', id = '§ 2.', months = 60, fine = 25000, color = 'red', description = 'Med fengsel og bot straffes den som forårsaker brann, oversvømmelse, sprengning, sammenstyrtning, sjøskade, jernbaneulykke, lommetennisulykke, luftfartsulykke eller lignende ulykke, som lett kan medføre tap av menneskeliv.'},
    },
    [10] = {
        [1] = {title = '§ 1. Dokumentforfalskning', class = 'Lovbrudd', id = '§ 1.', months = 10, fine = 15000, color = 'orange', description = 'Med bot straffes den som </br></br> a) ettergjør eller forfalsker et dokument, eller anskaffer et ettergjort eller forfalsket dokument med forsett om bruke det eller la det fremstå som ekte eller uforfalsket, </br></br> b) rettsstridig bruker et dokument som nevnt i bokstav a og lar det fremstå som ekte eller uforfalsket, eller </br></br> c) utsteder et dokument og uriktig tillegger seg en stilling som er av vesentlig betydning for dokumentets bevisverdi, og lar dokumentet fremstå som riktig. </br></br> Med dokument menes i dette kapittel en informasjonsbærer som gjelder et rettsforhold eller ellers egner seg som bevis for et rettsforhold'},
        [2] = {title = '§ 2. Uriktig erklæring til bruk som bevis', class = 'Lovbrudd', id = '§ 2.', months = 12, fine = 15000, color = 'orange', description = 'Med bot og fengsel straffes den som</br></br>a)i et dokument utstedt som ledd i forvaltningens virksomhet, i rettspleie eller i en helseattest gir en uriktig erklæring som er bestemt til å brukes som bevis,</br></br>b)bruker som riktig en slik erklæring, eller</br></br>c)forsettlig eller grovt uaktsomt utferdiger uriktig dokument som er egnet som bevis for å oppnå skatte- eller avgiftsmessige fordeler.'},
        [3] = {title = '§ 3 a. Korrupsjon', class = 'Grovt lovbrudd', id = '§ 3 a.', months = 36, fine = 25000, color = 'red', description = 'Med bot og fengsel straffes den som straffes den eller de som unnlater utøvelsen av oppgaver tilknyttet stilling, verv eller andre oppdrag. Det er et viktig å skille mellom korrupsjon og brudd på arbeidskontrakt.'},
        [4] = {title = '§ 3 b. Grov korrupsjon', class = 'Grovt lovbrudd', id = '§ 3 b.', months = 60, fine = 50000, color = 'red', description = 'Grov korrupsjon straffes med bot og fengsel. Ved avgjørelsen av om overtredelsen er grov, skal det særlig legges vekt på følgende</br>a. om den har eller kunne hatt til følge betydelig økonomisk fordel,</br>b. om den har eller kunne hatt grove konsekvenser for andre, og</br>b. alvorligheten av handlingen begått.'},
        [5] = {title = '§ 4 a. Brudd på arbeidskontrakt', class = 'Lovbrudd', id = '§ 4 a.', months = 0, fine = 50000, color = 'orange', description = 'For brudd på arbeidskontrakt straffes den eller de som bryter med regler på arbeidsplassen eller utfører en ulovlig handling i/på arbeid. Alle som er ansatt et sted er å anse under en kontrakt hvis ikke annet er spesifisert.'},
        [6] = {title = '§ 4 b. Grovt brudd på arbeidskontrakt', class = 'Grovt lovbrudd', id = '§ 4 b.', months = 30, fine = 100000, color = 'red', description = 'Ved avgjørelsen av om overtredelsen er grov, skal det særlig legges vekt på følgende</br></br</br>a. inntjening tapt for bedrift,</br>b. handlingens påvirkning på bedriftens rykte, og</br>c. alvorligheten av handlingen begått'},
        [7] = {title = '§ 5. Ugyldig oppsigelse', class = 'Grovt lovbrudd', id = '§ 5.', months = 0, fine = 0, color = 'red', description = 'Ved avgjørelsen om oppsigelsen er ugyldig må det trekkes til tinghuset for en avgjørelse der. '},
    },
    [11] = {
        [1] = {title = '§ 1. Fartsovertredelse i en 60 sone', class = 'Lovbrudd', id = '§ 1.', months = 0, fine = 20000, color = 'orange', description = 'Fartsovertredelse med</br>a) 5-10kmt over fartsgrense = 75% avslag av bot - 5000kr</br>b) 11-20kmt over fartsgrense = 60% avslag av bot - 8000kr</br>c) 21-30kmt over fartsgrense = 30% avslag av bot - 14000kr</br>D) 31-80kmt over fartsgrense = 0% avslag i bot pluss førerkortbeslag - 20000kr</br>E) 81+ kmt over fartsgrense = Er uforsvarlig kjøring og endres til § 10.14</br></br>Er overtredelsen gjort med registrert kjøretøy kan det på pkt D bli satt 1 prikk på kjøretøyet. </br></br> Les § 10.28 for systemet rundt prikker'},
        [2] = {title = '§ 2. Fartsovertredelse i en 80 sone', class = 'Lovbrudd', id = '§ 2.', months = 0, fine = 20000, color = 'orange', description = 'Fartsovertredelse med</br>a) 5-10kmt over fartsgrense = 75% avslag av bot - 5000kr</br>b) 11-20kmt over fartsgrense = 60% avslag av bot - 8000kr</br>c) 21-30kmt over fartsgrense = 30% avslag av bot - 14000kr</br>D) 31-80kmt over fartsgrense = 0% avslag i bot pluss førerkortbeslag - 20000kr</br>E) 81+ kmt over fartsgrense = Er uaktsom kjøring og endres til § 10.15</br></br>Er overtredelsen gjort med registrert kjøretøy kan det på pkt D bli satt 1 prikk på kjøretøyet. </br></br>Les § 10.28 for systemet rundt prikker'},
        [3] = {title = '§ 3. Fartsovertredelse i en 120 sone', class = 'Lovbrudd', id = '§ 3.', months = 0, fine = 20000, color = 'orange', description = 'Fartsovertredelse med</br>a) 5-10kmt over fartsgrense = 75% avslag av bot - 5000kr</br>b) 11-20kmt over fartsgrense = 60% avslag av bot - 8000kr</br>c) 21-30kmt over fartsgrense = 30% avslag av bot - 14000kr</br>D) 31-80kmt over fartsgrense = 0% avslag i bot pluss førerkortbeslag - 20000kr</br>E) 81+ kmt over fartsgrense = Er grov uaktsom kjøring og endres til § 10.16</br></br>Er overtredelsen gjort med registrert kjøretøy kan det på pkt D bli satt 1 prikk på kjøretøyet. </br></br> Les § 10.28 for systemet rundt prikker'},
        [4] = {title = '§ 4. Uforsvarlig kjøring', class = 'Grovt lovbrudd', id = '§ 4.', months = 10, fine = 20000, color = 'red', description = 'Uforsvarlig kjøring av en sånn art at kjøringen er fare for enten seg selv, andre eller på områder ikke angitt/egnet for kjøring. Straffes med bot, fengsel og førerkort beslag.</br></br>Er det benyttet et registrert kjøretøy så kan dette medføre i 1-2 prikker på kjøretøyet</br></br>Les § 10.28 for systemet rundt prikker'},
        [5] = {title = '§ 5. Uaktsom kjøring', class = 'Grovt lovbrudd', id = '§ 5.', months = 15, fine = 20000, color = 'red', description = 'Uaktsom kjøring av en sånn art at kjøringen er fare for enten seg selv, andre eller på områder ikke angitt/egnet for kjøring. Straffes med bot, fengsel og førerkort beslag. Kjøretøyet kan beslaglegges opptil 6timer.</br></br>Er det benyttet et registrert kjøretøy så kan dette medføre i 2-3 prikker på kjøretøyet</br></br>Les § 10.28 for systemet rundt prikker'},
        [6] = {title = '§ 6. Grov uaktsom kjøring', class = 'Grovt lovbrudd', id = '§ 6.', months = 20, fine = 25000, color = 'red', description = 'Grov uaktsom kjøring av en sånn art at kjøringen er stor fare for enten seg selv, andre eller på områder ikke angitt/egnet for kjøring. Straffen for grov uaktsom kjøring er dersom kjøringen har hatt resultat til følge død eller betydelig skade på kropp eller helse, og lovbryteren har utvist uaktsomhet med hensyn til følgen eller kunne ha innsett muligheten for den. Kjøretøyet som er brukt kan beslaglegges opptil 12timer</br></br>Er det benyttet et registrert kjøretøy så kan dette medføre i 3-4 prikker på kjøretøyet</br></br>Les § 10.28 for systemet rundt prikker'},
        [7] = {title = '§ 7. Kjøring i ruspåvirket tilstand ', class = 'Lovbrudd', id = '§ 7.', months = 5, fine = 20000, color = 'orange', description = 'I Norge er det ulovlig å kjøre bil med over 0,2 i promille. Å kjøre bil etter at man har drukket alkohol er både livsfarlig og dyrt. Ikke så lenge etter at man har drukket alkohol vil de fleste av oss kjenne at alkohol påvirker kroppen vår. Alkoholen blir tatt opp i blodet, og man kan måle om man har promille. Eller påvirket av andre rusmidler eller legemidler som ikke er egnet til det traffikale bildet.</br></br>Er det benyttet et registrert kjøretøy så kan dette medføre i opptil 2 prikker på kjøretøyet</br></br>Les § 10.28 for systemet rundt prikker'},
        [8] = {title = '§ 8 a. Kjøring uten sertifikat', class = 'Lovbrudd', id = '§ 8 a.', months = 0, fine = 20000, color = 'orange', description = 'Kjøring uten gyldig sertifikat for det brukte framkomstmiddel. Den som skal føre motorvogn må ha førerett og ha ervervet førerkort der dette kreves, samt eventuelt gyldig kompetansebevis, for vedkommende gruppe av motorvogner.</br></br>Kjører vedkommende i eget eid kjøretøy så vil kjøretøyet bli inntauet for opptil 2 timer og kan få 1 prikk på kjøretøyet</br></br>Er ikke vedkommende eier av kjøretøyet skal eier forsøkes kontaktet og varslet'},
        [9] = {title = '§ 8 b. Gjenntagene kjøring uten sertifikat', class = 'Grovt lovbrudd', id = '§ 8 b.', months = 20, fine = 20000, color = 'red', description = 'Ved gjentagende overtredelser for kjøring uten sertifikat. Tatt 2+ ganger uten å ha innehatt sertifikatet i mellomtiden. </br></br>Kjøring uten gyldig sertifikat for det brukte framkomstmiddel. Den som skal føre motorvogn må ha førerett og ha ervervet førerkort der dette kreves, samt eventuelt gyldig kompetansebevis, for vedkommende gruppe av motorvogner.</br></br>Kjører vedkommende i eget eid kjøretøy så vil kjøretøyet bli inntauet for opptil 6 timer og kan få 3 prikker på kjøretøyet</br></br>Er ikke vedkommende eier av kjøretøyet skal eier forsøkes kontaktet og bli varslet om forholdet og kjøretøyet vil få 1 prikk'},
        [10] = {title = '§ 9 a. Parkeringsovertredelse', class = 'Lovbrudd', id = '§ 9 a.', months = 0, fine = 1500, color = 'green', description = 'Hvis en parkerer på ikke egnede områder, til hinder for normal traffikk og utrykknings kjøretøy straffes med bøter. Hvis bilen ikke blir flyttet etter bot er gitt så politiet fritt til å få den tauet på eiers regning. </br></br> Dette kan gjøres ved å inntaue kjøretøyet og eier kan hente ut kjøretøyet for angitt pris. Her må det dokumenteres i en rapport og skrives inn i SVV på kjøretøyet'},
        [11] = {title = '§ 9 b. Grov parkeringsovertredelse', class = 'Lovbrudd', id = '§ 9 b.', months = 0, fine = 3500, color = 'green', description = 'Hvis en ved gjentatte hendelser parkerer på ikke egnede områder, til hinder for normal traffikk og utrykknings kjøretøy straffes med bøter. Hvis bilen ikke blir flyttet etter bot er gitt så politiet fritt til å inndra kjøretøyet intill 4 timer. </br></br> Dette kan gjøres ved å inntaue kjøretøyet og eier kan hente ut kjøretøyet for angitt pris. Her må det dokumenteres i en rapport og skrives inn i SVV på kjøretøyet'},
        [12] = {title = '§ 10. Kjøretøyet har vesentlige feil og mangler', class = 'Lovbrudd', id = '§ 10.', months = 0, fine = 7500, color = 'greem', description = 'Fører av kjøretøy er pliktig til å sørge for at kjøretøyet er i forsvarlig stand, helt og funksjonelt og uten mangler. Eller har tilleggsutstyr ikke godkjent i det trafikale bilde som f eks som neon og lykter som ikke har en korrekt farge i vegtrafikk bildet uten korrekte godkjennelser og papirer fra autorisert verksted.</br></br>Utstyr som ikke er godkjent - </br>a- Lys under bilen (neonlys) skal være avslått i offentlig trafikk. Lovlig når kjøretøyet er parkert eller stilles ut. Men, med godkjennelse fra autorisert verksted, frafaller denne da de har målt korrekt lumen ikke er til forstyrrelse. </br>b- Nitro montert i den hensikt å brukes på motor i vanlig trafikkbilde. Frakoblet utstyr for show kjøretøy er godkjent.</br>c- Full Soting foran A stolpe. Fullsoting foran A stolpe er ikke godkjent, sjåføren skal ha tilstrekkelig med sikt ut frontrute. Hvis et autorisert verksted har godkjent sikt så vil denne frafalle</br>d- Fullsoting foran A stolpe kan ved søknad godkjennes av autorisert verksted ved utstedt lisensiering innenfor gitte kriterier som: firmabil/tjenestebil ved særlig hensyn til kunde/klientforhold, nødetaters kjøretøy ved frakt av tredjeperson, ved medisinsk grunnlag attestert av helse. Og så lenge sjåfør har tilstrekkelig med sikt. </br>e- I for stor grad negativ eller positiv camber vinkel </br>f- Dekkdimensjon bredere enn bakre hjulbue, foran eller indre.</br>g- kjøretøyet er uten gyldig skilt </br></br> Eier av kjøretøyet skal ha rimelig mulighet til å tilrette seg pålegg fra politiet til enten å endre kjøretøyet til forsvarlig stand, eller innhente godkjennelser. Ved gjentatte brudd på dette vil det defineres som brudd på politiets gjentagene pålegg'},
        [13] = {title = '§ 11. Uregistrert kjøretøy', class = 'Lovbrudd', id = '§ 11.', months = 0, fine = 10000, color = 'orange', description = 'Bil eller motoriserte kjøretøy som ikke er registrert i cadsystemet. Det er sjåføren av kjøretøyet som er ansvarlig for at bilen er registrert i cad systemet'},
        [14] = {title = '§ 12. Vinscratchet kjøretøy', class = 'Grovt lovbrudd', id = '§ 12.', months = 10, fine = 25000, color = 'red', description = 'Et kjøretøy som er modifisert dithen der chassisnummeret er fjernet eier og eller fører av det modifiserte kjøretøyet straffes med fengsel og bot og kjøretøyet skal konfiskeres og beslaglegges med øyeblikklig virkning. '},
        [15] = {title = '§ 13. Forbud mot ulovlig drosjevirksomhet', class = 'Lovbrudd', id = '§ 13.', months = 0, fine = 8000, color = 'green', description = 'Personer som driver drosjevirksomhet må ha drosjeløyve fra Statens Vegvesen. Ved gjentatte brudd på denne paragrafen kan personens kjøretøy bli inntauet i opptil 24timer av politiet. '},
        [16] = {title = '§ 14. Generelle helsekrav ved psykiske lidelser og svekkelser', class = 'Lovbrudd', id = '§ 14.', months = 0, fine = 0, color = 'green', description = 'Generelle helsekrav ved psykiske lidelser og svekkelser. Helsekrav er ikke oppfylt ved psykisk lidelse eller svekkelse dersom liten sykdomsinnsikt, avvikende atferd, svikt i impulskontroll eller sviktende vurderings- og tilpasningsevne medfører trafikksikkerhetsrisiko. Her må medisinsk sakskyndige inn å avgi en avklaring på om alminnelige regler om førerrett, førerkort, førerprøve og kompetansebevis skal inndras. Og varigheten av dette'},
        [17] = {title = '§ 15 a. D Boost', class = 'Lovbrudd', id = '§ 15 a.', months = 15, fine = 8000, color = 'orange', description = 'Den eller de som på bestilling stjeler et kjøretøy etter oppdragsgivers bestilling.'},
        [18] = {title = '§ 15 b. C Boost', class = 'Lovbrudd', id = '§ 15 b.', months = 20, fine = 12000, color = 'orange', description = 'Den eller de som på bestilling stjeler et kjøretøy etter oppdragsgivers bestilling.'},
        [19] = {title = '§ 15 c. B Boost', class = 'Lovbrudd', id = '§ 15 c.', months = 25, fine = 24000, color = 'orange', description = 'Den eller de som på bestilling stjeler et kjøretøy etter oppdragsgivers bestilling.'},
        [20] = {title = '§ 15 d. A Boost', class = 'Grovt lovbrudd', id = '§ 15 d.', months = 30, fine = 36000, color = 'red', description = 'Den eller de som på bestilling stjeler et kjøretøy etter oppdragsgivers bestilling.'},
        [21] = {title = '§ 15 e. S Boost', class = 'Grovt lovbrudd', id = '§ 15 e.', months = 35, fine = 43000, color = 'red', description = 'Den eller de som på bestilling stjeler et kjøretøy etter oppdragsgivers bestilling.'},
        [22] = {title = '§ 15 f. S+ Boost', class = 'Grovt lovbrudd', id = '§ 15 f.', months = 40, fine = 62000, color = 'red', description = 'Den eller de som på bestilling stjeler et kjøretøy etter oppdragsgivers bestilling.'},
        [23] = {title = '§ 16. Påbud om bruk av hjelm', class = 'Lovbrudd', id = '§ 16.', months = 0, fine = 1999, color = 'green', description = 'Enhver skal bruke godkjent styrthjelm under kjøring med beltemotorsykkel, to- og trehjuls motorvogn (herunder firehjuls motorsykkel), sidevogn til tohjuls motorsykkel eller i slede til beltemotorsykkel.</br>Påbudet gjelder likevel ikke:</br>A) Når kjøretøyet står stille'},
        [24] = {title = '§ 17 a. Gateracing', class = 'Lovbrudd', id = '§ 17 a.', months = 10, fine = 15000, color = 'orange', description = 'Den eller de som deltar i kappløp med motorkjøretøy utenfor godkjent bane.</br></br>Kjøretøyet som ble brukt i handlingen kan beslaglegges i opptil 12 timer.'},
        [25] = {title = '§ 17 b. Gateracing med premiering', class = 'Grovt lovbrudd', id = '§ 17 b.', months = 25, fine = 25000, color = 'red', description = 'Samme lovtekst som gateracing </br></br> Organisert gateracing</br>Der tre eller fler fra samme gruppering/gjeng bedriver ulovlig racing kan samtlige medlemmer av gruppering/gjeng straffes som en organisasjon.'},
        [26] = {title = '§ 17 c. Organisert gateracing', class = 'Grovt lovbrudd', id = '§ 17 c.', months = 120, fine = 50000, color = 'red', description = 'Samme lovtekst som gateracing </br></br> Organisert gateracing</br>Der tre eller fler fra samme gruppering/gjeng bedriver ulovlig racing kan samtlige medlemmer av gruppering/gjeng straffes som en organisasjon.'},
        [27] = {title = '§ 18. Prikkbelastet kjøretøy', class = 'Lovbrudd', id = '§ 18.', months = 0, fine = 0, color = 'green', description = 'Les på informasjon rundt prikkbelastning under politiets interne informasjons side'},
    },
    [12] = {
        [1] = {title = '§ 1. Medvirkning', class = 'Lovbrudd', id = '§ 1.', months = 0, fine = 0, color = 'orange', description = 'Et straffebrudd rammer også den som medvirker til overtredelsen, når ikke annet er bestemt. Hvis annet skal bestemmes så skal den som skal idømmes medvirkning ikke ha vært med på hele hendelsen eller store deler. Men kun ha hatt en liten aktiv bistående rolle. Derimot sørger vedkommende for at de hovedmistenkte kommer seg unna grunnet vedkommende sin bistand, vil vedkommende kunne straffes i sin helhet og kan også straffes inklusive de lovbrudd som de hovedmistenkte ville bli siktet for. '},
        [2] = {title = '§ 2. Forsøk', class = 'Lovbrudd', id = '§ 2.', months = 0, fine = 0, color = 'orange', description = 'Den som har forsett om å fullbyrde et lovbrudd som kan medføre fengsel, og som foretar noe som leder direkte mot utføringen, straffes for forsøk, når ikke annet er bestemt. Den som frivillig avstår fra å fullbyrde lovbruddet eller avverger at det blir fullbyrdet, straffes likevel ikke for forsøk. Blir vedkommende tatt i fersk gjerning og avbryter sitt pågående lovbrudd og overgir seg vil kunne straffes for forsøk hvis lovbruddet ikke har blitt fullbyrdet. '},
        [3] = {title = '§ 3. Nødrett', class = 'Formildende', id = '§ 3.', months = 0, fine = 0, color = 'green', description = 'En handling som ellers ville være straffbar, er lovlig når</br>a)den blir foretatt for å redde liv, helse, eiendom eller en annen interesse fra en fare for skade som ikke kan avverges på annen rimelig måte, og</br>b)denne skaderisikoen er langt større enn skaderisikoen ved handlingen.'},
        [4] = {title = '§ 4. Nødverge', class = 'Formildende', id = '§ 4.', months = 0, fine = 0, color = 'green', description = 'En handling som ellers ville være straffbar, er lovlig når den</br>a)blir foretatt for å avverge et ulovlig angrep,</br>b)ikke går lenger enn nødvendig, og</br>c)ikke går åpenbart ut over hva som er forsvarlig under hensyn til hvor farlig angrepet er, hva slags interesse som angrepet krenker, og angriperens skyld.</br></br>Regelen i første ledd gjelder tilsvarende for den som iverksetter en lovlig pågripelse eller søker å hindre at noen unndrar seg varetektsfengsling eller gjennomføring av frihetsstraff.</br></br>Utøving av offentlig myndighet kan bare møtes med nødverge når myndighetsutøvingen er ulovlig, og den som gjennomfører den, opptrer forsettlig eller grovt uaktsomt.'},
        [5] = {title = '§ 5. Selvtekt', class = 'Formildende', id = '§ 5.', months = 0, fine = 0, color = 'green', description = 'En handling som ellers ville være straffbar, er lovlig når den som har retten, handler for å gjenopprette en ulovlig endret tilstand, og det ville være urimelig å måtte vente på myndighetenes bistand. Makt mot en person kan bare brukes når rettskrenkelsen er åpenbar, og må ikke gå lenger enn forsvarlig.'},
        [6] = {title = '§ 6. Tilregnelighet', class = 'Formildende', id = '§ 6.', months = 0, fine = 0, color = 'green', description = 'For å kunne straffes må lovbryteren være tilregnelig på handlingstidspunktet. Lovbryteren er ikke tilregnelig dersom han på handlingstidspunktet er</br>a)under 15 år,</br>b)psykotisk,</br>c)psykisk utviklingshemmet i høy grad, eller</br>d)har en sterk bevissthetsforstyrrelse.</br></br>Bevissthetsforstyrrelse som er en følge av selvforskyldt rus, fritar ikke for straff'},
    },
    [13] = {
        [1] = {title = '§ 1. Skjerpende', class = 'Grovt lovbrudd', id = '§ 1.', months = 0, fine = 0, color = 'red', description = 'Ved straffutmålingen skal det i skjerpende retning især tas i betraktning at lovbruddet: </br></br> a) er begått med midler eller metoder som er særlig farlige eller har stort skadepotensial, </br> b) har satt menneskers liv eller helse i fare eller voldt velferdstap, </br> c) er tilsiktet et vesentlig mer alvorlig resultat eller det lett kunne ha blitt følgen, </br> d) er begått på en særlig hensynsløs måte, </br> e) er ledd i en planlagt eller organisert virksomhet, </br> f) er begått av flere i fellesskap, </br> g) er forøvet ved at lovbryteren har utnyttet eller forledet unge personer, personer i en meget vanskelig livssituasjon, som er psykisk utviklingshemmet eller står i et avhengighetsforhold til lovbryteren, </br> h) har rammet personer som er forsvarsløse eller særlig utsatt for lovbrudd, </br> i) har sin bakgrunn i andres religion eller livssyn, hudfarge, nasjonale eller etniske opprinnelse, homofile orientering, funksjonsevne eller andre forhold som støter an mot grupper med et særskilt behov for vern, </br> j) er begått i offentlig tjeneste eller er forøvet ved brudd på en særlig tillit, </br> k) er begått av noen som tidligere er ilagt en strafferettslig reaksjon for liknende handlinger eller andre handlinger som er av betydning for saken, </br> l) er begått i nærvær av barn under 15 år. </br></br> Kan gi opp til 100% straffeøkende dom over dette så må dommer kontaktes '},
        [2] = {title = '§ 2. Formildende omstendigheter', class = 'Formildende', id = '§ 2.', months = 0, fine = 0, color = 'green', description = 'Ved straffutmålingen skal det i formildende retning især tas i betraktning at: </br></br> a) det foreligger en situasjon eller tilstand som nevnt i § 80 bokstav b, c, d, e, i eller j, </br> b) lovbryteren har forebygget, gjenopprettet eller begrenset skaden eller velferdstapet voldt ved lovbruddet, eller søkt å gjøre det, </br> c) lovbruddet i betydelig grad er foranlediget av den skadelidtes forhold, </br> d) lovbryteren på handlingstidspunktet har redusert evne til realistisk å vurdere sitt forhold til omverdenen på grunn av psykisk lidelse, psykisk utviklingshemming, bevissthetsforstyrrelse som ikke er en følge av selvforskyldt rus, eller en sterk sinnsbevegelse, </br> e) det har gått lang tid siden lovbruddet, eller saksbehandlingen har tatt lengre tid enn rimelig ut fra lovbruddets art, uten at lovbryteren kan lastes for dette, </br> f) lovbryteren har avgitt en uforbeholden tilståelse, eller i vesentlig grad bidratt til oppklaring av andre lovbrudd, </br> g) lovbryteren selv er hardt rammet av lovbruddet, eller straffreaksjonen vil bli en sterk belastning på grunn av høy alder, sykdom eller andre omstendigheter, </br> h) det er gode utsikter til rehabilitering, </br> i) lovbryteren var under 18 år på handlingstidspunktet.'},
        [3] = {title = '§ 3. Fastsetting av straff under minstestraffen eller til en mildere straffart', class = 'Formildende', id = '§ 3.', months = 0, fine = 0, color = 'green', description = 'Straffen kan settes under minstestraffen i straffebudet eller til en mildere straffart når lovbryteren </br></br> A)</br></br> 1.uten å vite at han er mistenkt i vesentlig grad har forebygget eller gjenopprettet skaden ved lovbruddet, eller </br></br> 2. har avlagt en uforbeholden tilståelse, </br></br> b) dømmes for forsøk, </br></br> c) </br> 1. har handlet på grunn av avhengighetsforhold til en annen deltaker, eller </br> 2. har deltatt bare i liten grad, </br> d) har overskredet grensene for </br> 1.nødrett (jf. § 17), </br> 2.nødverge (jf. § 18), eller </br> 3.selvtekt (jf. § 19), </br> e) har handlet i berettiget harme, under tvang eller under overhengende fare, </br> f) på handlingstidspunktet har en alvorlig psykisk lidelse med en betydelig svekket evne til realistisk å vurdere sitt forhold til omverdenen, men ikke er psykotisk, </br> g) på handlingstidspunktet er psykisk utviklingshemmet i lettere grad, </br> h) på handlingstidspunktet har en noe mindre sterk bevissthetsforstyrrelse enn den som fritar for straff etter § 20 bokstav d. Er bevissthetsforstyrrelsen en følge av selvforskyldt rus, gjelder dette likevel bare når særdeles formildende omstendigheter tilsier det, </br> i) på handlingstidspunktet er under 18 år, eller </br> j) har handlet i uaktsom rettsuvitenhet ved overtredelser av straffebud som krever forsett eller grov uaktsomhet.'},
        [4] = {title = '§ 4. Forhold som kan føre til straffritak', class = 'Formildende', id = '§ 4.', months = 0, fine = 0, color = 'green', description = 'Retten kan frifinne den som </br> a) uten å vite at han er mistenkt, i vesentlig grad har forebygget eller gjenopprettet skaden ved et lovbrudd som kan straffes med bot, eller </br> b) har overskredet grensene for </br> 1. nødrett (jf. § 17), </br> 2. nødverge (jf. § 18), eller </br> 3. selvtekt (jf. § 19), </br></br> og særlige grunner tilsier frifinnelse'},
        [5] = {title = '§ 5. Varetektsfradrag', class = 'Formildende', id = '§ 5.', months = 0, fine = 0, color = 'green', description = 'Den tiden den siktede har vært berøvet friheten i anledning av saken, kommer til fradrag i straffen etter reglene i denne paragraf. Ved idømming av fengselsstraff og bot gis varetektsfradraget først i fengselsstraffen. Ved idømming av forvaring gis varetektsfradraget fullt ut både i minstetiden og i tidsrammen </br></br> Ved idømming av samfunnsstraff gis varetektsfradraget i den subsidiære fengselsstraffen samtidig som antallet timer samfunnsstraff og gjennomføringstiden reduseres forholdsmessig. I samarbeid med kriminalomsorgen vil dette kunne utføres. Å de vil kunne reddusere soning i henhold til sine rettningslinjer'},
    },
    [14] = {
        [1] = {title = '§ 1. Opphør av straffansvar ved foreldelse', class = 'Formildende', id = '§ 1.', months = 0, fine = 0, color = 'green', description = 'En handling kan ikke straffes når foreldelse er inntrådt dommer sin avgjørelse'},
        [2] = {title = '§ 2. Foreldelsesfristen', class = 'Formildende', id = '§ 2.', months = 0, fine = 0, color = 'green', description = 'Fristen for foreldelse av straffansvar er</br>a)2 år når den høyeste lovbestemte straffen er bot eller fengsel inntil 1 år,</br>b)5 år når den høyeste lovbestemte straffen er fengsel inntil 3 år,</br>c)10 år når den høyeste lovbestemte straffen er fengsel inntil 10 år,</br>d)15 år når den høyeste lovbestemte straffen er fengsel inntil 15 år,</br>e)25 år når den høyeste lovbestemte straffen er fengsel inntil 21 år.</br>Ved beregningen av fristen er det uten betydning at en annen straff kan idømmes ved siden av bot eller fengselsstraff.</br></br>Har noen i samme handling begått flere lovbrudd som etter første ledd skulle foreldes til forskjellig tid, gjelder den lengste fristen for alle lovbruddene.'},
    },
    [15] = {
        [1] = {title = '§ 1 a. Terrorhandlinger', class = 'Grovt lovbrudd', id = '§ 1 a.', months = 160, fine = 160000, color = 'red', description = 'Terrorhensikt foreligger dersom en handling som nevnt i første ledd begås i den hensikt</br>a)å forstyrre alvorlig en funksjon av grunnleggende betydning i samfunnet, som for eksempel lovgivende, utøvende eller dømmende myndighet, energiforsyning, sikker forsyning av mat eller vann, bank- og pengevesen eller helseberedskap og smittevern,</br>b)å skape alvorlig frykt i en befolkning, eller</br>c)urettmessig å tvinge offentlige myndigheter eller en mellomstatlig organisasjon til å gjøre, tåle eller unnlate noe av vesentlig betydning for landet eller organisasjonen, eller for et annet land eller en mellomstatlig organisasjon.</br></br>Den som har forsett om å fullbyrde et lovbrudd som nevnt i første ledd eller § 132, og foretar handlinger som legger til rette for og peker mot gjennomføringen, straffes for forsøk. Forsøket straffes mildere enn fullbyrdet overtredelse. § 16 annet ledd gjelder tilsvarende.'},
        [2] = {title = '§ 1 b. Grove terrorhandlinger', class = 'Grovt lovbrudd', id = '§ 1 b.', months = 350, fine = 350000, color = 'red', description = 'Grov overtredelse av § 15.10A straffes med fengsel inntil 14 år. Ved avgjørelsen av om terrorhandlingen er grov, skal det særlig legges vekt på om den</br>a)har medført tap av flere menneskeliv eller svært omfattende ødeleggelse av eiendom eller miljø, eller særlig nærliggende fare for det,</br>b)er utført med særlig skadelige midler,</br>c)er begått av en person som i kraft av sin stilling nyter en særlig tillit som kan utnyttes til å gjennomføre en terrorhandling. </br> d)har vært gjenntagende hendelser av lignende situasjoner'},
        [3] = {title = '§ 2. Terrortrusler', class = 'Grovt lovbrudd', id = '§ 2.', months = 85, fine = 85000, color = 'red', description = 'Den som truer med å begå en handling som nevnt i § 15.10A og § 15.10B, straffes med fengsel inntil 7 år.</br></br> Dersom trusselen leder til en følge som nevnt i § 15.10B annet ledd, straffes handlingen med fengsel inntil 10 år.'},
        [4] = {title = '§ 3. Kapring av luftfartøy og skip mv.', class = 'Grovt lovbrudd', id = '§ 3.', months = 40, fine = 40000, color = 'red', description = 'Den som ved vold, trusler, teknologi eller på annen ulovlig måte tiltvinger seg kontroll over et luftfartøy i tjeneste eller et skip, eller på annen måte oppnår kontroll over eller griper inn i en flygning eller seilas, straffes med fengsel inntil 14 år. </br></br> På samme måte straffes den som med slike midler tiltvinger seg kontroll over innretninger eller anlegg på kontinentalsokkelen.'},
        [5] = {title = '§ 4. Forstyrrelse av den sikre drift av luftfartøy og skip mv.', class = 'Grovt lovbrudd', id = '§ 4.', months = 30, fine = 30000, color = 'red', description = 'Med fengsel inntil 6 år straffes den som ved vold, materiell ødeleggelse, meddelelse av feilaktig informasjon eller på annen måte forstyrrer den sikre drift av luftfartøy, flyplass, skip eller innretninger eller anlegg på kontinentalsokkelen, og derved volder fare for tap av menneskeliv eller betydelig skade på kropp, eiendom eller miljø'},
        [6] = {title = '§ 5. Farefull bruk og brukstyveri av luftfartøy og skip', class = 'Grovt lovbrudd', id = '§ 5.', months = 50, fine = 50000, color = 'red', description = 'Med fengsel inntil 7 år straffes den som fører eller bruker et luftfartøy eller skip med forsett om derved å volde tap av menneskeliv eller betydelig skade på kropp, eiendom eller miljø.'},
    }
}

Config.AllowedJobs = {}
for index, value in pairs(Config.PoliceJobs) do
    Config.AllowedJobs[index] = value
end
for index, value in pairs(Config.AmbulanceJobs) do
    Config.AllowedJobs[index] = value
end
for index, value in pairs(Config.DojJobs) do
    Config.AllowedJobs[index] = value
end

Config.ColorNames = {
    [0] = "Metallic Black",
    [1] = "Metallic Graphite Black",
    [2] = "Metallic Black Steel",
    [3] = "Metallic Dark Silver",
    [4] = "Metallic Silver",
    [5] = "Metallic Blue Silver",
    [6] = "Metallic Steel Gray",
    [7] = "Metallic Shadow Silver",
    [8] = "Metallic Stone Silver",
    [9] = "Metallic Midnight Silver",
    [10] = "Metallic Gun Metal",
    [11] = "Metallic Anthracite Grey",
    [12] = "Matte Black",
    [13] = "Matte Gray",
    [14] = "Matte Light Grey",
    [15] = "Util Black",
    [16] = "Util Black Poly",
    [17] = "Util Dark silver",
    [18] = "Util Silver",
    [19] = "Util Gun Metal",
    [20] = "Util Shadow Silver",
    [21] = "Worn Black",
    [22] = "Worn Graphite",
    [23] = "Worn Silver Grey",
    [24] = "Worn Silver",
    [25] = "Worn Blue Silver",
    [26] = "Worn Shadow Silver",
    [27] = "Metallic Red",
    [28] = "Metallic Torino Red",
    [29] = "Metallic Formula Red",
    [30] = "Metallic Blaze Red",
    [31] = "Metallic Graceful Red",
    [32] = "Metallic Garnet Red",
    [33] = "Metallic Desert Red",
    [34] = "Metallic Cabernet Red",
    [35] = "Metallic Candy Red",
    [36] = "Metallic Sunrise Orange",
    [37] = "Metallic Classic Gold",
    [38] = "Metallic Orange",
    [39] = "Matte Red",
    [40] = "Matte Dark Red",
    [41] = "Matte Orange",
    [42] = "Matte Yellow",
    [43] = "Util Red",
    [44] = "Util Bright Red",
    [45] = "Util Garnet Red",
    [46] = "Worn Red",
    [47] = "Worn Golden Red",
    [48] = "Worn Dark Red",
    [49] = "Metallic Dark Green",
    [50] = "Metallic Racing Green",
    [51] = "Metallic Sea Green",
    [52] = "Metallic Olive Green",
    [53] = "Metallic Green",
    [54] = "Metallic Gasoline Blue Green",
    [55] = "Matte Lime Green",
    [56] = "Util Dark Green",
    [57] = "Util Green",
    [58] = "Worn Dark Green",
    [59] = "Worn Green",
    [60] = "Worn Sea Wash",
    [61] = "Metallic Midnight Blue",
    [62] = "Metallic Dark Blue",
    [63] = "Metallic Saxony Blue",
    [64] = "Metallic Blue",
    [65] = "Metallic Mariner Blue",
    [66] = "Metallic Harbor Blue",
    [67] = "Metallic Diamond Blue",
    [68] = "Metallic Surf Blue",
    [69] = "Metallic Nautical Blue",
    [70] = "Metallic Bright Blue",
    [71] = "Metallic Purple Blue",
    [72] = "Metallic Spinnaker Blue",
    [73] = "Metallic Ultra Blue",
    [74] = "Metallic Bright Blue",
    [75] = "Util Dark Blue",
    [76] = "Util Midnight Blue",
    [77] = "Util Blue",
    [78] = "Util Sea Foam Blue",
    [79] = "Uil Lightning blue",
    [80] = "Util Maui Blue Poly",
    [81] = "Util Bright Blue",
    [82] = "Matte Dark Blue",
    [83] = "Matte Blue",
    [84] = "Matte Midnight Blue",
    [85] = "Worn Dark blue",
    [86] = "Worn Blue",
    [87] = "Worn Light blue",
    [88] = "Metallic Taxi Yellow",
    [89] = "Metallic Race Yellow",
    [90] = "Metallic Bronze",
    [91] = "Metallic Yellow Bird",
    [92] = "Metallic Lime",
    [93] = "Metallic Champagne",
    [94] = "Metallic Pueblo Beige",
    [95] = "Metallic Dark Ivory",
    [96] = "Metallic Choco Brown",
    [97] = "Metallic Golden Brown",
    [98] = "Metallic Light Brown",
    [99] = "Metallic Straw Beige",
    [100] = "Metallic Moss Brown",
    [101] = "Metallic Biston Brown",
    [102] = "Metallic Beechwood",
    [103] = "Metallic Dark Beechwood",
    [104] = "Metallic Choco Orange",
    [105] = "Metallic Beach Sand",
    [106] = "Metallic Sun Bleeched Sand",
    [107] = "Metallic Cream",
    [108] = "Util Brown",
    [109] = "Util Medium Brown",
    [110] = "Util Light Brown",
    [111] = "Metallic White",
    [112] = "Metallic Frost White",
    [113] = "Worn Honey Beige",
    [114] = "Worn Brown",
    [115] = "Worn Dark Brown",
    [116] = "Worn straw beige",
    [117] = "Brushed Steel",
    [118] = "Brushed Black steel",
    [119] = "Brushed Aluminium",
    [120] = "Chrome",
    [121] = "Worn Off White",
    [122] = "Util Off White",
    [123] = "Worn Orange",
    [124] = "Worn Light Orange",
    [125] = "Metallic Securicor Green",
    [126] = "Worn Taxi Yellow",
    [127] = "police car blue",
    [128] = "Matte Green",
    [129] = "Matte Brown",
    [130] = "Worn Orange",
    [131] = "Matte White",
    [132] = "Worn White",
    [133] = "Worn Olive Army Green",
    [134] = "Pure White",
    [135] = "Hot Pink",
    [136] = "Salmon pink",
    [137] = "Metallic Vermillion Pink",
    [138] = "Orange",
    [139] = "Green",
    [140] = "Blue",
    [141] = "Mettalic Black Blue",
    [142] = "Metallic Black Purple",
    [143] = "Metallic Black Red",
    [144] = "Hunter Green",
    [145] = "Metallic Purple",
    [146] = "Metaillic V Dark Blue",
    [147] = "MODSHOP BLACK1",
    [148] = "Matte Purple",
    [149] = "Matte Dark Purple",
    [150] = "Metallic Lava Red",
    [151] = "Matte Forest Green",
    [152] = "Matte Olive Drab",
    [153] = "Matte Desert Brown",
    [154] = "Matte Desert Tan",
    [155] = "Matte Foilage Green",
    [156] = "DEFAULT ALLOY COLOR",
    [157] = "Epsilon Blue",
    [158] = "Unknown",
}

Config.ColorInformation = {
    [0] = "black",
    [1] = "black",
    [2] = "black",
    [3] = "darksilver",
    [4] = "silver",
    [5] = "bluesilver",
    [6] = "silver",
    [7] = "darksilver",
    [8] = "silver",
    [9] = "bluesilver",
    [10] = "darksilver",
    [11] = "darksilver",
    [12] = "matteblack",
    [13] = "gray",
    [14] = "lightgray",
    [15] = "black",
    [16] = "black",
    [17] = "darksilver",
    [18] = "silver",
    [19] = "utilgunmetal",
    [20] = "silver",
    [21] = "black",
    [22] = "black",
    [23] = "darksilver",
    [24] = "silver",
    [25] = "bluesilver",
    [26] = "darksilver",
    [27] = "red",
    [28] = "torinored",
    [29] = "formulared",
    [30] = "blazered",
    [31] = "gracefulred",
    [32] = "garnetred",
    [33] = "desertred",
    [34] = "cabernetred",
    [35] = "candyred",
    [36] = "orange",
    [37] = "gold",
    [38] = "orange",
    [39] = "red",
    [40] = "mattedarkred",
    [41] = "orange",
    [42] = "matteyellow",
    [43] = "red",
    [44] = "brightred",
    [45] = "garnetred",
    [46] = "red",
    [47] = "red",
    [48] = "darkred",
    [49] = "darkgreen",
    [50] = "racingreen",
    [51] = "seagreen",
    [52] = "olivegreen",
    [53] = "green",
    [54] = "gasolinebluegreen",
    [55] = "mattelimegreen",
    [56] = "darkgreen",
    [57] = "green",
    [58] = "darkgreen",
    [59] = "green",
    [60] = "seawash",
    [61] = "midnightblue",
    [62] = "darkblue",
    [63] = "saxonyblue",
    [64] = "blue",
    [65] = "blue",
    [66] = "blue",
    [67] = "diamondblue",
    [68] = "blue",
    [69] = "blue",
    [70] = "brightblue",
    [71] = "purpleblue",
    [72] = "blue",
    [73] = "ultrablue",
    [74] = "brightblue",
    [75] = "darkblue",
    [76] = "midnightblue",
    [77] = "blue",
    [78] = "blue",
    [79] = "lightningblue",
    [80] = "blue",
    [81] = "brightblue",
    [82] = "mattedarkblue",
    [83] = "matteblue",
    [84] = "matteblue",
    [85] = "darkblue",
    [86] = "blue",
    [87] = "lightningblue",
    [88] = "yellow",
    [89] = "yellow",
    [90] = "bronze",
    [91] = "yellow",
    [92] = "lime",
    [93] = "champagne",
    [94] = "beige",
    [95] = "darkivory",
    [96] = "brown",
    [97] = "brown",
    [98] = "lightbrown",
    [99] = "beige",
    [100] = "brown",
    [101] = "brown",
    [102] = "beechwood",
    [103] = "beechwood",
    [104] = "chocoorange",
    [105] = "yellow",
    [106] = "yellow",
    [107] = "cream",
    [108] = "brown",
    [109] = "brown",
    [110] = "brown",
    [111] = "white",
    [112] = "white",
    [113] = "beige",
    [114] = "brown",
    [115] = "brown",
    [116] = "beige",
    [117] = "steel",
    [118] = "blacksteel",
    [119] = "aluminium",
    [120] = "chrome",
    [121] = "wornwhite",
    [122] = "offwhite",
    [123] = "orange",
    [124] = "lightorange",
    [125] = "green",
    [126] = "yellow",
    [127] = "blue",
    [128] = "green",
    [129] = "brown",
    [130] = "orange",
    [131] = "white",
    [132] = "white",
    [133] = "darkgreen",
    [134] = "white",
    [135] = "pink",
    [136] = "pink",
    [137] = "pink",
    [138] = "orange",
    [139] = "green",
    [140] = "blue",
    [141] = "blackblue",
    [142] = "blackpurple",
    [143] = "blackred",
    [144] = "darkgreen",
    [145] = "purple",
    [146] = "darkblue",
    [147] = "black",
    [148] = "purple",
    [149] = "darkpurple",
    [150] = "red",
    [151] = "darkgreen",
    [152] = "olivedrab",
    [153] = "brown",
    [154] = "tan",
    [155] = "green",
    [156] = "silver",
    [157] = "blue",
    [158] = "black",
}

Config.ClassList = {
    [0] = "Compact",
    [1] = "Sedan",
    [2] = "SUV",
    [3] = "Coupe",
    [4] = "Muscle",
    [5] = "Sport Classic",
    [6] = "Sport",
    [7] = "Super",
    [8] = "Motorbike",
    [9] = "Off-Road",
    [10] = "Industrial",
    [11] = "Utility",
    [12] = "Van",
    [13] = "Bike",
    [14] = "Boat",
    [15] = "Helicopter",
    [16] = "Plane",
    [17] = "Service",
    [18] = "Emergency",
    [19] = "Military",
    [20] = "Commercial",
    [21] = "Train"
}

function GetJobType(job)
	if Config.PoliceJobs[job] then
		return 'police'
	elseif Config.AmbulanceJobs[job] then
		return 'ambulance'
	elseif Config.DojJobs[job] then
		return 'doj'
	else
		return nil
	end
end
