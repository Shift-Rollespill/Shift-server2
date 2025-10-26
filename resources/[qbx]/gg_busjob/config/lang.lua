lang = {}
--  lang:get("noti_stop_working")
lang.translations = {
    gg = "[ADVARSEL] Plassholdertekst Skjema: %s", -- Placeholder Text Ignore

    noti_bus_despawn = 'Jobb forlatt, returner til bussdepotet for å jobbe igjen.',
    noti_tip_add = 'Du mottok et tips på kr%s',
    noti_route_complete = 'Rute fullført. Du har fått betalt. En ny rute er klar — kjør til neste stopp eller returner til depotet når som helst for å avslutte.',
    noti_seats_req = 'Bussen din har ikke nok seter for denne ruten.',

    popup_next_stop = 'Fortsett til neste busstopp.',
    popup_bus_remove = 'Bussen fjernes om %s sekunder. Gå inn i bussen.',
    popup_bus_remove_02 = 'Gå inn i bussen.',
    popup_stop_bus = 'Stopp ved busstoppet.',
    popup_board_bus = 'Vent på at passasjerene går av og på.',

    target_gc_su = "Bytt Uniform",
    target_gc_er = "Avslutt Rute",

    nav_overview = 'Oversikt',
    nav_progress = 'Fremgang',
    nav_vehicles = 'Kjøretøy',    
    nav_jobs = 'Jobber',
    nav_riders = 'Passasjerlogg',
    nav_leaderboard = 'Topplister',

    leaderboard_mostexperience = 'Mest Erfaring',
    leaderboard_mostjobs = 'Fullførte Ruter',

    unlocks_vehicle = 'Lås Opp Buss',
    unlocks_route = 'Lås Opp Rute',

    waypoint_destination = "Destinasjon",

    -- Defaults
    default_inventory_additem = "Kunne ikke legge til gjenstand",
    default_inventory_removeitem = "Kunne ikke fjerne gjenstand",
    default_money_addmoney = "Kunne ikke legge til penger",
    default_money_removemoney = "Ikke nok penger til kjøpet",
    default_error = "Kunne ikke utføre handlingen",
}


lang.ui_translations = {
    util_close_btn = "Lukk",
    util_esc_btn = "ESC",
    util_xp = "XP",
    util_money = "Penger",
    util_experience = "Erfaring",
    util_level = "Nivå",
    util_lvl = "Niv.",

    overview_level_progress = "Fremgang til Neste Nivå",
    overview_daily_experience = "Erfaring Tjent I Dag",
    overview_daily_money = "Penger Tjent I Dag",
    overview_daily_jobs = "Ruter Fullført I Dag",
    overview_claim_reward_packages_title = "Jobber Fullført til Belønning",
    overview_claim_reward_title = "Hent Belønning",
    overview_claim_reward_desc = "Klikk på gaven øverst til venstre",
    overview_claim_reward_title2 = "Belønning Hentet",
    overview_claim_reward_desc2 = "Nyt belønningen din!",
    overview_reward_item = "Gjenstand",

    progress_current_level = "Fremgang Nåværende Nivå",
    progress_level = "Nivå:",
    progress_money_bonus = "Erfaringsbonus",
    progress_money_bonus2 = "Bonus Erfaring",
    progress_exp_bonus = "Pengebonus",
    progress_exp_bonus2 = "Bonus Penger",
    progress_new_unlocks = "Nye Opplåste",
    progress_bonus_multi = "Bonus Multiplikatorer",

    leaderboards_header_pname = "Spillernavn",
    leaderboards_right_yourplacement = "Din Plassering",
    leaderboards_rank = "Rang",

    jobs_route_info_title = "Vis Ruteinformasjon",
    jobs_route_info_desc = "Velg en rute for å se detaljer og starte!",
    jobs_route_reward_title = "Rute Belønninger",
    jobs_route_req_title = "Rutekrav",
    jobs_route_req_01 = "Påkrevde Seter",
    jobs_route_req_02 = "Påkrevd Nivå",
    jobs_route_start = "Start Rute",
    jobs_route_cancel = "Avslutt Rute",
    jobs_route_error_01 = "Bussen din har ikke nok kapasitet for denne ruten, vennligst velg en større buss.",
    jobs_route_error_02 = "For lavt nivå",
    jobs_locked = "Låst",
    jobs_active = "Aktiv",

    riders_rides = "Turer",
    riders_unknown = "Ukjent",

    vehicles_seats = "Seter",
    vehicles_owned = "Eid",
    vehicles_purchase = "Kjøp",
    vehicles_select = "Velg",
    vehicles_selected = "Valgt"
}


-- IGNORE CODE BELOW
function lang:get(key, ...)
    local translation = self.translations[key]
    if not translation then
        return "Translation not found for key: " .. key
    end
    return string.format(translation, ...)
end