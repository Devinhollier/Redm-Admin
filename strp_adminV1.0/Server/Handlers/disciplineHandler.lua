--========================================
-- Helper Functions
--========================================

-- Allow different inputs for ease of use
function DurationToMs(value, unit)
    value = tonumber(value)
    unit = tostring(unit or ""):lower()

    if not value or value <= 0 or unit == "" then
        return nil, "[STRP-ADMIN] Invalid duration value or unit."
    end

    local units = {
        minute = 60 * 1000,
        minutes = 60 * 1000,
        hour = 60 * 60 * 1000,
        hours = 60 * 60 * 1000,
        day = 24 * 60 * 60 * 1000,
        days = 24 * 60 * 60 * 1000,
        week = 7 * 24 * 60 * 60 * 1000,
        weeks = 7 * 24 * 60 * 60 * 1000,
        month = 30 * 24 * 60 * 60 * 1000,
        months = 30 * 24 * 60 * 60 * 1000
    }

    local mult = units[unit]
    if not mult then
        return nil, ("[STRP-ADMIN] Invalid duration unit: %s"):format(unit)
    end

    return value * mult
end

function FormatRemainingTime(seconds)
    seconds = tonumber(seconds)
    if not seconds or seconds <= 0 then
        return "Expired"
    end

    local days = math.floor(seconds / 86400)
    seconds = seconds % 86400

    local hours = math.floor(seconds / 3600)
    seconds = seconds % 3600

    local minutes = math.floor(seconds / 60)
    seconds = seconds % 60

    local parts = {}

    if days > 0 then
        table.insert(parts, ("%d day%s"):format(days, days ~= 1 and "s" or ""))
    end

    if hours > 0 then
        table.insert(parts, ("%d hour%s"):format(hours, hours ~= 1 and "s" or ""))
    end

    if minutes > 0 then
        table.insert(parts, ("%d minute%s"):format(minutes, minutes ~= 1 and "s" or ""))
    end

    if seconds > 0 and #parts == 0 then
        table.insert(parts, ("%d second%s"):format(seconds, seconds ~= 1 and "s" or ""))
    end

    return table.concat(parts, ", ")
end

function EnsurePlayerHasRecord(steamId, license, steamName, ip, discordId)
    exports.oxmysql:execute([[
        INSERT INTO strp_admin (
            steam_id,
            steam_name,
            license,
            ip,
            discord_id
        )
        VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
            steam_name = VALUES(steam_name),
            license = VALUES(license),
            ip = VALUES(ip),
            discord_id = VALUES(discord_id)
    ]], {
        steamId,
        steamName,
        license,
        ip,
        discordId
    }, function(result)
        print("[ADMIN] ensured strp_admin row for", steamName)
    end)
end

function CheckBan(src, cb)
    local steamId = GetPlayerIdentifierByType(src, "steam") or ""

    if steamId == "" then
        cb(true, "[STRP-ADMIN] No steam identifier found.", nil)
        return
    end

    exports.oxmysql:execute([[
        SELECT ban, ban_history
        FROM strp_admin
        WHERE steam_id = ?
        LIMIT 1
    ]], { steamId }, function(result)
        local row = result and result[1]

        if not row then
            cb(true, "[STRP-ADMIN] No ban record found.", nil)
            return
        end

        local currentBan = DecodeJson(row.ban) or {}
        local banHistory = DecodeJson(row.ban_history) or {}

        if type(currentBan) ~= "table" then
            currentBan = {}
        end

        if type(banHistory) ~= "table" then
            banHistory = {}
        end

        if next(currentBan) == nil then
            cb(true, "[STRP-ADMIN] You have no active bans.", nil)
            return
        end

        local now = os.time()
        local endTime = currentBan.dates and tonumber(currentBan.dates.endTime)

        if not endTime then
            cb(false, "[STRP-ADMIN] Ban record is invalid. Contact staff.", currentBan)
            return
        end

        -- Ban expired, shift to history and clear active ban
        if now >= endTime then
            currentBan.removeReason = "Ban expired"
            currentBan.shiftDate = os.date("%d/%m/%y %H:%M")
            currentBan.shiftedBy = "SYSTEM"

            table.insert(banHistory, currentBan)

            exports.oxmysql:execute([[
                UPDATE strp_admin
                SET ban = ?, ban_history = ?
                WHERE steam_id = ?
            ]], {
                EncodeJson({}),
                EncodeJson(banHistory),
                steamId
            }, function(updateResult)
                if not updateResult then
                    cb(false, "[STRP-ADMIN] Expired ban detected, but failed to clear it.", currentBan)
                    return
                end

                -- sync in-memory cache if player object already exists
                if Players[src] then
                    Players[src].ban = {}
                    Players[src].historyBans = banHistory
                end

                 local discordId = ""
                if Players[src] and Players[src].discordId then
                    discordId = Players[src].discordId
                end

                NotifyBotBanExpired(steamId, GetPlayerName(src) or "Unknown", discordId, currentBan)

                cb(true, "[STRP-ADMIN] Ban expired and was cleared.", currentBan)
            end)

            return
        end
        
        local remaining = FormatRemainingTime(endTime - now)
        cb(false, ("[STRP-ADMIN] You are still banned for %s"):format(remaining), currentBan)
    end)
end

function UpdateExpiredWarnings(steamId, warnings, historyWarnings)
    exports.oxmysql:execute([[
        UPDATE strp_admin
        SET warns = ?, warn_history = ?
        WHERE steam_id = ?
    ]], {
        EncodeJson(warnings or {}),
        EncodeJson(historyWarnings or {}),
        steamId
    }, function(result)
    end)
end
--==========================
-- Build Ban
--==========================

function BuildBan(playerData, adminData, adminSrc, banData, cb)
    playerData = playerData or {}
    adminData = adminData or {}
    banData = banData or {}

    local inputDuration = tonumber(banData.duration)
    if not inputDuration or inputDuration <= 0 then
        cb(false, "[STRP-ADMIN] Invalid ban duration.")
        return
    end

    local machineDuration, durationErr = DurationToMs(inputDuration, banData.durationType)
    if not machineDuration then
        cb(false, durationErr or "[STRP-ADMIN] Invalid duration.")
        return
    end

    local reason = Trim(tostring(banData.reason or "No reason provided"))
    local playerCharName = playerData.charName or "Unknown"
    local playerSteamName = playerData.steamName or "Unknown"
    local playerSteamId = playerData.steamId or ""
    local adminSteamName = adminData.steamName or "SYSTEM"

    if playerSteamId == "" then
        cb(false, "[STRP-ADMIN] Could not resolve target steam ID.")
        return
    end

    local createdAt = os.date("%d/%m/%y %H:%M")
    local startTime = os.time()
    local durationSec = math.floor(machineDuration / 1000)
    local endTime = startTime + durationSec
    local startDate = os.date("%d/%m/%y %H:%M", startTime)
    local endDate = os.date("%d/%m/%y %H:%M", endTime)

    exports.oxmysql:execute([[
        SELECT ban, ban_history
        FROM strp_admin
        WHERE steam_id = ?
        LIMIT 1
    ]], { playerSteamId }, function(result)
        local row = result and result[1]
        if not row then
            cb(false, ("[STRP-ADMIN] No strp_admin record found for %s"):format(playerSteamName))
            return
        end

        local currentBan = DecodeJson(row.ban) or {}
        local banHistory = DecodeJson(row.ban_history) or {}

        if type(currentBan) ~= "table" then
            currentBan = {}
        end

        if type(banHistory) ~= "table" then
            banHistory = {}
        end

        -- Generate next numeric ban ID for this player
        local nextBanId = 1

        if next(currentBan) ~= nil then
            local currentId = tonumber(currentBan.id) or 0
            if currentId >= nextBanId then
                nextBanId = currentId + 1
            end
        end

        for _, oldBan in ipairs(banHistory) do
            local existingId = tonumber(oldBan.id) or 0
            if existingId >= nextBanId then
                nextBanId = existingId + 1
            end
        end

        local ban = {
            id = nextBanId,
            charName = playerCharName,
            adminName = adminSteamName,
            reason = reason,
            createdAt = createdAt,
            dates = {
                startTime = startTime,
                endTime = endTime,
                startDate = startDate,
                endDate = endDate,
                durationSec = durationSec
            }
        }

        if next(currentBan) ~= nil then
            currentBan.removeReason = "New ban implemented"
            currentBan.shiftDate = os.date("%d/%m/%y %H:%M")
            currentBan.shiftedBy = "SYSTEM"
            table.insert(banHistory, currentBan)
        end

        exports.oxmysql:execute([[
            UPDATE strp_admin
            SET ban = ?, ban_history = ?
            WHERE steam_id = ?
        ]], {
            EncodeJson(ban),
            EncodeJson(banHistory),
            playerSteamId
        }, function(updateResult)
            if not updateResult then
                cb(false, "[STRP-ADMIN] Failed to save ban.")
                return
            end

            if playerData.online and playerData.source and Players[playerData.source] then
                Players[playerData.source].ban = ban
                Players[playerData.source].historyBans = banHistory
            end

            SendDisciplineDiscordLog("ban", {
                playerSteamName = playerSteamName,
                playerCharName = playerCharName,
                discordId = playerData.discordId,
                adminSteamName = adminSteamName,
                reason = reason,
                durationText = ("%d %s"):format(inputDuration, tostring(banData.durationType)),
                endDate = endDate,
                banId = ban.id
            })

            local adminMsg = ("[STRP-ADMIN] You have banned %s for %d %s. Reason: %s [Ban ID: %s]")
                :format(playerSteamName, inputDuration, tostring(banData.durationType), reason, ban.id)

            local clMsg = ("[STRP-ADMIN] You have been banned by %s for %d %s. Reason: %s")
                :format(adminSteamName, inputDuration, tostring(banData.durationType), reason)

            local message = ("------[STRP-ADMIN]------\n%s has been banned for %d %s\nReason: %s\nBan ID: %s\n------------------")
                :format(playerSteamName, inputDuration, tostring(banData.durationType), reason, ban.id)

            cb(true, adminMsg, clMsg, playerData.online == true, playerData.source, message)
        end)
    end)
end

function UnBan(playerData, adminData, adminSrc, data, cb)
    local reason = Trim(tostring(data.reason or "No reason provided"))
    local playerCharName = playerData.charName or "Unknown"
    local playerSteamName = playerData.steamName or "Unknown"
    local playerSteamId = playerData.steamId or ""
    local adminSteamName = adminData.steamName or "SYSTEM"

    if playerSteamId == "" then
        cb(false, "[STRP-ADMIN] Could not resolve target steam ID.")
        return
    end

    exports.oxmysql:execute([[
        SELECT ban, ban_history
        FROM strp_admin
        WHERE steam_id = ?
        LIMIT 1
    ]], { playerSteamId }, function(result)
        local row = result and result[1]

        if not row then
            cb(false, "[STRP-ADMIN] No active ban record found.")
            return
        end

        local currentBan = DecodeJson(row.ban) or {}
        local banHistory = DecodeJson(row.ban_history) or {}

        if type(currentBan) ~= "table" then
            currentBan = {}
        end

        if type(banHistory) ~= "table" then
            banHistory = {}
        end

        if next(currentBan) == nil then
            cb(false, "[STRP-ADMIN] No active ban record found.")
            return
        end

        currentBan.removeReason = reason
        currentBan.shiftDate = os.date("%d/%m/%y %H:%M")
        currentBan.shiftedBy = adminSteamName

        table.insert(banHistory, currentBan)

        exports.oxmysql:execute([[
            UPDATE strp_admin
            SET ban = ?, ban_history = ?
            WHERE steam_id = ?
        ]], {
            EncodeJson({}),
            EncodeJson(banHistory),
            playerSteamId
        }, function(updateResult)
            if not updateResult then
                cb(false, "[STRP-ADMIN] Failed to clear ban.")
                return
            end

            if playerData.online and playerData.source and Players[playerData.source] then
                Players[playerData.source].ban = {}
                Players[playerData.source].historyBans = banHistory
            end

            SendDisciplineDiscordLog("unban", {
                playerSteamName = playerSteamName,
                playerCharName = playerCharName,
                discordId = playerData.discordId,
                steamId = playerData.steamId,
                adminSteamName = adminSteamName,
                reason = currentBan.reason or "No reason provided",
                removeReason = reason
            })

            cb(true, "[STRP-ADMIN] Ban was cleared.", "[STRP-ADMIN] You have been unbanned")
        end)
    end)
end
--========================================
-- WARNING
--========================================
function BuildWarn(playerData, adminData, adminSrc, warnData, cb)
    playerData = playerData or {}
    adminData = adminData or {}
    warnData = warnData or {}

    local machineDuration, durationErr = DurationToMs(
        tonumber(Config.warns.warnDuration[1]),
        Config.warns.warnDuration[2]
    )

    if not machineDuration then
        cb(false, durationErr or "[STRP-ADMIN] Invalid warning duration config.")
        return
    end

    local reason = Trim(tostring(warnData.reason or "No reason provided"))
    local playerCharName = playerData.charName or "Unknown"
    local playerSteamName = playerData.steamName or "Unknown"
    local playerSteamId = playerData.steamId or ""
    local adminSteamName = adminData.steamName or "SYSTEM"

    if playerSteamId == "" then
        cb(false, "[STRP-ADMIN] Could not resolve target steam ID.")
        return
    end

    local createdAt = os.date("%d/%m/%y %H:%M")
    local startTime = os.time()
    local durationSec = math.floor(machineDuration / 1000)
    local endTime = startTime + durationSec
    local startDate = os.date("%d/%m/%y %H:%M", startTime)
    local endDate = os.date("%d/%m/%y %H:%M", endTime)

    exports.oxmysql:execute([[
        SELECT warns, warn_history
        FROM strp_admin
        WHERE steam_id = ?
        LIMIT 1
    ]], { playerSteamId }, function(result)
        local row = result and result[1]
        if not row then
            cb(false, ("[STRP-ADMIN] No strp_admin record found for %s"):format(playerSteamName))
            return
        end

        local warns = DecodeJson(row.warns) or {}
        local warnHistory = DecodeJson(row.warn_history) or {}

        if type(warns) ~= "table" then warns = {} end
        if type(warnHistory) ~= "table" then warnHistory = {} end

        -- Generate next numeric warn ID for this player
        local nextWarnId = 1
        for _, existingWarn in ipairs(warns) do
            local existingId = tonumber(existingWarn.id) or 0
            if existingId >= nextWarnId then
                nextWarnId = existingId + 1
            end
        end

        local warn = {
            id = nextWarnId,
            charName = playerCharName,
            adminName = adminSteamName,
            reason = reason,
            createdAt = createdAt,
            dates = {
                startTime = startTime,
                endTime = endTime,
                startDate = startDate,
                endDate = endDate,
                durationSec = durationSec
            }
        }

        table.insert(warns, warn)

        exports.oxmysql:execute([[
            UPDATE strp_admin
            SET warns = ?, warn_history = ?
            WHERE steam_id = ?
        ]], {
            EncodeJson(warns),
            EncodeJson(warnHistory),
            playerSteamId
        }, function(updateResult)
            if not updateResult then
                cb(false, "[STRP-ADMIN] Failed to save warning.")
                return
            end

            if playerData.online and playerData.source and Players[playerData.source] then
                Players[playerData.source].warns = warns
            end

            DebugPrint("Discord ID: " .. playerData.discordId)

            SendDisciplineDiscordLog("warn", {
                playerSteamName = playerSteamName,
                playerCharName = playerCharName,
                steamId = playerSteamId,
                discordId = playerData.discordId,
                adminSteamName = adminSteamName,
                reason = reason,
                warnId = warn.id
            })

            local threshold = tonumber(Config.warns.autoBanThreshold) or 3
            if threshold <= 0 then threshold = 3 end

            local hitAutoBan = Config.warns.autoBan == true and #warns >= threshold

            if hitAutoBan then
                local autoBanData = {
                    duration = Config.warns.autoBanDuration[1],
                    durationType = Config.warns.autoBanDuration[2],
                    reason = Config.warns.autoBanMessage
                }

                BuildBan(playerData, adminData, adminSrc, autoBanData, function(banOk, banAdminMsg, banClMsg, shouldKick, targetSource)
                    if not banOk then
                        cb(false, "[STRP-ADMIN] Warning saved, but auto-ban failed.")
                        return
                    end

                    local adminMsg = ("[STRP-ADMIN] You have warned %s for %s. Auto-ban triggered.\n%s")
                        :format(playerSteamName, reason, banAdminMsg)

                    cb(true, adminMsg, banClMsg, shouldKick, targetSource)
                end)

                return
            end

            local adminMsg = ("[STRP-ADMIN] You have warned %s for %s [Warn ID: %s]")
                :format(playerSteamName, reason, warn.id)

            local clMsg = ("[STRP-ADMIN] You have been warned by %s. Reason: %s")
                :format(adminSteamName, reason)

            cb(true, adminMsg, clMsg, false, playerData.source)
        end)
    end)
end

function UnWarn(playerData, adminData, adminSrc, data, cb)
    local reason = Trim(tostring(data.reason or "No reason provided"))
    local warnId = tonumber(data.warnId)
    DebugPrint("Warnid: " .. warnId)
    local playerCharName = playerData.charName or "Unknown"
    local playerSteamName = playerData.steamName or "Unknown"
    local playerSteamId = playerData.steamId or ""
    local adminSteamName = adminData.steamName or "SYSTEM"

    if playerSteamId == "" then
        cb(false, "[STRP-ADMIN] Could not resolve target steam ID.")
        return
    end

    if not warnId then
        cb(false, "[STRP-ADMIN] Invalid warning ID.")
        return
    end

    exports.oxmysql:execute([[
        SELECT warns, warn_history
        FROM strp_admin
        WHERE steam_id = ?
        LIMIT 1
    ]], { playerSteamId }, function(result)
        local row = result and result[1]

        if not row or not row.warns then
            cb(false, "[STRP-ADMIN] No warning record found.")
            return
        end

        local currentWarns = DecodeJson(row.warns) or {}
        local warnHistory = DecodeJson(row.warn_history) or {}

        if type(currentWarns) ~= "table" then
            currentWarns = {}
        end

        if type(warnHistory) ~= "table" then
            warnHistory = {}
        end

        if next(currentWarns) == nil then
            cb(false, "[STRP-ADMIN] No active warning record found.")
            return
        end

        local index = 0

        for k, v in ipairs(currentWarns) do
            if tonumber(v.id) == warnId then
                currentWarns[k].removeReason = reason
                currentWarns[k].shiftDate = os.date("%d/%m/%y %H:%M")
                currentWarns[k].shiftedBy = adminSteamName
                index = k
                break
            end
        end

        if index == 0 then
            cb(false, ("[STRP-ADMIN] Warning ID %s not found."):format(warnId))
            return
        end

        local clearedWarn = currentWarns[index]

        table.insert(warnHistory, clearedWarn)
        table.remove(currentWarns, index)

        exports.oxmysql:execute([[
            UPDATE strp_admin
            SET warns = ?, warn_history = ?
            WHERE steam_id = ?
        ]], {
            EncodeJson(currentWarns),
            EncodeJson(warnHistory),
            playerSteamId
        }, function(updateResult)
            if not updateResult then
                cb(false, "[STRP-ADMIN] Failed to clear warning.")
                return
            end

            if playerData.online and playerData.source and Players[playerData.source] then
                Players[playerData.source].warns = currentWarns
                Players[playerData.source].historyWarns = warnHistory
            end

            DebugPrint("Discord ID: " .. playerData.discordId)
            
            SendDisciplineDiscordLog("unwarn", {
                playerSteamName = playerSteamName,
                playerCharName = playerCharName,
                steamId = playerSteamId,
                discordId = playerData.discordId,
                adminSteamName = adminSteamName,
                reason = clearedWarn.reason or "No reason provided",
                removeReason = reason,
                warnId = clearedWarn.id or warnId
            })

            cb(true, "[STRP-ADMIN] Warning was cleared.", "[STRP-ADMIN] One of your warnings has been cleared.")
        end)
    end)
end
