shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
name 'shift_police'
description 'Police tools for Shift, based on ND_Police v1.1.4'
use_experimental_fxv2_oal 'yes'
lua54 'yes'

files {
    "audiodata/nd_police.dat54.rel",
    "audiodirectory/nd_police.awc",
    "data/**",
    "bridge/**/client.lua",
    "html/cuffescape/**"
}

ui_page "html/cuffescape/index.html"

data_file "DLC_ITYP_REQUEST" "stream/cuffs_main.ytyp"
data_file "AUDIO_WAVEPACK" "audiodirectory"
data_file "AUDIO_SOUNDDATA" "audiodata/nd_police.dat"

-- Rambukk (WEAPON_BATTERINGRAM), asset fra github.com/Epixx1337/Battering-Ram
data_file "WEAPONINFO_FILE" "data/batteringram/weapons.meta"
data_file "WEAPON_ANIMATIONS_FILE" "data/batteringram/weaponanimations.meta"
data_file "WEAPON_METADATA_FILE" "data/batteringram/weaponarchetypes.meta"
data_file "PED_PERSONALITY_FILE" "data/batteringram/pedpersonality.meta"

dependencies {
    "qbx_core",
    "ox_target",
    "ox_inventory",
    "ox_lib",
    "ox_doorlock"
}

shared_scripts {
    "@ox_lib/init.lua",
    "shared/bridge.lua"
}

server_scripts {
    'server/main.lua',
    'server/cuff.lua',
    'server/compat.lua',
    'server/ram.lua',
    'server/duty.lua'
}

client_scripts {
    'client/main.lua',
    'client/cuff_escape.lua',
    'client/cuff.lua',
    'client/escort.lua',
    'client/spikes.lua',
    'client/compat.lua',
    'client/locker_rooms.lua',
    'client/ram.lua',
    'client/duty.lua'
}
