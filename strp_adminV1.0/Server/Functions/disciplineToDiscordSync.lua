local function FormatDiscordMention(discordId)
    discordId = tostring(discordId or "")
    if discordId == "" then
        return "Unknown"
    end

    discordId = discordId:gsub("^discord:", "")
    return ("<@%s>"):format(discordId)
end

function SendDisciplineDiscordLog(action, data)
    local webhook = Config.commandwebhook
    if not webhook or webhook == "" then
        print("[STRP-ADMIN] No Discord webhook configured for discipline logs.")
        return
    end

    local colorMap = {
        ban = 15158332,
        unban = 3066993,
        warn = 15844367,
        unwarn = 3447003
    }

    local titleMap = {
        ban = "Player Banned",
        unban = "Player Unbanned",
        warn = "Player Warned",
        unwarn = "Warning Removed"
    }

    local function SafeValue(value, fallback)
        if value == nil or value == "" then
            return fallback or "Unknown"
        end
        return tostring(value)
    end

    local fields = {
        {
            name = "Player",
            value = SafeValue(data.playerSteamName, "Unknown"),
            inline = true
        },
        {
            name = "Character",
            value = SafeValue(data.playerCharName, "Unknown"),
            inline = true
        },
        {
            name = "SteamId",
            value = SafeValue(data.steamId, "Unknown"),
            inline = true
        },
        {
            name = "Discord",
            value = FormatDiscordMention(data.discordId),
            inline = true
        },
        {
            name = "Admin",
            value = SafeValue(data.adminSteamName, "SYSTEM"),
            inline = true
        },
        {
            name = "Reason",
            value = SafeValue(data.reason, "No reason provided"),
            inline = false
        }
    }

    if data.warnId ~= nil and tostring(data.warnId) ~= "" then
        table.insert(fields, {
            name = "Warn ID",
            value = tostring(data.warnId),
            inline = true
        })
    end

    if data.banId ~= nil and tostring(data.banId) ~= "" then
        table.insert(fields, {
            name = "Ban ID",
            value = tostring(data.banId),
            inline = true
        })
    end

    if data.durationText and data.durationText ~= "" then
        table.insert(fields, {
            name = "Duration",
            value = tostring(data.durationText),
            inline = true
        })
    end

    if data.endDate and data.endDate ~= "" then
        table.insert(fields, {
            name = "Ends",
            value = tostring(data.endDate),
            inline = true
        })
    end

    if data.removeReason and data.removeReason ~= "" then
        table.insert(fields, {
            name = "Removal Reason",
            value = tostring(data.removeReason),
            inline = false
        })
    end

    local payload = {
        username = "STRP Admin",
        embeds = {{
            title = titleMap[action] or "Moderation Action",
            color = colorMap[action] or 9807270,
            fields = fields,
            footer = {
                text = "STRP Moderation"
            },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }}
    }

    PerformHttpRequest(webhook, function(err, text, headers)
        if err ~= 200 and err ~= 204 then
            print(("[STRP-ADMIN] Failed to send Discord discipline log. HTTP: %s"):format(tostring(err)))
            if text and text ~= "" then
                print(("[STRP-ADMIN] Discord response: %s"):format(text))
            end
            print(("[STRP-ADMIN] Payload: %s"):format(json.encode(payload)))
        end
    end, "POST", json.encode(payload), {
        ["Content-Type"] = "application/json"
    })
end