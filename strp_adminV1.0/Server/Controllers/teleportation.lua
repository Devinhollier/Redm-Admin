local cP = Config.permissions

RegisterNetEvent('strp_admin:tpWayPointSV', function(coords)
    local src = source
    local admin = Admin.Require(src, "tp")
    local canBypass = AllowTesterBypass(src)

    if not admin and not canBypass then
        AdminOnlyMsg()
        return
    end

    TriggerClientEvent('strp_admin:tpWayPointClient', src, coords)
    local coordString = ("x:%s, y:%s, z:%s"):format(coords.x, coords.y, coords.z)
    local fmt = (cP["tp"].discordformat):format(coordString)

   local data = {
        pSrc = "N/A",
        adminSrc = src,
        playerCharName = "N/A",
        playerSteamName = "N/A",
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["tp"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:gotoSV', function(target)
    local src = source
    local admin = Admin.Require(src, "goto")
    local canBypass = AllowTesterBypass(src)

    if not admin and not canBypass then
        AdminOnlyMsg()
        return
    end
    
    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    local targetCoords = GetEntityCoords(GetPlayerPed(targetId))

    TriggerClientEvent('strp_admin:gotoClient', src, targetCoords)

    ChatMessage({255, 255, 255}, string.format('You have teleported to %s[%s]', targetData.charName, targetId), src)

    local coordString = ("x:%s, y:%s, z:%s"):format(targetCoords.x, targetCoords.y, targetCoords.z)
    local fmt = (cP["goto"].discordformat):format(coordString)

   local data = {
        pSrc = targetData.id,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["goto"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:bringSV', function(target)
    local src = source
    local admin = Admin.Require(src, "bring")
    
    if not admin then
        AdminOnlyMsg()
        return
    end

      
    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    local targetCoords = GetEntityCoords(GetPlayerPed(src))

    TriggerClientEvent('strp_admin:bringClient', targetId, targetCoords)

    ChatMessage({255, 255, 255}, string.format('You have teleported %s[%s] to you.', targetData.charName, targetId), src)
    ChatMessage({255, 255, 255}, string.format('You have been teleported by (Admin) %s[%s]', adminCharName, src), targetId)

    local coordString = ("x:%s, y:%s, z:%s"):format(targetCoords.x, targetCoords.y, targetCoords.z)
    local fmt = (cP["bring"].discordformat):format(coordString)

   local data = {
        pSrc = targetData.id,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["bring"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:tpBack', function(target)
    local src = source
    local admin = Admin.Require(src, "tpback")
    local isLastLocation = Players[target].lastLocation

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    if not isLastLocation then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Player has not been Teleported.", src)
        return
    end

    TriggerClientEvent('strp_admin:tpBackClient', target, src)

    ChatMessage({255, 255, 255}, string.format('You have teleported %s[%s] back.', targetData.charName, targetId), src)
    ChatMessage({255, 255, 255}, string.format('You have been teleported back by (Admin) %s[%s]', adminCharName, src), targetId)
    --LogtoDiscord(string.format(Config.permissions["tpback"].discordformat, admin.steamName, adminCharName, targetData.charName), "log", src, Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:sendtoSV', function(coords, location, target)
    local src = source
    local admin = Admin.Require(src, "sendto")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)
    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    if not coords or not location then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Invalid coordinates.", src)
        return
    end

    TriggerClientEvent('strp_admin:sendtoClient', targetId, coords)

    ChatMessage(
        {255, 255, 255},
        string.format('You have sent %s[%s] to %s.', targetData.charName or "Unknown", targetId, location),
        src
    )

    ChatMessage(
        {255, 255, 255},
        string.format('You have been sent to %s by (Admin) %s[%s]', location, adminCharName, src),
        targetId
    )

    local fmt = (cP["sendto"].discordformat):format(location)

   local data = {
        pSrc = targetData.id,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["sendto"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:locations', function()
    local src = source
    local admin = Admin.Require(src, "locations")

    if not admin then
        AdminOnlyMsg()
        return
    end

    for name, coords in pairs(Config.Locations) do
        ChatMessage({255, 255, 255}, string.format('Location: %s - Coords: X: %.2f, Y: %.2f, Z: %.2f', name, coords.x, coords.y, coords.z), src)
    end
end)

RegisterNetEvent('strp_admin:noclipServerRequest', function()
    local src = source
    local admin = Admin.Require(src, "noclip")
    local canBypass = AllowTesterBypass(src)

    if not admin and not canBypass then
        AdminOnlyMsg()
        return
    end

    local isNoclipEnabled = admin:Noclip()
    local coords = GetEntityCoords(GetPlayerPed(src))
    local parseCoordsToString = string.format("X: %.2f, Y: %.2f, Z: %.2f", coords.x, coords.y, coords.z)
    TriggerClientEvent('strp_admin:noclipClient', src, isNoclipEnabled)

    local noclipMsg = isNoclipEnabled and "Activated" or "Deactivated"
   local fmt = (cP["noclip"].discordformat):format(noclipMsg, parseCoordsToString)

   local data = {
        pSrc = "N/A",
        adminSrc = src,
        playerCharName ="N/A",
        playerSteamName = "N/A",
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["noclip"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:spectateServer', function(target)
    local src = source
    local admin = Admin.Require(src, "spectate")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)
    if not targetId or not targetData then return end

    local ped = GetPlayerPed(target)
    if not DoesEntityExist(target) then
        ChatMessage({255, 0, 0}, "[SYSTEM] Target player does not exist.", src)
        return
    end

    local targetCoords = GetEntityCoords(ped)
    TriggerClientEvent('strp_admin:spectateClient', src, targetId, targetCoords)

    local isSpectating = admin:Spectate()
    local specMsg = isSpectating and "Activated" or "Deactivated"
    local fmt = (cP["spectate"].discordformat):format(specMsg)

   local data = {
        pSrc = targetData.id,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["spectate"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent("strp_admin:tpTo", function(player1Id, target, coords)
    local src = source
    local admin = Admin.Require(src, "tpto")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local playerToTp, playerData = Player.ResolveTarget(src, player1Id)
    local targetId, targetData = Player.ResolveTarget(src, target)
    if (not playerToTp or not playerData) then return end
    local chatMsgA = nil
    local chatMsgP = nil

    if not coords and (targetId and targetData) then
        local targetPed = GetPlayerPed(targetId)
        if not DoesEntityExist(targetPed) then
            ChatMessage({255, 0, 0}, "[SYSTEM] Target player does not exist.", src)
            return
        end
        local targetCoords = GetEntityCoords(targetPed)
        local c = {
            x = targetCoords.x,
            y = targetCoords.y,
            z = targetCoords.z
        }
        TriggerClientEvent('strp_admin:sendtoClient', playerToTp, c)
        chatMsgA = ("[STRP-ADMIN] You sent %s to %s at coords {%s}"):format(playerData.charName, targetData.charName, c)
        chatMsgP = ("[STRP-ADMIN] (Admin) %s sent you to %s"):format(admin.steamName, targetData.charName)
    end

    if coords and (not targetId and not targetData) then
        TriggerClientEvent('strp_admin:sendtoClient', playerToTp, coords)
        chatMsgA = ("[STRP-ADMIN] You sent %s to coords {%s}"):format(playerData.charName, coords)
        chatMsgP = ("[STRP-ADMIN] (Admin) %s sent you to coords {%s}"):format(admin.steamName, coords)
    end

    ChatMessage({255, 255, 0}, chatMsgA, src)
    ChatMessage({255, 255, 0}, chatMsgP, player1Id)
end)