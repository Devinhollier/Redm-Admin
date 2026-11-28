fx_version "adamant"
games {"rdr3"}
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
author 'Blueice/Karner'
description 'Admin Panel'
lua54 'yes'

shared_scripts {
  'Config/config.lua',
  'Functions/functions.lua',
}

server_scripts {
  '@mysql-async/lib/MySQL.lua',
  'Server/Handlers/*.lua',
  'Server/Controllers/*.lua',
  'Server/Functions/*.lua',
  'Server/server.lua',
}

client_scripts {
  'Client/client.lua',
  'Client/functions/clientFunctions.lua',
  'Client/commands.lua',
  'Client/functions/threads.lua',
  'Client/Listeners/*.lua',
  'Client/nuiEvents/*.lua'
}

server_exports {
  'IsPlayerDonator',
  'GetPlayerData',
  'HasAdminPerm',
}

ui_page "HTML/html.html"
files {
  "HTML/html.html",
  "HTML/js/*.js",
  "HTML/styles.css"
}