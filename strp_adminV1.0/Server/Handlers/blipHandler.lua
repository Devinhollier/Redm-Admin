Blips = {}
Blip = {}
Blip.__index = Blip

---@class Blip
---@field id integer
---@field playerSrc integer
---@field coords vector3
---@field refreshRate integer
---@field blipName string

function Blip.new(location, playerData)
    local self = setmetatable({}, Blip)

    self.id = playerData.charId
    self.playerSrc = playerData.source
    self.coords = location
    self.refreshRate = Config.blipsRefresh or 10000
    self.blipName = ("[%s] %s (%s)"):format(
        playerData.id or "?",
        playerData.charName or "Unknown",
        playerData.steamName or "Unknown"
    )

    if Blips[self.id] then
        return false, "Player already has a blip on."
    end

    Blips[self.id] = self
    return true, self
end

function Blip:updateCoords()
    if not self.playerSrc then
        return nil, self.id
    end

    local ped = GetPlayerPed(self.playerSrc)
    if not ped or ped == 0 then
        return nil, self.id
    end

    self.coords = GetEntityCoords(ped)
    return self.coords, self.id
end

function Blip:delete()
    Blips[self.id] = nil
    return true
end