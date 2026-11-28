Config = Config or {}
Config.framework = 'vorp'
Config.commandwebhook = "https://discord.com/api/webhooks/1121562280165900408/3QyxL279ABGHZoUFTpHZV534jOUL9BaW8wlUMif6V2Ue7Rggz8hoF0vsCjDRSNSDLU4E"
Config.Debug = false -- turn on debugging

Config.pingTickets = true -- Ping admins every x interval if tickets are pending
Config.pingTicketsDuration = 30 * 60 * 1000 -- Thirty Minutes

Config.warns = {
    doesExpire = true, -- do warnings last forever
    warnDuration = {1, "months"}, -- ({duration, "unit"})
    autoBan = true, -- Does system autoBan after x time ?
    autoBanThreshold = 5, -- how many warns until auto banned (Default is 3 if you enter invalid number)
    autoBanDuration = {1, "months"}, -- How long to ban ({duration, unit})
    autoBanMessage = "You have been banned due to reaching more than 5 warnings." -- Message the players see
}
Config.broadCastBanInfo = false -- Broadcast to all players if someone was bannned | for how long | reason

Config.discordBot = {
    url = "http://127.0.0.1:3105/internal/ban-expired",
    secret = "24a2ffa67c346cc7456729cbba68f4553bb9d68759d061aacf09847914fa634e"
}

Config.keys = { --TODO: ADD TO GLOBAL CONSTANTS
    ["G"] = 0x760A9C6F,
    ["F"] = 0xB2F377E8,
	["BACKSPACE"] = 0x156F7119,
    ["ENTER"] = 0xC7B5340A,
	["E"] = 0xCEFD9220,
	["SHIFT"] = 0x8FFC75D6,
    ["SPACEBAR"] = 0xD9D0E1C0,
	["LALT"] = 0x8AAA0AD4,
	["B"] = 0x4CC0E2FE,
	["up"] = 0xE6F612E4,
    ["CTRL"] = 0xDB096B85,
}

Config.Locations = {
    { label = "Blackwater", aliases = {"bw", "black", "blackwater"}, coords = vector3(-853.774, -1334.91, 43.329) },
    { label = "Armadillo", aliases = {"arma", "armadillo"}, coords = vector3(-3627.68, -2589.64, -14.30) },
    { label = "Tumbleweed", aliases = {"tw", "tumbleweed"}, coords = vector3(-5450.99, -2951.09, -1.085) },
    { label = "Gaptooth", aliases = {"gap", "gaptooth"}, coords = vector3(-5974.45, -3226.14, -21.72) },
    { label = "Thieves", aliases = {"thieves", "thieveslanding"}, coords = vector3(-1416.53, -2320.01, 43.024) },
    { label = "Beechers", aliases = {"beechers", "beechershope"}, coords = vector3(-1637.81, -1403.01, 82.858) },
    { label = "Strawberry", aliases = {"straw", "strawberry"}, coords = vector3(-1748.14, -388.091, 156.44) },
    { label = "Appleseed", aliases = {"apple", "appleseed"}, coords = vector3(-1406.84, -247.082, 99.612) },
    { label = "MacFarlane", aliases = {"mac", "macfarlane", "macfarlanes"}, coords = vector3(-2395.90, -2422.37, 60.425) },
    { label = "PaintedSky", aliases = {"painted", "paintedsky"}, coords = vector3(-625.472, -32.8619, 85.316) },
    { label = "Pronghorn", aliases = {"prong", "pronghorn"}, coords = vector3(-2570.13, 368.7461, 150.35) },
    { label = "HangingDog", aliases = {"hanging", "hangingdog"}, coords = vector3(-2189.31, 709.0828, 122.16) },
}

--[[Admin roles on discord for access in the script
    Key is the Discord Role ID
    name is the normalised string
    rank is the display rank
    number is the rank hierarchy (lower number = higher rank) // access control searches for the lowest needed rank and compares
    color is the RGB color for chat messages
--]]

Config.noclip = {
    controls = {
        up = Config.keys["SPACEBAR"],
        down = Config.keys["SHIFT"],
        left = 0x7065027D,
        right = 0xB4E465B4,
        forward = 0x8FD015D8,
        backward = 0xD27782E3,
        speed = Config.keys["F"], -- KEY TO CHANGE NOCLIP SPEED
        stop = Config.keys["G"], -- KEY TO STOP NOCLIP
        playersdistance = 20,
        cam = 0x24978A28
    },
    speeds ={
        { label = 'Very Slow', speed = 0 },
        { label = 'Slow',      speed = 0.5 },
        { label = 'Normal',    speed = 2 },
        { label = 'Fast',      speed = 10 },
        { label = 'Very Fast', speed = 15 },
        { label = 'Max',       speed = 30 },
    },
    offsets             = {
        y = 0.2,                -- Forward and backward movement speed multiplier
        z = 0.1,                -- Upward and downward movement speed multiplier
        h = 1,                  -- Rotation movement speed multiplier
    },
}

Config.adminRoles = {
        ["808035988470235136"]  = {name="OWNER",          rank="Owner",          number=1, color={134,134,134}},
        ["742419898474692617"]  = {name="MANAGER",        rank="Manager",        number=2, color={187,0,0}},
        ["1229101495442473091"] = {name="LEAD_DEVELOPER", rank="Lead Developer", number=3, color={0,0,255}},
        ["1106304562140299334"] = {name="LEAD_ADMIN",     rank="Lead Admin",     number=4, color={55,135,20}},
        ["1069107023750377554"] = {name="SENIOR_ADMIN",   rank="Senior Admin",   number=5, color={0,163,108}},
        ["1039549608445104138"] = {name="GENERAL_ADMIN",  rank="General Admin",  number=6, color={7,202,0}},
        ["1069095590312554567"] = {name="JUNIOR_ADMIN",   rank="Junior Admin",   number=7, color={71,212,91}},
        ["1069094213410619414"] = {name="SUPPORT",        rank="Support",        number=8, color={3,194,252}},
        ["857647644113108992"]  = {name="DEVELOPER",      rank="Developer",      number=9, color={100,100,255}},
    }

--[[Donator roles on discord for access in the script
    Key is the Discord Role ID
    name is the normalised string
    rank the rank hierarchy (lower number = higher rank) // access control searches for the lowest needed rank and compares
--]]

Config.donatorRoles = {
        ["1377740923605225565"] = { name = "HIGHROLLER",   number = 1 },
        ["1085545113725444127"] = { name = "TRAILBLAZER", number = 2 },
        ["1118263097975640174"] = { name = "PROSPECTOR",   number = 3 }
    }

Config.testerRole = "1257313971724353537"
Config.enableTesterBypass = false -- allows testers to use basic admin commands

Config.frozenposition = true

Config.adminjail = {
    jailpos = vector3(2369.5132, -1492.2881, 45.9974),
    radius = 13.0,
    jailexitpos = {2680.5466, -1449.5090, 46.3672}
}

Config.blipsrefresh = 5000
Config.weapons = { --TODO: ADD TO GLOBAL CONSTANTS
    {item = "WEAPON_LASSO", label = "Lasso"},
    {item = "WEAPON_LASSO_REINFORCED", label = "Reinforced Lasso"},
    {item = "WEAPON_MELEE_KNIFE", label = "Knife"},
    {item = "WEAPON_MELEE_KNIFE_RUSTIC", label = "Knife Rustic"},
    {item = "WEAPON_MELEE_KNIFE_HORROR", label = "Knife Horror"},
    {item = "WEAPON_MELEE_KNIFE_CIVIL_WAR", label = "Knife Civil War"},
    {item = "WEAPON_MELEE_KNIFE_JAWBONE", label = "Knife Jawbone"},
    {item = "WEAPON_MELEE_KNIFE_MINER", label = "Knife Miner"},
    {item = "WEAPON_MELEE_KNIFE_VAMPIRE", label = "Knife Vampire"},
    {item = "WEAPON_MELEE_CLEAVER", label = "Cleaver"},
    {item = "WEAPON_MELEE_HATCHET", label = "Hatchet"},
    {item = "WEAPON_MELEE_HATCHET_DOUBLE_BIT", label = "Hachet Double Bit"},
    {item = "WEAPON_MELEE_HATCHET_HEWING", label = "Hachet Hewing"},
    {item = "WEAPON_MELEE_HATCHET_HUNTER", label = "Hachet Hunter"},
    {item = "WEAPON_MELEE_HATCHET_VIKING", label = "Hachet Viking"},
    {item = "WEAPON_THROWN_TOMAHAWK", label = "Tomahawk"},
    {item = "WEAPON_THROWN_TOMAHAWK_ANCIENT", label = "Tomahawk Ancient"},
    {item = "WEAPON_THROWN_THROWING_KNIVES", label = "Throwing Knifes"},
    {item = "WEAPON_MELEE_MACHETE", label = "Machete"},
    {item = "WEAPON_BOW", label = "Bow"},
    {item = "WEAPON_BOW_IMPROVED", label = "Improved Bow"},
    {item = "WEAPON_PISTOL_SEMIAUTO", label = "Pistol Semi-Auto"},
    {item = "WEAPON_PISTOL_MAUSER", label = "Pistol Mauser"},
    {item = "WEAPON_PISTOL_VOLCANIC", label = "Pistol Volcanic"},
    {item = "WEAPON_PISTOL_M1899", label = "Pistol M1899"},
    {item = "WEAPON_REVOLVER_SCHOFIELD", label = "Revolver Schofield"},
    {item = "WEAPON_REVOLVER_NAVY", label = "Revolver Navy"},
    {item = "WEAPON_REVOLVER_NAVY_CROSSOVER", label = "Revolver Navy Crossover"},
    {item = "WEAPON_REVOLVER_LEMAT", label = "Revolver Lemat"},
    {item = "WEAPON_REVOLVER_DOUBLEACTION", label = "Revolver Double Action"},
    {item = "WEAPON_REVOLVER_CATTLEMAN", label = "Revolver Cattleman"},
    {item = "WEAPON_REVOLVER_CATTLEMAN_MEXICAN", label = "Revolver Cattleman mexican"},
    {item = "WEAPON_REVOLVER_CATTLEMAN_DUALWIELD", label = "Revolver Cattleman Dual"},
    {item = "WEAPON_RIFLE_VARMINT", label = "Varmint Rifle"},
    {item = "WEAPON_REPEATER_WINCHESTER", label = "Winchester Repeater"},
    {item = "WEAPON_REPEATER_HENRY", label = "Henry Reapeater"},
    {item = "WEAPON_REPEATER_EVANS", label = "Evans Repeater"},
    {item = "WEAPON_REPEATER_CARBINE", label = "Carabine Reapeater"},
    {item = "WEAPON_SNIPERRIFLE_ROLLINGBLOCK", label = "Rolling Block Rifle"},
    {item = "WEAPON_SNIPERRIFLE_CARCANO", label = "Carcano Rifle"},
    {item = "WEAPON_RIFLE_SPRINGFIELD", label = "Springfield Rifle"},
    {item = "WEAPON_RIFLE_ELEPHANT", label = "Elephant Rifle"},
    {item = "WEAPON_RIFLE_BOLTACTION", label = "BoltAction Rifle"},
    {item = "WEAPON_SHOTGUN_SEMIAUTO", label = "Semi-Auto Shotgun"},
    {item = "WEAPON_SHOTGUN_SAWEDOFF", label = "Sawedoff Shotgun"},
    {item = "WEAPON_SHOTGUN_REPEATING", label = "Repeating Shotgun"},
    {item = "WEAPON_SHOTGUN_DOUBLEBARREL_EXOTIC", label = "Double Barrel Exotic Shotgun"},
    {item = "WEAPON_SHOTGUN_PUMP", label = "Pump Shotgun"},
    {item = "WEAPON_SHOTGUN_DOUBLEBARREL", label = "Double Barrel Shotgun"},
    {item = "WEAPON_KIT_CAMERA", label = "Camera"},
    {item = "WEAPON_KIT_CAMERA_ADVANCED", label = "Advanced Camera"},
    {item = "WEAPON_KIT_BINOCULARS_IMPROVED", label = "Improved Binoculars"},
    {item = "WEAPON_MELEE_KNIFE_TRADER", label = "Knife Trader"},
    {item = "WEAPON_KIT_BINOCULARS", label = "Binoculars"},
    {item = "WEAPON_MELEE_LANTERN", label = "Lantern"},
    {item = "WEAPON_MELEE_DAVY_LANTERN", label = "Davy Lantern"},
    {item = "WEAPON_MELEE_LANTERN_HALLOWEEN", label = "Halloween Lantern"},
    {item = "WEAPON_THROWN_POISONBOTTLE", label = "Poison Bottle"},
    {item = "WEAPON_KIT_METAL_DETECTOR", label = "Metal Detector"},
    {item = "WEAPON_THROWN_DYNAMITE", label = "Dynamite"},
    {item = "WEAPON_THROWN_MOLOTOV", label = "Molotov"},
    {item = "WEAPON_MELEE_MACHETE_COLLECTOR", label = "Machete Collector"},
    {item = "WEAPON_MELEE_LANTERN_ELECTRIC", label = "Electric Lantern"},
    {item = "WEAPON_MELEE_TORCH", label = "Torch"},
    {item = "WEAPON_MOONSHINEJUG_MP", label = "Moonshine Jug"},
    {item = "WEAPON_THROWN_BOLAS", label = "Bolas"},
    {item = "WEAPON_THROWN_BOLAS_HAWKMOTH", label = "Bolas Hawkmoth"},
    {item = "WEAPON_THROWN_BOLAS_IRONSPIKED", label = "Bolas Ironspiked"},
    {item = "WEAPON_THROWN_BOLAS_INTERTWINED", label = "Bolas Intertwined"},
    {item = "WEAPON_FISHINGROD", label = "Fishing Rod"},
    {item = "WEAPON_MACHETE_HORROR", label = "Machete Horror"},
    {item = "WEAPON_MELEE_LANTERN_HALOWEEN", label = "Lantern Haloween"},
    {item = "WEAPON_MELEE_HAMMER", label = "Hammer"},
}

Config.adminStashName = "admin_stash"

-- Item/weapon icons are loaded from vorp_inventory's shared image folder
-- (nui://vorp_inventory/html/img/<item>.png). Nothing is shipped locally.
Config.itemPath = "nui://vorp_inventory/html/img"

-- You can also add commands for other scripts to use the permission system.
Config.permissions = {
        ["amenu"] = {
            command = "amenu",
            minrole = "SUPPORT",
        },
        ["announce"] = { -- working
            command = "announce",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s", -- message
        },
        ["noclip"] = { -- working
            command = "noclip",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s at coords: {%s}", -- Activate/deactivate | coords
        },
        ["kill"] = { -- working
            command = "kill",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Killed",
        },
        ["revive"] = { -- working
            command = "revive",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Revived",
        },
        ["reviveme"] = { -- working
            command = "reviveme",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Revived themselves",
        },
        ["heal"] = { -- working
            command = "heal",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Healed",
        },
        ["healme"] = { -- working
            command = "healme",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Healed themselves",
        },
        ["bring"] = { -- working
            command = "bring",
            minrole = "SUPPORT",
            discordformat = "Brought player to Coords: {%s}", -- coords
        },
        ["goto"] = { -- working
            command = "goto",
            minrole = "SUPPORT",
            discordformat = "Teleported to player at coords: {%s}", -- coords
        },
        ["tp"] = { -- working
            command = "tp",
            minrole = "SUPPORT",
            discordformat = "Teleported to coords: {%s}", -- coords
        },
        ["tpto"] = { -- not working
            command = "tpto",
            minrole = "SUPPORT",
            discordformat = "Teleported to coords: {%s}" ,-- coords
        },
        ["sendback"] = { -- unsure
            command = "sendback",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Sent player back to coords: {%s}", -- coords
        },
        ["asetjob"] = { -- working
            command = "asetjob",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Set job to %s", -- Job .. Grade
        },
        ["agivemoney"] = { -- working
            command = "agivemoney",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Gave $%s", -- amount
        },
        ["agiveitem"] = { -- working
            command = "agiveitem",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Spawned: x%s %s", -- amount | item
        },
        ["god"] = {
            command = "god",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s God Mode", -- active/deactive
        },
        ["freeze"] = {
            command = "freeze",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s player", -- activate/deactive
        },
        ["kick"] = {
            command = "kick",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Kicked with reason: %s", -- reason
        },
        ["ajail"] = {
            command = "ajail",
            minrole = "JUNIOR_ADMIN",
            discordformat = "JAILED for %s minutes for: %s" -- Time | reason
        },
        ["lightning"] = {
            command = "lightning",
            minrole = "MANAGER",
        },
        ["instance"] = {
            command = "Instance",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Switched to instance %s", -- Instance
        },
        ["fixveh"] = {
            command = "fixveh",
            minrole = "JUNIOR_ADMIN",
        },
        ["fixhorse"] = {
            command = "fixhorse",
            minrole = "JUNIOR_ADMIN",
        },
        ["devlveh"] = {
            command = "devlveh",
            minrole = "JUNIOR_ADMIN",
        },
        ["devlhorse"] = {
            command = "devlhorse",
            minrole = "JUNIOR_ADMIN",
        },
        ["blips"] = {
            command = "blips",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s blips", -- Activated/Deactivated
        },
        ["checkjob"] = {
            command = "checkjob",
            minrole = "JUNIOR_ADMIN",
        },
        ["agiveweapon"] = {
            command = "agiveweapon",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Spawned: %s", -- Weapon
        },
        ["spectate"] = {
            command = "spectate",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s Spectating",
        },
        ["sendto"] = {
            command = "sendto",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Send to %s", -- Coords or town
        },
        ["adminstash"] = {
            command = "astash",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s x%s %s" -- took/put in | amount? | item/weapon
        },
        ["report"] = {
            command = "report",
        },
        ["checkreports"] = {
            command = "checkreports",
            minrole = "JUNIOR_ADMIN",
        },
        ["opentickets"] = { -- opens /amenu straight into the tickets view
            command = "tickets",
            minrole = "JUNIOR_ADMIN",
        },
        ["openreports"] = { -- alias of /tickets
            command = "reports",
            minrole = "JUNIOR_ADMIN",
        },
        ["checkreportdetail"] = {
            command = "checkreportdetail",
            minrole = "JUNIOR_ADMIN",
        },
        ["acceptreport"] = {
            command = "ar",
            minrole = "JUNIOR_ADMIN",
        },
        ["closereport"] = {
            command = "cr",
            minrole = "JUNIOR_ADMIN",
        },
        ["ticketreply"] = {
            command = "r",
            minrole = "JUNIOR_ADMIN",
        },
        ["achat"] = {
            command = "a",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s: %s", --admin steam, message
        },
        ["hideachat"] = {
            command = "hideachat",
            minrole = "JUNIOR_ADMIN",
        },
        ["schat"] = {
            command = "sc",
            minrole = "SUPPORT",
            discordformat = "%s: %s", --admin steam, message
        },
        ["abchat"] = {
            command = "ab",
            radius = 10,
            color = {0, 255, 0},
            minrole = "JUNIOR_ADMIN",
            discordformat = "(ab) %s: %s", --admin steam, message
        },
        ["ebchat"] = {
            command = "eb",
            radius = 15,
            color = {255, 204, 0},
            minrole = "JUNIOR_ADMIN",
            discordformat = "(Event) %s: %s", --admin steam, message
        },
        ["atag"] = {
            command = "aduty",
            minrole = "JUNIOR_ADMIN",
        },
        ["removehorsetrait"] = {
            command = "removehorsetrait",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s playing as %s has REMOVED HORSE TRAIT: %s from %s",
        },
        ["displayhorsetrait"] = {
            command = "displayhorsetrait",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s playing as %s has DISPLAYED HORSE TRAIT: %s from %s",
        },
        ["checkstats"] = {
            command = "checkstats",
            minrole = "SUPPORT"
        },
        ["checkofflinestats"] = {
            command = "checkofflinestats",
            minrole = "SUPPORT",
            webhook = ''
        },
        ["displayadmins"] = {
            command = "admins",
        },
        ["hideadmin"] = {
            command = "hideadmin",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s from public admin list", -- active/deactive
        },
        ["ahidename"] = {
            command = "ahidename",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Has turned their name plate %s"
        },
        ["muteachat"] = {
            command = "muteachat",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s playing as %s has MUTED ADMIN CHAT for %s",
        },
        ["adminalert"] = {
            command = "adminalert",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s", -- Message
        },
        ["locations"] = {
            command = "locations",
            minrole = "JUNIOR_ADMIN",
        },
        ["characterkill"] = {
            command = "characterkill",
            minrole = "GENERAL_ADMIN",
            webhook = 'Has been character killed.'
        },
        ["deletecharacter"] = {
            command = "deletecharacter",
            minrole = "GENERAL_ADMIN",
            webhook = 'Has had character deleted.'
        },
        ["restorecharacter"] = { 
            command = "restorecharacter",
            minrole = "GENERAL_ADMIN",
            webhook = 'Has restored character %s (%s)' -- Player CHaracter | Player Steam
        },
        ["lookupplayer"] = {
            command = "lookupplayer",
            minrole = "GENERAL_ADMIN",
            webhook = ''
        },
        ["openplayerinv"] = {
            command = "aopeninv",
            minrole = "JUNIOR_ADMIN",
            discordformat = "Opened player inventory.",
        },
        ["mute"] = { -- Only works with STRP chat system
            command = "amute",
            minrole = "JUNIOR_ADMIN",
            discordformat = "%s playing as %s has %s %s for %s minutes. Reason: %s",
        },
        ["showdiscipline"] = {
            command = "adisc",
            minrole = "JUNIOR_ADMIN",
        },
        ["ban"] = {
            command = "aban",
            minrole = "GENERAL_ADMIN",
            discordformat = "Has been banned for %d reason:%s" -- Amount | amount type | reason
        },
        ["warn"] = {
            command = "awarn",
            minrole = "GENERAL_ADMIN",
            discordformat = "Has been warned reason:%s" -- Reason
        },
        ["unban"] = {
            command = "aunban",
            minrole = "SENIOR_ADMIN",
            discordformat = "Has been unbanned reason %s" -- reason
        },
        ["unwarn"] = {
            command = "aunwarn",
            minrole = "GENERAL_ADMIN",
            discordformat = "Has had a warning removed"
        },
        ["mytime"] = {
            command = "mytime"
        },
}