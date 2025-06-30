shared_script '@WaveShield/resource/waveshield.lua' --this line was automatically written by WaveShield

fx_version 'cerulean'
games {'gta5'}

author 'The Ambitioneers'
description 'Roxwood County DLC'


lua54 'yes'

server_scripts
{
    'startup.lua'
}

escrow_ignore 
{
    'startup.lua',
}

dependency '/assetpacks'