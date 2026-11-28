local cP = Config.permissions

RegisterNUICallback('close', function(data, cb)
    ExecuteCommand("amenu")

    cb("close")
end)

RegisterNUICallback('spectate', function(data, cb)
    local targetId = data.id

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["spectate"].command, targetId)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('revive', function(data, cb)
    local targetId = data.id

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["revive"].command, targetId)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('heal', function(data, cb)
    local targetId = data.id

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["heal"].command, targetId)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

--[[RegisterNUICallback('checkstats', function(data, cb)
    local targetId = data.id

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["checkstats"].command, targetId)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)]]

RegisterNUICallback('deletecharacter', function(data, cb)
    local targetId = data.id


    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["deletecharacter"].command, targetId)
    ExecuteCommand(commandString)
    Wait(100)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('ck', function(data, cb)
    local targetId = data.id


    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["characterkill"].command, targetId)
    ExecuteCommand(commandString)
    Wait(100)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('sendto', function(data, cb)
    local senderId = data.id
    local targetId = data.targetId

    if not senderId then
        cb({ error = 'No target selected.' })
        return
    end

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["sendto"].command, senderId, targetId)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('tp', function(data, cb)
    local targetId = data.id
    local coords = {}
    local town = nil
    local type = nil

    if data.coords then
        coords = data.coords
        type = "coords"
    elseif data.town then
        town = data.town
        type = "town"
    end

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ""

    if type == "coords" then
        commandString = ("%s %s %.2f %.2f %.2f"):format(cP["sendto"].command, targetId, coords.x, coords.y, coords.z)
    elseif type == "town"then
        commandString = ("%s %s %s"):format(cP["sendto"].command, targetId, town)
    end

    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('goto', function(data, cb)
    local targetId = data.id

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["goto"].command, targetId)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('bring', function(data, cb)
    local targetId = data.id

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["bring"].command, targetId)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('freeze', function(data, cb)
    local targetId = data.id

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    local commandString = ("%s %s"):format(cP["freeze"].command, targetId)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('giveMoney', function(data, cb)
    local targetId = data.id
    local amount = data.amount

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    if not amount then
        cb({ error = 'No amount selected.' })
        return
    end

    local commandString = ("%s %s %s"):format(cP["agivemoney"].command, targetId, amount)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId, amount)
end)

RegisterNUICallback('giveWeapons', function(data, cb)
    local targetId = data.id
    local weapon = data.item

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    if not weapon then
        cb({ error = 'No weapon selected.' })
        return
    end

    local commandString = ("%s %s %s"):format(cP["agiveweapon"].command, targetId, weapon)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId, weapon)
end)

RegisterNUICallback('giveItems', function(data, cb)
    local targetId = data.id
    local item = data.item
    local amount = data.amount

    if not targetId then
        cb({ error = 'No target selected.' })
        return
    end

    if not item then
        cb({ error = 'No item selected.' })
        return
    end

    if not amount then
        cb({ error = 'No amount selected.' })
        return
    end

    local commandString = ("%s %s %s %s"):format(cP["agiveitem"].command, targetId, item, amount)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId, item, amount)
end)

RegisterNUICallback('kill', function(data, cb)
    local targetId = data.id

    if not targetId then
        cb({ error = "No target Id." })
    end

    local commandString = ("%s %s"):format(cP["kill"].command, targetId)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId)
end)

RegisterNUICallback('kick', function(data, cb)
    local targetId = data.id
    local reason = data.reason

    if not targetId then
        cb({ error = "No target Id." })
    end

    if not reason then
        cb({ error = "No reason given." })
    end

    local commandString = ("%s %s %s"):format(cP["kick"].command, targetId, reason)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb(targetId, reason)
end)

RegisterNUICallback("awarn", function(data, cb)
    local targetId = data.id
    local reason = data.reason

    if not targetId then
        cb({error = "No Target Id."})
    end

    if not reason then
        cb({ error = "No reason given." })
    end

    local commandString = ("%s %s %s"):format(cP["warn"].command, targetId, reason)
    ExecuteCommand(commandString)
    cb(targetId, reason)
end)

RegisterNUICallback("aban", function(data, cb)
    local targetId = data.id
    local reason = data.reason
    local duration = data.duration
    local durationType = data.unit

    if not targetId then
        cb({error = "No Target Id."})
    end

    if not reason then
        cb({ error = "No reason given." })
    end

    if not duration then
        cb({ error = "No duration given." })
    end

    if not durationType then
        cb({ error = "No duration type given." })
    end

    data = {
        playerId = targetId,
        duration = duration,
        durationType = durationType,
        reason = reason
    }

    local commandString = ("%s %s %s"):format(cP["ban"].command, targetId, reason)
    ExecuteCommand(commandString)
    cb(targetId, reason, duration, durationType, reason)
end)

-- mute

-- warnings

RegisterNUICallback('announce', function(data, cb)
    local message = data.message
    if not message or message == "" then
        cb({ error = "No message given." })
        return
    end

    ExecuteCommand(("%s %s"):format(cP["announce"].command, message))
    cb("ok")
end)

RegisterNUICallback('adminalert', function(data, cb)
    local message = data.message
    if not message or message == "" then
        cb({ error = "No message given." })
        return
    end

    ExecuteCommand(("%s %s"):format(cP["adminalert"].command, message))
    cb("ok")
end)

RegisterNUICallback('showWarnings', function(data, cb)
    local targetId = data.id
    if not targetId then
        cb({ error = "No target selected." })
        return
    end

    ExecuteCommand(("%s %s"):format(cP["showdiscipline"].command, targetId))
    cb("ok")
end)

RegisterNUICallback('amute', function(data, cb)
    local targetId = tonumber(data.id)
    if not targetId then
        cb({ error = "No target selected." })
        return
    end

    local duration = tonumber(data.duration) or 30
    local reason = data.reason
    if not reason or reason == "" then reason = "No reason provided" end

    TriggerServerEvent("strp_admin:MuteSever", targetId, duration, reason)
    cb("ok")
end)

RegisterNUICallback('openTickets', function(data, cb)
    TriggerServerEvent("strp_admin:openTicketsServer")
    cb("ok")
end)

RegisterNUICallback('reviveme', function(data, cb)

    local commandString = ("%s"):format(cP["reviveme"].command)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb("reviveme")
end)

RegisterNUICallback('healme', function(data, cb)

    local commandString = ("%s"):format(cP["healme"].command)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb("healme")
end)

RegisterNUICallback('god', function(data, cb)

    local commandString = ("%s"):format(cP["god"].command)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb("god")
end)

RegisterNUICallback('noclip', function(data, cb)

    local commandString = ("%s"):format(cP["noclip"].command)
    ExecuteCommand(commandString)
    -- and so does callback response data
    cb("noclip")
end)

RegisterNetEvent("strp_admin:recieveTicketData", function(tickets)
    SendNUIMessage({
        type = "setTickets",
        tickets = tickets
    })
end)

RegisterNetEvent("strp_admin:sendPermMapNUI", function(map, role, steamName)
    SendNUIMessage({
        type = "perms",
        perms = map,
        accessLevel = role,
        myAdminName = steamName
    })
end)

RegisterNUICallback('closeAmenu', function(data, cb)
    ExecuteCommand("closeamenu")
    -- and so does callback response data
    cb("closeamenu")
end)

RegisterNUICallback('selectTicket', function(data, cb)
    local ticketId = data.id

    if not ticketId then
        cb{error = "No ticket ID"}
        return
    end

    TriggerServerEvent("strp_admin:selectedTicket", ticketId)
    cb("ok")
end)

RegisterNUICallback('claim', function(data, cb)
    local ticketId = data.id

    if not ticketId then
        cb({ error = "No ticket ID" })
        return
    end

    ExecuteCommand(("%s %s"):format(cP["acceptreport"].command, ticketId))
    cb("ok")
end)

RegisterNUICallback('closeticket', function(data, cb)
    local ticketId = data.id

    if not ticketId then
        cb({ error = "No ticketId" })
        return
    end

    ExecuteCommand(("%s %s"):format(cP["closereport"].command, ticketId))
    cb("ok")
end)

RegisterNUICallback('ticketReply', function(data, cb)
    local text = data.text

    if not text or text == "" then
        cb({ error = "No reply text" })
        return
    end

    ExecuteCommand(("%s %s"):format(cP["ticketreply"].command, text))
    cb("ok")
end)