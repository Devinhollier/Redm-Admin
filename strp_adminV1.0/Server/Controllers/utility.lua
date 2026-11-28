local cP = Config.permissions

RegisterNetEvent('strp_admin:locations', function()
    local src = source
    local admin = Admin.Require(src, "locations")

    if not admin then
        AdminOnlyMsg()
        return
    end

    ChatMessage({255, 255, 0}, "========== [ LOCATIONS ] ==========", src)

    for _, v in ipairs(Config.Locations) do
        local x = math.floor(v.coords.x + 0.5)
        local y = math.floor(v.coords.y + 0.5)
        local z = math.floor(v.coords.z + 0.5)

        local line = ("%-12s | X: %-6d Y: %-6d Z: %-4d"):format(
            v.label,
            x,
            y,
            z
        )

        ChatMessage({255, 255, 0}, line, src)
    end

    ChatMessage({255, 255, 0}, "===================================", src)
end)

RegisterNetEvent('strp_admin:openAmenuServer', function()
    local src = source
    local admin = Admin.Require(src, "amenu")
    
    if not admin then
        AdminOnlyMsg()
        return
    end

    local players = PrepPlayersForNui()
    local items, weapons = PrepItemsForNUI()
    local perms = BuildPermsForNUI(src)
    local tickets = BundleTicketsForNUI()
    local staff = BuildOnlineStaffForNUI()
    local counts = GetTicketCounts()

    DebugPrint("Trigger amenu event from server")
    TriggerClientEvent("strp_admin:openAmenuCL", src, players, items, weapons, perms, tickets, staff, counts, nil)
end)

RegisterNetEvent('strp_admin:checkjob', function(job)
    local src = source
    local admin = Admin.Require(src, "checkjob")

    if not admin then
        AdminOnlyMsg()
        return
    end

    CheckJob(src, job)
end)

RegisterNetEvent("strp_admin:checkStats", function(target)
    local src = source

    local srcNum = tonumber(src)
    local targetNum = tonumber(target)

    if srcNum ~= targetNum then
        local admin = Admin.Require(src, "checkstats")
        if not admin then
            AdminOnlyMsg()
            return
        end
    end

    ResolveStatsByNameOrSource(target, src, function(resolved, err)
        if err then
            ChatMessage({255, 0, 0}, err, src)
            return
        end

        if not resolved then
            return
        end

        if resolved.online and resolved.playerObj then
            resolved.playerObj:checkStats(src)
            return
        end

        PrintOfflineStats(resolved, src)
    end)
end)

RegisterNetEvent('strp_admin:playerLookUpSV', function(firstName, lastName)
    local src = source
    local admin = Admin.Require(src, "playerlookup")

    if not admin then
        AdminOnlyMsg()
        return
    end

    PlayerLookUp(firstName, lastName, src)
end)

RegisterNetEvent('strp_admin:hideAdmin', function()
    local src = source
    local admin = Admin.Require(src, "hideadmin")

    if not admin then
        AdminOnlyMsg()
        return
    end

    DebugPrint("Hide admin")
    admin:TogAdmin(src)
end)

RegisterNetEvent('strp_admin:hideachat', function()
    local src = source
    local admin = Admin.Require(src, "hideachat")

    if not admin then
        AdminOnlyMsg()
        return
    end

    DebugPrint("Hide admin")
    admin:HideChat(src)
end)

RegisterNetEvent("strp_admin:atagServer", function()
    local src = source
    local admin = Admin.Require(src, "atag")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local isOnMsg, adminSteam, isOn = admin:TogDuty()

    local color = isOn and { 84, 225, 82 } or { 234, 63, 63 }
    local msg = isOn and "[STRP-ADMIN] You are now on admin duty." or "[STRP-ADMIN] You are now off admin duty."
    ChatMessage(color, msg, src)

    local newName = "(Admin) " .. adminSteam
    TriggerEvent("nameplates:setadminplayer", src, newName, isOn)
end)


RegisterNetEvent('strp_admin:adminAlert', function(message)
    local src = source
    local admin = Admin.Require(src, "adminalert")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local adminName = (Players[src] and Players[src].discordName)
        or admin.steamName
        or "Unknown"

    local formatted = ("Admin Announcement\nfrom %s %s:\n^0%s"):format(
        admin.rank or "Admin",
        adminName,
        message
    )

    for k, v in pairs(Players) do
        ChatMessage({255, 60, 60}, formatted, k)
    end


    local fmt = (cP["adminalert"].discordformat):format(message)

   local data = {
        pSrc = "N/A",
        adminSrc = src,
        playerCharName = "N/A",
        playerSteamName = "N/A",
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["adminalert"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:adminstash', function()
    DebugPrint("Triggered ASTASH event")
    local src = source
    local admin = Admin.Require(src, "adminstash")

    if not admin then
        AdminOnlyMsg()
        return
    end

    admin:OpenStash()
end)

AddEventHandler("vorp_inventory:Server:OnItemTakenFromCustomInventory", function(item, invId, source)
    DebugPrint("Took from inv")

    if invId ~= "astash" then
        return
    end

    DebugPrint("Validated to astash")

    local src = source
    local admin = Admins[src]

    if not admin then
        DebugPrint(("[STRP-ADMIN] Ignoring admin stash event from non-admin source %s"):format(src))
        return
    end

    local isAmount = (item.amount > 1)
    local sAmount = isAmount and tostring(item.amount) or ""
    local fmt = (cP["adminstash"].discordformat):format("Took", sAmount, item.name)

    local data = {
        pSrc = "N/A",
        adminSrc = src,
        playerCharName = "N/A",
        playerSteamName = "N/A",
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["adminstash"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

AddEventHandler("vorp_inventory:Server:OnItemMovedToCustomInventory", function(item, invId, source)
    if invId ~= "astash" then
        return
    end

    local src = source
    local admin = Admins[src]

    if not admin then
        DebugPrint(("[STRP-ADMIN] Ignoring admin stash event from non-admin source %s"):format(src))
        return
    end

    local isAmount = (item.amount > 1)
    local sAmount = isAmount and tostring(item.amount) or ""
    local fmt = (cP["adminstash"].discordformat):format("Put in", sAmount, item.name)

    local data = {
        pSrc = "N/A",
        adminSrc = src,
        playerCharName = "N/A",
        playerSteamName = "N/A",
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["adminstash"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)


RegisterNetEvent("strp_admin:characterKill", function(target) 
    local src = source
    local admin = Admin.Require(src, "characterkill")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local adminData = Admins[src]
    local targetId, targetData = Player.ResolveTarget(src, target)
    if not targetId or not targetData then return end

    DeleteCharacter(targetId, src, true, targetData, adminData)
end)


RegisterNetEvent("strp_admin:deleteCharacter", function(target) 
    local src = source
    local admin = Admin.Require(src, "deletecharacter")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local adminData = Admins[src]
    local targetId, targetData = Player.ResolveTarget(src, target)
    if not targetId or not targetData then return end

    DeleteCharacter(targetId, src, false, targetData, adminData)
end)

RegisterNetEvent("strp_admin:characterRestore", function(firstName, lastName) 
    local src = source
    local admin = Admin.Require(src, "restorecharacter")

    if not admin then
        AdminOnlyMsg()
        return
    end

    RestoreCharacter(firstName, lastName, src)
end)

RegisterNetEvent("strp_admin:displayAdmins", function()
    local playerId = source
    DisplayAdmin(playerId)
end)

RegisterNetEvent('strp_admin:announcement', function(message)
    DebugPrint("[STRP-ADMIN] Announcement event with msg: " .. message)
    local src = source
    local admin = Admin.Require(src, "announce")

    if not admin then
        AdminOnlyMsg()
        return
    end

    if Config.framework == 'vorp' then
        Core.NotifySimpleTop(-1, "Announcement", message, 20000)
    else
        -- Assuming a different framework, you might need to implement announcement logic here
    end

    --LogtoDiscord(string.format(Config.permissions["announce"].discordformat, GetPlayerName(admin), message), "log", admin, Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:godmode', function()
    local src = source
    local admin = Admin.Require(src, "god")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local isGod = admin:Godmode()
    ChatMessage({255, 255, 255}, string.format("Godmode %s.", isGod and "enabled" or "disabled"), src)
    
    TriggerClientEvent('strp_admin:enablegod', src, isGod)

    --LogtoDiscord(string.format(Config.permissions["god"].discordformat, admin.steamName, admin.characterName, isGod and "enabled" or "disabled"), "log", admin, Config.commandwebhook)
end)

RegisterNetEvent("strp_admin:server:toggleBlips", function()
    local src = source
    local admin = Admin.Require(src, "god")

    if not admin then
        AdminOnlyMsg()
        return
    end

    admin.isBlipsActive = not admin.isBlipsActive

    if admin.isBlipsActive then
        local sendBlips = {}

        for _, blipObj in pairs(Blips) do
            local coords = select(1, blipObj:updateCoords())

            table.insert(sendBlips, {
                id = blipObj.id,
                coords = coords or blipObj.coords,
                blipName = blipObj.blipName
            })
        end

        TriggerClientEvent("strp_admin:client:setBlipsState", src, {
            isBlipsActive = true,
            blips = sendBlips
        })
    else
        TriggerClientEvent("strp_admin:client:setBlipsState", src, {
            isBlipsActive = false,
            blips = {}
        })
    end
end)

RegisterNetEvent("strp_admin:server:requestBlipUpdates", function()
    local src = source
    local admin = Admin.Require(src, "god")

    if not admin or not admin.isBlipsActive then
        return
    end

    local updates = {}

    for _, blipObj in pairs(Blips) do
        local coords, blipId = blipObj:updateCoords()

        if coords and blipId then
            table.insert(updates, {
                id = blipId,
                coords = coords
            })
        end
    end

    TriggerClientEvent("strp_admin:client:updateBlips", src, updates)
end)

RegisterNetEvent("strp_admin:hideAdminName", function()
    local src = source
    local admin = Admin.Require(src, "ahidename")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local success, msg = admin:HideName()
    ChatMessage({255, 255, 0},"[STRP-ADMIN]" .. ' '.. msg, src)
end)

PlayerPlaytime = {}

PLAYTIME_INTERVAL_SECONDS = 5 * 60
MAX_HEARTBEAT_DRIFT = 60 -- small tolerance

function EnsurePlaytime(src)
    PlayerPlaytime[src] = PlayerPlaytime[src] or {
        totalSeconds = 0,
        lastHeartbeat = os.time()
    }

    return PlayerPlaytime[src]
end

RegisterNetEvent("strp_admin:playtimeHeartbeat", function()
    local src = source
    local data = EnsurePlaytime(src)

    local now = os.time()
    local diff = now - (data.lastHeartbeat or now)

    if diff < 0 then
        diff = 0
    end

    -- Clamp so client can't disappear for 3 hours and then get all of it in one ping
    local maxAllowed = PLAYTIME_INTERVAL_SECONDS + MAX_HEARTBEAT_DRIFT
    if diff > maxAllowed then
        diff = PLAYTIME_INTERVAL_SECONDS
    end

    data.totalSeconds = (data.totalSeconds or 0) + diff
    data.lastHeartbeat = now

    print(("[PLAYTIME] %s gained %s sec, total now %s sec")
        :format(src, diff, data.totalSeconds))
    
    Players[src]:AccumTime(diff)
end)

RegisterNetEvent("strp_admin:checkMyTime", function()
    local src = source
    local player = Players[src]

    if not player then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] Failed to locate player object.", src)
        return
    end

    local hours = player:GetPlaytimeHoursDecimal()
    ChatMessage({255, 255, 0}, ("[STRP-ADMIN] You have played for %.2f hours."):format(hours), src)
end)

AddEventHandler("playerDropped", function()
    local src = source

    for id, blipObj in pairs(Blips) do
        if blipObj.playerSrc == src then
            Blips[id] = nil
            break
        end
    end
end)