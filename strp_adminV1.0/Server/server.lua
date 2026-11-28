Core = exports.vorp_core:GetCore()

RegisterCommand("testtables", function(source, args, rawCommand)
    
    for k, v in pairs(Players) do
        print("Player Table for key:", k)
        print(json.encode(v, { indent = true }))
    end

    for k, v in pairs(Admins) do
        print("Admin Table for key:", k)
        print(json.encode(v, { indent = true }))
    end
end, false)

AddEventHandler("playerConnecting", function(playerName, setKickReason, deferrals)
    local src = source

    deferrals.defer()
    Wait(0)

    DebugPrint("[STRP-ADMIN] Attempitng to check ban")
    deferrals.update(("Checking ban status for %s..."):format(playerName))
    Wait(5000)

   
    CheckBan(src, function(clearToJoin, msg, banData)
        if not clearToJoin then
            deferrals.done(msg)
            return
        end

        DebugPrint("[STRP-ADMIN] ban check done")
        deferrals.update("Ban check complete.")
        Wait(5000)

        deferrals.done()
    end)
end)

-- On character selected / login
AddEventHandler("vorp:SelectedCharacter", function(source, character)
    if not source then
        print("[ERROR] Missing source in vorp:SelectedCharacter")
        return
    end

    local src = tonumber(source)
    if not src then
        print("[ERROR] Invalid source in vorp:SelectedCharacter:", source)
        return
    end

    Player.new(src)
    Wait(100)
    Admin.new(src)
    
    local playtime = EnsurePlaytime(src)
    playtime.lastHeartbeat = os.time()

    TriggerClientEvent("strp_admin:startPlaytimeTracking", src)

    local hasTicket, ticketId = CheckIfHasTicket(src)
    if hasTicket and ticketId and Tickets[ticketId] then
        local ticket = Tickets[ticketId]

        if ticket.status and ticket.status.state == "disconnected" then
            local playerMsg, alertMsg = ticket:Reconnected()

            if alertMsg then
                TriggerEvent("strp_admin:alertAdminsTicket", alertMsg)
            end

            if playerMsg then
                ChatMessage({255, 255, 0}, "[STRP-ADMIN] " .. playerMsg, src)
            end
        end
    end
end)

-- On disconnect
AddEventHandler("playerDropped", function(reason)
    local src = source
    local player = Players[src]
    
    TriggerClientEvent("strp_admin:stopPlaytimeTracking", src)

    local data = PlayerPlaytime[src]
    if data then
        local now = os.time()
        local diff = now - (data.lastHeartbeat or now)

        if diff < 0 then
            diff = 0
        end

        local maxAllowed = PLAYTIME_INTERVAL_SECONDS + MAX_HEARTBEAT_DRIFT
        if diff > maxAllowed then
            diff = PLAYTIME_INTERVAL_SECONDS
        end

        data.totalSeconds = (data.totalSeconds or 0) + diff
        data.lastHeartbeat = now

        print(("[PLAYTIME] Final save for %s. Total tracked: %s sec")
            :format(src, data.totalSeconds))

        if player then
            player:AccumTime(diff)
            player:SaveTime()
        end

        PlayerPlaytime[src] = nil
    elseif player then
        -- fallback save in case heartbeat table was somehow missing
        player:SaveTime()
    end

    local hasTicket, ticketId = CheckIfHasTicket(src)
    if hasTicket and ticketId and Tickets[ticketId] then
        Tickets[ticketId]:Disconnected()
    end

    local hasTicketAdmin, aTicketId = CheckIfAdminOnTicket(src)
    if hasTicketAdmin and aTicketId and Tickets[aTicketId] then
        local success, playerMsg, alertMsg, playerId = Tickets[aTicketId]:ReleaseAdmin(src)

        if success then
            if playerId and playerMsg then
                ChatMessage({255, 255, 0}, "[STRP-ADMIN] " .. playerMsg, playerId)
            end

            if alertMsg then
                TriggerEvent("strp_admin:alertAdminsTicket", alertMsg)
            end
        end
    end

    if player then
        player:remove()
    end

    Admins[src] = nil
end)

-- On resource restart: rebuild registries for online players
AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    print("[SYSTEM] ^2" .. resourceName .. " Initializing Player and Admin Tables.^0")

    Players = Players or {}
    Admins  = Admins  or {}

    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id) or id
        Player.new(src)
        Admin.new(src)
    end

    Loaditems()
end)

-- DEBUG TABLES

RegisterNetEvent("strp_admin:testPlayerTable", function()
    local src = source
    print(json.encode(Players[src], { indent = true }))
end)

RegisterNetEvent("strp_admin:testAdminTable", function()
    local src = source
    print(json.encode(Admins[src], { indent = true }))
end)

RegisterNetEvent("strp_admin:requestChatSuggestions", function()
    local src = source
    local permMap = BuildClientPermMap(src)
    TriggerClientEvent("strp_admin:receiveChatPerms", src, permMap)
end)
------------------------------------------------------------------------------- EVENTS --------------------------------------------------------------------------------

------------------------------------------------------------------------------- NUI -----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------

-- NOTE: /amenu is handled by strp_admin:openAmenuServer in
-- Server/Controllers/utility.lua. The older openAmenuSV / bundleTicketsForNUI
-- handlers that used to live here were dead code and have been removed.

----- Admin Chats -----



----- object updates -----

RegisterNetEvent('strp_admin:updateLastLocationSV', function(update)
    local src = source
  local p = Players[src]
  if not p then return end

  if type(update) ~= "table" then return end
  local x,y,z = tonumber(update.x), tonumber(update.y), tonumber(update.z)
  if not x or not y or not z then return end

  p.lastLocation = { x=x, y=y, z=z }
end)


