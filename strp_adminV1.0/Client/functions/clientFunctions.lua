print("CLient Funcs loaded")
local VORPcore = exports.vorp_core:GetCore()
local noclipPromptsCreated = false
local spectatingPromptsCreated = false
local prompt1 = GetRandomIntInRange(0, 0xffffff)
local prompt2 = GetRandomIntInRange(0, 0xffffff)
local prompt3 = GetRandomIntInRange(0, 0xffffff)
local prompt4 = GetRandomIntInRange(0, 0xffffff)
local PromptGroup = GetRandomIntInRange(0, 0xffffff)
local promptS = GetRandomIntInRange(0, 0xffffff)
local PromptGroupS = GetRandomIntInRange(0, 0xffffff)

local PlayerBlips = {}
local EntityBlips = {}
local LocationBlips = {}

local Peds = {}
local PlayerBlipSprite = -700928964

function ClientDebugPrint(...)
    if Config.Debug then
        print("[DEBUG]", ...)
    end
end

function ChatMessageClient(color, args)
    TriggerEvent('chat:addMessage', {
        color = color,
        multiline = true,
        args = {args}
    })
end

function SetUpNoClipPrompt()
    Citizen.CreateThread(function()
        while NoclipActive do
            if noclipPromptsCreated then return end

            -- Register prompt for Up/Down controls
            prompt1 = UiPromptRegisterBegin()
            PromptSetControlAction(prompt1, Config.noclip.controls.down)
            PromptSetControlAction(prompt1, Config.noclip.controls.up)
            local str = CreateVarString(10, 'LITERAL_STRING', "Down / Up")
            PromptSetText(prompt1, str)
            PromptSetEnabled(prompt1, true)
            PromptSetVisible(prompt1, true)
            PromptSetStandardMode(prompt1, true)
            PromptSetGroup(prompt1, PromptGroup)
            Citizen.InvokeNative(0xC5F428EE08FA7F2C, prompt1, true)
            PromptRegisterEnd(prompt1)

            -- Register prompt for Speed control
            prompt2 = UiPromptRegisterBegin()
            PromptSetControlAction(prompt2, Config.noclip.controls.speed)
            local str2 = CreateVarString(10, 'LITERAL_STRING', "Speed")
            PromptSetText(prompt2, str2)
            PromptSetEnabled(prompt2, true)
            PromptSetVisible(prompt2, true)
            PromptSetStandardMode(prompt2, true)
            PromptSetGroup(prompt2, PromptGroup)
            Citizen.InvokeNative(0xC5F428EE08FA7F2C, prompt2, true)
            PromptRegisterEnd(prompt2)

            -- Register prompt for Forward/Backward controls
            prompt3 = UiPromptRegisterBegin()
            PromptSetControlAction(prompt3, Config.noclip.controls.backward)
            PromptSetControlAction(prompt3, Config.noclip.controls.forward)
            local str3 = CreateVarString(10, 'LITERAL_STRING', "Backwards / Forwards")
            PromptSetText(prompt3, str3)
            PromptSetEnabled(prompt3, true)
            PromptSetVisible(prompt3, true)
            PromptSetStandardMode(prompt3, true)
            PromptSetGroup(prompt3, PromptGroup)
            Citizen.InvokeNative(0xC5F428EE08FA7F2C, prompt3, true)
            PromptRegisterEnd(prompt3)

            -- Register prompt for canceling noclip
            prompt4 = UiPromptRegisterBegin()
            PromptSetControlAction(prompt4, Config.noclip.controls.stop)
            local str4 = CreateVarString(10, 'LITERAL_STRING', "Cancel Noclip")
            PromptSetText(prompt4, str4)
            PromptSetEnabled(prompt4, true)
            PromptSetVisible(prompt4, true)
            PromptSetStandardMode(prompt4, true)
            PromptSetGroup(prompt4, PromptGroup)
            Citizen.InvokeNative(0xC5F428EE08FA7F2C, prompt4, true)
            PromptRegisterEnd(prompt4)

            noclipPromptsCreated = true -- Mark prompts as created
        end
    end)
end


function SetupSpectatePrompts()
    Citizen.CreateThread(function()
        while IsSpectating do
            if spectatingPromptsCreated then return end
            local str = "Cancel Noclip"
            promptS = UiPromptRegisterBegin()
            PromptSetControlAction(promptS, Config.noclip.controls.stop)
            str = CreateVarString(10, 'LITERAL_STRING', str)
            PromptSetText(promptS, str)
            PromptSetEnabled(promptS, 1)
            PromptSetVisible(promptS, 1)
            PromptSetStandardMode(promptS, 1)
            PromptSetGroup(promptS, PromptGroupS)
            Citizen.InvokeNative(0xC5F428EE08FA7F2C, promptS, true)
            PromptRegisterEnd(promptS)

            spectatingPromptsCreated = true
        end
    end)
end

-------blip functions-------

function BlipAddForEntity(blip, entity)
	return Citizen.InvokeNative(0x23f74c2fda6e7c61, blip, entity)
end

function BlipAddForCoord(blipHash, x, y, z)
	return Citizen.InvokeNative(0x554D9D53F696D002, blipHash, x, y, z)
end

function GetPedCrouchMovement(ped)
	return Citizen.InvokeNative(0xD5FE956C70FF370B, ped)
end

function SetBlipNameFromPlayerString(blip, playerString)
	Citizen.InvokeNative(0x9CB1A1623062F402 , blip, playerString)
end

local entityEnumerator = {
	__gc = function(enum)
		if enum.destructor and enum.handle then
			enum.destructor(enum.handle)
		end
		enum.destructor = nil
		enum.handle = nil
	end
}

function EnumerateEntities(firstFunc, nextFunc, endFunc)
	return coroutine.wrap(function()
		local iter, id = firstFunc()

		if not id or id == 0 then
			endFunc(iter)
			return
		end

		local enum = {handle = iter, destructor = endFunc}
		setmetatable(enum, entityEnumerator)

		local next = true
		repeat
			coroutine.yield(id)
			next, id = nextFunc(iter)
		until not next

		enum.destructor, enum.handle = nil, nil
		endFunc(iter)
	end)
end

function EnumerateObjects()
	return EnumerateEntities(FindFirstObject, FindNextObject, EndFindObject)
end

function EnumeratePeds()
	return EnumerateEntities(FindFirstPed, FindNextPed, EndFindPed)
end

function IsVisiblePlayer(ped)
	local myPed = PlayerPedId()
	return ped ~= myPed and IsPedAPlayer(ped) and not GetPedCrouchMovement(ped)
end

function IsInvisiblePlayer(ped)
	local myPed = PlayerPedId()
	return ped ~= myPed and IsPedAPlayer(ped) and GetPedCrouchMovement(ped)
end

function AddBlip(table, entity, blipHash)
	if not table[entity] or not DoesBlipExist(table[entity]) then
		local blip = BlipAddForEntity(blipHash, entity)
		table[entity] = blip
		return blip
	end
	return nil
end

function AddPlayerBlip(ped)
	local blip = AddBlip(PlayerBlips, ped, PlayerBlipSprite)
	SetBlipNameToPlayerName(blip, NetworkGetPlayerIndexFromPed(ped))
end

function AddBlipsForEntities()
	for _, ped in ipairs(Peds) do
		if IsVisiblePlayer(ped) then
			AddPlayerBlip(ped)
		end
	end
end

function UpdateBlips()
	for entity, blip in pairs(PlayerBlips) do
		if not DoesEntityExist(entity) or not IsPedAPlayer(entity) or IsInvisiblePlayer(entity) then
			RemoveBlip(blip)
			PlayerBlips[entity] = nil
		end
	end
	AddBlipsForEntities()
end

function RemoveAllPlayerBlips()
	for entity, blip in pairs(PlayerBlips) do
		RemoveBlip(blip)
	end
	PlayerBlips = {}
end


function RemoveAllBlips()
	RemoveAllPlayerBlips()
end

function IsNearby(myPed, entity, distance)
	if not distance then
		return true
	end

	local myCoords = GetEntityCoords(myPed)
	local entityCoords = GetEntityCoords(entity)

	return #(myCoords.xy - entityCoords.xy) <= distance
end

function SetPlayerBlipSprite(sprite)
	if sprite then
		PlayerBlipSprite = sprite
	else
		PlayerBlipSprite = Config.PlayerBlipSprite
	end

	RemoveAllPlayerBlips()
end

AddEventHandler("onResourceStop", function(resourceName)
	if GetCurrentResourceName() == resourceName then
		RemoveAllBlips()
	end
end)




--[[function CreateBlips(playerList)
    -- Clear existing blips
    for _, blip in pairs(LiveBlips) do
        RemoveBlip(blip)
    end
    LiveBlips = {}

    -- Iterate through the playerList table
    for playerId, playerData in pairs(playerList) do
        print("Processing Player ID:", playerId)

        local serverId = playerId -- The key itself is the server ID
        local name = playerData.name -- Retrieve the character name
        local playerPed = playerData.ped -- Retrieve the ped

        if playerPed and playerPed ~= 0 then
            print("Creating blip for:", name, "Server ID:", serverId)

            local blipHash = `BLIP_AMBIENT_COMPANION` -- Replace with the appropriate blip hash
            local blip = BlipAddForEntity(blipHash, playerPed) -- Add the blip for the entity

            -- Customize the blip
            SetBlipSprite(blip, -185399168) -- Example sprite; adjust as needed
            SetBlipScale(blip, 0.8) -- Adjust the size of the blip

            -- Set the server ID or name as the blip label
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(name .. " (" .. serverId .. ")") -- Display the name and server ID
            EndTextCommandSetBlipName(blip)

            -- Store the blip in the LiveBlips table
            table.insert(LiveBlips, blip)
        else
            print("No valid ped for Server ID:", serverId)
        end
    end

    return LiveBlips
end]]




function DrawText(text, x, y)
    SetTextFont(0) -- Set the font (0 is default)
    SetTextProportional(1)
    SetTextScale(0.5, 0.5) -- Set the text scale
    SetTextColour(255, 255, 255, 255) -- White color
    SetTextDropshadow(0, 0, 0, 0, 255) -- Set the shadow behind the text
    SetTextEdge(1, 0, 0, 0, 255) -- Set the edge (black edge)
    SetTextDropShadow() -- Apply drop shadow
    SetTextOutline() -- Apply outline
    SetTextCentre(true) -- Center the text

    -- Set the position of the text
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y) -- Draw the text at the specified (x, y) position
end

function GetPlayersClient(player)
    local players = GetActivePlayers()
    for i = 1, #players, 1 do
        local server = GetPlayerServerId(players[i])
        if tonumber(server) == tonumber(player) then
            local ped = 0
            while ped == 0 do
                ped = GetPlayerPed(players[i])
                Wait(10)
            end
            return ped
        end
    end
end

local function disableControls()
    DisableControlAction(0, 0xB238FE0B, true) --disable controls here
    DisableControlAction(0, 0x3C0A40F2, true) --disable controls here
end

local function enableControls()
    EnableControlAction(0, 0xB238FE0B, true) --disable controls here
    EnableControlAction(0, 0x3C0A40F2, true) --disable controls here
end

function StartNoClipThread()
	local player = PlayerPedId()
	local index = 1
	local currentSpeed = Config.noclip.speeds[index].speed
	local FollowCamMode = true
	local Label = Config.noclip.speeds[index].label
	
	Citizen.CreateThread(function() -- NOCLIP controller
		while NoclipActive do
			if IsPedInAnyVehicle(PlayerPedId(), false) then
				player = GetVehiclePedIsIn(PlayerPedId(), false)
			else
				player = PlayerPedId()
			end

			local yoff = 0.0
			local zoff = 0.0

			disableControls()

			if IsDisabledControlJustPressed(1, Config.noclip.controls.cam) then
				FollowCamMode = not FollowCamMode
			end

            SetUpNoClipPrompt()
			local string = string.format('Speed: %s %s', Label, tostring(currentSpeed))
			local label = CreateVarString(10, 'LITERAL_STRING', string) -- prompt here
            --print(string)
			PromptSetActiveGroupThisFrame(PromptGroup, label)

			if IsDisabledControlJustPressed(1, Config.noclip.controls.speed) then
				if index ~= #Config.noclip.speeds then
                    print(tostring(index))
                    index = index + 1
                else
                    index = 1
                end
                
                currentSpeed = Config.noclip.speeds[index].speed
                Label = Config.noclip.speeds[index].label
                --print(Label)
                
			end

			if IsDisabledControlPressed(0, Config.noclip.controls.forward) then
				if Config.frozenposition then
					yoff = -Config.noclip.offsets.y
				else
					yoff = Config.noclip.offsets.y
				end
			end

			if IsDisabledControlPressed(0, Config.noclip.controls.backward) then
				if Config.frozenposition then
					yoff = Config.noclip.offsets.y
				else
					yoff = -Config.noclip.offsets.y
				end
			end

			if not FollowCamMode and IsDisabledControlPressed(0, Config.noclip.controls.left) then
				SetEntityHeading(PlayerPedId(), GetEntityHeading(PlayerPedId()) + Config.noclip.offsets.h)   
			end

			if not FollowCamMode and IsDisabledControlPressed(0, Config.noclip.controls.right) then
				SetEntityHeading(PlayerPedId(), GetEntityHeading(PlayerPedId()) - Config.noclip.offsets.h)
			end

			if IsDisabledControlPressed(0, Config.noclip.controls.up) then
				zoff = Config.noclip.offsets.z
			end

			if IsDisabledControlPressed(0, Config.noclip.controls.down) then
				zoff = -Config.noclip.offsets.z
			end

			--[[if IsDisabledControlPressed(0, Config.noclip.controls.stop) then
				SetEveryoneIgnorePlayer(PlayerId(), false)
				SetPedCanBeTargetted(player, true)
                SetEntityCollision(player, true, true)
                FreezeEntityPosition(player, false)
                SetEntityInvincible(player, false)
                SetEntityVisible(player, true)
                SetEveryoneIgnorePlayer(PlayerPedId(), false)
                SetPedCanBeTargetted(player, true)
				NoclipActive = false
                UiPromptDisablePromptsThisFrame()
                FollowCamMode = false
				break
			end]]

            if IsDisabledControlPressed(0, Config.noclip.controls.stop) then
                SetEveryoneIgnorePlayer(PlayerId(), false)
				SetPedCanBeTargetted(player, true)
                NoclipActive = false
                FollowCamMode = false
                --EnableControls()
                SetEntityCollision(player, true, true)
                FreezeEntityPosition(player, false)
                SetEntityInvincible(player, false)
                SetEntityVisible(player, true)
                SetEveryoneIgnorePlayer(PlayerPedId(), false)
                SetPedCanBeTargetted(player, true)
                enableControls()
                --UiPromptsDisablePromptsThisFrame()
                TriggerServerEvent('strp_admin:noclipServerRequest', false)

                break
            end

			local newPos = GetOffsetFromEntityInWorldCoords(player, 0.0, yoff * (currentSpeed + 0.3), zoff* (currentSpeed + 0.3))
			local heading = GetEntityHeading(player)
			SetEntityVelocity(player, 0.0, 0.0, 0.0)

			if Config.frozenposition then
				SetEntityRotation(player, 0.0, 0.0, 180.0, 0, false)
			else
				SetEntityRotation(player, 0.0, 0.0, 0.0, 0, false)
			end
			if (FollowCamMode) then
				SetEntityHeading(player, GetGameplayCamRelativeHeading())
			else
				SetEntityHeading(player, heading);
			end
			if Config.FrozenPosition then
				SetEntityCoordsNoOffset(player, newPos.x, newPos.y, newPos.z, not NoclipActive, not NoclipActive,
					not NoclipActive)
			else
				SetEntityCoordsNoOffset(player, newPos.x, newPos.y, newPos.z, NoclipActive, NoclipActive, NoclipActive)
			end

			SetEntityAlpha(player, 51, false)
			if (player ~= PlayerPedId()) then
				SetEntityAlpha(PlayerPedId(), 51, false)
			end

			SetEntityCollision(player, false, false)
			FreezeEntityPosition(player, true)
			SetEntityInvincible(player, true)
			SetEntityVisible(player, false)
			SetEveryoneIgnorePlayer(PlayerPedId(), true)
			SetPedCanBeTargetted(player, false)
			Wait(0)

			ResetEntityAlpha(player)
			if (player ~= PlayerPedId()) then
				ResetEntityAlpha(PlayerPedId())
			end

			SetEntityCollision(player, true, true)
			FreezeEntityPosition(player, false)
			SetEntityInvincible(player, false)
			SetEntityVisible(player, true)
			SetEveryoneIgnorePlayer(PlayerPedId(), false)
			SetPedCanBeTargetted(player, true)
		end
	end)
end

function GetPlayersClient(player)
    local players = GetActivePlayers()
    for i = 1, #players, 1 do
        local server = GetPlayerServerId(players[i])
        if tonumber(server) == tonumber(player) then
            local ped = 0
            while ped == 0 do
                ped = GetPlayerPed(players[i])
                Wait(10)
            end
            return ped
        end
    end
end

function Spectate(target, targetCoords)
    local admin = PlayerPedId()
    local lastCoords
    local player
    local ped = 0
    if not IsSpectating then
        DoScreenFadeOut(2000)
        repeat Wait(0) until not IsScreenFadingOut()
        lastCoords = GetEntityCoords(admin)
        --print("Saved lastCoords:", lastCoords)
        SetEntityVisible(admin, false)
        SetEntityCanBeDamaged(admin, false)
        SetEntityInvincible(admin, true)
        Wait(500)
        SetEntityCoords(admin, targetCoords.x + 15, targetCoords.y + 15, targetCoords.z, false, false, false, false)
        Wait(500)
        ped = GetPlayersClient(target)
        Wait(500)
        Camera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        AttachCamToEntity(Camera, ped, 0.0, -5.0, 2.0, false)
        AttachEntityToEntity(admin, ped, 0, 0.0, 0.0, 1.0)
        PointCamAtEntity(Camera, ped) 
        SetCamActive(Camera, true)
        RenderScriptCams(true, true, 1, true, true, 0)
        DoScreenFadeIn(2000)
        repeat Wait(0) until IsScreenFadingIn()
        IsSpectating = true

        -- Start the while loop for spectate mode
        while IsSpectating do
            Wait(0)  -- Prevent blocking other scripts
            -- Set up the spectate prompt
            SetupSpectatePrompts()
            local string = string.format('Leave Spectate')
            local label = CreateVarString(10, 'LITERAL_STRING', string)
            PromptSetActiveGroupThisFrame(PromptGroupS, label)

            -- Check for the cancel input
            if IsControlJustPressed(1, Config.noclip.controls.stop) then
                IsSpectating = false
                DoScreenFadeOut(1000)
                repeat Wait(0) until not IsScreenFadingOut()
                RenderScriptCams(false, false, 0, true, true)  -- Disable camera smoothly
                DestroyCam(Camera, false)                      -- Destroy the camera
                SetEntityVisible(admin, true, false)
                SetEntityCanBeDamaged(admin, true)             -- Restore damage state
                SetEntityInvincible(admin, false)              -- Remove invincibility
                DetachEntity(admin, true, false)
                SetEntityCoords(admin, lastCoords.x, lastCoords.y, lastCoords.z, false, false, false, false)
                DoScreenFadeIn(1000)
                Wait(1000) -- Allow time for screen fade incremental
            end
        end
    end
end

function Ajail(reason, duration, bucket)
    IsJailed = not IsJailed -- Set IsJailed to true
    local jailPos = Config.adminjail.jailpos
    local jailExit = Config.adminjail.jailexitpos
    local player = PlayerPedId()
    SetPlayerRoutingBucket(PlayerId(), bucket)
    SetEntityCoords(player, jailPos[1], jailPos[2], jailPos[3], false, false, false, false, true)
    ChatMessageClient({255, 0, 0}, "You were jailed for: " .. reason)

    local jailEndTime = GetGameTimer() + (duration * 60000) -- Duration in milliseconds

    Citizen.CreateThread(function()
        while IsJailed do
            local playerPos = GetEntityCoords(player)
            local dist = #(vector3(jailPos[1], jailPos[2], jailPos[3]) - playerPos)
            local screenWidth, screenHeight = GetScreenResolution()
            local x = screenWidth / 2
            local y = screenHeight / 2 + 0.1 * screenHeight -- Adjust Y position as needed

            -- Calculate remaining time
            local remainingTime = (jailEndTime - GetGameTimer()) / 1000 -- Convert from milliseconds to seconds
            
            if remainingTime > 0 then
                local minutes = math.floor(remainingTime / 60)
                local seconds = remainingTime % 60
                DrawText(string.format("Jail Time Remaining: %02d:%02d", minutes, seconds), x, y)

                Wait(1000) -- Wait for one second
            else
                -- Time's up, release the player
                IsJailed = false
                SetPlayerRoutingBucket(PlayerId(), 0)
                SetEntityCoords(player, jailExit[1], jailExit[2], jailExit[3], false, false, false, false, true)
                ChatMessage({0, 255, 0}, "[SYSTEM] You have been released from jail.")
                break -- Exit the loop after releasing
            end

            -- Check if player is leaving the jail area
            if dist > Config.adminjail.radius then
                SetEntityCoords(player, jailExit[1], jailExit[2], jailExit[3], false, false, false, false, true)
                ChatMessage({255, 0, 0}, "[SYSTEM] You cannot leave the jail area.")
            end

            Wait(0) -- Yield to avoid blocking other processes
        end
    end)
end

function NormalizeLocationInput(str)
    str = tostring(str or "")
    str = str:lower()
    str = str:gsub("%s+", "")
    str = str:gsub("[%p_]", "")
    return str
end

function ResolveLocation(input)
    local normalizedInput = NormalizeLocationInput(input)
    local suggestions = {}
    local seen = {}

    for _, loc in ipairs(Config.Locations) do
        local names = { loc.label }

        if type(loc.aliases) == "table" then
            for _, alias in ipairs(loc.aliases) do
                table.insert(names, alias)
            end
        end

        for _, name in ipairs(names) do
            local normalizedName = NormalizeLocationInput(name)

            if normalizedName == normalizedInput then
                return loc, nil
            end

            if normalizedName:find(normalizedInput, 1, true) or normalizedInput:find(normalizedName, 1, true) then
                if not seen[loc.label] then
                    suggestions[#suggestions + 1] = loc
                    seen[loc.label] = true
                end
            end
        end
    end

    return nil, suggestions
end