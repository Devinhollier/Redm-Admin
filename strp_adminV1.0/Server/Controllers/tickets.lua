-- Admins no longer get ticket traffic in the chat box - it shows up as a
-- small toast in the top-right of the NUI instead (see HTML/js/admin-ui-*).
RegisterNetEvent("strp_admin:alertAdminsTicket", function(alertMsg)
    local src = source

    for adminSrc in pairs(Admins) do
        if tonumber(adminSrc) ~= tonumber(src) then
            TriggerClientEvent("strp_admin:ticketToast", tonumber(adminSrc), {
                title = "Admin Tickets",
                body = alertMsg,
                kind = "ticket",
            })
        end
    end
end)

RegisterNetEvent("strp_admin:createTicket", function(message)
    local src = source

    local hasTicket = CheckIfHasTicket(src)
    if hasTicket then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] You already have an active ticket.", src)
        return
    end

    local ticket, alertMsg, playerMsg = Ticket.new(src, message)

    if not ticket then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] Failed to create ticket.", src)
        return
    end

    for adminSrc in pairs(Admins) do
        TriggerClientEvent("strp_admin:ticketToast", tonumber(adminSrc), {
            title = "Admin Ticket Received",
            body = ("#%s  -  type /ar %s to accept"):format(ticket.id, ticket.id),
            kind = "ticket-new",
            ticketId = ticket.id,
        })
    end

    BroadcastTicketState()
    ChatMessage({255, 255, 0}, "[STRP-ADMIN] " .. playerMsg, src)
end)

RegisterNetEvent("strp_admin:acceptTicket", function(ticketId)
    local src = source
    local admin = Admin.Require(src, "acceptreport")

    if not admin then
        AdminOnlyMsg()
        return
    end

    ticketId = tonumber(ticketId)
    local ticket = ticketId and Tickets[ticketId] or nil

    if not ticket then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] This ticket does not exist.", src)
        return
    end

    local success, adminMsg, playerMsg, playerId, alertMsg = ticket:Accept(src)

    if not success then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] " .. adminMsg, src)
        return
    end

    ChatMessage({255, 255, 0}, "[STRP-ADMIN] " .. adminMsg, src)
    ChatMessage({255, 255, 0}, "[STRP-ADMIN] " .. playerMsg, playerId)

    for k, v in pairs(Admins) do
        if tonumber(k) ~= tonumber(src) then
            TriggerClientEvent("strp_admin:ticketToast", tonumber(k), {
                title = "Admin Tickets",
                body = alertMsg,
                kind = "ticket",
            })
        end
    end

    BroadcastTicketState()
end)

RegisterNetEvent("strp_admin:closeTicket", function(ticketId)
    local src = source
    local admin = Admin.Require(src, "closereport")

    if not admin then
        AdminOnlyMsg()
        return
    end

    ticketId = tonumber(ticketId)
    local ticket = ticketId and Tickets[ticketId] or nil

    if not ticket then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] This ticket does not exist.", src)
        return
    end

    local success, adminMsg, playerMsg, playerId = ticket:Close(src)

    if not success then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] " .. adminMsg, src)
        return
    end

    ChatMessage({255, 255, 0}, "[STRP-ADMIN] " .. adminMsg, src)
    ChatMessage({255, 255, 0}, "[STRP-ADMIN] " .. playerMsg, playerId)

    BroadcastTicketState()
end)

RegisterNetEvent("strp_admin:changeTicketAdmin", function(ticketId)
    local src = source
    local admin = Admin.Require(src, "acceptreport")

    if not admin then
        AdminOnlyMsg()
        return
    end

    ticketId = tonumber(ticketId)
    local ticket = ticketId and Tickets[ticketId] or nil

    if not ticket then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] This ticket does not exist.", src)
        return
    end

    local success, playerMsg, alertMsg, playerId = ticket:ReleaseAdmin(src)

    if not success then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] " .. playerMsg, src)
        return
    end

    if playerId then
        ChatMessage({255, 255, 0}, "[STRP-ADMIN] " .. playerMsg, playerId)
    end

    if alertMsg then
        TriggerEvent("strp_admin:alertAdminsTicket", alertMsg)
    end

    ChatMessage({255, 255, 0}, "[STRP-ADMIN] Ticket released successfully.", src)

    BroadcastTicketState()
end)

RegisterNetEvent("strp_admin:checkForTickets", function()
    local src = source
    local admin = Admin.Require(src, "checkreports")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local isTickets, msg = ListAllTickets()
    local color = isTickets and {255, 255, 0} or {255, 0, 0}

    ChatMessage(color, "[STRP-ADMIN] " .. msg, src)
end)

RegisterNetEvent("strp_admin:checkTicketDetail", function(ticketId)
    local src = source
    local admin = Admin.Require(src, "checkreportdetail")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local lines = BuildTicketDetailLines(ticketId)

    if not lines then
        ChatMessage({255, 0, 0}, "[REPORT] This ticket does not exist.", src)
        return
    end

    for _, line in ipairs(lines) do
        ChatMessage(line.color, line.text, src)
    end
end)

RegisterNetEvent("strp_admin:replyAnyTicket", function(message)
    local src = source

    local hasAdminTicket, adminTicketId = CheckIfAdminOnTicket(src)
    if hasAdminTicket then
        local ticket = Tickets[adminTicketId]
        local isAccepted, msg, playerId = ticket:AdminReply(src, message)

        if not isAccepted then
            ChatMessage({255, 0, 0}, "[STRP-ADMIN] " .. msg, src)
            return
        end

        local formatted = FormatTicketReply(
            ticket.id,
            src,
            ticket.currentAdmin or "Admin",
            message
        )

        ChatMessage({80, 170, 255}, formatted, playerId)
        ChatMessage({80, 170, 255}, formatted, src)
        BroadcastTicketState()
        return
    end

    local hasPlayerTicket, playerTicketId = CheckIfHasTicket(src)
    if hasPlayerTicket then
        local ticket = Tickets[playerTicketId]
        local isAccepted, msg, adminSrc = ticket:Reply(message)

        if not isAccepted then
            ChatMessage({255, 0, 0}, "[STRP-ADMIN] " .. msg, src)
            return
        end

        local formatted = FormatTicketReply(
            ticket.id,
            ticket.user.id,
            ticket.user.steamName or ticket.user.charName or ("Player %s"):format(ticket.user.id),
            message
        )

        ChatMessage({80, 170, 255}, formatted, adminSrc)
        ChatMessage({80, 170, 255}, formatted, src)
        BroadcastTicketState()
        return
    end

    ChatMessage({255, 0, 0}, "[STRP-ADMIN] You do not have an active ticket to reply to.", src)
end)

-- /reports and /tickets - jump straight into the tickets view of /amenu.
RegisterNetEvent("strp_admin:openTicketsServer", function()
    local src = source
    local admin = Admin.Require(src, "checkreports")

    if not admin then
        AdminOnlyMsg()
        return
    end

    local players = PrepPlayersForNui()
    local items, weapons = PrepItemsForNUI()
    local perms = BuildPermsForNUI(src)
    local tickets = BundleTicketsForNUI()
    local staff = BuildOnlineStaffForNUI()
    local counts = GetTicketCounts()

    TriggerClientEvent("strp_admin:openAmenuCL", src, players, items, weapons, perms, tickets, staff, counts, "tickets")
end)

RegisterNetEvent("strp_admin:selectedTicket", function(ticketId)
    local src = source

    local selected = {}
    if Tickets[ticketId] then
        selected = Tickets[ticketId]
    end

    TriggerClientEvent("strp_admin:sendTicketToNui", src, selected)
end)

Citizen.CreateThread(function()
    while Config.pingTickets do
        Citizen.Wait(Config.pingTicketsDuration)

        local isTickets, msg = OutstandingTickets()
        if isTickets then
            TriggerEvent("strp_admin:alertAdminsTicket", msg)
        end
    end
end)