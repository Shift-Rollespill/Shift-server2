shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'perf_canary'
description 'Kjent, justerbar kostnad for å teste perflab (bare dev). /canary <ms> [raf]'

ui_page 'html/index.html'
files { 'html/index.html' }

shared_script '@ox_lib/init.lua'
server_script 'server.lua'
client_script 'client.lua'
