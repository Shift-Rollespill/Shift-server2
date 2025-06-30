shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

--
--███████╗██╗░░░░░██╗░░░██╗███████╗███████╗██╗░░░██╗███╗░░░███╗░█████╗░██████╗░░██████╗
--██╔════╝██║░░░░░██║░░░██║██╔════╝██╔════╝╚██╗░██╔╝████╗░████║██╔══██╗██╔══██╗██╔════╝
--█████╗░░██║░░░░░██║░░░██║█████╗░░█████╗░░░╚████╔╝░██╔████╔██║██║░░██║██║░░██║╚█████╗░
--██╔══╝░░██║░░░░░██║░░░██║██╔══╝░░██╔══╝░░░░╚██╔╝░░██║╚██╔╝██║██║░░██║██║░░██║░╚═══██╗
--██║░░░░░███████╗╚██████╔╝██║░░░░░██║░░░░░░░░██║░░░██║░╚═╝░██║╚█████╔╝██████╔╝██████╔╝
--╚═╝░░░░░╚══════╝░╚═════╝░╚═╝░░░░░╚═╝░░░░░░░░╚═╝░░░╚═╝░░░░░╚═╝░╚════╝░╚═════╝░╚═════╝░
--
--  █▀▄ █ █▀ █▀▀ █▀█ █▀█ █▀▄ ░ █▀▀ █▀▀ ░░▄▀ █▀▀ █░░ █░█ █▀▀ █▀▀ █▄█ █▀▄▀█ █▀█ █▀▄ █▀
--  █▄▀ █ ▄█ █▄▄ █▄█ █▀▄ █▄▀ ▄ █▄█ █▄█ ▄▀░░ █▀░ █▄▄ █▄█ █▀░ █▀░ ░█░ █░▀░█ █▄█ █▄▀ ▄█







fx_version 'cerulean'
games {'gta5'}
description 'www.fluffymods.com'

files{
	'**/weaponcomponents.meta',
	'**/weaponarchetypes.meta',
	'**/weaponanimations.meta',
	'**/pedpersonality.meta',
	'meta/M4A1MK2/weapons_carbinerifle_mk2.meta',
	'meta/M4A1MK2/weaponcomponents.meta',
	'meta/FM41/weapons.meta',
	'meta/FM42/weapons.meta',
	'meta/FN-590/weapons.meta',
	'meta/Glock19/weapons.meta',
}

data_file 'WEAPONCOMPONENTSINFO_FILE' '**/weaponcomponents.meta'
data_file 'WEAPON_METADATA_FILE' '**/weaponarchetypes.meta'
data_file 'WEAPON_ANIMATIONS_FILE' '**/weaponanimations.meta'
data_file 'PED_PERSONALITY_FILE' '**/pedpersonality.meta'
data_file 'WEAPONINFO_FILE' 'meta/FM41/weapons.meta'
data_file 'WEAPONINFO_FILE' 'meta/FM42/weapons.meta'
data_file 'WEAPONINFO_FILE' 'meta/FN-590/weapons.meta'
data_file 'WEAPONINFO_FILE' 'meta/Glock19/weapons.meta'
data_file 'WEAPONINFO_FILE_PATCH' 'meta/M4A1MK2/weapons_carbinerifle_mk2.meta'


client_script 'cl_weaponNames.lua'



escrow_ignore {
  'stream/**/*.ytd',
  'data/**/*.meta',
  'cl_weaponNames.lua'
}


lua54 'yes'

dependency '/assetpacks'