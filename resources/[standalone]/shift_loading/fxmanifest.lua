shared_script '@WaveShield/resource/include.lua'

fx_version 'cerulean'
game 'gta5'

loadscreen 'html/index.html'
loadscreen_manual_shutdown 'yes'
loadscreen_cursor 'yes'

files {
    'html/**',
}

client_script 'loadscreen.lua'
server_script 'server.lua'
