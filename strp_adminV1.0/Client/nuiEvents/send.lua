-- preparedTickets / onlineStaff / ticketCounts / openMode are all optional -
-- older call sites (plain /amenu) simply leave the tail nil.
RegisterNetEvent("strp_admin:openAmenuCL", function(preparedPlayers, items, weapons, perms, preparedTickets, onlineStaff, ticketCounts, openMode)
    ClientDebugPrint("Client amenu triggered")

    local forceOpen = openMode ~= nil and openMode ~= false

    -- /tickets and /reports must never toggle the panel shut - they always
    -- land you on the tickets view.
    if IsAdminPanelOpen and not forceOpen then
        SendNUIMessage({ type = "openAdminPanel", visible = false })
        SetNuiFocus(false, false)
        IsAdminPanelOpen = false
        return
    end

    SendNUIMessage({
        type = "openAdminPanel",
        visible = true,
        players = preparedPlayers,
        openMode = openMode or nil,
    })

    SendNUIMessage({
        type = "loadtables",
        items = items,
        weapons = weapons,
    })

    SendNUIMessage({
        type = "perms",
        perms = perms and (perms.perms or perms) or {},
        accessLevel = perms and (perms.access or perms.rank) or "",
        myAdminName = perms and perms.name or "",
    })

    SendNUIMessage({
        type = "setTickets",
        tickets = preparedTickets or {},
    })

    SendNUIMessage({
        type = "onlineStaff",
        staff = onlineStaff or {},
    })

    SendNUIMessage({
        type = "ticketCounts",
        counts = ticketCounts or { open = 0, pending = 0, resolvedToday = 0 },
    })

    if forceOpen then
        SendNUIMessage({ type = "setMode", mode = openMode })
    end

    SetNuiFocus(true, true)
    IsAdminPanelOpen = true
end)

-- Live ticket list + counts push (fired by the server whenever a ticket
-- changes). Only refreshes data - never steals focus or opens the panel.
RegisterNetEvent("strp_admin:ticketStateCL", function(tickets, counts)
    SendNUIMessage({ type = "setTickets", tickets = tickets or {} })
    SendNUIMessage({ type = "ticketCounts", counts = counts or { open = 0, pending = 0, resolvedToday = 0 } })
end)

-- Top-right toast (incoming tickets, ping reminders, releases, ...).
RegisterNetEvent("strp_admin:ticketToast", function(data)
    if type(data) ~= "table" then return end
    SendNUIMessage({ type = "adminToast", toast = data })
end)

RegisterNetEvent("strp_admin:sendTicketToNui", function(selected)
    if type(selected) ~= "table" then return end
    if next(selected) == nil then return end

    SendNUIMessage({
        type = "setTicketDetails",
        ticket = selected,
    })
end)
