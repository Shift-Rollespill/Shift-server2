shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield



fx_version 'cerulean'
game 'gta5'

description 'Radio animasjon for nødetatt/ sivil'
author 'Sandeeer'
version '1.0.0'

client_scripts {
    '@ox_lib/init.lua', 
    'client.lua'
}

files({
	'stream/**',
})

shared_script '@qb-core/shared/locale.lua'

lua54 'yes'
