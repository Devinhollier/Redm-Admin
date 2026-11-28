local Core = exports.vorp_core:GetCore()

Players = {}
Player = {}
Player.__index = Player
local K_DISCORD_API = exports['k-discord-int']:initiate()


---@class Player
---@field id integer
---@field steamId string
---@field steamName string
---@field charId string
---@field group string
---@field isDonator boolean
---@field money integer
---@field discordId string
---@field LastLogin string
---@field job string
---@field jobGrade integer
---@field charName string
---@field bank table
---@field bans table
---@field warnings table
---@field jail table
---@return self table


local function SafeQuery(query, params)
    local ok, result = pcall(function()
        return MySQL.query.await(query, params)
    end)

    if not ok then
        print("[DB ERROR]", result)
        return {}
    end

    if type(result) ~= "table" then
        return {}
    end

    return result
end

function Player.new(src)
    if Players[src] then
        return false, "Player already exists"
    end

    DebugPrint("Creating Player object for playerId:", src)

    local self = setmetatable({}, Player)

    local user = Core.getUser(src)
    if not user then
        return false, "User not found"
    end

    local char = user.getUsedCharacter
    if not char then
        return false, "Character not found"
    end

    self.id       = src
    self.steamId   = GetPlayerIdentifierByType(src, "steam") or ""
    self.license = GetPlayerIdentifierByType(src, "license") or ""
    self.steamName = GetPlayerName(src) or ""
    self.ip = GetPlayerEndpoint(src)
    self.discordId = CleanDiscordId(GetPlayerIdentifierByType(src, "discord"))
    EnsurePlayerHasRecord(self.steamId, self.license, self.steamName, self.ip, self.discordId)

    self.charId   = char.charIdentifier
    self.charName = (char.firstname or "") .. " " .. (char.lastname or "")
    self.money    = char.money or 0
    self.job      = char.job or "unemployed"
    self.jobGrade = char.jobGrade or 0

    -- Characters table
    local rows = SafeQuery(
        "SELECT * FROM characters WHERE charIdentifier = ?",
        { self.charId }
    )

    local row = rows[1] or {}
    self.LastLogin = FormatDate(row.LastLogin) or ""
    self.aliasInQueue = row.alias_in_queue or nil
    self.customMaskId = row.custom_mask_id or nil
    self.isMaskActive = false
    self.aliasGranted = row.alias_granted or 0
    self.isAliasActive = false
    self.playtimeSeconds = row.seconds_played or 0

    -- Bank
    rows = SafeQuery(
        "SELECT * FROM bank_users WHERE identifier = ?",
        { self.charId }
    )

    row = rows[1] or {}
    self.bank = DecodeJson(row.bank) or {}

    -- Admin table
    rows = SafeQuery(
        "SELECT * FROM strp_admin WHERE steam_id  = ?",
        { self.steamId }
    )

    row = rows[1] or {}
    self.ban          = DecodeJson(row.ban) or {}
    self.warns        = DecodeJson(row.warns) or {}
    self.historyWarns = DecodeJson(row.warn_history) or {}
    self.historyBans  = DecodeJson(row.ban_history) or {}
    self.jail         = DecodeJson(row.jail) or {}
    self.isfrozen = false

    -- Discord roles (non-fatal)
    local success, discordRoleIDs = pcall(function()
        return K_DISCORD_API.GetPlayerDiscordRoles(src)
    end)

    if not success or type(discordRoleIDs) ~= "table" then
        DebugPrint("Discord roles unavailable for:", src)
        discordRoleIDs = {}
    end

    local bestRole

    for _, roleId in ipairs(discordRoleIDs) do
        roleId = tostring(roleId)
        local cfg = Config.donatorRoles[roleId]

        if cfg and (not bestRole or cfg.number < bestRole.number) then
            bestRole = cfg
        end

        if roleId == Config.testerRole then
            self.isTester = true
            DebugPrint("USER IS A TESTER.")
        else
            self.isTester = false
            DebugPrint("USER IS NOT A TESTER.")
        end
    end

    self.group     = bestRole and bestRole.name or "user"
    self.isDonator = bestRole ~= nil

    -- Best-effort Discord username. k-discord-int builds vary, so probe the
    -- likely export names and fall back to the account name if none answer.
    local dName
    local okName, resName = pcall(function()
        if type(K_DISCORD_API.GetPlayerDiscordName) == "function" then
            return K_DISCORD_API.GetPlayerDiscordName(src)
        elseif type(K_DISCORD_API.GetDiscordName) == "function" then
            return K_DISCORD_API.GetDiscordName(src)
        elseif type(K_DISCORD_API.getPlayerDiscordName) == "function" then
            return K_DISCORD_API.getPlayerDiscordName(src)
        end
    end)
    if okName and type(resName) == "string" and resName ~= "" then
        dName = resName
    end
    self.discordName = dName or self.steamName

    Players[src] = self

    DebugPrint("Player object created:", src)

    return true
end

function Player:AccumTime(seconds)
    seconds = tonumber(seconds) or 0
    if seconds <= 0 then return end

    self.playtimeSeconds = (tonumber(self.playtimeSeconds) or 0) + seconds
end

function Player:GetPlaytimeHours()
    return math.floor((tonumber(self.playtimeSeconds) or 0) / 3600)
end

function Player:GetPlaytimeHoursDecimal()
    return (tonumber(self.playtimeSeconds) or 0) / 3600
end
function Player:SaveTime()
    local charId = self.charId
    local seconds = tonumber(self.playtimeSeconds) or 0

    exports.oxmysql:execute(
        "UPDATE characters SET seconds_played = ? WHERE charIdentifier = ?",
        {seconds, charId},
        function(result)
            local affectedRows = 0

            if type(result) == "table" then
                affectedRows = result.affectedRows or result.changedRows or 0
            elseif type(result) == "number" then
                affectedRows = result
            end

            if affectedRows > 0 then
                DebugPrint("Playtime saved for charId:", charId, "Seconds:", seconds)
            else
                DebugPrint("Failed to save playtime for charId:", charId, "Result:", json.encode(result))
            end
        end
    )
end

function Player:GrantAlias()
    if self.aliasGranted == 1 then
        return false, "This player has already has an unused alias token.", "You already have an unused alias token."
    end

    self.aliasGranted = 1

    exports.oxmysql:execute(
        [[
        UPDATE characters
        SET
            alias_granted = 1
        WHERE charidentifier = ?
        ]],
        {self.charId},
        function(affectedRows)
            if affectedRows and affectedRows > 0 then
                return true, "Player has succesfully been granted an alias token.", "You have been granted an alias token"
            else
                return false, "Alias was unsucessful with a Database failure.", "The system was unable to allocate you an alias, attending admin has been notified."
            end
        end
    )
end

function Player:SetAlias(alias)
    if #alias > 32 then
        return false, "^1Alias too long. Max 32 characters (including white spaces)"
    end

    self.aliasInQueue = alias
    return true, "You have set your alias, use /alias to toggle it on and off."
end

function Player:ToggleAlias()
    local firstName, lastName = self.aliasInQueue:match("^(.*)%s+(%S+)$")

    if not firstName then
        firstName = self.aliasInQueue
        lastName = ""
    end

    local oldFirst, oldLast = self.charName:match("^(.*)%s+(%S+)$")

    local user = Core.getUser(self.id)
    if not user then
        return false, "Unable to find VORP user object."
    end

    local char = user.getUsedCharacter

    char.setFirstname(firstName)
    char.setLastname(lastName)

    self.aliasInQueue = oldFirst .. ' ' .. oldLast

    exports.oxmysql:execute(
        [[
        UPDATE characters
        SET
            firstname = ?, lastname = ?, alias_in_queue = ?
        WHERE charidentifier = ?
        ]],
        {firstName, lastName, self.aliasInQueue},
        function(affectedRows)
            if affectedRows and affectedRows > 0 then
                self.isAliasActive = not self.isAliasActive
                local isActive = "Active" and self.isAliasActive or "Inactive"
                return true, ("Alias is %s"):format(isActive)
            else
                return false, "System experienced an error trying to assign your alias, please open a support ticket."
            end
        end
    )
end

function Player:SetMaskId(customMaskId)
    local charId = self.charId
    local maskedName = "Stranger " .. customMaskId

    exports.oxmysql:execute(
        "SELECT charidentifier FROM characters WHERE custom_mask_id = ? AND charidentifier != ?",
        {maskedName, charId},
        function(duplicateCheck)
            if duplicateCheck and #duplicateCheck > 0 then
                return false, "(Bandana/Mask) \n This mask ID is already in use."
            end

        exports.oxmysql:execute(
            "UPDATE characters SET custom_mask_id = ? WHERE charidentifier = ?",
            {maskedName, charId},
            function(result)
                if result and result.affectedRows and result.affectedRows > 0 then
                    if self.isMaskActive then
                        self.customMaskId = maskedName
                        SyncPlayer(self.id)
                       return true, "(Bandana/Mask)\n Your mask identity has been updated to: " .. maskedName
                    else
                        return true, "(Bandana/Mask\n Custom Mask ID set to: " .. maskedName
                    end
                else
                    return false, "(Bandana/Mask\n Failed to save custom mask ID.)"
                end
            end
        )
        end
    )
end

function Player:ToggleMask(value)
    if value then
        if not self.customMaskId then
            self.customMaskId = "Strange " .. tostring(math.random(10000, 99999))
        end
        self.isMaskActive = true
        SyncPlayer(self.id)
        return "(Bandana/Mask)\n You are currently hiding your identity as " .. self.customMaskId .. "."
    else
        self.isMaskActive = false
        SyncPlayer(self.id)
        return "You have removed your mask, revealing your identity."
    end
end

function Player:IsTester()
    return self.IsTester or false
end

function Player:freeze()
    self.isfrozen = not self.isfrozen
    return self.isfrozen
end

function Player:ReadInfo()
    if getmetatable(self) ~= Player then
        return nil, "Invalid player instance"
    end

    local adminObj = Admins and Admins[self.id] or nil

    return {
        id = self.id,
        steamId = self.steamId,
        steamName = self.steamName,
        license = self.license,
        ip = self.ip,
        charId = self.charId,
        charName = self.charName,
        discordName = self.discordName,

        -- existing
        group = self.group,
        isDonator = self.isDonator,
        money = self.money,
        discordId = self.discordId,
        LastLogin = self.LastLogin,
        job = self.job,
        jobGrade = self.jobGrade,
        bank = self.bank,
        ban = self.ban,
        warns = self.warns,
        historyWarns = self.historyWarns,
        historyBans = self.historyBans,
        isAdmin = adminObj ~= nil,

        -- (optional but useful for UI badges)
        adminRoleName = adminObj and adminObj.roleName or nil,
        adminRank     = adminObj and adminObj.rank or nil,
        adminNumber   = adminObj and adminObj.number or nil,
        adminColor    = adminObj and adminObj.color or nil,
        adminOnDuty   = adminObj and adminObj.isOnDuty or false,
        adminHidden   = adminObj and adminObj.isHidden or false,
    }
end

function BundlePlayersForNUI()
    local t = {}

    for _, v in pairs(Players) do
        table.insert(t, v:ReadInfo())
    end

    return t
end

function Player:warn(warnData)
    if getmetatable(self) ~= Player then
        return false, nil, nil, "Invalid player instance"
    end

    if type(self.warns) ~= "table" then
        self.warns = {}
    end

    local threshold = tonumber(Config.warns.autoBanThreshold) or 3
    if threshold <= 0 then
        threshold = 3
    end

    table.insert(self.warns, warnData)

    local shouldAutoBan = Config.warns.autoBan == true and #self.warns >= threshold
    return shouldAutoBan, self.warns, self.steamId
end

function Player:checkWarnExpired()
    local altered = false
    local now = os.time()

    if type(self.warns) ~= "table" then
        self.warns = {}
    end

    if type(self.historyWarns) ~= "table" then
        self.historyWarns = {}
    end

    for i = #self.warns, 1, -1 do
        local v = self.warns[i]
        if v and v.dates and v.dates.endTime and now >= v.dates.endTime then
            table.insert(self.historyWarns, v)
            table.remove(self.warns, i)
            altered = true
        end
    end

    if altered then
        UpdateExpiredWarnings(self.steamId, self.warns, self.historyWarns)
    end
end

function Player:checkStats(adminSrc)
    adminSrc = tonumber(adminSrc)
    if not adminSrc then return end

    local function safe(v)
        if v == nil or v == "" then return "N/A" end
        return tostring(v)
    end

    local function jsonCount(t)
        if type(t) ~= "table" then return 0 end
        local c = 0
        for _ in pairs(t) do c = c + 1 end
        return c
    end

    local function remainingFromEndTime(endTime)
        endTime = tonumber(endTime)
        if not endTime then
            return "N/A"
        end

        local now = os.time()
        local remaining = endTime - now
        return FormatRemainingTime(remaining)
    end

    -- =========================
    -- HEADER
    -- =========================
    ChatMessage({255,255,0},
        ("========== PLAYER INFO [%s] =========="):format(self.id),
        adminSrc
    )

    -- =========================
    -- BASIC INFO
    -- =========================
    ChatMessage({255,255,255},
        ("Name: %s | CharID: %s"):format(safe(self.charName), safe(self.charId)),
        adminSrc
    )

    ChatMessage({255,255,255},
        ("Steam: %s | Discord: %s"):format(safe(self.steamName), safe(self.discordId)),
        adminSrc
    )

    ChatMessage({255,255,255},
        ("Last Login: %s"):format(safe(self.LastLogin)),
        adminSrc
    )

    ChatMessage({255, 255, 255},
        ("Playtime: %s hours"):format(self:GetPlaytimeHoursDecimal()),
        adminSrc
    )

    -- =========================
    -- ECONOMY
    -- =========================
    ChatMessage({200,255,200},
        ("Money: $%s | Bank Accounts: %s"):format(
            safe(self.money),
            jsonCount(self.bank)
        ),
        adminSrc
    )

    -- =========================
    -- JOB
    -- =========================
    ChatMessage({200,200,255},
        ("Job: %s | Grade: %s"):format(
            safe(self.job),
            safe(self.jobGrade)
        ),
        adminSrc
    )

    -- =========================
    -- ADMIN / STATUS
    -- =========================
    ChatMessage({255,200,200},
        ("Group: %s | Donator: %s"):format(
            safe(self.group),
            tostring(self.isDonator)
        ),
        adminSrc
    )

    local hasBan = (type(self.ban) == "table" and next(self.ban) ~= nil) and 1 or 0

    ChatMessage({255,200,200},
        ("Bans: %s | Warnings: %s | Jail: %s"):format(
            hasBan,
            jsonCount(self.warns),
            jsonCount(self.jail)
        ),
        adminSrc
    )

    -- =========================
    -- ACTIVE BAN DETAILS
    -- =========================
    if hasBan == 1 then
        local banReason = safe(self.ban.reason)
        local banAdmin = safe(self.ban.adminName)
        local banCreated = safe(self.ban.createdAt)
        local banRemaining = "N/A"

        if self.ban.dates and self.ban.dates.endTime then
            banRemaining = remainingFromEndTime(self.ban.dates.endTime)
        end

        ChatMessage({255,120,120},
            ("Active Ban | By: %s | Reason: %s"):format(banAdmin, banReason),
            adminSrc
        )

        ChatMessage({255,120,120},
            ("Ban Created: %s | Remaining: %s"):format(banCreated, banRemaining),
            adminSrc
        )
    else
        ChatMessage({120,255,120},
            "Active Ban: None",
            adminSrc
        )
    end

    -- =========================
    -- WARNING DETAILS
    -- =========================
    if type(self.warns) == "table" and #self.warns > 0 then
        ChatMessage({255,180,80},
            "---------- ACTIVE WARNINGS ----------",
            adminSrc
        )

        for i, warn in ipairs(self.warns) do
            local warnId = safe(warn.id or i)
            local warnReason = safe(warn.reason)
            local warnAdmin = safe(warn.adminName)
            local warnCreated = safe(warn.createdAt)
            local warnRemaining = "N/A"

            if warn.dates and warn.dates.endTime then
                warnRemaining = remainingFromEndTime(warn.dates.endTime)
            end

            ChatMessage({255,180,80},
                ("Warn #%s | By: %s | Remaining: %s"):format(
                    warnId,
                    warnAdmin,
                    warnRemaining
                ),
                adminSrc
            )

            ChatMessage({255,180,80},
                ("Created: %s | Reason: %s"):format(
                    warnCreated,
                    warnReason
                ),
                adminSrc
            )
        end
    else
        ChatMessage({120,255,120},
            "Active Warnings: None",
            adminSrc
        )
    end

    -- =========================
    -- FOOTER
    -- =========================
    ChatMessage({255,255,0},
        "======================================",
        adminSrc
    )
end

function CheckOfflineStats()
    
end

function Player:IsDonator()
    if getmetatable(self) ~= Player then
        return false, "Invalid player instance"
    end

    return self.isDonator == true, self.group
end

function Player:updateDetails(data)
    if getmetatable(self) ~= Player then
        return false, "Invalid player instance"
    end

    for key, value in pairs(data) do
        if self[key] ~= nil then
            self[key] = value
        end
    end

    return true
end

function Player:remove()
    Players[self.id] = nil
end

function GetAdminCharName(src)
    return (Players[src] and Players[src].charName) or "Unknown"
end

function Player.ResolveTarget(src, target)
    local targetId = tonumber(target)
    DebugPrint("Resolving target:", target, "->", targetId)
    if not targetId then
        ChatMessage({255, 0, 0}, "[SYSTEM] Invalid target ID.", src)
        return nil
    end
    DebugPrint("Checking if player exists for ID:", targetId, "Name:", GetPlayerName(targetId))
    if not GetPlayerName(targetId) then
        ChatMessage({255, 0, 0}, "[SYSTEM] Target is not online.", src)
        return nil
    end
    DebugPrint("Fetching player data for target ID:", targetId)
    local targetData = Players[targetId]
    if not targetData then
        ChatMessage({255, 0, 0}, "[SYSTEM] Target not found in Players registry.", src)
        return nil
    end
    DebugPrint("Target resolved successfully:", targetId, targetData.charName)
    return targetId, targetData
end

function ResolveStatsByNameOrSource(input, src, cb)
    input = Trim(tostring(input or ""))
    input = input:gsub("%s+", " ")

    if input == "" then
        cb(nil, "[SYSTEM] ^0No input provided.")
        return
    end

    -- =========================
    -- TRY SOURCE ID FIRST
    -- =========================
    local srcId = tonumber(input)
    if srcId then
        local v = Players[srcId]
        if v then
            cb({
                source = v.id,
                charName = v.charName or "",
                steamName = v.steamName or "",
                steamId = v.steamId or "",
                online = true,
                playerObj = v
            })
            return
        end

        cb(nil, ("[SYSTEM] ^0No online player found with Player ID %s."):format(input))
        return
    end

    -- =========================
    -- REQUIRE FULL NAME
    -- =========================
    local firstName, lastName = input:match("^(%S+)%s+(.+)$")
    if not firstName or not lastName then
        cb(nil, "[SYSTEM] ^0Please enter a valid Player ID or full character name.")
        return
    end

    -- =========================
    -- CHECK ONLINE PLAYERS FIRST
    -- =========================
    local lowered = input:lower()
    for _, v in pairs(Players) do
        if v.charName and v.charName:lower() == lowered then
            cb({
                source = v.id,
                charName = v.charName or "",
                steamName = v.steamName or "",
                steamId = v.steamId or "",
                job = v.job,
                grade = v.jobgrade,
                money = v.money,
                lastLogin = FormatDate(v.LastLogin),
                online = true,
                playerObj = v
            })
            return
        end
    end

    -- =========================
    -- EXACT DB MATCH
    -- =========================
    exports.oxmysql:execute([[
        SELECT *
        FROM characters
        WHERE LOWER(firstname) = LOWER(?) AND LOWER(lastname) = LOWER(?)
        LIMIT 1
    ]], { firstName, lastName }, function(result)
        if result and result[1] then
            local row = result[1]

            cb({
                source = nil,
                charName = ((row.firstname or "") .. " " .. (row.lastname or "")):gsub("^%s+", ""):gsub("%s+$", ""),
                steamName = row.steamname or "",
                steamId = row.identifier or "",
                job = row.job,
                grade = row.jobgrade,
                money = row.money,
                lastLogin = FormatDate(row.LastLogin),
                online = false,
                playerObj = nil
            })
            return
        end

        -- =========================
        -- FALLBACK SUGGESTIONS
        -- =========================
        local fullLike = "%" .. input .. "%"

        exports.oxmysql:execute([[
            SELECT *
            FROM characters
            WHERE LOWER(CONCAT(firstname, ' ', lastname)) LIKE LOWER(?)
            LIMIT 5
        ]], { fullLike }, function(suggestions)
            if not suggestions or #suggestions == 0 then
                ChatMessage(
                    {255, 0, 0},
                    ("[SYSTEM] ^0No character found for '%s'."):format(input),
                    src
                )
                cb(nil)
                return
            end

            ChatMessage(
                {255, 200, 0},
                ("[SYSTEM] ^0No exact character found for '%s'. Did you mean:"):format(input),
                src
            )

            for _, row in ipairs(suggestions) do
                local fullName = ((row.firstname or "") .. " " .. (row.lastname or ""))
                    :gsub("^%s+", "")
                    :gsub("%s+$", "")

                ChatMessage(
                    {255, 255, 255},
                    ("[SYSTEM] ^0- %s"):format(fullName ~= "" and fullName or "Unknown"),
                    src
                )
            end

            ChatMessage(
                {255, 200, 0},
                "[SYSTEM] ^0Please rerun the command with the correct first and last name.",
                src
            )

            cb(nil)
        end)
    end)
end

function PrintOfflineStats(targetData, adminSrc)
    local function safe(v)
        if v == nil or v == "" then return "N/A" end
        return tostring(v)
    end

    local function decodeTable(v)
        local t = DecodeJson(v)
        return type(t) == "table" and t or {}
    end

    local function jsonCount(t)
        if type(t) ~= "table" then return 0 end
        local c = 0
        for _ in pairs(t) do c = c + 1 end
        return c
    end

    local function remainingFromEndTime(endTime)
        endTime = tonumber(endTime)
        if not endTime then
            return "N/A"
        end

        local now = os.time()
        local remaining = endTime - now
        return FormatRemainingTime(remaining)
    end

    exports.oxmysql:execute([[
        SELECT steam_id, warns, warn_history, ban, ban_history, jail
        FROM strp_admin
        WHERE steam_id = ?
        LIMIT 1
    ]], { targetData.steamId }, function(result)
        local row = result and result[1]

        local warns = {}
        local ban = {}
        local jail = {}

        if row then
            warns = decodeTable(row.warns)
            ban = decodeTable(row.ban)
            jail = decodeTable(row.jail)
        end

        local hasBan = (type(ban) == "table" and next(ban) ~= nil) and 1 or 0

        ChatMessage({255,255,0},
            ("========== PLAYER INFO [OFFLINE] =========="),
            adminSrc
        )

        ChatMessage({255,255,255},
            ("Name: %s"):format(safe(targetData.charName)),
            adminSrc
        )

        ChatMessage({255,255,255},
            ("Steam: %s | Steam ID: %s"):format(
                safe(targetData.steamName),
                safe(targetData.steamId)
            ),
            adminSrc
        )

        ChatMessage({255,255,255},
            ("Job: %s | Job Grade: %s"):format(
                safe(targetData.job),
                safe(targetData.grade)
            ),
            adminSrc
        )

        ChatMessage({255,255,255},
            ("Money: %s | Last Login: %s"):format(
                safe(targetData.money),
                safe(targetData.lastLogin)
            ),
            adminSrc
        )

        ChatMessage({200,200,255},
            "Status: Offline",
            adminSrc
        )

        ChatMessage({255,200,200},
            ("Bans: %s | Warnings: %s | Jail: %s"):format(
                hasBan,
                jsonCount(warns),
                jsonCount(jail)
            ),
            adminSrc
        )

        if hasBan == 1 then
            local banReason = safe(ban.reason)
            local banAdmin = safe(ban.adminName)
            local banCreated = safe(ban.createdAt)
            local banRemaining = "N/A"

            if ban.dates and ban.dates.endTime then
                banRemaining = remainingFromEndTime(ban.dates.endTime)
            end

            ChatMessage({255,120,120},
                ("Active Ban | By: %s | Reason: %s"):format(banAdmin, banReason),
                adminSrc
            )

            ChatMessage({255,120,120},
                ("Ban Created: %s | Remaining: %s"):format(banCreated, banRemaining),
                adminSrc
            )
        else
            ChatMessage({120,255,120},
                "Active Ban: None",
                adminSrc
            )
        end

        if type(warns) == "table" and #warns > 0 then
            ChatMessage({255,180,80},
                "---------- ACTIVE WARNINGS ----------",
                adminSrc
            )

            for i, warn in ipairs(warns) do
                local warnId = safe(warn.id or i)
                local warnReason = safe(warn.reason)
                local warnAdmin = safe(warn.adminName)
                local warnCreated = safe(warn.createdAt)
                local warnRemaining = "N/A"

                if warn.dates and warn.dates.endTime then
                    warnRemaining = remainingFromEndTime(warn.dates.endTime)
                end

                ChatMessage({255,180,80},
                    ("Warn #%s | By: %s | Remaining: %s"):format(
                        warnId,
                        warnAdmin,
                        warnRemaining
                    ),
                    adminSrc
                )

                ChatMessage({255,180,80},
                    ("Created: %s | Reason: %s"):format(
                        warnCreated,
                        warnReason
                    ),
                    adminSrc
                )
            end
        else
            ChatMessage({120,255,120},
                "Active Warnings: None",
                adminSrc
            )
        end

        ChatMessage({255,255,0},
            "======================================",
            adminSrc
        )
    end)
end

function Player:addMoney(amount)
    self.money = self.money + amount
    local user = Core.getUser(self.id)
    local character = user.getUsedCharacter
    character.addCurrency(0, amount) -- 0 for money, 1 for gold
    return true
end

-- Polling Player Details Changeing (No event for Money)
AddEventHandler("vorp:playerJobChange", function(targetId, newjob, oldjob, adminSrc)
    if Players[targetId] then
        Players[targetId].job = newjob
    end

    if adminSrc then
        local adminName = GetAdminCharName(adminSrc)
        ChatMessage({255,255,255}, string.format("Job changed to %s by Admin %s", newjob, adminName), targetId)

        local playerName = Players[targetId] and Players[targetId].charName or "Unknown"
        ChatMessage({255,255,255}, string.format("You changed %s's job to %s from %s", playerName, newjob, oldjob), adminSrc)
        return
    end

    ChatMessage({255,255,255}, string.format("Your job has been changed to %s", newjob), targetId)
end)

AddEventHandler("vorp:playerJobGradeChange", function(targetId, newjobgrade, oldjobgrade, adminSrc)
    if Players[targetId] then
        Players[targetId].jobGrade = newjobgrade
    end

    if adminSrc then
        local adminName = GetAdminCharName(adminSrc)
        ChatMessage({255,255,255}, string.format("Job Grade changed to %s by Admin %s", newjobgrade, adminName), targetId)

        local playerName = Players[targetId] and Players[targetId].charName or "Unknown"
        ChatMessage({255,255,255}, string.format("You changed %s's job grade to %s from %s", playerName, newjobgrade, oldjobgrade), adminSrc)
        return
    end

    ChatMessage({255,255,255}, string.format("Your job grade has been changed to %s", newjobgrade), targetId)
end)

--[[
function PollPlayerMoneyChange()
    local data = {}
    for playerId, player in pairs(Players) do
        local user = Core.getUser(playerId)
        if user then
            local char = user.getUsedCharacter 
            if char.money ~= player.money then
                data.money = char.money
                player:updateDetails(data)
                data = {}
            end
        end
    end
end
]]

function FindPlayerByInput(input, cb)
    input = Trim(tostring(input or ""))

    if input == "" then
        cb(nil, "[STRP-ADMIN] No input provided.")
        return
    end

    -- =========================
    -- SOURCE ID
    -- =========================
    local srcId = tonumber(input)
    if srcId then
        local v = Players[srcId]
        if v then
            cb({
                source = v.id,
                charName = v.charName or "",
                steamName = v.steamName or "",
                steamId = v.steamId or "",
                license = v.license or "",
                discordId = v.discordId or "",
                online = true
            })
            return
        end

        cb(nil, ("[STRP-ADMIN] No player found with Player ID %s"):format(input))
        return
    end

    -- =========================
    -- STEAM ID
    -- =========================
    if input:match("^steam:%x+$") then
        for _, v in pairs(Players) do
            if v.steamId == input then
                cb({
                    source = v.id,
                    charName = v.charName or "",
                    steamName = v.steamName or "",
                    steamId = v.steamId or "",
                    license = v.license or "",
                    discordId = v.discordId or "",
                    online = true
                })
                return
            end
        end

        exports.oxmysql:execute([[
            SELECT c.firstname, c.lastname, c.steamname, c.identifier, s.discord_id
            FROM characters c
            LEFT JOIN strp_admin s ON s.steam_id = c.identifier
            WHERE c.identifier = ?
            LIMIT 1
        ]], { input }, function(result)
            if not result or not result[1] then
                cb(nil, ("[STRP-ADMIN] No player found with steam ID %s"):format(input))
                return
            end

            local row = result[1]

            cb({
                source = nil,
                charName = ((row.firstname or "") .. " " .. (row.lastname or "")):gsub("^%s+", ""):gsub("%s+$", ""),
                steamName = row.steamname or "",
                steamId = row.identifier or "",
                license = "",
                discordId = row.discord_id or "",
                online = false
            })
        end)

        return
    end

    -- =========================
    -- STEAM NAME
    -- =========================
    for _, v in pairs(Players) do
        if v.steamName and v.steamName:lower() == input:lower() then
            cb({
                source = v.id,
                charName = v.charName or "",
                steamName = v.steamName or "",
                steamId = v.steamId or "",
                license = v.license or "",
                discordId = v.discordId or "",
                online = true
            })
            return
        end
    end

    exports.oxmysql:execute([[
        SELECT c.firstname, c.lastname, c.steamname, c.identifier, s.discord_id
        FROM characters c
        LEFT JOIN strp_admin s ON s.steam_id = c.identifier
        WHERE LOWER(c.steamname) = LOWER(?)
        LIMIT 1
    ]], { input }, function(result)
        if not result or not result[1] then
            cb(nil, ("[STRP-ADMIN] No player found with steam name %s"):format(input))
            return
        end

        local row = result[1]

        cb({
            source = nil,
            charName = ((row.firstname or "") .. " " .. (row.lastname or "")):gsub("^%s+", ""):gsub("%s+$", ""),
            steamName = row.steamname or "",
            steamId = row.identifier or "",
            license = "",
            discordId = row.discord_id or "",
            online = false
        })
    end)
end

function Player:addMoney(amount)
    self.money = self.money + amount
    local user = Core.getUser(self.id)
    local character = user.getUsedCharacter
    character.addCurrency(0, amount) -- 0 for money, 1 for gold
    return true
end

function AllowTesterBypass(src)
    local isTester = Players[src]:IsTester() or false
    local bypassEnabled = Config.enableTesterBypass

    if bypassEnabled and isTester then
        return true
    else
        return false
    end
end

-- Player Exports
exports('GetPlayerData', function(playerId)
    local player = Players[playerId]
    if not player then
        return nil
    end

    return player:ReadInfo()
end)

exports('IsPlayerDonator', function(playerId)
    local player = Players[playerId]
    if not player then
        return false
    end

    return player:IsDonator()
end)