ActiveBlips = {}
IsBlipsActive = false

function CreateBlips(data)
    if not data then return end

    for _, blipData in pairs(data) do
        local id = blipData.id
        local coords = blipData.coords
        local name = blipData.blipName or "Unknown"

        if id and coords and not ActiveBlips[id] then
            local styleHash = GetHashKey("BLIP_STYLE_TEAM_WAYPOINT")
            local spriteHash = GetHashKey("BLIP_GOLD")

            local blip = Citizen.InvokeNative(
                0x554D9D53F696D002,
                styleHash,
                coords.x,
                coords.y,
                coords.z
            )

            SetBlipSprite(blip, spriteHash, true)
            Citizen.InvokeNative(0x9CB1A1623062F402, blip, tostring(name))

            ActiveBlips[id] = blip
        end
    end
end

function UpdateBlips(data)
    if not data then return end

    for _, blipData in pairs(data) do
        local id = blipData.id
        local coords = blipData.coords

        if id and coords and ActiveBlips[id] then
            Citizen.InvokeNative(0x662D364ABF16DE2F, ActiveBlips[id], coords.x, coords.y, coords.z)
        end
    end
end

function RemoveAllBlips()
    for id, blip in pairs(ActiveBlips) do
        if blip then
            RemoveBlip(blip)
        end

        ActiveBlips[id] = nil
    end
end

RegisterNetEvent("strp_admin:client:setBlipsState", function(data)
    if not data then return end

    IsBlipsActive = data.isBlipsActive == true

    if not IsBlipsActive then
        RemoveAllBlips()
        return
    end

    CreateBlips(data.blips or {})
end)
