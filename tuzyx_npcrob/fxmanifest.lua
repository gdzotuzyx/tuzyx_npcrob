fx_version 'cerulean'
game 'gta5'

author 'Tuzyx'
description 'NPC Robbery'
version '1.0.0'

shared_script '@ox_lib/init.lua' -- Fixes the 'lib' nil error

shared_scripts {
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'es_extended',
    'ox_target',
    'ox_inventory',
    'ox_lib'
}