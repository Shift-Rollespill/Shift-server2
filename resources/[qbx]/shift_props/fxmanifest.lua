fx_version 'cerulean'
game 'gta5'

author 'Shift'
description 'Shift Props - Norwegian Props'
version '1.0.0'

this_is_a_map 'yes'

files {
    'stream/**.yft',
    'stream/**.ytd',
    'stream/**.ydr',
    -- FruitOS-skjermer (shift_fruitos): .ytyp må stå her og registreres under.
    -- *_on er kopier med egen teksturordbok; maskinen som er i bruk byttes til
    -- den, så skrivebordet bare vises på den ene skjermen.
    'stream/fruitos/shift_monitor_01.ytyp',
    'stream/fruitos/shift_monitor_01_on.ytyp',
    'stream/fruitos/shift_monitor.ytyp',
    'stream/fruitos/shift_monitor_on.ytyp',
    'stream/fruitos/shift_monitor_li.ytyp',
    'stream/fruitos/shift_monitor_li_on.ytyp',
    -- Katalogskjermene i shift_bilforhandler (egne kopier av shift_monitor_li, så
    -- katalogen aldri vises på FruitOS-PC-ene eller andre skjermer). Én per forhandler.
    'stream/bilforhandler/shift_monitor_li_kat.ytyp',
    'stream/bilforhandler/shift_monitor_pdm_kat.ytyp'
}

data_file 'DLC_ITYP_REQUEST' 'shift_monitor_01.ytyp'
data_file 'DLC_ITYP_REQUEST' 'shift_monitor_01_on.ytyp'
data_file 'DLC_ITYP_REQUEST' 'shift_monitor.ytyp'
data_file 'DLC_ITYP_REQUEST' 'shift_monitor_on.ytyp'
data_file 'DLC_ITYP_REQUEST' 'shift_monitor_li.ytyp'
data_file 'DLC_ITYP_REQUEST' 'shift_monitor_li_on.ytyp'
data_file 'DLC_ITYP_REQUEST' 'shift_monitor_li_kat.ytyp'
data_file 'DLC_ITYP_REQUEST' 'shift_monitor_pdm_kat.ytyp'
