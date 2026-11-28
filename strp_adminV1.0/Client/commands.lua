ChatPerms = {}

function CanSuggest(key)
    if ChatPerms[key] == nil then
        return false
    end
    return ChatPerms[key] == true
end

function Cmd(key)
    local perm = Config.permissions[key]
    return perm and ("/" .. perm.command) or nil
end

ChatSuggestions = {
    {
        key = "announce",
        description = "Broadcast a message to all players.",
        params = {
            { name = "message", help = "The message to broadcast." }
        }
    },
    {
        key = "amenu",
        description = "Open the admin menu."
    },
    {
        key = "heal",
        description = "Heal a player.",
        params = {
            { name = "playerId", help = "The ID of the player to heal." }
        }
    },
    {
        key = "healme",
        description = "Heal yourself."
    },
    {
        key = "revive",
        description = "Revive a player.",
        params = {
            { name = "playerId", help = "The ID of the player to revive." }
        }
    },
    {
        key = "reviveme",
        description = "Revive yourself."
    },
    {
        key = "kill",
        description = "Kill a player.",
        params = {
            { name = "playerId", help = "The ID of the player to kill." }
        }
    },
    {
        key = "kick",
        description = "Kick a player from the server.",
        params = {
            { name = "playerId", help = "The ID of the player to kick." },
            { name = "reason", help = "Reason for the kick." }
        }
    },
    {
        key = "agivemoney",
        description = "Give money to a player.",
        params = {
            { name = "playerId", help = "The ID of the player." },
            { name = "amount", help = "The amount of money to give." }
        }
    },
    {
        key = "agiveitem",
        description = "Give an item to a player.",
        params = {
            { name = "playerId", help = "The ID of the player." },
            { name = "item", help = "The item name. Can contain spaces." },
            { name = "amount", help = "The amount to give." }
        }
    },
    {
        key = "agiveweapon",
        description = "Give a weapon to a player.",
        params = {
            { name = "playerId", help = "The ID of the player." },
            { name = "weapon", help = "The weapon name. Can contain spaces." }
        }
    },
    {
        key = "god",
        description = "Toggle god mode."
    },
    {
        key = "freeze",
        description = "Freeze a player.",
        params = {
            { name = "playerId", help = "The ID of the player to freeze." }
        }
    },
    {
        key = "bring",
        description = "Bring a player to your location.",
        params = {
            { name = "playerId", help = "The ID of the player to bring." }
        }
    },
    {
        key = "goto",
        description = "Teleport to a player.",
        params = {
            { name = "playerId", help = "The ID of the player." }
        }
    },
    {
        key = "sendback",
        description = "Send one player to another player.",
        params = {
            { name = "playerId", help = "The player being moved." },
            { name = "targetId", help = "The destination player ID." }
        }
    },
    {
        key = "sendto",
        description = "Send a player to a configured location or custom coordinates.",
        params = {
            { name = "playerId", help = "The ID of the player." },
            { name = "location", help = "Configured location name or alias." },
            { name = "x y z", help = "Or enter raw coordinates instead." }
        }
    },
    {
        key = "tp",
        description = "Teleport yourself to your waypoint or to typed coordinates.",
        params = {
            { name = "x, y, z", help = "Optional comma-separated coordinates." }
        }
    },
    {
        key = "tpto",
        description = "Teleport one player to another player or to coordinates.",
        params = {
            { name = "playerId", help = "The player being teleported." },
            { name = "targetId / x y z", help = "Destination player ID or coordinates." }
        }
    },
    {
        key = "noclip",
        description = "Toggle noclip."
    },
    {
        key = "spectate",
        description = "Spectate a player.",
        params = {
            { name = "playerId", help = "The ID of the player to spectate." }
        }
    },
    {
        key = "asetjob",
        description = "Set a player's job and grade.",
        params = {
            { name = "playerId", help = "The ID of the player." },
            { name = "job", help = "The job name." },
            { name = "grade", help = "The grade number." }
        }
    },
    {
        key = "ajail",
        description = "Send a player to admin jail.",
        params = {
            { name = "playerId", help = "The ID of the player." },
            { name = "duration", help = "Duration in minutes." },
            { name = "reason", help = "Reason for the jail." }
        }
    },
    {
        key = "instance",
        description = "Move a player to a routing bucket / instance.",
        params = {
            { name = "playerId", help = "The ID of the player." },
            { name = "bucket", help = "The bucket / instance number." }
        }
    },
    {
        key = "blips",
        description = "Toggle player blips."
    },
    {
        key = "checkjob",
        description = "Check data for a job.",
        params = {
            { name = "job", help = "The name of the job." }
        }
    },
    {
        key = "adminstash",
        description = "Open the admin stash."
    },
    {
        key = "report",
        description = "Submit a report to administrators.",
        params = {
            { name = "reason", help = "Reason for the report." }
        }
    },
    {
        key = "opentickets",
        description = "Open the admin menu on the tickets view."
    },
    {
        key = "openreports",
        description = "Open the admin menu on the tickets view (alias of /tickets)."
    },
    {
        key = "acceptreport",
        description = "Accept a report.",
        params = {
            { name = "ticketId", help = "The ticket ID to accept." }
        }
    },
    {
        key = "ar",
        description = "Alias for acceptreport.",
        params = {
            { name = "ticketId", help = "The ticket ID to accept." }
        }
    },
    {
        key = "closereport",
        description = "Close a report.",
        params = {
            { name = "ticketId", help = "The ticket ID to close." }
        }
    },
    {
        key = "cr",
        description = "Alias for closereport.",
        params = {
            { name = "ticketId", help = "The ticket ID to close." }
        }
    },
    {
        key = "achat",
        description = "Send a message to admin chat.",
        params = {
            { name = "message", help = "The message to send." }
        }
    },
    {
        key = "schat",
        description = "Send a message to staff chat.",
        params = {
            { name = "message", help = "The message to send." }
        }
    },
    {
        key = "abchat",
        description = "Send a local admin broadcast chat message.",
        params = {
            { name = "message", help = "The message to send." }
        }
    },
    {
        key = "ebchat",
        description = "Send an event broadcast chat message.",
        params = {
            { name = "message", help = "The message to send." }
        }
    },
    {
        key = "atag",
        description = "Toggle your admin duty tag."
    },
    {
        key = "removehorsetrait",
        description = "Remove a horse trait from a player.",
        params = {
            { name = "playerId", help = "The ID of the player." },
            { name = "trait", help = "trainer, tamer, stablemaster, breeder, or farrier." }
        }
    },
    {
        key = "displayhorsetrait",
        description = "Display horse trait data."
    },
    {
        key = "checkstats",
        description = "Check a player's stats. Supports player ID or full character name.",
        params = {
            { name = "target", help = "Player ID or full character name." }
        }
    },
    {
        key = "checkofflinestats",
        description = "Check offline stats by first and last name.",
        params = {
            { name = "firstName", help = "Character first name." },
            { name = "lastName", help = "Character last name." }
        }
    },
    {
        key = "displayadmins",
        description = "Display currently active admins."
    },
    {
        key = "hideadmin",
        description = "Toggle admin visibility."
    },
    {
        key = "hideachat",
        description = "Toggle the admin chat."
    },
    {
        key = "ahidename",
        description = "Hide your nameplate from other players (Needs to be used outside their render range.)"
    },
    {
        key = "muteachat",
        description = "Toggle admin chat mute state."
    },
    {
        key = "adminalert",
        description = "Send an alert to admins.",
        params = {
            { name = "message", help = "The alert message." }
        }
    },
    {
        key = "locations",
        description = "Display configured teleport locations."
    },
    {
        key = "characterkill",
        description = "Character kill a player.",
        params = {
            { name = "playerId", help = "The ID of the player." }
        }
    },
    {
        key = "deletecharacter",
        description = "Delete a character.",
        params = {
            { name = "playerId", help = "The ID of the player." }
        }
    },
    {
        key = "restorecharacter",
        description = "Restore a character by name.",
        params = {
            { name = "firstName", help = "Character first name." },
            { name = "lastName", help = "Character last name." }
        }
    },
    {
        key = "lookupplayer",
        description = "Look up a player by character name.",
        params = {
            { name = "firstName", help = "Character first name." },
            { name = "lastName", help = "Character last name." }
        }
    },
    {
        key = "openplayerinv",
        description = "Open a player's inventory.",
        params = {
            { name = "playerId", help = "The ID of the player." }
        }
    },
    {
        key = "mute",
        description = "Mute a player.",
        params = {
            { name = "playerId", help = "The ID of the player." },
            { name = "duration", help = "Duration in minutes." },
            { name = "reason", help = "Reason for the mute." }
        }
    },
    {
        key = "showdiscipline",
        description = "Show a player's discipline history.",
        params = {
            { name = "target", help = "Player ID or Steam ID." }
        }
    },
    {
        key = "ban",
        description = "Ban a player.",
        params = {
            { name = "target", help = "Player ID, Steam ID, or Steam name." },
            { name = "duration", help = "Duration value." },
            { name = "type", help = "minutes, hours, days, weeks, or months." },
            { name = "reason", help = "Reason for the ban." }
        }
    },
    {
        key = "warn",
        description = "Warn a player.",
        params = {
            { name = "target", help = "Player ID, Steam ID, or Steam name." },
            { name = "reason", help = "Reason for the warning." }
        }
    },
    {
        key = "unban",
        description = "Remove a player's active ban.",
        params = {
            { name = "target", help = "Player ID, Steam ID, or Steam name." },
            { name = "reason", help = "Reason for removing the ban." }
        }
    },
    {
        key = "unwarn",
        description = "Remove a warning from a player.",
        params = {
            { name = "target", help = "Player ID, Steam ID, or Steam name." },
            { name = "warningId", help = "The warning ID to remove." },
            { name = "reason", help = "Reason for removing the warning." }
        }
    },
    {
        key = "playercheckstats",
        description = "Check your own stats."
    },
    {
        key = "mytime",
        description = "Check your total playtime hours."
    },
}

for _, suggestion in ipairs(ChatSuggestions) do
    local command = Cmd(suggestion.key)
    if command then
        TriggerEvent("chat:addSuggestion", command, suggestion.description, suggestion.params or {})
    end
end

RegisterCommand(Config.permissions["announce"].command, function(source, args, rawCommand) -- announce (WORKING)
ClientDebugPrint("Announcement command triggered")
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, 'Enter Valid Announcement')
        return
    end
    --print("entercommand")
    local announcement = table.concat(args, " ")
    ClientDebugPrint("Announcement with Message: " .. announcement)
    TriggerServerEvent("strp_admin:announcement", announcement)
end, false)

RegisterCommand(Config.permissions["amenu"].command, function(source, args, rawCommand) -- amenu
    TriggerServerEvent('strp_admin:openAmenuServer')

end, false)

----admin commands----
RegisterCommand(Config.permissions["heal"].command, function(source, args, rawCommand) -- WORKING
    local targetID = tonumber(args[1])
    if not targetID then
        ChatMessageClient({255, 0, 0}, {'Current player ID is not online.'})
        return
    end
    TriggerServerEvent('strp_admin:healPlayerSV', targetID)
end, false)

RegisterCommand(Config.permissions["healme"].command, function(source, args, rawCommand) -- healme (WORKING)
    TriggerServerEvent('strp_admin:healMeSV')
end, false)

RegisterCommand(Config.permissions["revive"].command, function(source, args, rawCommand) -- revive (WORKING)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, {'Current player ID is not online.'})
        return
    end
    local id = args[1]
    TriggerServerEvent('strp_admin:revivePlayerSV', id)
end, false)

RegisterCommand(Config.permissions["reviveme"].command, function(source, args, rawCommand) -- reviveme (WORKING)
    TriggerServerEvent('strp_admin:reviveMeSV')
end, false)

RegisterCommand(Config.permissions["kill"].command, function(source, args, rawCommand) -- kill (WORKING)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, 'Current player ID is not online.')
        return
    end
    local id = args[1]
    TriggerServerEvent('strp_admin:killplayerServer', id)
end, false)

RegisterCommand(Config.permissions["kick"].command, function(source, args, rawCommand) -- Kick
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, 'Current player ID is not online.')
        return
    elseif not args[2] or args[2] == '' then
        ChatMessageClient({255, 0, 0}, 'Enter a reason')
        return
    end
    local id = args[1]
    table.remove(args, 1)
    local reason = table.concat(args, " ")
    TriggerServerEvent('strp_admin:kickplayerServer', id, reason)
end,false)

RegisterCommand(Config.permissions["agivemoney"].command, function(source, args, rawCommand) -- give money (WORKING) (NEEDS TARGETID ChatMessageClient)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    elseif not args[2] or args[2] == '' or tonumber(args[2]) == nil then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Enter a valid number for the amount")
        return
    end
    local targetID = tonumber(args[1])
    local amount = tonumber(args[2])
    TriggerServerEvent('strp_admin:givemoney', targetID, amount)
end, false)

RegisterCommand(Config.permissions["agiveitem"].command, function(source, args, rawCommand)
    if #args < 3 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Usage: /giveitem [id] [item] [amount]")
        return
    end

    local targetId = tonumber(args[1])
    if not targetId then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid player ID.")
        return
    end

    local amount = tonumber(args[#args])
    if not amount then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid amount.")
        return
    end

    -- everything between id and amount = item name
    local itemParts = {}
    for i = 2, #args - 1 do
        itemParts[#itemParts + 1] = args[i]
    end

    local item = table.concat(itemParts, " ")

    TriggerServerEvent('strp_admin:giveitem', targetId, item, amount)
end, false)


RegisterCommand(Config.permissions["agiveweapon"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    elseif not args[2] or args[2] == '' then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please Enter valid weapon")
        return
    end

    local targetId = args[1]
    local weaponInput = table.concat(args, " ", 2)
    TriggerServerEvent('strp_admin:giveweapon', targetId, weaponInput)
end, false)

RegisterCommand(Config.permissions["god"].command, function(source, args, rawCommand) -- god
    TriggerServerEvent('strp_admin:godmode')
end,false)

RegisterCommand(Config.permissions["freeze"].command, function(source, args, rawCommand) -- freeze (WORKING)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    end
    local target = tonumber(args[1])
    if not target then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid player ID")
        return
    end
    TriggerServerEvent('strp_admin:freezeServer', target)
end, false)


--tp--
RegisterCommand(Config.permissions["bring"].command, function(source, args, rawCommand) -- bring (working)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, '[SYSTEM] Please enter valid player ID.')
        return
    end
    local adminCoords = GetEntityCoords(PlayerPedId())
    local targetId = args[1]
    TriggerServerEvent('strp_admin:bringSV', targetId, adminCoords)
end, false)

RegisterCommand(Config.permissions["goto"].command, function(source, args, rawCommand) -- goto (WORKING)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, '[SYSTEM] Please enter valid player ID.')
        return
    end
    local targetId = args[1]
    TriggerServerEvent('strp_admin:gotoSV', targetId)
end, false)

RegisterCommand(Config.permissions["sendback"].command, function(source, args, rawCommand) -- sendback
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, '[SYSTEM] Please enter valid player ID.')
        return
    end
    local targetId = args[1]
    local toId = args[2]
    TriggerServerEvent('strp_admin:sendtoServer', targetId, toId)
end, false)

RegisterCommand(Config.permissions["sendto"].command, function(source, args, rawCommand)
    if #args < 2 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Usage: /sendto [ID] [location] OR /sendto [ID] [x] [y] [z]")
        return
    end

    local targetId = tonumber(args[1])
    if not targetId then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid player ID.")
        return
    end

    -- =========================
    -- DIRECT XYZ MODE
    -- =========================
    if #args >= 4 then
        local x = tonumber(args[2])
        local y = tonumber(args[3])
        local z = tonumber(args[4])

        if x and y and z then
            local coords = vector3(x, y, z)
            TriggerServerEvent("strp_admin:sendtoSV", coords, ("Coords: %.2f, %.2f, %.2f"):format(x, y, z), targetId)
            return
        end
    end

    -- =========================
    -- LOCATION MODE
    -- =========================
    local locationInput = table.concat(args, " ", 2)
    local match, suggestions = ResolveLocation(locationInput)

    if match then
        TriggerServerEvent("strp_admin:sendtoSV", match.coords, match.label, targetId)
        return
    end

    if suggestions and #suggestions > 0 then
        ChatMessageClient({255, 200, 0}, ("[SYSTEM] No exact location found for '%s'. Did you mean:"):format(locationInput))

        for i = 1, math.min(#suggestions, 5) do
            local loc = suggestions[i]
            local aliasText = ""

            if type(loc.aliases) == "table" and #loc.aliases > 0 then
                aliasText = (" (aliases: %s)"):format(table.concat(loc.aliases, ", "))
            end

            ChatMessageClient({255, 255, 255}, ("[SYSTEM] - %s%s"):format(loc.label, aliasText))
        end

        return
    end

    ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid location name. Use a valid configured location or raw X Y Z coordinates.")
end, false)

RegisterCommand(Config.permissions["tp"].command, function(source, args, rawCommand)
    local isWaypoint = IsWaypointActive()

    if (isWaypoint or isWaypoint == 1) then
        local waypointCoords = GetWaypointCoords()
        TriggerServerEvent('strp_admin:tpWayPointSV', waypointCoords)
    else
        local coordsString = table.concat(args, " ")
        local x, y, z = coordsString:match("([%d%.%-]+),%s*([%d%.%-]+),%s*([%d%.%-]+)")

        x = tonumber(x)
        y = tonumber(y)
        z = tonumber(z)

        if x and y and z then
            TriggerServerEvent('strp_admin:tpWayPointSV', {x = x, y = y, z = z})
        else
            print("Invalid coordinates format.")
        end
    end
end, false)


RegisterCommand(Config.permissions["noclip"].command, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:noclipServerRequest') -- new event, no need to send boolean
end, false)


RegisterCommand(Config.permissions["spectate"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    end
    local targetId = args[1]
    TriggerServerEvent('strp_admin:spectateServer', targetId)
end,false)


--character commands--
RegisterCommand(Config.permissions["asetjob"].command, function(source, args, rawCommand) --set job (WORKING)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    elseif not args[2] or args[2] == '' then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] No Job Given")
        return
    elseif not args[3] or args[3] == '' then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] No Grade Given")
        return
    end
    local targetID = tonumber(args[1])
    local job = args[2]
    local grade = tonumber(args[3])
    TriggerServerEvent('strp_admin:setJobSV', targetID, job, grade)
end, false)

RegisterCommand(Config.permissions["ajail"].command, function(source, args, rawCommand) -- ajail
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    end

    local targetID = args[1]
    local duration = tonumber(args[2])
    table.remove(args, 1)
    local reason = table.concat(args, " ")
    TriggerServerEvent('strp_admin:ajailServer', targetID, reason, duration)
end,false)

RegisterCommand(Config.permissions["instance"].command, function(source, args, rawCommand) --instance
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    elseif not args[2] or args[2] == '' then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid Bucket number")
        return
    end

    local targetID = args[1]
    local bucket = args[2]
    TriggerServerEvent('strp_admin:instancechangeServer', targetID, bucket)
end,false)

RegisterCommand(Config.permissions["blips"].command, function(source, args, rawCommand) -- player blips
    TriggerServerEvent('strp_admin:newblip')
end,false)

RegisterCommand(Config.permissions["checkjob"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "Enter a valid job")
        return
    end
    local job = args[1]
    TriggerServerEvent('strp_admin:checkjob', job)
end, false)

RegisterCommand(Config.permissions["adminstash"].command, function(source, args, rawCommand)
    ClientDebugPrint("Command Astash")
    print("STASH")
    TriggerServerEvent('strp_admin:adminstash')
end,false)

RegisterCommand(Config.permissions["abchat"].command, function(srouce, args, rawCommand)
    if #args == 0 then
        return
    end
    local message = table.concat(args, " ")

    TriggerServerEvent("strp_admin:abchatServer", message)
end, false)

RegisterCommand(Config.permissions["ebchat"].command, function(srouce, args, rawCommand)
    if #args == 0 then
        return
    end
    local message = table.concat(args, " ")

    TriggerServerEvent("strp_admin:ebchatServer", message)
end, false)

RegisterCommand(Config.permissions["atag"].command, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:atagServer')
end, false)

RegisterCommand(Config.permissions["removehorsetrait"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    elseif not args[2] or args[2] == '' then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid tamer/trainer")
        return
    end

    

    local targetID = tonumber(args[1])
    local trait = args[2]

    if not trait == 'trainer' or not trait == 'tamer' or not trait == 'stablemaster' or not trait == 'breeder' or not trait == 'farrier' then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid Trait")
        return
    end

    TriggerServerEvent('strp_admin:removeHorseTrait', targetID, trait)
end, false)

RegisterCommand(Config.permissions["displayhorsetrait"].command, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:displayHorseTrait')
end, false)

RegisterCommand(Config.permissions["checkstats"].command, function(source, args, rawCommand)
    if #args == 0 then
        return
    end

    local target = table.concat(args, " ")
    TriggerServerEvent("strp_admin:checkStats", target)
end, false)

RegisterCommand(Config.permissions["checkofflinestats"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter both first and last name.")
        return
    end

    local firstName = args[1]
    local lastName = args[2]

    TriggerServerEvent("strp_admin:checkOfflineStats", firstName, lastName)
end, false)

RegisterCommand(Config.permissions["muteachat"].command, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:muteAChat')
end, false)

RegisterCommand(Config.permissions["achat"].command, function(source, args, rawCommand)
    if #args == 0 then
        return
    end

    local message = table.concat(args, " ")
    TriggerServerEvent('strp_admin:achat', message)
end, false)

RegisterCommand(Config.permissions["schat"].command, function(source, args, rawCommand)
    if #args == 0 then
        return
    end

    local message = table.concat(args, " ")
    TriggerServerEvent('strp_admin:schat', message)
end, false)

RegisterCommand(Config.permissions["tpto"].command, function(source, args, rawCommand)
    if #args < 2 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Usage: /tpto <playerId> <targetId or x y z>")
        return
    end

    local playerToTeleportId = args[1]
    if not playerToTeleportId then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid player ID to teleport.")
        return
    end

    -- Case 1: teleport to another player
    if #args == 2 then
        local targetPlayerId = args[2]
        if not targetPlayerId then
            ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid target player ID.")
            return
        end

        TriggerServerEvent("strp_admin:tpTo", playerToTeleportId, targetPlayerId, nil)

    -- Case 2: teleport to coordinates
    elseif #args >= 3 then
        local x = tonumber(args[2])
        local y = tonumber(args[3])
        local z = tonumber(args[4]) or 0

        if not x or not y then
            ChatMessageClient({255, 0, 0}, "[SYSTEM] Invalid coordinates.")
            return
        end

        local coords = {x = x, y = y, z = z}
        TriggerServerEvent("strp_admin:tpTo", playerToTeleportId, nil, coords)
        print(("Teleported player %d to coords %.2f, %.2f, %.2f"):format(playerToTeleportId, x, y, z))
    end
end, false)



RegisterCommand(Config.permissions["displayadmins"].command, function(source, args)
    TriggerServerEvent('strp_admin:displayAdmins')
end, false)

RegisterCommand(Config.permissions["hideadmin"].command, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:hideAdmin')
end, false)

RegisterCommand(Config.permissions["hideachat"].command, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:hideachat')
end, false)

RegisterCommand(Config.permissions["ahidename"].command, function(source, args, rawCommand)
    TriggerServerEvent("strp_admin:hideAdminName")
end, false)

RegisterCommand(Config.permissions["adminalert"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter a message for the admin alert.")
        return
    end

    local message = table.concat(args, " ")
    TriggerServerEvent('strp_admin:adminAlert', message)
end, false)

RegisterCommand(Config.permissions["locations"].command, function()
    TriggerServerEvent('strp_admin:locations')
end, false)

RegisterCommand(Config.permissions["characterkill"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    end

    local targetID = tonumber(args[1])
    TriggerServerEvent('strp_admin:characterKill', targetID)
end, false)

RegisterCommand(Config.permissions["deletecharacter"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    end

    local targetID = tonumber(args[1])
    TriggerServerEvent('strp_admin:deleteCharacter', targetID)
end, false)

RegisterCommand(Config.permissions["restorecharacter"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player name.")
        return
    end
    local firstname, lastname

    if #args < 2 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter both first and last name.")
        return
    end

    firstname = table.concat(args, " ", 1, #args - 1)
    lastname = args[#args]

    TriggerServerEvent('strp_admin:characterRestore', firstname, lastname)
end, false)

RegisterCommand(Config.permissions["lookupplayer"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player name.")
        return
    end
    local firstname, lastname

    if #args < 2 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter both first and last name.")
        return
    end

    firstname = table.concat(args, " ", 1, #args - 1)
    lastname = args[#args]

    TriggerServerEvent('strp_admin:lookupPlayer', firstname, lastname)
end, false)

RegisterCommand(Config.permissions["openplayerinv"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter valid player ID.")
        return
    end

    local targetID = tonumber(args[1])
    TriggerServerEvent('strp_admin:openPlayerInventory', targetID)
end, false)

--=======================================
-- TICKETS
--=======================================

RegisterCommand(Config.permissions["report"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessage({255, 255, 0}, "[STRP-ADMIN] You need to submit a reason for the ticket.")
        return
    end

    local msg = table.concat(args, " ")
    TriggerServerEvent("strp_admin:createTicket", msg)
end, false)


    RegisterCommand(Config.permissions["acceptreport"].command, function(source, args, rawCommand)
        if #args == 0 then
            ChatMessage({255, 0, 0}, "[STRP-ADMIN] Please specify a ticket ID.")
            return
        end

        local ticketId = tonumber(args[1])
        if not ticketId then
            ChatMessage({255, 0, 0}, "[STRP-ADMIN] Ticket ID must be a number.")
            return
        end
        TriggerServerEvent("strp_admin:acceptTicket", ticketId)
    end,false)



    RegisterCommand(Config.permissions["closereport"].command, function(source, args, rawCommand)
        if #args == 0 then
            ChatMessage({255, 0, 0}, "[STRP-ADMIN] Please specify a ticket ID.")
            return
        end

        local ticketId = tonumber(args[1])
        if not ticketId then
            ChatMessage({255, 0, 0}, "[STRP-ADMIN] Ticket ID must be a number.")
            return
        end
        TriggerServerEvent("strp_admin:closeTicket", ticketId)
    end, false)


RegisterCommand(Config.permissions["checkreports"].command, function(source, args, rawCommand)
    TriggerServerEvent("strp_admin:checkForTickets")
end, false)

-- /tickets and /reports both open the admin menu straight into the tickets view.
RegisterCommand(Config.permissions["opentickets"].command, function(source, args, rawCommand)
    TriggerServerEvent("strp_admin:openTicketsServer")
end, false)

RegisterCommand(Config.permissions["openreports"].command, function(source, args, rawCommand)
    TriggerServerEvent("strp_admin:openTicketsServer")
end, false)

RegisterCommand(Config.permissions["checkreportdetail"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] Please specify a ticket ID.")
        return
    end

    local ticketId = tonumber(args[1])
    if not ticketId then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] Ticket ID must be a number.")
        return
    end
    TriggerServerEvent("strp_admin:checkTicketDetail", ticketId)
end, false)

RegisterCommand(Config.permissions["ticketreply"].command, function(source, args, rawCommand)
    if #args == 0 then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] Please enter a reply.")
        return
    end

    local msg = table.concat(args, " ")
    TriggerServerEvent("strp_admin:replyAnyTicket", msg)
end, false)

--[[ --Troll commands
RegisterCommand(Config.permissions["lightning"].commands, function(source, args, rawCommand) -- lightning
    if #args == 0 then
        local targetID = GetPlayerServerId(PlayerId())
        TriggerServerEvent('strp_admin:lightningServer', targetID)
    else
        local targetID = args
        TriggerServerEvent('strp_admin:lightningServer', targetID)
    end
end,false) ]]

--Vechicle/horses
--[[ RegisterCommand(Config.permissions["fixveh"].commands, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:fixvehServer')
end,false)

RegisterCommand(Config.permissions["fixhorse"].commands, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:fixhorseServer')
end,false)

RegisterCommand(Config.permissions["delveh"].commands, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:delvehServer')
end,false)

RegisterCommand(Config.permissions["devlhorse"].commands, function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:delhorseServer')
end,false)



RegisterCommand('report', function(source, args, rawCommand)
    TriggerServerEvent('strp_admin:sendSrctoNUI')
end, false) ]]

RegisterCommand(Config.permissions["showdiscipline"].command, function(source, args, raw)
    if not args or not args[1] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter either player ID or Steam ID.")
        return
    end

    local target = args[1]

    TriggerServerEvent("strp_admin:displayDiscipline", target)
end, false)

RegisterCommand(Config.permissions["ban"].command, function(source, args, raw)
    if not args or not args[1] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter either player ID or Steam ID or Steam Name.")
        return
    elseif not args[2] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter a duration.")
        return
    elseif not args[3] then
    ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter a duration type.")
        return
    elseif not args[4] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter a reason.")
        return
    end

    local data = {}

    local playerId = args[1]
    local duration = args[2]
    local durationType = args[3]

    local reason = table.concat(args, " ", 4, #args)

    data = {
        playerId = playerId,
        duration = duration,
        durationType = durationType,
        reason = reason
    }

    TriggerServerEvent("strp_admin:banPlayer", data)
end, false)

RegisterCommand(Config.permissions["warn"].command, function(source, args, raw)
    if not args or not args[1] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter either player ID or Steam ID or Steam Name.")
        return
    elseif not args[2] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter a reason.")
        return
    end

    local playerId = args[1]
    local reason = table.concat(args, " ", 2, #args)

    local data = {
        playerId = playerId,
        reason = reason
    }

    TriggerServerEvent("strp_admin:warnPlayer", data)
end, false)

RegisterCommand(Config.permissions["unban"].command, function(Source, args, raw)
    if not args or not args[1] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter either player ID or Steam ID or Steam Name.")
        return
    elseif not args[2] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter a reason.")
        return
    end

    local playerId = args[1]
    local reason = table.concat(args, " ", 2, #args)

    local data = {
        playerId = playerId,
        reason = reason
    }

    TriggerServerEvent("strp_admin:unBan", data)
end, false)

RegisterCommand(Config.permissions["unwarn"].command, function(source, args, raw)
    if not args or not args[1] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter either player ID or Steam ID or Steam Name.")
        return
    elseif not args[2] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter a warning ID for this player.")
        return
    elseif not args[3] then
        ChatMessageClient({255, 0, 0}, "[SYSTEM] Please enter a reason.")
        return
    end

     local playerId = args[1]
     local warnId = args[2]
     local reason = table.concat(args, " ", 3, #args)

     local data = {
        playerId = playerId,
        warnId = tonumber(warnId),
        reason = reason
     }

     TriggerServerEvent("strp_admin:unWarn", data)
end, false)

RegisterCommand(Config.permissions["mytime"].command, function()
    TriggerServerEvent("strp_admin:checkMyTime")
end, false)