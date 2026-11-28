RegisterNetEvent("strp_admin:banPlayer", function(data)
    local src = source
    local admin = Admin.Require(src, "ban")

    if not admin then
        AdminOnlyMsg()
        return
    end

    FindPlayerByInput(data.playerId, function(playerData, err)
        if not playerData then
            ChatMessage({255, 0, 0}, err, src)
            return
        end

        BuildBan(playerData, admin, src, data, function(ok, adminMsg, clMsg, shouldKick, targetSource, broadCastMsg)
            if not ok then
                ChatMessage({255, 0, 0}, adminMsg or "[STRP-ADMIN] Failed to ban player.", src)
                return
            end

            ChatMessage({255, 255, 0}, adminMsg, src)

            if Config.broadCastBanInfo then
                ChatMessage({255,180,80}, broadCastMsg, -1)
            end
            
            if shouldKick and targetSource then
                ChatMessage({255, 255, 0}, clMsg, targetSource)
                Wait(100)
                DropPlayer(targetSource, clMsg)
            end
        end)
    end)
end)

RegisterNetEvent("strp_admin:warnPlayer", function(data)
    local src = source
    local admin = Admin.Require(src, "warn")

    if not admin then
        AdminOnlyMsg()
        return
    end

    FindPlayerByInput(data.playerId, function(playerData, err)
        if not playerData then
            ChatMessage({255, 0, 0}, err, src)
            return
        end

        BuildWarn(playerData, admin, src, data, function(ok, adminMsg, clMsg, shouldKick, targetSource)
            if not ok then
                ChatMessage({255, 0, 0}, adminMsg or "[STRP-ADMIN] Failed to warn player.", src)
                return
            end

            ChatMessage({255, 255, 0}, adminMsg, src)

            if playerData.online and playerData.source and clMsg then
                ChatMessage({255, 255, 0}, clMsg, playerData.source)
            end

            if shouldKick and targetSource then
                Wait(100)
                TriggerClientEvent("strp_admin:kickplayerServer", targetSource, clMsg)
            end
        end)
    end)
end)

RegisterNetEvent("strp_admin:unBan", function(data)
    local src = source
    local admin = Admin.Require(src, "unban")

    if not admin then
        AdminOnlyMsg()
        return
    end

    FindPlayerByInput(data.playerId, function(playerData, err)
        if not playerData then
            ChatMessage({255, 0, 0}, err, src)
            return
        end

        UnBan(playerData, admin, src, data, function(ok, adminMsg, clMsg)
            if not ok then
                ChatMessage({255, 0, 0}, adminMsg or "[STRP-ADMIN] Failed to unban player.", src)
                return
            end

            ChatMessage({255, 255, 0}, adminMsg, src)

            if playerData.online and playerData.source and clMsg then
                ChatMessage({255, 255, 0}, clMsg, playerData.source)
            end
        end)
    end)
end)

RegisterNetEvent("strp_admin:unWarn", function(data)
    local src = source
    local admin = Admin.Require(src, "unwarn")

    if not admin then
        AdminOnlyMsg()
        return
    end

    FindPlayerByInput(data.playerId, function(playerData, err)
        if not playerData then
            ChatMessage({255, 0, 0}, err, src)
            return
        end

        UnWarn(playerData, admin, src, data, function(ok, adminMsg, clMsg)
             if not ok then
                ChatMessage({255, 0, 0}, adminMsg or "[STRP-ADMIN] Failed to unban player.", src)
                return
            end

            ChatMessage({255, 255, 0}, adminMsg, src)

            if playerData.online and playerData.source and clMsg then
                ChatMessage({255, 255, 0}, clMsg, playerData.source)
            end
        end)
    end)
end)
--[[
    FindPlayerByInput(input, function(playerData, idTypeOrError)
    if not playerData then
        print(idTypeOrError)
        return
    end

    local idType = idTypeOrError

    print("Found player:")
    print("Type:", idType)
    print("Firstname:", playerData.firstname)
    print("Lastname:", playerData.lastname)
    print("Steam Name:", playerData.steamName)
    print("Steam ID:", playerData.steamId)
end)
]]