local pendingDeletion = {}
local CONFIRM_SECONDS = 20

local pendingRestore = {} -- [adminId] = { charId, expiresAt }
local RESTORE_CONFIRM_SECONDS = 20

function IdPlayer(src, targetPlayer)
    -- Try numeric ID lookup first
    local targetId = tonumber(targetPlayer)

    if targetId then
        local p = Players[targetId]
        if p then
            ChatMessage({255, 255, 255},
                string.format("[%s] %s", tostring(targetId), p.characterName),
                src
            )
        else
            ChatMessage({255, 0, 0},
                "[SYSTEM] ^0No player found with that ID.",
                src
            )
        end
        return
    end

    -- Name-based search (min 3 chars)
    if #targetPlayer < 3 then
        ChatMessage({255, 0, 0},
            "[SYSTEM] ^0Please enter at least 3 characters for name search.",
            src
        )
        return
    end

    local searchTerm = targetPlayer:lower()
    local matches = {}

    for playerId, player in pairs(Players) do
        if player.characterName then
            local name = player.characterName:lower()
            if name:find(searchTerm, 1, true) then
                table.insert(
                    matches,
                    string.format("[%s] %s", tostring(playerId), player.characterName)
                )
            end
        end
    end

    if #matches > 0 then
        ChatMessage({200, 200, 255},
            "[SYSTEM] ^0Found players:\n^0" .. table.concat(matches, "\n^0"),
            src
        )
    else
        ChatMessage({255, 0, 0},
            "[SYSTEM] ^0No player found with that name.",
            src
        )
    end
end

local function ExpirePendingDeletion(adminId, now)
    local pending = pendingDeletion[adminId]
    if pending and pending.expiresAt <= now then
        pendingDeletion[adminId] = nil
        return nil
    end
    return pending
end

local function IsDeletionConfirmed(pending, targetId, charId, isCK)
    return pending
        and pending.charId == charId
        and pending.targetId == targetId
        and pending.isCk == isCK
end

local function SetPendingDeletion(adminId, targetId, charId, isCK)
    pendingDeletion[adminId] = {
        charId = charId,
        targetId = targetId,
        isCk = isCK,
        expiresAt = os.time() + CONFIRM_SECONDS
    }
end

local function GetDeletionText(isCK, targetId, characterName)
    if isCK then
        return {
            confirm = ("[Admin] Confirm CK for ID: %s (%s)\nType /characterkill %s again within %ds.")
                :format(targetId, characterName, targetId, CONFIRM_SECONDS),
            drop = "You have been character killed by an admin.",
            success = "[SYSTEM] ^0Character killed and deleted.",
            broadcast = ("(Character Kill) %s has been character killed."):format(characterName)
        }
    end

    return {
        confirm = ("[Admin] Confirm delete for ID: %s (%s)\nType /deletecharacter %s again within %ds.")
            :format(targetId, characterName, targetId, CONFIRM_SECONDS),
        drop = "Your character has been deleted by an admin.",
        success = "[SYSTEM] ^0Character deleted permanently.",
        broadcast = nil
    }
end

local function BuildCharacterDeletionQueries(charId, isCK)
    local queries = {
        {
            query = "DELETE FROM visn_telegram_characters WHERE character_id = @id",
            values = { id = charId }
        }
    }

    if isCK then
        queries[#queries + 1] = {
            query = "INSERT INTO history_characters SELECT * FROM characters WHERE charidentifier = @id",
            values = { id = charId }
        }
    end

    queries[#queries + 1] = {
        query = "DELETE FROM characters WHERE charidentifier = @id",
        values = { id = charId }
    }

    return queries
end

local function ExecuteCharacterDeletion(charId, isCK)
    charId = tonumber(charId)
    if not charId then
        error("ExecuteCharacterDeletion: invalid charId")
    end

    local ok = MySQL.transaction.await(BuildCharacterDeletionQueries(charId, isCK))
    if not ok then
        error(("Character deletion transaction failed for charId %s"):format(charId))
    end
end

local function PerformCharacterDeletion(targetId, adminId, charId, isCK, text)
    pendingDeletion[adminId] = nil

    DropPlayer(targetId, text.drop)
    Wait(500)

    local ok, err = pcall(function()
        ExecuteCharacterDeletion(charId, isCK)
    end)

    if not ok then
        print("^1[ERROR] Character deletion failed: " .. tostring(err) .. "^0")
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Error deleting character. Check logs.", adminId)
        return false
    end

    ChatMessage({255, 0, 0}, text.success, adminId)

    if text.broadcast then
        ChatMessage({255, 0, 0}, text.broadcast, -1)
    end

    Players[targetId] = nil
    return true
end

function DeleteCharacter(targetId, adminId, isCK, targetData, adminData)
    targetId = tonumber(targetId)
    adminId = tonumber(adminId)

    if not targetId or not adminId or not targetData then
        return false, "invalid ids or targetData"
    end

    -- Player objects store the identifier as `charId` (see Player.new); older
    -- callers / DB rows use `charIdentifier` / `charidentifier`. Accept any.
    local charId = targetData.charId
        or targetData.charIdentifier
        or targetData.charidentifier
    if not charId then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Invalid character data.", adminId)
        return false, "missing charIdentifier"
    end

    local characterName = targetData.characterName
        or targetData.charName
        or ("Character #%s"):format(charId)

    local text = GetDeletionText(isCK, targetId, characterName)
    local pending = ExpirePendingDeletion(adminId, os.time())

    if IsDeletionConfirmed(pending, targetId, charId, isCK) then
        return PerformCharacterDeletion(targetId, adminId, charId, isCK, text)
    end

    SetPendingDeletion(adminId, targetId, charId, isCK)
    ChatMessage({234, 63, 63}, text.confirm, adminId)
    return true, "confirmation required"
end

local function executeCharacterRestore(charId)
    MySQL.query.await(
        "INSERT INTO characters SELECT * FROM history_characters WHERE charidentifier = @id",
        { id = charId }
    )

    MySQL.query.await(
        "DELETE FROM history_characters WHERE charidentifier = @id",
        { id = charId }
    )
end

function RestoreCharacter(firstname, lastname, adminId)
    adminId = tonumber(adminId)
    if not adminId then return end

    -- trim input
    firstname = firstname:match("^%s*(.-)%s*$")
    lastname  = lastname:match("^%s*(.-)%s*$")

    if firstname == "" or lastname == "" then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Invalid name input.", adminId)
        return
    end

    local result = MySQL.query.await(
        "SELECT * FROM history_characters " ..
        "WHERE LOWER(firstname) LIKE LOWER(@firstname) " ..
        "AND LOWER(lastname) LIKE LOWER(@lastname)",
        {
            firstname = "%" .. firstname .. "%",
            lastname  = "%" .. lastname .. "%"
        }
    )

    if not result or #result == 0 then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0No character found with that name.", adminId)
        return
    end

    -- Multiple matches → list + abort
    if #result > 1 then
        for _, data in pairs(result) do
            ChatMessage(
                {255, 255, 0},
                string.format(
                    "[SYSTEM] ^0Found character: %s %s (ID: %s)",
                    data.firstname,
                    data.lastname,
                    data.charidentifier
                ),
                adminId
            )
        end

        ChatMessage(
            {255, 0, 0},
            "[SYSTEM] ^0Multiple characters found. Please refine your search or restore by ID.",
            adminId
        )
        return
    end

    local charId = result[1].charidentifier
    local now = os.time()

    -- Expire old pending restore
    local pending = pendingRestore[adminId]
    if pending and pending.expiresAt <= now then
        pendingRestore[adminId] = nil
        pending = nil
    end

    -- Second confirmation
    if pending and pending.charId == charId then
        pendingRestore[adminId] = nil

        local ok, err = pcall(function()
            executeCharacterRestore(charId)
        end)

        if not ok then
            print("^1[ERROR] Character restore failed: " .. tostring(err) .. "^0")
            ChatMessage(
                {255, 0, 0},
                "[SYSTEM] ^0Error restoring character. Check server logs.",
                adminId
            )
            return
        end

        ChatMessage(
            {255, 0, 0},
            string.format("[ADMIN] Character %s %s (ID: %s) restored successfully.",
                result[1].firstname,
                result[1].lastname,
                charId
            ),
            adminId
        )
        return
    end

    -- First confirmation
    pendingRestore[adminId] = {
        charId = charId,
        expiresAt = now + RESTORE_CONFIRM_SECONDS
    }

    ChatMessage(
        {234, 63, 63},
        string.format(
            "[Admin] You are about to restore character: %s %s (ID: %s)\nType /restorecharacter %s %s again within %ds to confirm.",
            result[1].firstname,
            result[1].lastname,
            charId,
            firstname,
            lastname,
            RESTORE_CONFIRM_SECONDS
        ),
        adminId
    )
end

function PlayerLookUp(firstname, lastname, adminId)
    adminId = tonumber(adminId)
    if not adminId then return end

    -- trim input
    firstname = (firstname or ""):match("^%s*(.-)%s*$")
    lastname  = (lastname  or ""):match("^%s*(.-)%s*$")

    if firstname == "" or lastname == "" then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Invalid name input.", adminId)
        return
    end

    -- EXACT match first
    local exact = MySQL.query.await(
        "SELECT * FROM characters " ..
        "WHERE LOWER(firstname) = LOWER(@firstname) " ..
        "AND LOWER(lastname) = LOWER(@lastname) " ..
        "LIMIT 2",
        { firstname = firstname, lastname = lastname }
    )

    local data = nil

    if exact and #exact == 1 then
        data = exact[1]
    else
        -- FUZZY fallback
        local fuzzy = MySQL.query.await(
            "SELECT charidentifier, firstname, lastname " ..
            "FROM characters " ..
            "WHERE LOWER(firstname) LIKE LOWER(@firstname) " ..
            "AND LOWER(lastname) LIKE LOWER(@lastname) " ..
            "LIMIT 10",
            { firstname = "%" .. firstname .. "%", lastname = "%" .. lastname .. "%" }
        )

        if not fuzzy or #fuzzy == 0 then
            ChatMessage({255, 0, 0}, "[SYSTEM] ^0No characters found matching that name.", adminId)
            return
        end

        ChatMessage({255, 255, 0}, "[SYSTEM] ^0Multiple or partial matches found:", adminId)
        for _, c in ipairs(fuzzy) do
            ChatMessage(
                {200, 200, 255},
                string.format(" - %s %s (ID: %s)", c.firstname, c.lastname, c.charidentifier),
                adminId
            )
        end
        ChatMessage({255, 255, 0}, "[SYSTEM] ^0Refine your search or use the character ID.", adminId)
        return
    end

    -- Build normalized Data table (your requested shape)
    local Data = {
        playerId       = data.playerId or "N/A",
        steamName      = data.steamName or (GetPlayerName(tonumber(data.playerId) or -1) or "Unknown"),
        steamId        = data.identifier or "Unknown",

        characterName  = data.characterName
            or (string.format("%s %s", data.firstname or "", data.lastname or "")):gsub("%s+", " "):match("^%s*(.-)%s*$"),

        isDonator      = data.isDonator or false,
        donatorRole    = data.donatorRole or "None",

        job            = data.job or "Unemployed",
        jobGrade       = data.jobGrade or 0,

        coords         = data.coords or "N/A",

        charIdentifier = data.charIdentifier or data.charidentifier,
        identifier     = data.identifier or "Unknown",

        invMoney       = tonumber(data.invMoney or data.money) or 0,
        bankData       = data.bankData or {},

        hours          = tonumber(data.hours) or 0,
        lastLogin      = data.lastLogin or data.LastLogin or "N/A",
    }

    -- Display in stable, readable order
    ChatMessage({200, 255, 200},
        string.format("[SYSTEM] ^0Exact match found: %s (ID: %s)", Data.characterName, tostring(Data.charIdentifier)),
        adminId
    )

    local displayOrder = {
        { key = "playerId",       label = "Player ID" },
        { key = "steamName",      label = "Steam Name" },
        { key = "steamId",        label = "Steam ID" },
        { key = "characterName",  label = "Character" },
        { key = "job",            label = "Job" },
        { key = "jobGrade",       label = "Job Grade" },
        { key = "isDonator",      label = "Donator" },
        { key = "donatorRole",    label = "Donator Role" },
        { key = "invMoney",       label = "Inventory Money" },
        { key = "hours",          label = "Hours Played" },
        { key = "lastLogin",      label = "Last Login" },
        { key = "charIdentifier", label = "Char Identifier" },
        { key = "identifier",     label = "Identifier" },
        { key = "coords",         label = "Coords" },
    }

    for _, entry in ipairs(displayOrder) do
        local value = Data[entry.key]
        if type(value) == "boolean" then
            value = value and "Yes" or "No"
        end

        -- avoid dumping huge tables into chat
        if type(value) == "table" then
            value = "(table)"
        end

        ChatMessage(
            {200, 200, 255},
            string.format("^0%s: %s | ", entry.label, tostring(value)),
            adminId
        )
    end
end

function CheckJob(adminId, job)
    adminId = tostring(adminId)
    if type(job) ~= "string" then
        ChatMessage({255, 0, 0}, "[SYSTEM] ^0Invalid job specified.", adminId)
        return
    end

    local query = MySQL.query.await(
        "SELECT steamname, firstname, lastname FROM `characters` " ..
        "WHERE LOWER(job) LIKE LOWER(@job) ",
        {job = "%" .. job .. "%"}
    )
    if not query or #query == 0 then
        ChatMessage({255, 0, 0}, string.format("[SYSTEM] ^0No characters found with job: %s", job), adminId)
        return
    end

    local message = ""
    for _, players in ipairs(query) do
        local steamName = players.steamname or "Unknown"
        local firstName = players.firstname or "Unknown"
        local lastName = players.lastname or "Unknown"

        message = message .. string.format("%s %s - (%s)\n", firstName, lastName, steamName)
    end

    ChatMessage({255, 0, 0}, string.format("[%s]\n^0%s", job:upper(), message), adminId)
end

function DisplayAdmin(target)
    target = tonumber(target)
    if not target then return end

    local viewer = Admins[target] -- the admin running /admins (or nil)
    local canSeeHidden = viewer and (viewer.number or math.huge) <= 5 -- Senior Admin+

    local list = {}

    for _, admin in pairs(Admins) do
        if canSeeHidden or not admin.isHidden then
            table.insert(list, admin)
        end
    end

    table.sort(list, function(a, b)
        if a.number == b.number then
            return (a.steamName or "") < (b.steamName or "")
        end
        return a.number < b.number
    end)

    if #list == 0 then
        ChatMessage(
            {0, 255, 0},
            "[Admin] \n^0No Admins online currently.\nPlease open a Discord ticket for assistance.",
            target
        )
        return
    end

    for _, admin in ipairs(list) do
        local status = "^2Visible^0"
        if admin.isHidden then
            status = "^1Hidden^0"
        end

        local line
        if canSeeHidden then
            line = string.format(
                "^2Online^7 - ^7%s^0 %s (ID: %s) ^7[%s^7]^0",
                tostring(admin.rank or "Admin"),
                tostring(admin.steamName or "Unknown"),
                tostring(admin.playerId or "?"),
                status
            )
        else
            line = string.format(
                "^2Online^7 - ^7%s^0 %s (ID: %s) ^2 - Online^0",
                tostring(admin.rank or "Admin"),
                tostring(admin.steamName or "Unknown"),
                tostring(admin.playerId or "?")
            )
        end

        ChatMessage(admin.color or {255, 255, 255}, line, target)
    end
end

function JsonHelper(data, mode)
    if mode == "encode" then
        if type(data) ~= "table" then
            return "{}"
        end
        return json.encode(data)
    end

    if mode == "decode" then
        if type(data) ~= "string" or data == "" then
            return {}
        end

        local decoded = json.decode(data)
        return type(decoded) == "table" and decoded or {}
    end

    return {}
end


function GetSteamIdentifier(src)
    if not src then return nil end

    for _, identifier in ipairs(GetPlayerIdentifiers(src)) do
        if identifier:sub(1, 6) == "steam:" then
            return identifier
        end
    end

    return nil
end

function CleanDiscordId(identifier)
    identifier = tostring(identifier or "")
    return identifier:gsub("^discord:", "")
end

function BuildNamePayload(src)
    local p = Players[src]
    if not p then return end

    local a = Admins[src] or {}
    local isMask = p.isMaskActive

    local payload = {
        name = p.charName,
        id = p.id,
        maskedname = p.customMaskId and isMask or false,
        aliasname = false,
        adminame = a.steamName or false,
        hide = a.hideName or false,
    }

    return payload
end

function SyncPlayer(src)
    local payload = BuildNamePayload(src)
    if payload then
        TriggerClientEvent("nameplates:updatePlayer", -1, src, payload)
    end
end