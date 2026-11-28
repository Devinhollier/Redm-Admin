function NotifyBotBanExpired(playerSteamId, playerSteamName, discordId, banData)
    if not Config.discordBot or not Config.discordBot.url or Config.discordBot.url == "" then
        return
    end

    local payload = {
        secret = Config.discordBot.secret,
        steamId = playerSteamId or "",
        steamName = playerSteamName or "Unknown",
        discordId = discordId or "",
        banId = banData and banData.id or nil,
        reason = banData and banData.reason or "No reason provided",
        removeReason = banData and banData.removeReason or "Ban expired",
        shiftDate = banData and banData.shiftDate or os.date("%d/%m/%y %H:%M")
    }

    PerformHttpRequest(Config.discordBot.url, function(err, text, headers)
        if err ~= 200 then
            print(("[STRP-ADMIN] Failed to notify Discord bot of expired ban. HTTP: %s"):format(tostring(err)))
            if text and text ~= "" then
                print(("[STRP-ADMIN] Bot response: %s"):format(text))
            end
        end
    end, "POST", json.encode(payload), {
        ["Content-Type"] = "application/json"
    })
end