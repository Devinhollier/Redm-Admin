 print("Threads loaded")
 
 Citizen.CreateThread(function()
    repeat Wait(1000) until LocalPlayer.state.IsInSession
    while true do
        Wait(1000)
        if IsControlJustPressed(1, '0x3C3DD371') or IsControlJustPressed(1, '0x156F7119') then
            ExecuteCommand('amenu')
        elseif IsControlJustPressed(1, '0x3C3DD371') or IsControlJustPressed(1, '0x156F7119') and IsAdminPanelOpen then 
            SetNuiFocus(false, false) -- Remove NUI focus
            SendNUIMessage({ type = "closeAdminPanel" })
        end
    end
end)

local playtimeTracking = false
local PLAYTIME_INTERVAL = 5 * 60 * 1000 -- 5 minutes in milliseconds

RegisterNetEvent("strp_admin:startPlaytimeTracking", function()
    if playtimeTracking then return end
    playtimeTracking = true

    Citizen.createThread(function()
        while playtimeTracking do
            Wait(PLAYTIME_INTERVAL)
            if playtimeTracking then
                TriggerServerEvent("strp_admin:playtimeHeartbeat")
            end
        end
    end)
end)

RegisterNetEvent("strp_admin:stopPlaytimeTracking", function()
    playtimeTracking = false
end)