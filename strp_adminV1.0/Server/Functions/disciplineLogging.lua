function SendDisciplineLog(action, data)
    local colorMap = {
        ban = 15158332,
        unban = 3066993,
        warn = 15844367,
        unwarn = 3447003
    }

    local discordMention = data.discordId and ("<@" .. data.discordId .. ">") or "Not linked"

    local payload = {
        username = "STRP Admin",
        embeds = {{
            title = ("Moderation Action: %s"):format(action:upper()),
            color = colorMap[action] or 9807270,
            fields = {
                { name = "Player", value = data.playerSteamName or "Unknown", inline = true },
                { name = "Character", value = data.playerCharName or "Unknown", inline = true },
                { name = "Discord", value = discordMention, inline = true },
                { name = "Admin", value = data.adminSteamName or "SYSTEM", inline = true },
                { name = "Admin Character", value = data.adminCharName or "Unknown", inline = true },
                { name = "Reason", value = data.reason or "No reason provided", inline = false }
            },
            footer = {
                text = "STRP Moderation"
            },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }}
    }

    if data.durationText then
        table.insert(payload.embeds[1].fields, {
            name = "Duration",
            value = data.durationText,
            inline = true
        })
    end

    if data.endDate then
        table.insert(payload.embeds[1].fields, {
            name = "Ends",
            value = data.endDate,
            inline = true
        })
    end

    PerformHttpRequest(Config.commandwebhook, function(err, text, headers)
        if err and err ~= 200 and err ~= 204 then
            print(("[STRP-ADMIN] Discord webhook failed: %s"):format(tostring(err)))
        end
    end, "POST", json.encode(payload), { ["Content-Type"] = "application/json" })
end