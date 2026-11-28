RegisterNetEvent("strp_admin:setPlayerMaskId", function(value)
    local src = source
    local player = Players[src]

    if not player then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] Failed to locate player object.")
        return
    end

    local message = player:ToggleMask(value)
    ChatMessage({255, 255, 255}, message, src)
end)

RegisterNetEvent("mask:setCustomId", function (customMaskId)
    local src = source

    if not customMaskId or customMaskId == "" then
        ChatMessage({255, 0, 0}, "[STRP-ADMIN] Invalid Mask ID.", src)
        return
    end

    local p = Players[src]

    if not p then return end

    local success, msg = p:SetMaskId(customMaskId)
    ChatMessage({255, 255, 255}, msg, src)
end)

RegisterNetEvent("strp_admin:grantAlias", function(target)
    local src = source
    
end)