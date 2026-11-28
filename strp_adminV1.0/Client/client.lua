IsAdminPanelOpen = false
local cP = Config.permissions

RegisterNetEvent("strp_admin:receiveChatPerms", function(permMap)
    ChatPerms = permMap or {}

    for _, suggestion in ipairs(ChatSuggestions) do
        local command = Cmd(suggestion.key)

        if command and CanSuggest(suggestion.key) then
            TriggerEvent("chat:addSuggestion", command, suggestion.description, suggestion.params or {})
        end
    end
end)


RegisterNetEvent("strp_admin:client:updateBlips", function(data)
    if not IsBlipsActive then return end
    UpdateBlips(data)
end)

CreateThread(function()
    while true do
        if IsBlipsActive then
            TriggerServerEvent("strp_admin:server:requestBlipUpdates")
            Wait(Config.blipRefreshRate or 10000)
        else
            Wait(1000)
        end
    end
end)

