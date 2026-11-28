local isGod = false

RegisterNetEvent('strp_admin:enablegod', function(isGodSV)
    print('god mode client trigger')
    isGod = isGodSV
    --print(godEnabled)
    local ped = PlayerPedId()
    --print('ped = ' ..tostring(ped))
    print(isGod)
    if isGod then
        local player = PlayerId()
        SetEntityCanBeDamaged(ped, false)
        SetEntityInvincible(ped, true)
        SetPlayerInvincible(player, true) -- ✅ correct usage
        SetPedConfigFlag(ped, 2, true) -- no critical hits
        SetPedCanRagdoll(ped, false)
        SetPedCanBeTargetted(ped, false)
        Citizen.InvokeNative(0x5240864E847C691C, ped, false) -- can't be incapacitated
        Citizen.InvokeNative(0xFD6943B6DF77E449, ped, false) -- can't be lassoed
    else
        local player = PlayerId()
        SetEntityCanBeDamaged(ped, true)
        SetEntityInvincible(ped, false)
        SetPlayerInvincible(player, false) -- ✅ correct usage
        SetPedConfigFlag(ped, 2, false)
        SetPedCanRagdoll(ped, true)
        SetPedCanBeTargetted(ped, true)
        Citizen.InvokeNative(0x5240864E847C691C, ped, true)
        Citizen.InvokeNative(0xFD6943B6DF77E449, ped, true)
    end
end)