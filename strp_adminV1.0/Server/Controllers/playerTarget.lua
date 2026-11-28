local cP = Config.permissions

RegisterNetEvent("strp_admin:openPlayerInventory", function(target)
    local src = source
    local admin = Admin.Require(src, "openplayerinv")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local data = {
        source = src,
        target = targetId,
        title = "Search Inventory",
    }

    exports.vorp_inventory:openPlayerInventory(data)
    -- LOG?
end)

RegisterNetEvent('strp_admin:killplayerServer', function(target)
    local src = source
    local admin = Admin.Require(src, "kill")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    TriggerClientEvent('strp_admin:killplayerClient', targetId)
    ChatMessage({255, 255, 255}, string.format('You have killed %s[%s].', targetData.charName, targetId), src)
    ChatMessage({255, 255, 255}, string.format('You have been killed by (Admin) %s[%s]', adminCharName, src), targetId)

   local fmt = cP["kill"].discordformat

   local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["kill"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:kickplayerServer', function(target, reason)
    local src = source
    local admin = Admin.Require(src, "kick")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    DropPlayer(target, string.format("You have been kicked by (Admin) %s[%s]. Reason: %s", adminCharName, src, reason))

    ChatMessage({255, 255, 255}, string.format('You have kicked %s[%s]. Reason: %s', targetData.charName, targetId, reason), src)
    
    local fmt = (cP["kick"].discordformat):format(reason)

   local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["kick"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:instanceChangeSV', function(target, bucket)
    local src = source
    local admin = Admin.Require(src, "instance")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    targetData:setInstance(bucket)

    SetPlayerRoutingBucket(target, bucket)

    ChatMessage({255, 255, 255}, string.format('You have changed %s[%s] to instance %s.', targetData.charName, targetId, bucket), src)
    ChatMessage({255, 255, 255}, string.format('You have been moved to instance %s by (Admin) %s[%s]', bucket, adminCharName, src), targetId)

    local fmt = (cP["instance"].discordformat):format(tostring(bucket))

   local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["instance"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:setJobSV', function(target, job, grade)
    local src = source
    local admin = Admin.Require(src, "asetjob")
    local canBypass = AllowTesterBypass(src)

    if not admin and not canBypass then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)
    if not targetId or not targetData then return end

    local user = Core.getUser(targetId)
    if not user then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Could not resolve target user.", src)
        return
    end

    local character = user.getUsedCharacter
    if type(character) == "function" then
        character = character()
    end

    if not character then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Could not resolve target character.", src)
        return
    end

    local oldJob   = targetData.job
    local oldGrade = targetData.jobGrade

    -- Apply without firing framework events
    character.setJob(job, true)
    character.setJobGrade(grade, true)

    -- Update cache immediately
    targetData.job = job
    targetData.jobGrade = grade

    -- Fire your notification events once
    TriggerEvent("vorp:playerJobChange", targetId, job, oldJob, src)
    TriggerEvent("vorp:playerJobGradeChange", targetId, grade, oldGrade, src)

    local fmt = (cP["asetjob"].discordformat):format(job .. ' ' .. grade)

   local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["asetjob"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:giveitem', function(target, itemInput, amount)
    local src = source
    local admin = Admin.Require(src, "agiveitem")
    local canBypass = AllowTesterBypass(src)

    if not admin and not canBypass then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)
    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    -- sanitize inputs
    itemInput = tostring(itemInput or ""):gsub("^%s+", ""):gsub("%s+$", "")
    amount = math.floor(tonumber(amount) or 0)

    if itemInput == "" or amount <= 0 then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Invalid item or amount.", src)
        return
    end

    if Config.framework ~= "vorp" then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Unsupported framework.", src)
        return
    end

    -- =====================================================
    -- Resolve admin input -> canonical item row
    -- =====================================================
    local resolved = ResolveItem(itemInput, 8)
    if not resolved.ok then
        ChatMessage({255, 0, 0}, ("[SYSTEM] ^0Unknown/ambiguous item: ^3%s^0."):format(itemInput), src)

        -- show suggestions if we have them
        if resolved.suggestions and #resolved.suggestions > 0 then
            ChatMessage({255,255,255}, "[SYSTEM] Suggestions:", src)
            for _, r in ipairs(resolved.suggestions) do
                ChatMessage({255,255,255}, ("- %s (^3%s^0)"):format(r.label, r.item), src)
            end
        end
        return
    end

    local row = resolved.row
    local itemName = row.item   -- THIS is what vorp_inventory expects
    local label = row.label or itemName

    -- =====================================================
    -- Inventory ops (FIXED: use targetId, not `target`)
    -- =====================================================
    local canCarry = exports.vorp_inventory:canCarryItem(targetId, itemName, amount)
    if not canCarry then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Target cannot carry that.", src)
        return
    end

    local success = exports.vorp_inventory:addItem(targetId, itemName, amount)
    if not success then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Item could not be added.", src)
        return
    end

    -- Optional: only do this if you *really* need the label from inventory
    -- Wait(200)
    -- local itemData = exports.vorp_inventory:getItem(targetId, itemName)
    -- label = (itemData and itemData.label) or label

    -- messages
    ChatMessage({255,255,255},
        ("You have given %s[%s] %s x%s."):format(targetData.charName, targetId, label, amount),
        src
    )

    ChatMessage({255,255,255},
        ("You have received %s x%s from (Admin) %s[%s]."):format(label, amount, adminCharName, src),
        targetId
    )

    local fmt = (cP["agiveitem"].discordformat):format(tostring(amount) ,label)

   local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["agiveitem"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:giveweapon', function(target, weaponInput)
    local src = source
    local admin = Admin.Require(src, "agiveweapon")
    local canBypass = AllowTesterBypass(src)

    if not admin and not canBypass then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)
    DebugPrint("Admin", src, "is giving weapon to target:", target, "->", targetId)
    if not targetId or not targetData then return end

    if Config.framework ~= "vorp" then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Weapon giving is not implemented for this framework.", src)
        return
    end

    weaponInput = trim(weaponInput)
    if weaponInput == "" then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Please enter a weapon.", src)
        return
    end

    local res = ResolveWeapon(weaponInput, 8)
    if not res.ok then
        ChatMessage({255, 0, 0}, ("[SYSTEM] ^0Weapon not found/ambiguous: ^3%s^0."):format(weaponInput), src)
        if res.suggestions and #res.suggestions > 0 then
            ChatMessage({255,255,255}, "[SYSTEM] Suggestions:", src)
            for _, r in ipairs(res.suggestions) do
                ChatMessage({255,255,255}, ("- %s (^3%s^0)"):format(r.label, r.item), src)
            end
        end
        return
    end

    local weaponItem = res.row.item   -- "WEAPON_LASSO"
    local label      = res.row.label or weaponItem
    local adminCharName = GetAdminCharName(src)

    local canCarry = exports.vorp_inventory:canCarryWeapons(targetId, 1, nil, weaponItem)
    if not canCarry then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Target cannot carry this weapon.", src)
        return
    end

    exports.vorp_inventory:createWeapon(targetId, weaponItem, {}, {}, {})

    ChatMessage({255, 255, 255},
        ("You have given %s[%s] %s."):format(targetData.charName, targetId, label),
        src
    )

    ChatMessage({255, 255, 255},
        ("You have received %s from (Admin) %s[%s]"):format(label, adminCharName, src),
        targetId
    )

    local fmt = (cP["agiveweapon"].discordformat):format(label)

   local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["agiveweapon"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:givemoney', function(target, amount)
    local src = source
    local admin = Admin.Require(src, "agivemoney")

    local canBypass = AllowTesterBypass(src)

    if not admin and not canBypass then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)
    amount = tonumber(amount)

    local ok = targetData:addMoney(amount)

    if not ok then
        ChatMessage({255, 0, 0}, "[SYSTEM] Failed to add money to target.", src)
        return
    end

    ChatMessage({255,255,255},
        string.format("You have given %s[%s] $%s.", targetData.charName, target, tostring(amount)),
        src
    )

    ChatMessage({255,255,255},
        string.format("You have received $%s from (Admin) %s[%s].", amount, adminCharName, src),
        targetId
    )

    local fmt = (cP["agivemoney"].discordformat):format(tostring(amount))

   local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["agivemoney"]
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:freezeServer', function(target)
    local src = source
    local admin = Admin.Require(src, "freeze")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    local isFrozen = targetData:freeze()


    TriggerClientEvent('strp_admin:freezeClient', targetId, isFrozen)

    ChatMessage({255, 255, 255}, string.format('You have %s %s[%s].', isFrozen and "frozen" or "unfrozen", targetData.charName, targetId), src)
    ChatMessage({255, 255, 255}, string.format('You have been %s by (Admin) %s[%s]', isFrozen and "frozen" or "unfrozen", adminCharName, src), targetId)

    local frozenMsg = isFrozen and "Frozen" or "Unfrozen"
    local fmt = (cP["freeze"].discordformat):format(frozenMsg)

   local data = {
        pSrc = targetId,
        adminSrc = src,
        playerCharName = targetData.charName,
        playerSteamName = targetData.steamName,
        adminSteamName = admin.steamName,
        adminCharName = admin.charName,
        message = fmt,
        commandUsed = cP["freeze"].command
    }

    LogToDiscord(data, "command", Config.commandwebhook)
end)

RegisterNetEvent('strp_admin:MuteSever', function(target, duration, reason)
    local src = source
    local admin = Admin.Require(src, "mute")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    local adminCharName = GetAdminCharName(src)

    duration = duration and os.time() + (duration * 60) or nil

    local isMuted = targetData:Mute(reason, duration)
    
    TriggerClientEvent('strp_admin:muteClient', targetId, isMuted)

    ChatMessage({255, 255, 255}, string.format('You have %s %s[%s].', isMuted and "muted" or "unmuted", targetData.charName,   targetId), src)
    ChatMessage({255, 255, 255}, string.format('You have been %s by (Admin) %s[%s]', isMuted and "muted" or "unmuted", adminCharName, src), targetId)

    --LogtoDiscord(string.format(Config.permissions["mute"].discordformat, admin.steamName, adminCharName, isMuted and "muted" or "unmuted", targetData.charName, duration and duration or "permanent", reason), "log", admin, Config.commandwebhook)
    
    if isMuted then
        TriggerEvent('strp_rpchat:applyMute', targetId)
    else
        TriggerEvent('strp_rpchat:unmuteplayer', targetId)
    end
end)

RegisterNetEvent('strp_admin:ajailServer', function(target, jailTime, reason)
    local src = source
   local admin = Admin.Require(src, "mute")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local targetId, targetData = Player.ResolveTarget(src, target)

    if not targetId or not targetData then return end

    TriggerClientEvent('strp_admin:ajailClient', targetId, reason, jailTime, target)
end)