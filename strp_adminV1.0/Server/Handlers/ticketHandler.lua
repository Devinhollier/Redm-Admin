Tickets = {}
Ticket = {}
Ticket.__index = Ticket

local iTicketState = {
    pending = {
        state = "pending",
        colour = "",
    },
    accepted = {
        state = "accepted",
        colour = "",
    },
    closed = {
        state = "closed",
        colour = "",
    },
    disconnected = {
        state = "disconnected",
        colour = "",
    }
}

-- Rolling "resolved today" counter. Reset lazily whenever the calendar day
-- changes so we never need a timer.
TicketStats = TicketStats or { day = os.date("%Y-%m-%d"), resolvedToday = 0 }

local function RollTicketStatsDay()
    local today = os.date("%Y-%m-%d")
    if TicketStats.day ~= today then
        TicketStats.day = today
        TicketStats.resolvedToday = 0
    end
end

function NoteTicketResolved()
    RollTicketStatsDay()
    TicketStats.resolvedToday = TicketStats.resolvedToday + 1
end

-- { open = <not closed>, pending = <pending/disconnected>, resolvedToday = n }
function GetTicketCounts()
    RollTicketStatsDay()

    local open, pending = 0, 0
    for _, v in pairs(Tickets) do
        local s = v.status and v.status.state
        if s and s ~= "closed" then
            open = open + 1
            if s == "pending" or s == "disconnected" then
                pending = pending + 1
            end
        end
    end

    return { open = open, pending = pending, resolvedToday = TicketStats.resolvedToday }
end

-- Push the full ticket list + counts to every online admin's NUI.
function BroadcastTicketState()
    local tickets = BundleTicketsForNUI()
    local counts = GetTicketCounts()

    for adminSrc in pairs(Admins) do
        TriggerClientEvent("strp_admin:ticketStateCL", tonumber(adminSrc), tickets, counts)
    end
end

local function GetPlayerInfoSafe(src)
    if not Players or not Players[src] or not Players[src].ReadInfo then
        return nil
    end

    return Players[src]:ReadInfo()
end

function GenerateTicketId()
    local maxId = 0
    for id, _ in pairs(Tickets) do
        if type(id) == "number" and id > maxId then
            maxId = id
        end
    end
    return maxId + 1
end

function CheckIfHasTicket(playerId)
    for k, v in pairs(Tickets) do
        if v.user and v.user.id == playerId and v.status.state ~= "closed" then
            return true, k
        end
    end
    return false, nil
end

function CheckIfAdminOnTicket(adminSrc)
    for k, v in pairs(Tickets) do
        if v.currentAdminSrc == adminSrc and v.status.state == "accepted" then
            return true, k
        end
    end
    return false, nil
end

function Ticket.new(playerId, message)
    local playerData = GetPlayerInfoSafe(playerId)
    if not playerData then
        return nil, "Could not read player info."
    end

    local ticketId = GenerateTicketId()
    local charName = playerData.charName or ("Player %s"):format(playerId)
    local steamName = playerData.steamName or "Unknown"
    local title = TicketTitle(message, 10)

    local obj = setmetatable({
        id = ticketId,
        user = {
            id = playerId,
            charName = charName,
            steamName = steamName
        },
        title = title,
        message = message,
        messages = {
            {
                author = charName,
                time = os.date("%H:%M"),
                text = message
            }
        },
        status = iTicketState.pending,
        currentAdmin = nil,
        currentAdminSrc = nil,
        historyAdmins = {},
        createdAt = os.date("%H:%M"),
        acceptedAt = nil,
        closedAt = nil,
    }, Ticket)

    Tickets[ticketId] = obj

    local alertMsg = ("[REPORT] #%s | %s | \"%s\"\nUse /ar %s to accept."):format(
        ticketId,
        charName,
        title,
        ticketId
    )

    local playerMsg = ("[REPORT] Your report has been submitted. Ticket ID: #%s"):format(ticketId)

    return obj, alertMsg, playerMsg
end

function Ticket:Accept(adminSrc)
    local adminData = GetPlayerInfoSafe(adminSrc)
    if not adminData then
        return false, "Invalid admin instance.", nil, nil
    end

    if self.status.state ~= "pending" and self.status.state ~= "disconnected" then
        return false, "Ticket cannot be accepted because it is not pending.", nil, nil
    end

    self.currentAdmin = adminData.steamName or ("Admin %s"):format(adminSrc)
    self.currentAdminSrc = adminSrc
    self.acceptedAt = os.date("%H:%M")
    self.status = iTicketState.accepted

    local adminMsg = ("[REPORT] You accepted ticket #%s from (%s) %s."):format(self.id, self.user.id, self.user.charName)
    local playerMsg = ("[REPORT] %s has accepted your report (#%s)."):format(self.currentAdmin, self.id)
    local adminAlertMsg = ("[REPORT] %s has accepted report #%s"):format(self.currentAdmin, self.id)

    return true, adminMsg, playerMsg, self.user.id, adminAlertMsg
end

function Ticket:Close(adminSrc)
    local adminData = GetPlayerInfoSafe(adminSrc)
    if not adminData then
        return false, "Invalid admin instance.", nil, nil
    end

    if self.status.state == "closed" then
        return false, "Ticket is already closed.", nil, nil
    end

    if self.status.state == "pending" then
        return false, "You cannot close a pending ticket. Accept it first.", nil, nil
    end

    if self.status.state == "accepted" and self.currentAdminSrc ~= adminSrc then
        return false, "You cannot close an active ticket you did not accept.", nil, nil
    end

    self.status = iTicketState.closed
    self.closedAt = os.date("%H:%M")
    self.closedDate = os.date("%Y-%m-%d")
    NoteTicketResolved()

    if self.currentAdmin then
        table.insert(self.historyAdmins, self.currentAdmin)
    end

    local closedBy = self.currentAdmin or adminData.charName or "Admin"

    self.currentAdmin = nil
    self.currentAdminSrc = nil

    local adminMsg = ("[REPORT] Ticket #%s has been closed."):format(self.id)
    local playerMsg = ("[REPORT] Your report (#%s) has been closed by %s."):format(self.id, closedBy)

    return true, adminMsg, playerMsg, self.user.id
end

function Ticket:ReleaseAdmin(adminSrc)
    if self.status.state ~= "accepted" then
        return false, "Ticket is not currently accepted.", nil, nil
    end

    if self.currentAdminSrc ~= adminSrc then
        return false, "You are not the admin assigned to this ticket.", nil, nil
    end

    local oldAdminName = self.currentAdmin or "An admin"

    if self.currentAdmin then
        table.insert(self.historyAdmins, self.currentAdmin)
    end

    self.currentAdmin = nil
    self.currentAdminSrc = nil
    self.status = iTicketState.pending
    self.acceptedAt = nil

    local playerMsg = ("[REPORT] %s released your report (#%s). Another admin may now accept it."):format(oldAdminName, self.id)
    local alertMsg = ("[REPORT] #%s from %s is available again | \"%s\"\nUse /ar %s to accept."):format(
        self.id,
        self.user.charName,
        self.title or TicketTitle(self.message or "", 10),
        self.id
    )

    return true, playerMsg, alertMsg, self.user.id
end

function Ticket:Disconnected()
    self.status = iTicketState.disconnected

    if self.currentAdmin then
        table.insert(self.historyAdmins, self.currentAdmin)
    end

    self.currentAdmin = nil
    self.currentAdminSrc = nil
end

function Ticket:Reconnected()
    self.status = iTicketState.pending

    local alertMsg = ("Ticket %s from %s has been reopened because they reconnected."):format(self.id, self.user.charName)
    local playerMsg = "Your previous ticket has been reopened."

    return playerMsg, alertMsg
end

function Ticket:Reply(message)
    if self.status.state ~= "accepted" then
        return false, "There is no admin attached to your ticket yet. Please wait for an admin to claim it.", nil
    end

    local mTable = {
        author = self.user.charName,
        time = os.date("%H:%M"),
        text = message
    }

    table.insert(self.messages, mTable)
    return true, nil, self.currentAdminSrc
end

function Ticket:AdminReply(adminSrc, message)
    if self.status.state ~= "accepted" then
        return false, "This ticket is not currently accepted.", nil
    end

    if self.currentAdminSrc ~= adminSrc then
        return false, "You are not the admin assigned to this ticket.", nil
    end

    local mTable = {
        author = self.currentAdmin or "Admin",
        time = os.date("%H:%M"),
        text = message
    }

    table.insert(self.messages, mTable)
    return true, nil, self.user.id
end

function OutstandingTickets()
    local pending = {}

    for _, v in pairs(Tickets) do
        if v.status.state == "pending" then
            table.insert(pending, v.id)
        end
    end

    if #pending > 0 then
        return true, ("There are %s pending tickets. Please use /checkreports."):format(#pending)
    end

    return false, "There are no pending tickets currently."
end

function ListAllTickets()
    local activeTickets = {}

    for _, v in pairs(Tickets) do
        if v.status.state ~= "closed" then
            table.insert(activeTickets, v)
        end
    end

    if #activeTickets == 0 then
        return false, "There are no open reports."
    end

    table.sort(activeTickets, function(a, b)
        return a.id > b.id
    end)

    local lines = { "Open Reports" }

    for _, v in ipairs(activeTickets) do
        table.insert(lines, ("[#%s] %s %s - \"%s\""):format(
            v.id,
            FormatTicketStatus(v.status),
            v.user.charName or "Unknown",
            v.title or TicketTitle(v.message or "", 10)
        ))
    end

    return true, table.concat(lines, "\n")
end

function CheckTicketDetail(ticketId)
    ticketId = tonumber(ticketId)
    if not ticketId or not Tickets[ticketId] then
        return "[REPORT] This ticket does not exist."
    end

    local t = Tickets[ticketId]
    local history = (#t.historyAdmins > 0 and table.concat(t.historyAdmins, ", ")) or "None"

    local lines = {
        ("Report #%s"):format(t.id),
        ("Status: %s"):format((t.status.state or "unknown"):upper()),
        ("Player: %s (%s)"):format(t.user.charName or "Unknown", t.user.steamName or "Unknown"),
        ("Claimed By: %s"):format(t.currentAdmin or "None"),
        ("Created: %s"):format(t.createdAt or "Unknown"),
        ("Accepted: %s"):format(t.acceptedAt or "N/A"),
        ("Closed: %s"):format(t.closedAt or "N/A"),
        ("Title: \"%s\""):format(t.title or TicketTitle(t.message or "", 10)),
        ("Message: %s"):format(t.message or "N/A"),
        ("History: %s"):format(history)
    }

    return table.concat(lines, "\n")
end

function TicketTitle(message, wordLimit)
    local words = {}
    local count = 0

    for word in tostring(message):gmatch("%S+") do
        count = count + 1
        if count <= wordLimit then
            words[#words + 1] = word
        end
    end

    local title = table.concat(words, " ")

    if count > wordLimit then
        title = title .. "..."
    end

    return title
end

function FormatTicketStatus(status)
    local state = (status and status.state or "unknown"):upper()

    if state == "PENDING" then
        return "[PENDING]"
    elseif state == "ACCEPTED" then
        return "[ACCEPTED]"
    elseif state == "CLOSED" then
        return "[CLOSED]"
    elseif state == "DISCONNECTED" then
        return "[DISCONNECTED]"
    end

    return "[UNKNOWN]"
end

function FormatTicketReply(ticketId, src, author, message)
    local srcText = src and ("(%s) "):format(src) or ""
    return ("[REPORT #%s] %s%s: %s"):format(
        ticketId,
        srcText,
        author or "Unknown",
        message or ""
    )
end

function BundleTicketsForNui()
    local ticketsNUI = {}

    for _, v in pairs(Tickets) do
        local t = {
            id = v.id,
            title = FirstWords(v.message or "", 8),
            status = v.status and v.status.state or "pending",
            statusColor = v.status and v.status.colour or "",
            authorId = v.user.id,
            authorName = v.user.charName,
            createdAt = v.createdAt,
            claimedBy = v.currentAdmin,
            message = v.message,
            messages = v.messages or {}
        }

        table.insert(ticketsNUI, t)
    end

    return ticketsNUI
end

function BuildTicketDetailLines(ticketId)
    ticketId = tonumber(ticketId)
    if not ticketId or not Tickets[ticketId] then
        return nil
    end

    local t = Tickets[ticketId]
    local history = (#t.historyAdmins > 0 and table.concat(t.historyAdmins, ", ")) or "None"
    local claimedBy = t.currentAdmin or "None"
    local statusText = (t.status and t.status.state or "unknown"):upper()
    local statusColor = TicketStatusColor(t.status and t.status.state)
    local replies = t.messages or {}

    local function safeText(value, fallback)
        if value == nil or value == "" then
            return fallback or "N/A"
        end
        return tostring(value)
    end

    local lines = {
        { color = {255, 215, 0}, text = ("------------ REPORT INFO [%s] ------------"):format(t.id) },
        { color = {255, 255, 255}, text = ("Name: %s | Src: %s"):format(
            safeText(t.user and t.user.charName, "Unknown"),
            safeText(t.user and t.user.id, "N/A")
        ) },
        { color = {200, 200, 255}, text = ("Steam: %s"):format(
            safeText(t.user and t.user.steamName, "Unknown")
        ) },
        { color = statusColor, text = ("Status: %s | Claimed By: %s"):format(
            statusText,
            safeText(claimedBy, "None")
        ) },
        { color = {255, 230, 160}, text = ("Title: %s"):format(
            safeText(t.title, TicketTitle(t.message or "", 10))
        ) },
        { color = {255, 255, 255}, text = ("Message: %s"):format(
            safeText(t.message, "N/A")
        ) },
        { color = {255, 210, 120}, text = ("Created: %s | Accepted: %s | Closed: %s"):format(
            safeText(t.createdAt, "Unknown"),
            safeText(t.acceptedAt, "N/A"),
            safeText(t.closedAt, "N/A")
        ) },
        { color = {255, 200, 200}, text = ("History Admins: %s"):format(history) },
    }

    if #replies > 0 then
        table.insert(lines, { color = {255, 215, 0}, text = "------------ REPLY LOG ------------" })

        for _, msg in ipairs(replies) do
            table.insert(lines, {
                color = {80, 170, 255},
                text = ("[%s] %s: %s"):format(
                    safeText(msg.time, "??:??"),
                    safeText(msg.author, "Unknown"),
                    safeText(msg.text, "")
                )
            })
        end
    end

    table.insert(lines, { color = {255, 215, 0}, text = "-----------------------------------" })

    return lines
end

function TicketStatusColor(state)
    state = tostring(state or ""):lower()

    if state == "pending" then
        return {255, 220, 120}
    elseif state == "accepted" then
        return {120, 255, 120}
    elseif state == "disconnected" then
        return {255, 170, 80}
    elseif state == "closed" then
        return {180, 180, 180}
    end

    return {255, 255, 255}
end

function BuildTicketForNUI(ticket)
    if not ticket then return nil end

    local outMessages = {}

    if type(ticket.messages) == "table" then
        for _, msg in ipairs(ticket.messages) do
            outMessages[#outMessages + 1] = {
                author = tostring(msg.author or "Unknown"),
                time = tostring(msg.time or ""),
                text = tostring(msg.text or "")
            }
        end
    end

    return {
        id = tonumber(ticket.id) or 0,
        title = tostring(ticket.title or TicketTitle(ticket.message or "", 8)),
        status = tostring((ticket.status and ticket.status.state) or "pending"),
        statusColor = tostring((ticket.status and ticket.status.colour) or ""),
        authorId = ticket.user and tonumber(ticket.user.id) or nil,
        authorName = ticket.user and tostring(ticket.user.charName or "Unknown") or "Unknown",
        createdAt = tostring(ticket.createdAt or ""),
        claimedBy = ticket.currentAdmin and tostring(ticket.currentAdmin) or nil,
        message = tostring(ticket.message or ""),
        messages = outMessages
    }
end

function BundleTicketsForNUI()
    local ticketsNUI = {}

    for _, ticket in pairs(Tickets) do
        ticketsNUI[#ticketsNUI + 1] = BuildTicketForNUI(ticket)
    end

    table.sort(ticketsNUI, function(a, b)
        return (a.id or 0) > (b.id or 0)
    end)

    return ticketsNUI
end