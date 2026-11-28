function LogToDiscord(data, postType, webhook)
    local timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
    local playerSrc = data.pSrc
    local adminSrc = data.adminSrc
    local playerCharName = data.playerCharName or "Unknown"
    local playerSteamName = data.playerSteamName or "Unknown"
    local adminSteamName = data.adminSteamName or "Unknown"
    local adminCharName = data.adminCharName or "Unknown"
    local message = data.message or "Message err."
    local commandUsed = data.commandUsed or "Unknown"

    if postType == "command" then
        local payload = {
            embeds = {
                {
                    title = "Admin Command",
                    color = 16711680,
                    fields = {
                        {
                            name = "Command Used",
                            value = ("```%s```"):format(commandUsed),
                            inline = true
                        },
                        {
                            name = "ID",
                            value = ("```%s```"):format(adminSrc),
                            inline = true
                        },
                        {
                            name = "Admin Character Name",
                            value = ("```%s```"):format(adminCharName),
                            inline = true
                        },
                        {
                            name = "Admin Steam Name",
                            value = ("```%s```"):format(adminSteamName),
                            inline = true
                        },
                        {
                            name = "Target Character Name",
                            value = ("```[%s] %s```"):format(playerSrc, playerCharName),
                            inline = true
                        },
                        {
                            name = "Target Steam Name",
                            value = ("```%s```"):format(playerSteamName),
                            inline = true
                        },
                        {
                            name = "Command",
                            value = ("```%s```"):format(message),
                            inline = true
                        }
                    },
                    footer = {
                        text = "🛡️ STRP_Admin"
                    },
                    timestamp = timestamp
                }
            }
        }

        PerformHttpRequest(webhook, function(statusCode, body, headers, errorData)
            if statusCode == 200 or statusCode == 204 then
                print("[STRP-ADMIN](Log) Sent successfully.")
            else
                print(("[STRP-ADMIN](Log) Failed. Status: %s"):format(tostring(statusCode)))
                print(("[STRP-ADMIN](Log) Body: %s"):format(tostring(body)))
                print(("[STRP-ADMIN](Log) Error: %s"):format(tostring(errorData)))
            end
        end, 'POST', json.encode(payload), {
            ['Content-Type'] = 'application/json'
        })
    end
end