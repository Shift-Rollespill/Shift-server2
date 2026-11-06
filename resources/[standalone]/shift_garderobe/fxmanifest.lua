fx_version "cerulean"
game "gta5"
lua54 "yes"

author "Shift"
description "Midlertidig garderobe som bruker illenium-appearance utenfra (uten WaveShield, uten ox_lib)"
version "1.0.0"

-- Bevisst INGEN '@WaveShield/resource/include.lua' og ingen '@ox_lib/init.lua'.
-- Kun illenium-appearance sine exports brukes.
dependency "illenium-appearance"

shared_script "config.lua"
client_script "client.lua"
server_script "server.lua"
