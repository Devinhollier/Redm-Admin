local lastLocation = nil
print("TP listeneres loaded")
RegisterNetEvent('strp_admin:bringClient', function(coords)
    lastLocation = GetEntityCoords(PlayerPedId())
    DoScreenFadeOut(1000)
    Wait(3000)
    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z, false, false, false, false)
    DoScreenFadeIn(1000)
    TriggerServerEvent('strp_admin:updateLastLocationSV', true)
end)

RegisterNetEvent('strp_admin:gotoClient', function(coords)
    lastLocation = GetEntityCoords(PlayerPedId())
    DoScreenFadeOut(1000)
    Wait(3000)
    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z, false, false, false, false)
    DoScreenFadeIn(1000)
    TriggerServerEvent('strp_admin:updateLastLocationSV', true)
end)

RegisterNetEvent('strp_admin:sendtoClient', function(coords)
    lastLocation = GetEntityCoords(PlayerPedId())
    DoScreenFadeOut(1000)
    Wait(3000)
    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z, false, false, false, false)
    DoScreenFadeIn(1000)
    TriggerServerEvent('strp_admin:updateLastLocationSV', true)
end)

RegisterNetEvent('strp_admin:tpBackClient', function(admin)
    if not lastLocation then
        return
    end

    DoScreenFadeOut(1000)
    Wait(3000)
    SetEntityCoords(PlayerPedId(), lastLocation.x, lastLocation.y, lastLocation.z, false, false, false, false)
    DoScreenFadeIn(1000)
    lastLocation = nil

    TriggerServerEvent('strp_admin:updateLastLocationSV', nil)
end)

RegisterNetEvent('strp_admin:tpWayPointClient', function(coords)
    local player = PlayerPedId()
    if not DoesEntityExist(player) then
        return
    end
    SetEntityVisible(player, false)
    DoScreenFadeOut(1000)
    local height
    for height = -35, 1000, 20.0 do
        SetEntityCoords(player, coords.x, coords.y, height, false, false, false, false)
        local foundground, groundZ, normal = GetGroundZAndNormalFor_3dCoord(coords.x, coords.y, height)
        if foundground then
            SetEntityCoords(player, coords.x, coords.y, groundZ - 1.0, false, false, false, false)
            break
        end
        Wait(500)
    end
    DoScreenFadeIn(1000)
    SetEntityVisible(player, true)
end)

RegisterNetEvent('strp_admin:noclipClient', function(state)
    NoclipActive = state
    StartNoClipThread()
end)

RegisterNetEvent('strp_admin:spectateClient', function(targetId, targetCoords)
    Spectate(targetId, targetCoords)
end)