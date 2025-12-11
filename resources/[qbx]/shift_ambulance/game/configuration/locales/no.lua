-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
if not Config.Language then Config.Language = 'no' end
if Config.Language ~= 'no' then return end

Strings = {

    kick_checkin_cooldown = 'Handlingene dine er vurdert som mistenkelige.',
    kick_checkin_cooldown_print = '%s prøvde å trigge shift_ambulance:tryRevive før cooldown.',
    kick_checkin_standalone_cooldown_print = '%s prøvde å trigge shift_ambulance:tryStandaloneRevive før cooldown.',
    toggle_duty_cooldown = 'Cooldown for tjeneste',
    toggle_duty_cooldown_desc = 'Du må vente minst 2 sekunder før du bytter tjenestestatus igjen.',
    kick_print_duty_cooldown = '%s prøvde å trigge shift_ambulance:svToggleDuty før cooldown.',
    kick_duty_cooldown = 'Du må vente minst 1 sekund før du bytter tjenestestatus igjen.',

    no_society_account = '[^3ADVARSEL^0] Society-konto finnes ikke for: %s',
    ems_worker = 'Ambulansearbeider',
    not_authorized = 'Ikke autorisert',
    not_authorized_desc = 'Du har ikke tilgang til dette!',
    not_on_duty = 'Ikke på vakt',
    not_on_duty_desc = 'Du er ikke på vakt!',
    gps_enabled = 'GPS aktivert',
    gps_enabled_desc = 'Du har aktivert GPS-en din',
    gps_disabled = 'GPS deaktivert',
    gps_disabled_desc = 'Du har deaktivert GPS-en din',

    possible_cause = 'Mulig årsak',

    full_name = 'Navn',
    pulse = 'BPM',
    bpm = 'BPM: %s',
    bleed_rate = 'Blødningsgrad',
    bleed_rate_low = 'Lav',
    bleed_rate_medium = 'Middels',
    bleed_rate_high = 'Høy',
    no_name = 'Ukjent navn',
    injuries = 'Skader',

    get_off_stretcher_ui = '[E] - Gå av båre',
    move = 'Flytt',
    move_desc = 'Flytt båren',
    put_in_vehicle = 'Legg i kjøretøy',
    stretcher_in_vehicle = 'Sett bort båre',
    put_in_vehicle_desc = 'Legg båren inn i et kjøretøy',
    place_on_stretcher = 'Legg pasient',
    place_on_stretcher_desc = 'Legg en pasient på båren',
    remove_from_stretcher = 'Fjern pasient',
    remove_from_stretcher_desc = 'Ta pasienten av båren',
    not_found = 'Ikke funnet',
    already_occupied_ambulance = 'Allerede opptatt',
    already_occupied_ambulance_desc = 'Denne ambulansen er allerede opptatt!',
    already_occupied_stretcher = 'Allerede opptatt',
    already_occupied_stretcher_desc = 'Denne båren er allerede opptatt!',
    vehicle_occupied = 'Kjøretøy opptatt',
    vehicle_occupied_desc = 'Ingen kan kjøre kjøretøyet mens du gjør dette!',
    not_occupied_stretcher = 'Ikke opptatt',
    not_occupied_stretcher_desc = 'Denne båren er ikke i bruk!',
    stretcher_placement_blocked = 'Kan ikke plassere',
    stretcher_placement_blocked_desc = 'Du kan ikke plassere båren her!',

    knocked_out = 'Knockout',
    knocked_out_desc = 'Du ble slått ut!',
    checkin_cooldown = 'Check-in cooldown',
    checkin_cooldown_desc = 'Du prøver å sjekke inn for fort, vent et øyeblikk.',
    checkingin_progress = 'Sjekker inn...',
    remove_dead_target = 'Fjern bevisstløs person',

    ply_injury_head = 'hodet',
    ply_injury_neck = 'nakken',
    ply_injury_spine = 'ryggraden',
    ply_injury_upper = 'overkroppen',
    ply_injury_lower = 'underkroppen',
    ply_injury_left_arm = 'venstre arm',
    ply_injury_left_leg = 'venstre bein',
    ply_injury_right_arm = 'høyre arm',
    ply_injury_right_leg = 'høyre bein',

    diagnosing_patient_progress = 'Diagnostiserer pasient...',
    treating_patient_progress = 'Behandler pasient...',
    recovering_progress = 'Gjenoppretter...',
    injury_report = 'Skaderapport',
    none = 'Ingen',
    mild = 'Mild',
    moderate = 'Moderat',
    severe = 'Alvorlig',
    deadly = 'Livstruende',
    injury_report_locations = 'Lokasjon',
    injury_report_type = 'Skadetype: %s',
    injury_report_severity = 'Alvorlighet: %s',
    injury_report_bleed = 'Blodtap',
    light_injury_title = 'Lett skade',
    moderate_injury_title = 'Moderat skade',
    extreme_injury_title = 'Ekstrem skade',
    injury_bleed_notify = 'Skade & Blødning',
    light_injury_desc = '%s er skadet, vurder å besøke lege!',
    moderate_injury_desc = '%s er kraftig skadet, du trenger lege!',
    extreme_injury_desc = '%s er kritisk skadet. Kom deg til sykehuset umiddelbart!',
    injury_msg_one = 'Du har en betydelig skade.',
    injury_msg_two = 'Du har en alvorlig skade.',
    injury_msg_three = 'Du har en kraftig skade.',
    injury_msg_four = 'Du er kritisk skadet.',
    bleed_msg_one = 'Du blør.',
    bleed_msg_two = 'Du blør kraftig. Trykk på såret.',
    bleed_msg_three = 'Du kommer til å blø i hjel!',
    fainted_title = 'Besvimt',
    fainted_so_high_desc = 'Du besvimte av rusnivået ditt.',
    cant_jump_title = 'Kan ikke hoppe',
    cant_jump_desc = 'Du er for skadet til å hoppe',
    blackout_title = 'Bevisstløs',
    blackout_desc = 'Du mistet bevisstheten på grunn av skade på %s! Søk medisinsk hjelp umiddelbart!',
    treated_fully_desc = 'Du er fullstendig behandlet og føler deg bedre enn noen gang!',
    treated_not_fully_desc = 'Du er behandlet, men trenger mer medisinsk oppfølging.',
    prescription_menu = 'Reseptmeny',
    prescription_menu_desc = 'Administrer resepter',

    no_stretcher_detected = 'Ingen båre',
    no_stretcher_detected_desc = 'Ingen aktiv båre ble funnet!',
    cant_run = 'Kan ikke løpe',
    cant_run_desc = 'Du er for skadet til å løpe!',
    no_back_seat = 'Ingen seter tilgjengelig',
    no_back_seat_desc = 'Det er ingen seter bak i ambulansen',
    enter_vehicle_back = 'Gå inn i ambulanse (bak)',
    stretcher_already_deployed = 'Båre allerede ute',
    stretcher_already_deployed_desc = 'Båren tilknyttet denne ambulansen er allerede tatt ut.',
    send_stretcher_home = 'Send tilbake',
    ambulance_not_found = 'Båre fjernet, men ambulanse ikke funnet!',
    bleedout = 'blødning',
    player_injury_critical_desc = 'Spilleren er i kritisk tilstand pga. %s!',
    gps_active = 'GPS aktivert',
    gps_active_desc = 'Spiller %s aktiverte sin GPS',
    gps_deactive = 'GPS deaktivert',
    gps_deactive_desc = 'Spiller %s deaktiverte sin GPS',

    no_wsb = '^0[^3ADVARSEL^0] wasabi_bridge ble IKKE startet etter framework eller før ressurs: %s',

    spawn_blocked = 'Garasje blokkert',
    spawn_blocked_desc = 'Kjøretøyet kan ikke tas ut fordi noe blokkerer!',

    menu_remove_crutch = 'Fjern krykke',
    menu_remove_crutch_desc = 'Fjern krykke fra pasient',
    menu_remove_chair = 'Fjern rullestol',
    menu_remove_chair_desc = 'Fjern rullestol fra pasient',

    toggle_stretcher = 'Ta båre',
    toggle_stretcher_desc = 'Ta båre fra nærmeste kjøretøy',

    no_vehicle_nearby = 'Kjøretøy',
    no_vehicle_nearby_desc = 'Ingen kjøretøy i nærheten',
    no_ambulance_nearby_desc = 'Ingen ambulanse i nærheten',

    on_duty = 'På vakt',
    on_duty_desc = 'Du har nå gått på vakt!',
    off_duty = 'Av vakt',
    off_duty_desc = 'Du har nå gått av vakt!',

    amount = 'Beløp',
    mr = 'Mr',
    mrs = 'Mrs',
    debt_collection = 'Inkasso',
    db_email =
    'Kjære %s %s, <br /><br />Statens innkrevingssentral har belastet bøtene du mottok fra politiet.<br />Det er trukket <strong>%s Kr</strong> fra kontoen din.<br /><br />Vennlig hilsen,<br />Mr. Wasabi',

    fine_sent = 'Bot sendt',
    fine_sent_desc = 'Du har sendt en bot på %s Kr!',
    fine_received = 'Bot mottatt',
    fine_received_desc = 'Du har mottatt en bot på %s Kr',

    -- LOGS
    log_killed_title = 'Spiller drept',
    log_killed_desc =
    '> *%s [%s] drepte %s [%s]\n\n**Drapsmann info:**\nNavn: `%s`\nPlayer ID: `%s`\nIdentifier: `%s`\nSteam: `%s`\nDiscord: `%s`\nXBL: `%s`\nFiveM: `%s`\nIP: ||%s||\n\n**Offer info:**\nNavn: `%s`\nPlayer ID: `%s`\nIdentifier: `%s`\nSteam: `%s`\nDiscord: `%s`\nXBL: `%s`\nFiveM: `%s`\nIP: ||%s||\n\n> **Dødsårsak:** `%s`',

    log_suicide_title = 'Selvmord',
    log_suicide_desc =
    '> %s [%s] tok sitt eget liv\n\n**Info:**\nNavn: `%s`\nPlayer ID: `%s`\nIdentifier: `%s`\nSteam: `%s`\nDiscord: `%s`\nXBL: `%s`\nFiveM: `%s`\nIP: ||%s||\n\n> **Årsak:** `%s`',

    unknown = 'UKJENT',

    log_admin_revive_title = 'Admin gjenopplivet spiller',
    log_admin_revive_desc =
    '> *%s [%s] gjenopplivet %s [%s]\n\n**Mål info:**\nNavn: `%s`\nPlayer ID: `%s`\nIdentifier: `%s`\nSteam: `%s`\nDiscord: `%s`\nXBL: `%s`\nFiveM: `%s`\nIP: ||%s||\n\n**Admin info:**\nNavn: `%s`\nPlayer ID: `%s`\nIdentifier: `%s`\nSteam: `%s`\nDiscord: `%s`\nXBL: `%s`\nFiveM: `%s`\nIP: ||%s||',

    log_self_revive_title = 'Admin selv-gjenopplivet',
    log_self_revive_desc =
    '> %s [%s] gjenopplivet seg selv\n\n**Info:**\nNavn: `%s`\nPlayer ID: `%s`\nIdentifier: `%s`\nSteam: `%s`\nDiscord: `%s`\nXBL: `%s`\nFiveM: `%s`\nIP: ||%s||',

    log_death_logs = 'Dødslogger',
    log_revive_logs = 'Gjenopplivingslogger',
    log_combat_logs = 'Kampsituasjonslogger',

    log_combatlog_title = 'Combat Log',
    log_combatlog_desc =
    '> %s [%s] combat logget\n\n**Info:**\nNavn: `%s`\nPlayer ID: `%s`\nIdentifier: `%s`\nSteam: `%s`\nDiscord: `%s`\nXBL: `%s`\nFiveM: `%s`\nIP: ||%s||',

    medbag_crutch = 'Krykke',
    medbag_crutch_desc = 'Hjelper pasienter å gå',
    menu_crutch = 'Gi krykke',
    menu_crutch_desc = 'Gi krykke til pasient',

    medbag_chair = 'Rullestol',
    medbag_chair_desc = 'For pasienter som ikke kan gå',
    menu_chair = 'Gi rullestol',
    menu_chair_desc = 'Gi rullestol til pasient',

    shot = 'skuddskade',
    stabbed = 'stikk',
    beat = 'slag-/stump skade',
    burned = 'brannskade',
    other = 'ukjent',

    JobMenuTitle = 'Ambulanse-meny',
    dispatch = 'Dispatch',
    dispatch_desc = 'Se etter pasienter som trenger hjelp',
    DispatchMenuTitle = 'Dispatch',
    GoBack = 'Tilbake',
    key_map_text = 'Ambulansetjeneste-meny',

    assistance_title = 'Hjelp etterspurt',
    assistance_desc = 'En person trenger medisinsk hjelp!',

    respawn_available_in = 'Respawn tilgjengelig om ~r~%s minutter %s sekunder~s~\n',
    respawn_bleedout_in = 'Du blør ut om ~r~%s minutter %s sekunder~s~\n',
    respawn_bleedout_prompt = 'Hold [~r~E~s~] for å respawne',

    distress_send = 'Trykk [~r~G~s~] for å sende nødsignal',
    distress_sent_title = 'Hjelp etterspurt',
    distress_sent_desc = 'Nødsignal sendt til alle enheter!',
    route_set_title = 'Rute satt',
    route_set_desc = 'Waypoint satt til pasienten!',

    diagnose_patient = 'Diagnostiser',
    diagnose_patient_desc = 'Diagnostiser nærmeste skadde person',
    no_requests = 'Ingen aktive forespørsler',

    revive_patient = 'Gjenoppliv',
    revive_patient_desc = 'Forsøk å gjenopplive personen',

    heal_patient = 'Helbred',
    heal_patient_desc = 'Forsøk å helbrede personen',

    sedate_patient = 'Berolig',
    sedate_patient_desc = 'Gi beroligende til pasient',

    drag_patient = 'Dra',
    drag_patient_desc = 'Dra nærmeste skadde person',

    place_stretcher_target = 'Legg til/fjern pasient',
    place_patient = 'Legg i/ta ut av kjøretøy',
    place_patient_desc = 'Plasser bevisstløs person inn/ut av kjøretøy',

    no_nearby = 'Ikke funnet',
    no_nearby_desc = 'Ingen personer i nærheten',

    no_injury = 'Ingen skade',
    no_injury_desc = 'Personen trenger ingen behandling',

    no_injury_dead_desc = 'Pasienten trenger ikke mer behandling. Prøv hjertestarter og håp på det beste!',

    player_injury = 'Person skadet',
    player_injury_desc = 'Denne personen har en %s skade',

    player_not_unconscious = 'Bevisst',
    player_not_unconscious_desc = 'Personen er ikke bevisstløs',

    player_unconscious = 'Bevisstløs',
    player_unconscious_desc = 'Pasienten må være bevisst for denne behandlingen!',

    player_reviving = 'Gjenoppliver',
    player_reviving_desc = 'Gjenoppliving pågår',

    player_noitem = 'Manglende gjenstand',
    player_noitem_desc = 'Du mangler nødvendig utstyr!',

    player_successful_revive = 'Gjenopplivet',
    player_successful_revive_reward_desc = 'Du gjenopplivet pasienten og tjente %s Kr!',
    player_successful_revive_desc = 'Du gjenopplivet pasienten!',

    player_healing = 'Helbreder',
    player_healing_desc = 'Helbreding pågår',

    player_successful_heal = 'Helbredet',
    player_successful_heal_desc = 'Pasienten ble helbredet!',

    player_healed_desc = 'Du ble helbredet av en medic!',

    not_medic = 'Ikke autorisert',
    not_medic_desc = 'Du er ikke trent til å bruke dette!',

    target_sedated = 'Beroliget',
    target_sedated_desc = 'Du har fått beroligende av en medic',
    player_successful_sedate_desc = 'Du har gitt pasienten beroligende',

    drop_bag_ui = '[E] - Slipp bag',
    drop_stretch_ui = '[E] - Plasser båre',

    pickup_bag_target = 'Plukk opp',
    move_target = 'Flytt',
    interact_bag_target = 'Åpne',

    successful = 'Vellykket',
    medbag_pickup = 'Du plukket opp medisinsk bag',
    medbag_pickup_civ = 'Du tok det du kunne bruke fra baggen',

    stretcher_pickup = 'Båren ble sendt tilbake til ambulansen',

    medbag = 'Medisinsk bag',
    medbag_tweezers = 'Pinsett',
    medbag_tweezers_desc = 'Brukes for å fjerne kuler',

    medbag_suture = 'Sutursett',
    medbag_suture_desc = 'Brukes til å sy sår',

    medbag_icepack = 'Is-pakke',
    medbag_icepack_desc = 'Brukes for å redusere hevelse',

    medbag_burncream = 'Brannsalve',
    medbag_burncream_desc = 'Brukes for å behandle brannsår',

    medbag_defib = 'Hjertestarter',
    medbag_defib_desc = 'Brukes for gjenoppliving',

    medbag_medikit = 'Medkit',
    medbag_medikit_desc = 'Brukes til å helbrede pasienter',

    medbag_sedative = 'Beroligende',
    medbag_sedative_desc = 'Brukes for å berolige pasienter',

    medbag_stretcher = 'Sammenleggbar båre',
    medbag_stretcher_desc = 'Brukes for å flytte pasienter',

    item_grab = 'Du tok ut verktøy fra medisinsk bag',
    wrong_equipment = 'Feil utstyr!',
    wrong_equipment_desc = 'Er du i det hele tatt trent til dette?',

    player_not_injured = 'Ikke skadet',
    player_not_injured_desc = 'Personen trenger ingen behandling og er klar for hjertestarter',

    player_treated = 'Behandlet',
    player_treated_desc = 'Du behandlet pasienten',

    revive_command_help = 'Admin-kommando for å gjenopplive spillere',
    revive_command_arg = 'Spiller-ID',

    reviveall_command_help = 'Admin-kommando for å gjenopplive alle',
    revivearea_command_help = 'Admin-kommando for å gjenopplive spillere i området',
    revivearea_command_arg = 'Radius',

    resetdeathcount_command_help = 'Admin-kommando for å resette deathcount',
    resetdeathcount_command_arg = 'Spiller-ID',

    viewdeathcount_command_help = 'Vis deathcount',

    alive_again = 'Levende igjen',
    alive_again_desc = 'En lokal kjørte deg til sykehuset!',

    request_supplies_target = 'Medisinske forsyninger',
    currency = 'Kr',

    not_enough_funds = 'Ikke nok penger',
    not_enough_funds_desc = 'Du har ikke nok penger!',

    hospital_garage = 'Sykehus-garasje',

    used_meditkit = 'Medkit brukt',
    used_medikit_desc = 'Du har klart å plastre deg selv',

    action_cancelled = 'Avbrutt',
    action_cancelled_desc = 'Du avbrøt handlingen',

    healing_self_prog = 'Behandler sår',

    checkin_hospital = 'Vellykket',
    checkin_hospital_desc = 'Du ble behandlet av sykehusets ansatte',

    max_ems = 'Medics tilgjengelig',
    max_ems_desc = 'Det er nok medics i byen! Send nødsignal!',

    player_busy = 'Opptatt',
    player_busy_desc = 'Du er opptatt med en annen handling!',

    cloakroom = 'Garderobe',
    civilian_wear = 'Sivile klær',

    bill_patient = 'Fakturer pasient',
    bill_patient_desc = 'Send faktura til pasient i nærheten',

    invalid_entry = 'Ugyldig',
    invalid_entry_desc = 'Ugyldig inntasting!',

    medical_services = 'Medisinske tjenester',
    hospital = 'Sykehus',

    interact_stretcher_ui = '[E] - Interager',
    stretcher_menu_title = 'Båre-meny',

    open_shop_ui = '[E] - Åpne apotek'
}

UIStrings = {
    player_dying = "DU ER DØENDE",
    player_passed = "DU HAR DØDD",
    ems_on_the_way = "Ambulansetjenesten er på vei!",
    press_ems_services = "for nød-tjenester",
    press_for_light = "for å se lyset",
    hold = "Hold",
    time_to_respawn = "Tid til respawn",
    press = "Trykk",
    player_hurt_critical = "Kritisk tilstand!",
    player_hurt_severe = "Du er alvorlig skadet",
    player_hurt_unconscious = "Bevisstløs",
    player_hurt_unconscious_direct = "Du er bevisstløs",
    player_hurt_find_help_or_ems = "Trykk <span class='color'>G</span> for å be om medisinsk hjelp",
    player_hurt_time_to_live = "Blør ut",
    player_hurt_auto_respawn = "Vitaler svekkes",
    player_hurt_respawn = "Hold E for å se lyset",

    ems_online = "MEDICS TILGJENGELIG",
    ems_offline = "MEDICS UTILGJENGELIG",
}
