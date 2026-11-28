RegisterNetEvent('strp_admin:healPlayerSV', function(target)
    local src = source
    local admin = Admin.Require(src, "heal")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    if Config.framework == 'vorp' then
        --TriggerClientEvent('vorp:heal', targetId)
        Core.Player.Heal(targetId)
    else
        -- Assuming a different framework, you might need to implement healing logic here
    end

    local adminCharName = GetAdminCharName(src)
    local adminData = Players[src]

    ChatMessage({255,255,255}, string.format("You have healed %s[%d]", targetData.charName or "Unknown", targetId), src)
    ChatMessage({255,255,255}, string.format("You have been healed by (Admin) %s[%d]", adminCharName, src), targetId)

    local fmt = Config.permissions["heal"].discordformat

    local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = adminData.steamName,
        adminCharName = adminData.charName,
        message = fmt,
        commandUsed = "Heal"
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:revivePlayerSV', function(target)
    local src = source
    local admin = Admin.Require(src, "revive")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    if Config.framework == 'vorp' then
        --TriggerClientEvent('vorp:OnPlayerRevive', targetId)
        Core.Player.Revive(targetId)
        --Core.Player.Revive(targetId)
    else
        -- Assuming a different framework, you might need to implement reviving logic here
    end

    local adminCharName = GetAdminCharName(src)
    local adminData = Players[src]
    
    ChatMessage({255, 255, 255}, string.format('You have revived %s[%s]', targetData.charName, target), src)
    ChatMessage({255, 255, 255}, string.format('You have been revived by (Admin) %s[%s]', adminCharName, src), target)

    local fmt = Config.permissions["revive"].discordformat

    local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = adminData.steamName,
        adminCharName = adminData.charName,
        message = fmt,
        commandUsed = "Revive"
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:healMeSV', function()
    local src = source
    local admin = Admin.Require(src, "healme")
    local canBypass = AllowTesterBypass(src)

    if not admin and not canBypass then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, src)

    if not targetId or not targetData then return end

    if Config.framework == 'vorp' then
        DebugPrint("Healing player using Vorp event")
        --TriggerClientEvent('vorp:heal', targetId)
        Core.Player.Heal(src)
    else
        -- Assuming a different framework, you might need to implement healing logic here
    end

    ChatMessage({255, 255, 255}, 'You have healed yourself.', targetId)
    local adminData = Players[src]
    DebugPrint(adminData.steamName)
    
    local fmt = Config.permissions["healme"].discordformat

    local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = adminData.steamName,
        adminCharName = adminData.charName,
        message = fmt,
        commandUsed = "healme"
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:reviveMeSV', function()
    local src = source
    local admin = Admin.Require(src, "reviveme")
    local canBypass = AllowTesterBypass(src)

    if not admin and not canBypass then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, src)

    if not targetId or not targetData then return end

    if Config.framework == 'vorp' then
        DebugPrint("Reviving player using Vorp event")
        --TriggerClientEvent('vorp:resurrectPlayer', src)
        Core.Player.Revive(targetId)
    else
        -- Assuming a different framework, you might need to implement reviving logic here
    end

    ChatMessage({255, 255, 255}, 'You have revived yourself.', src)
    local adminData = Players[src]
    
    local fmt = Config.permissions["reviveme"].discordformat

    local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = adminData.steamName,
        adminCharName = adminData.charName,
        message = fmt,
        commandUsed = "reviveme"
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)