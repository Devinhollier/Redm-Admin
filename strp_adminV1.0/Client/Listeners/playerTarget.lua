local IsFrozen = false

RegisterNetEvent('strp_admin:freezeClient', function(isFrozen)
    IsFrozen = isFrozen
    local ped = PlayerPedId()
    if IsFrozen then
        FreezeEntityPosition(ped, true)
    else
        FreezeEntityPosition(ped, false)
    end
end)

RegisterNetEvent('strp_admin:killplayerClient', function()
    print("CLIENT KILL TRIGGERED")
    SetEntityHealth(PlayerPedId(), 0)  -- Kill the player
end)

RegisterNetEvent("strp_admin:ajailClient", function(reason, time, target)
    Ajail(reason, time, target)
end)