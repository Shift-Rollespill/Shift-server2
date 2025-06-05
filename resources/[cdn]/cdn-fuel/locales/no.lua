local Translations = {
        -- Drivstoff
        set_fuel_debug = "Sett drivstoff til:",
        cancelled = "Avbrutt.",
        not_enough_money = "Du har ikke nok penger!",
        not_enough_money_in_bank = "Du har ikke nok penger på banken!",
        not_enough_money_in_cash = "Du har ikke nok penger i lommeboka!",
        more_than_zero = "Du må fylle mer enn 0L!",
        emergency_shutoff_active = "Pumpene er for øyeblikket stengt via nødstopp-systemet.",
        nozzle_cannot_reach = "Slangen rekker ikke så langt!",
        station_no_fuel = "Denne stasjonen er tom for drivstoff!",
        station_not_enough_fuel = "Stasjonen har ikke nok drivstoff!",
        show_input_key_special = "Trykk [G] nær kjøretøyet for å fylle det opp!",
        tank_cannot_fit = "Tanken din har ikke plass til dette!",
        tank_already_full = "Kjøretøyet ditt er allerede fullt!",
        need_electric_charger = "Kjøretøyet må til en ladestasjon!",
        cannot_refuel_inside = "Du kan ikke fylle drivstoff mens du er inne i kjøretøyet!",
        
        -- 2.1.2 -- Reservelager Henting ---
        fuel_order_ready = "Drivstoffbestillingen din er klar for henting! Sjekk GPS-en din for plasseringen!",
        draw_text_fuel_dropoff = "[E] Lever av lastebil",
        fuel_pickup_success = "Reservene dine er fylt opp til: %sL",
        fuel_pickup_failed = "Ron Oil har nettopp levert drivstoff til stasjonen din!",
        trailer_too_far = "Hengeren er ikke festet til lastebilen eller er for langt unna!",
    
        -- 2.1.0
        no_nozzle = "Du har ikke slangen!",
        vehicle_is_damaged = "Kjøretøyet er for skadet til å fylle drivstoff!",
        vehicle_too_far = "Du er for langt unna til å fylle drivstoff på dette kjøretøyet!",
        inside_vehicle = "Du kan ikke fylle drivstoff mens du er inne i kjøretøyet!",
        you_are_discount_eligible = "Hvis du går på vakt, kan du få en rabatt på "..Config.EmergencyServicesDiscount['discount'].."%!",
        no_fuel = "Ingen drivstoff..",
    
        -- Elektrisk
        electric_more_than_zero = "Du må lade mer enn 0KW!",
        electric_vehicle_not_electric = "Kjøretøyet ditt er ikke elektrisk!",
        electric_no_nozzle = "Kjøretøyet ditt er ikke elektrisk!",
    
        -- Telefon --
        electric_phone_header = "Elektrisk Lader",
        electric_phone_notification = "Totalkostnad for strøm: $",
        fuel_phone_header = "Bensinstasjon",
        phone_notification = "Totalkostnad: $",
        phone_refund_payment_label = "Refusjon @ Bensinstasjon!",
    
        -- Stasjoner
        station_per_liter = " / Liter!",
        station_already_owned = "Denne stasjonen er allerede eid!",
        station_cannot_sell = "Du kan ikke selge denne stasjonen!",
        station_sold_success = "Du solgte denne stasjonen med suksess!",
        station_not_owner = "Du eier ikke denne stasjonen!",
        station_amount_invalid = "Ugyldig beløp!",
        station_more_than_one = "Du må kjøpe mer enn 1L!",
        station_price_too_high = "Denne prisen er for høy!",
        station_price_too_low = "Denne prisen er for lav!",
        station_name_invalid = "Dette navnet er ugyldig!",
        station_name_too_long = "Navnet kan ikke være lengre enn "..Config.NameChangeMaxChar.." tegn.",
        station_name_too_short = "Navnet må være lengre enn "..Config.NameChangeMinChar.." tegn.",
        station_withdraw_too_much = "Du kan ikke ta ut mer enn stasjonen har!",
        station_withdraw_too_little = "Du kan ikke ta ut mindre enn $1!",
        station_success_withdrew_1 = "Du tok ut $",
        station_success_withdrew_2 = " fra denne stasjonens saldo!", -- La et mellomrom foran!
        station_deposit_too_much = "Du kan ikke sette inn mer enn du har!",
        station_deposit_too_little = "Du kan ikke sette inn mindre enn $1!",
        station_success_deposit_1 = "Du satte inn $",
        station_success_deposit_2 = " til denne stasjonens saldo!", -- La et mellomrom foran!
        station_cannot_afford_deposit = "Du har ikke råd til å sette inn $",
        station_shutoff_success = "Endret status for nødstengingsventil med suksess for denne stasjonen!",
        station_fuel_price_success = "Endret drivstoffpris til $",
        station_reserve_cannot_fit = "Reservene har ikke plass til dette!",
        station_reserves_over_max = "Du kan ikke kjøpe denne mengden, da det vil overstige maksimalgrensen på "..Config.MaxFuelReserves.." liter.",
        station_name_change_success = "Endret navn med suksess til: ", -- La et mellomrom på slutten!
        station_purchased_location_payment_label = "Kjøpte en Bensinstasjon: ",
        station_sold_location_payment_label = "Solgte en Bensinstasjon: ",
        station_withdraw_payment_label = "Tok ut penger fra Bensinstasjon. Lokasjon: ",
        station_deposit_payment_label = "Satte inn penger til Bensinstasjon. Lokasjon: ",
    
        -- Alle Fremdriftsindikatorer
        prog_refueling_vehicle = "Fyller drivstoff på kjøretøy..",
        prog_electric_charging = "Lader opp..",
        prog_jerry_can_refuel = "Fyller opp Jerrykanne..",
        prog_syphoning = "Tapper drivstoff..",

    
            -- Menyer
            
            menu_header_cash = "Kontanter",
            menu_header_bank = "Bank",
            menu_header_close = "Avbryt",
            menu_pay_with_cash = "Betal med kontanter.  \nDu har: $",
            menu_pay_with_bank = "Betal med bank.",
            menu_refuel_header = "Bensinstasjon",
            menu_refuel_accept = "Jeg vil kjøpe drivstoff.",
            menu_refuel_cancel = "Jeg vil ikke ha drivstoff likevel.",
            menu_pay_label_1 = "Bensin @ ",
            menu_pay_label_2 = " / L",
            menu_header_jerry_can = "Jerrykanne",
            menu_header_refuel_jerry_can = "Fyll opp Jerrykanne",
            menu_header_refuel_vehicle = "Fyll opp Kjøretøy",
        
            menu_electric_cancel = "Jeg vil ikke lade bilen min likevel.",
            menu_electric_header = "Elektrisk Lader",
            menu_electric_accept = "Jeg vil betale for strøm.",
            menu_electric_payment_label_1 = "Strøm @ ",
            menu_electric_payment_label_2 = " / KW",
        
            -- Stasjonsmenyer
            
            menu_ped_manage_location_header = "Administrer Denne Lokasjonen",
            menu_ped_manage_location_footer = "Hvis du er eier, kan du administrere denne lokasjonen.",
            
            menu_ped_purchase_location_header = "Kjøp Denne Lokasjonen",
            menu_ped_purchase_location_footer = "Hvis ingen eier denne lokasjonen, kan du kjøpe den.",
            
            menu_ped_emergency_shutoff_header = "Veksle Nødstopp",
            menu_ped_emergency_shutoff_footer = "Slå av drivstoff i tilfelle en nødsituasjon.   \n Pumpene er for øyeblikket ",
            
            menu_ped_close_header = "Avslutt Samtale",
            menu_ped_close_footer = "Jeg vil faktisk ikke diskutere noe mer.",
        
            menu_station_reserves_header = "Kjøp Reserver for ",
            menu_station_reserves_purchase_header = "Kjøp reserver for: $",
            menu_station_reserves_purchase_footer = "Ja, jeg vil kjøpe drivstoffreserver for $",
            menu_station_reserves_cancel_footer = "Jeg vil faktisk ikke kjøpe flere reserver!",
            
            menu_purchase_station_header_1 = "Den totale kostnaden vil være: $",
            menu_purchase_station_header_2 = " inkludert skatter.",
            menu_purchase_station_confirm_header = "Bekreft",
            menu_purchase_station_confirm_footer = "Jeg vil kjøpe denne lokasjonen for $",
            menu_purchase_station_cancel_footer = "Jeg vil faktisk ikke kjøpe denne lokasjonen likevel. Den prisen er galskap!",
        
            menu_sell_station_header = "Selg ",
            menu_sell_station_header_accept = "Selg Bensinstasjon",
            menu_sell_station_footer_accept = "Ja, jeg vil selge denne lokasjonen for $",
            menu_sell_station_footer_close = "Jeg har faktisk ikke mer å diskutere.",
        
            menu_manage_header = "Administrasjon av ",
            menu_manage_reserves_header = "Drivstoffreserver  \n",
            menu_manage_reserves_footer_1 =  " Liter av ",
            menu_manage_reserves_footer_2 =  " Liter  \nDu kan kjøpe flere reserver nedenfor!",
            
            menu_manage_purchase_reserves_header = "Kjøp Mer Drivstoff for Reserver",
            menu_manage_purchase_reserves_footer = "Jeg vil kjøpe flere drivstoffreserver for $",
            menu_manage_purchase_reserves_footer_2 = " / L!",
        
            menu_alter_fuel_price_header = "Endre Drivstoffpris",
            menu_alter_fuel_price_footer_1 = "Jeg vil endre drivstoffprisen på min Bensinstasjon!  \nFor øyeblikket er den $",
            
            menu_manage_company_funds_header = "Administrer Bedriftsmidler",
            menu_manage_company_funds_footer = "Jeg vil administrere midlene for denne lokasjonen.",
            menu_manage_company_funds_header_2 = "Administrasjon av Midler for ",
            menu_manage_company_funds_withdraw_header = "Ta Ut Midler",
            menu_manage_company_funds_withdraw_footer = "Ta ut midler fra stasjonens konto.",
            menu_manage_company_funds_deposit_header = "Sett Inn Midler",
            menu_manage_company_funds_deposit_footer = "Sett inn midler til stasjonens konto.",
            menu_manage_company_funds_return_header = "Tilbake",
            menu_manage_company_funds_return_footer = "Jeg vil diskutere noe annet!",
        
            menu_manage_change_name_header = "Endre Lokasjonsnavn",
            menu_manage_change_name_footer = "Jeg vil endre navnet på lokasjonen.",
        
            menu_manage_sell_station_footer = "Selg bensinstasjonen din for $",
        
            menu_manage_close = "Jeg har faktisk ikke mer å diskutere!",         

    -- Jerrykanne-menyer
    menu_jerry_can_purchase_header = "Kjøp Jerrykanne for $",
    menu_jerry_can_footer_full_gas = "Jerrykannen din er full!",
    menu_jerry_can_footer_refuel_gas = "Fyll opp Jerrykannen din!",
    menu_jerry_can_footer_use_gas = "Bruk bensinen din og fyll opp kjøretøyet!",
    menu_jerry_can_footer_no_gas = "Du har ingen bensin i Jerrykannen din!",
    menu_jerry_can_footer_close = "Jeg vil faktisk ikke ha en Jerrykanne likevel.",
    menu_jerry_can_close = "Jeg vil faktisk ikke bruke dette lenger.",

    -- Syfon-kit menyer
    menu_syphon_kit_full = "Syfonkittet ditt er fullt! Det har plass til maks " .. Config.SyphonKitCap .. "L!",
    menu_syphon_vehicle_empty = "Dette kjøretøyets bensintank er tom.",
    menu_syphon_allowed = "Stjel bensin fra et intetanende offer!",
    menu_syphon_refuel = "Bruk den stjålne bensinen til å fylle opp kjøretøyet!",
    menu_syphon_empty = "Bruk den stjålne bensinen til å fylle opp kjøretøyet!",
    menu_syphon_cancel = "Jeg vil faktisk ikke bruke dette lenger. Jeg har snudd et nytt blad!",
    menu_syphon_header = "Syfon",
    menu_syphon_refuel_header = "Fyll opp",

    -- Input
    input_select_refuel_header = "Velg hvor mye bensin du vil fylle.",
    input_refuel_submit = "Fyll opp kjøretøyet",
    input_refuel_jerrycan_submit = "Fyll opp Jerrykanne",
    input_max_fuel_footer_1 = "Opptil ",
    input_max_fuel_footer_2 = "L bensin.",
    input_insert_nozzle = "Sett inn drivstoffpumpen", -- Brukes også for Target!

    input_purchase_reserves_header_1 = "Kjøp Reserver  \nNåværende Pris: $",
    input_purchase_reserves_header_2 = Config.FuelReservesPrice .. " / Liter  \nNåværende Reserver: ",
    input_purchase_reserves_header_3 = " Liter  \nFull Reserver Kostnad: $",
    input_purchase_reserves_submit_text = "Kjøp Reserver",
    input_purchase_reserves_text = "Kjøp Drivstoffreserver.",

    input_alter_fuel_price_header_1 = "Endre Drivstoffpris   \nNåværende Pris: $",
    input_alter_fuel_price_header_2 = " / Liter",
    input_alter_fuel_price_submit_text = "Endre Drivstoffpris",

    input_change_name_header_1 = "Endre ",
    input_change_name_header_2 = " sitt navn.",
    input_change_name_submit_text = "Send Navneendring",
    input_change_name_text = "Nytt Navn..",

    input_withdraw_funds_header = "Ta Ut Midler  \nNåværende Balanse: $",
    input_withdraw_submit_text = "Ta Ut",
    input_withdraw_text = "Ta Ut Midler",

    input_deposit_funds_header = "Sett Inn Midler  \nNåværende Balanse: $",
    input_deposit_submit_text = "Sett Inn",
    input_deposit_text = "Sett Inn Midler",

    -- Target
    grab_electric_nozzle = "Ta Lader",
    insert_electric_nozzle = "Sett Inn laderen",
    grab_nozzle = "Ta drivstoffpumpen",
    return_nozzle = "Returner drivstoffpumpen",
    grab_special_nozzle = "Ta spesialpumpen",
    return_special_nozzle = "Returner spesialpumpen",
    buy_jerrycan = "Kjøp bensinkanne",
    station_talk_to_ped = "Diskuter med Bensinstasjon",

    -- Jerrykanne
    jerry_can_full = "Jerrykannen din er full!",
    jerry_can_refuel = "Fyll opp Jerrykannen din!",
    jerry_can_not_enough_fuel = "Jerrykannen har ikke nok drivstoff!",
    jerry_can_not_fit_fuel = "Jerrykannen kan ikke romme så mye drivstoff!",
    jerry_can_success = "Jerrykannen ble fylt opp!",
    jerry_can_success_vehicle = "Kjøretøyet ble fylt opp med Jerrykannen!",
    jerry_can_payment_label = "Kjøpte Jerrykanne.",

    -- Syfonering
    syphon_success = "Suksessfullt syfonert fra kjøretøyet!",
    syphon_success_vehicle = "Kjøretøyet ble fylt opp med Syfonkittet!",
    syphon_electric_vehicle = "Dette kjøretøyet er elektrisk!",
    syphon_no_syphon_kit = "Du trenger noe å syfonere bensin med.",
    syphon_inside_vehicle = "Du kan ikke syfonere fra innsiden av kjøretøyet!",
    syphon_more_than_zero = "Du må stjele mer enn 0L!",
    syphon_kit_cannot_fit_1 = "Du kan ikke syfonere så mye, kittet ditt har ikke plass til det! Du kan bare fylle: ",
    syphon_kit_cannot_fit_2 = " Liter.",
    syphon_not_enough_gas = "Du har ikke nok bensin til å fylle så mye!",
    syphon_dispatch_string = "(10-90) - Tyveri av Bensin",

}
Lang = Locale:new({phrases = Translations, warnOnMissing = true})