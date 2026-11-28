local Core = exports.vorp_core:GetCore()
Admins = {}
Admin = {}
Admin.__index = Admin

local DEBUG = Config.Debug or false
local K_DISCORD_API = exports['k-discord-int']:initiate()


local function normalizeRoleId(r)
    if type(r) == "table" then
        return tostring(r.id or r.role_id or r.roleId or "")
    end
    return tostring(r or "")
end

local function normalizeRoleName(s)
    return tostring(s)
        :gsub("^%s+", "")
        :gsub("%s+$", "")
        :upper()
        :gsub("%s+", "_")
end

local RoleNameToNumber = {}
for _, roleData in pairs(Config.adminRoles) do
    if roleData.name and roleData.number then
        RoleNameToNumber[normalizeRoleName(roleData.name)] = roleData.number
    end
end

--Constructor
function Admin.new(playerId)    
    DebugPrint("Admin.new called for playerId:", playerId)
    
    if Admins[playerId] ~= nil then
        return Admins[playerId]
    end

     local ok, res = pcall(function()
        return K_DISCORD_API.GetPlayerDiscordRoles(playerId)
    end)

    if not ok then
        print(("[Discord] GetPlayerDiscordRoles failed for %s: %s"):format(tostring(playerId), tostring(res)))
        return nil
    end

    if type(res) ~= "table" then
        print(("[Discord] Roles returned non-table for %s: %s"):format(tostring(playerId), tostring(res)))
        return nil
    end

    -- find best (smallest number)
    local discordRoleIDs = res

    local bestRole, bestRoleId
    local bestNumber = math.huge
    DebugPrint("Discord roles for playerId", playerId, ":", table.concat(discordRoleIDs, ", "))
    for _, r in ipairs(discordRoleIDs) do
        local roleKey = normalizeRoleId(r)
        local roleData = Config.adminRoles[roleKey]
        if roleData and roleData.number < bestNumber then
            bestNumber = roleData.number
            bestRole = roleData
            bestRoleId = roleKey
        end
    end

    if not bestRole then
        return nil
    end

    DebugPrint("Best admin role for playerId", playerId, "is", bestRole.name, "with number", bestRole.number)

    local obj = setmetatable({
        playerId = playerId,
        discordRoleId = bestRoleId,
        roleName = bestRole.name,
        rank = bestRole.rank,
        number = bestRole.number,
        color = bestRole.color,
        steamName = GetPlayerName(playerId) or "Unknown",
        isHidden = false,
        hideName = false,
        isOnDuty = false,
        adminChatDisabled = false,
        isNoclip = false,
        isGod = false,
        isBlipsActive = false,
        spectate = false,
    }, Admin)

    Admins[playerId] = obj
    DebugPrint("Admin object created for playerId", playerId, ":", obj)
    return obj
end

function Admin:HideName()
    self.hideName = not self.hideName
    local isHidden = self.hideName and "Hidden" or "Visible"
    local color = self.hideName and "^1" or "^2"
    return true, ("%sYour name is now %s"):format(color, isHidden)
end

function Admin:HasPerm(minRole)
    if minRole == nil or minRole == '' then
        return true
    end

    local key = normalizeRoleName(minRole)
    local required = RoleNameToNumber[key]

    if not required then
        print(("[Admin] Unknown minrole '%s' (normalized '%s') in permissions config"):format(tostring(minRole), key))
        return false
    end

    DebugPrint("Checking permissions for playerId", self.playerId, "adminRoleNumber:", self.number, "required:", required)
    return (self.number or math.huge) <= required
end

function Admin.Require(src, permKey)
    DebugPrint("Admin.Require called for src:", src, "permKey:", permKey)
    local admin = Admins[src] or Admin.new(src)
    if not admin then return nil end

    local perm = Config.permissions[permKey]
    if not perm then return nil end

    if not admin:HasPerm(perm.minrole) then
        return nil
    end
    DebugPrint("Admin.Require success for src:", src, "permKey:", permKey, "admin:", admin.steamName)
    return admin
end

function BuildClientPermMap(src)
    local map = {}
    local admin = Admins[src] or Admin.new(src)

    for permKey, permData in pairs(Config.permissions) do
        if not permData.minrole then
            map[permKey] = true
        elseif admin then
            map[permKey] = admin:HasPerm(permData.minrole) == true
        else
            map[permKey] = false
        end
    end

    return map
end

function Admin:Noclip()
    local status = self.isNoclip
    self.isNoclip = not self.isNoclip
    return status
end

function Admin:Spectate()
    local status = self.spectate
    self.spectate = not self.spectate
    return status
end

function Admin:Godmode()
    self.isGod = not self.isGod
    return self.isGod
end

function Admin:TogAdmin(playerId)
    if not Admins[playerId] then
        return
    end

    Admins[playerId].isHidden = not Admins[playerId].isHidden
    ChatMessage({255, 255, 0}, "You are now hiding your admin status.", playerId)
end

function Admin:TogDuty()
    self.isOnDuty = not self.isOnDuty
    local status = self.isOnDuty and "on" or "off"
    return status, self.steamName, self.isOnDuty
end

function Admin:HideChat(playerId)

    self.adminChatDisabled = not self.adminChatDisabled
    local status = self.adminChatDisabled and "enabled" or "disabled"
    ChatMessage({255, 255, 0}, "Admin chat has been " .. status .. ".", playerId)
end

function Admin:AChat(message)
    if not message or message == "" then return end

    local senderId = self.playerId

    if self.adminChatDisabled then
        ChatMessage({255, 0, 0}, "Admin chat is currently disabled for you.", senderId)
        return
    end

    local text = string.format(
        "(Admin Chat) %s %s^0: %s",
        tostring(self.rank or "Admin"),
        tostring(self.steamName or "Unknown"),
        tostring(message)
    )

    local chatColor = self.color or {255, 255, 255}

    ChatMessage(chatColor, text, senderId)

    for targetId, targetAdmin in pairs(Admins) do
        if targetId ~= senderId and not targetAdmin.adminChatDisabled and targetAdmin.number < 8 then
            ChatMessage(chatColor, text, targetId)
        end
    end
end

function Admin:SChat(message)
    if not message or message == "" then return end

    local senderId = self.playerId

    if self.adminChatDisabled then
        ChatMessage({255, 0, 0}, "Support chat is currently disabled for you.", senderId)
        return
    end

    local text = string.format(
        "(Support Chat) %s %s^0: %s",
        tostring(self.rank or "Admin"),
        tostring(self.steamName or "Unknown"),
        tostring(message)
    )

    -- 1️⃣ Send to sender first
    ChatMessage(self.color or {255,255,255}, text, senderId)

    -- 2️⃣ Send to all other admins
    for targetId, targetAdmin in pairs(Admins) do
        if targetId ~= senderId and not targetAdmin.adminChatDisabled then
            ChatMessage({43, 205, 246}, text, targetId)
        end
    end
end

function Admin:AbChat(message)
    local senderId = self.playerId

    local formattedMessage = string.format("((%s: %s))", self.steamName, message)
    local ped = GetPlayerPed(senderId)
    local coords = GetEntityCoords(ped)

    local data = {
        radius = Config.permissions["abchat"].radius,
        color = Config.permissions["abchat"].color
    }

    TriggerClientEvent("strp_rpchat:proximityChat", -1, formattedMessage, coords, data)
end

function Admin:EbChat(message)
    local senderId = self.playerId

    local formattedMessage = string.format("(EVENT (%s): %s)", self.steamName, message)
    local ped = GetPlayerPed(senderId)
    local coords = GetEntityCoords(ped)

    local data = {
        radius = Config.permissions["ebchat"].radius,
        color = Config.permissions["ebchat"].color
    }

    TriggerClientEvent("strp_rpchat:proximityChat", -1, formattedMessage, coords, data)
end

function Admin:AdminAlert(message)
    for _, id in ipairs(GetPlayers()) do
        ChatMessage({255, 0, 0}, "(Admin Alert)", id)
        ChatMessage(self.color, string.format("(%s) %s^0: %s", self.rank, self.steamName, message), id)
    end 
end

function Admin:OpenStash()
    DebugPrint("Attemping to Open Admin Stash")
    ::continue::
    local exists = exports.vorp_inventory:isCustomInventoryRegistered('astash')

    if exists then
        exports.vorp_inventory:openInventory(self.playerId)
        exports.vorp_inventory:openInventory(self.playerId, 'astash')
    else
        local data = {
            id = 'astash',
            name = 'Admin Stash',
            limit = 10000,
            acceptWeapons = true,
            shared = true,
            ignoreItemStackLimit = true,
            whiteListItems = false,
            UsePermissions = false,
            UseBlackList = false,
            whiteListWeapons = false,
            webhook = '',
        }

        exports.vorp_inventory:registerInventory(data)

        goto continue
    end
end

function Admin:OpenPlayerInventory(target)
    if not Players[target] then
        print("No player found")
        return
    end

    local data = {
        source = self.playerId, 
        target = target, 
        title = "Search inventory",
    }

    exports.vorp_inventory:openPlayerInventory(data)
end

-- Method exports --
exports('HasAdminPerm', function(playerId, minRole)
    local admin = Admins[playerId]
    if not admin then
        return false
    end

    return admin:HasPerm(minRole)
end)



-- Flat list of every currently-connected admin, highest rank first, for the
-- "Online Staff" panel in /amenu.
function BuildOnlineStaffForNUI()
    local list = {}

    for _, a in pairs(Admins) do
        list[#list + 1] = {
            name   = a.steamName or ("Admin %s"):format(a.playerId),
            rank   = a.rank or "Admin",
            roleName = a.roleName or "ADMIN",
            number = a.number or 999,
            onDuty = a.isOnDuty and true or false,
            hidden = a.isHidden and true or false,
        }
    end

    table.sort(list, function(x, y)
        if x.number == y.number then
            return (x.name or "") < (y.name or "")
        end
        return (x.number or 999) < (y.number or 999)
    end)

    return list
end

function BuildPermsForNUI(src)
    local admin = Admins[src] or Admin.new(src)
    local map = BuildClientPermMap(src)

    return {
        perms = map,
        access = tostring(admin and admin.roleName or ""),
        rank = tostring(admin and admin.rank or ""),
        number = tonumber(admin and admin.number or 999),
        name = tostring(admin and admin.steamName or ("Admin %s"):format(src))
    }
end