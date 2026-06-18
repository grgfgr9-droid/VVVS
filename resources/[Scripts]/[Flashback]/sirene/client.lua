local showGyroHelp = Config.showGyroHelp
local gyroToggleKey = Config.Key.gyroToggleKey
local sirenSoundKey = Config.Key.sirenSoundKey
local styleNextKey = Config.Key.styleNextKey
local stylePrevKey = Config.Key.stylePrevKey
local allowedVehicles = Config.allowedVehicles
local sirenSounds = Config.SirensSound
local maxSirenStyle = #sirenSounds

local gyroActive = false
local sirenSoundActive = false
local sirenStyle = 1
local scaleform

local VehSirenActive = {}

local function IsVehicleAllowed(veh)
    local model = GetEntityModel(veh)
    for _, v in ipairs(allowedVehicles) do
        if model == GetHashKey(v) then
            return true
        end
    end
    return false
end

local function PlaySirenSound(vehicle, NewSiren)
    if DoesEntityExist(vehicle) and not IsEntityDead(vehicle) then
		if VehSirenActive[vehicle] ~= nil then
            StopSound(VehSirenActive[vehicle])
            ReleaseSoundId(VehSirenActive[vehicle])
            VehSirenActive[vehicle] = nil
        end
        if NewSiren ~= 0 then
            VehSirenActive[vehicle] = GetSoundId()
            PlaySoundFromEntity(VehSirenActive[vehicle], sirenSounds[NewSiren].AudioString, vehicle, sirenSounds[NewSiren].Ref, 0, 0)
        end
	end
end

RegisterNetEvent('Sirene:StopAllSound', function(vehid)
    local veh = NetworkGetEntityFromNetworkId(vehid)
    StopSound(VehSirenActive[veh])
    ReleaseSoundId(VehSirenActive[veh])
    VehSirenActive[veh] = nil
end)

RegisterNetEvent("Sirene:PlaySirenSound", function(vehicleid, NewSiren)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleid)
    local ped = PlayerPedId()
    local myCoords = GetEntityCoords(ped)
    local vehCoords = GetEntityCoords(vehicle)
    local dist = #(myCoords - vehCoords)

    if dist < 300.0 then
        PlaySirenSound(vehicle, NewSiren)
    end
end)

CreateThread(function()
    TriggerServerEvent("Sirene:ServerSyncSiren")
end)

RegisterNetEvent('Sirene:ClientSyncSiren', function(stateTable)
    for netId, soundName in pairs(stateTable) do
        TriggerEvent('Sirene:PlaySirenSound', netId, soundName)
    end
end)

local function DrawGyroHelp()
    if not scaleform then
        scaleform = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
        while not HasScaleformMovieLoaded(scaleform) do
            Citizen.Wait(0)
        end
    end

    BeginScaleformMovieMethod(scaleform, "CLEAR_ALL")
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(scaleform, "SET_CLEAR_SPACE")
    ScaleformMovieMethodAddParamFloat(200.0)
    EndScaleformMovieMethod()

    local slot = 0

    -- Sirènes ON / OFF
    if gyroActive then
        BeginScaleformMovieMethod(scaleform, "SET_DATA_SLOT")
        ScaleformMovieMethodAddParamInt(slot)
        PushScaleformMovieMethodParameterString(GetControlInstructionalButton(0, sirenSoundKey, true))
        PushScaleformMovieMethodParameterString(sirenSoundActive and "Désactiver les sirènes" or "Activer les sirènes")
        EndScaleformMovieMethod()
        slot = slot + 1

        -- STYLE SIRENE AVEC FLECHES ← →
        local left  = GetControlInstructionalButton(0, stylePrevKey, true)
        local right = GetControlInstructionalButton(0, styleNextKey, true)

        BeginScaleformMovieMethod(scaleform, "SET_DATA_SLOT")
        ScaleformMovieMethodAddParamInt(slot)
        PushScaleformMovieMethodParameterString(left .. "  " .. right)
        PushScaleformMovieMethodParameterString(("Style sirène (%s)"):format(sirenSounds[sirenStyle].Name))
        EndScaleformMovieMethod()
        slot = slot + 1
    end

    -- Gyrophare ON/OFF
    BeginScaleformMovieMethod(scaleform, "SET_DATA_SLOT")
    ScaleformMovieMethodAddParamInt(slot)
    PushScaleformMovieMethodParameterString(GetControlInstructionalButton(0, gyroToggleKey, true))
    PushScaleformMovieMethodParameterString(gyroActive and "Gyrophare activé" or "Activer le gyrophare")
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
    ScaleformMovieMethodAddParamInt(0)
    EndScaleformMovieMethod()

    DrawScaleformMovieFullscreen(scaleform)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local playerPed = PlayerPedId()
        if IsPedInAnyVehicle(playerPed, false) then
            local veh = GetVehiclePedIsIn(playerPed, false)
            local vehid = NetworkGetNetworkIdFromEntity(veh)

            if IsVehicleAllowed(veh) then
                if IsControlJustPressed(0, gyroToggleKey) then
                    gyroActive = not gyroActive
                    SetVehicleSiren(veh, gyroActive)
                    SetVehicleHasMutedSirens(veh, true)
                    if not gyroActive then
                        sirenSoundActive = false
                        TriggerServerEvent("Sirene:Server:StopAllSound", vehid)
                    end
                end

                if gyroActive and IsControlJustPressed(0, sirenSoundKey) then
                    sirenSoundActive = not sirenSoundActive

                    if sirenSoundActive then
                        TriggerServerEvent("Sirene:changeSiren", vehid, sirenStyle)
                    else
                        TriggerServerEvent("Sirene:Server:StopAllSound", vehid)
                    end
                end

-- Empêche le changement de sirène si un menu est ouvert
local menuIsOpen =
    IsPauseMenuActive() or
    IsControlPressed(0, 200) or   -- ESC
    IsControlPressed(0, 199) or   -- P
    IsControlPressed(0, 177) or   -- Retour
    IsControlPressed(0, 202) or   -- Retour NUI
    IsControlPressed(0, 24)       -- Click gauche

if not menuIsOpen then

    -- STYLE SIRENE - NEXT
    if IsControlJustPressed(0, styleNextKey) then
        if sirenStyle == maxSirenStyle then
            sirenStyle = 1
        else
            sirenStyle = sirenStyle + 1
        end

        if sirenSoundActive then
            TriggerServerEvent("Sirene:changeSiren", vehid, sirenStyle)
        end
    end

    -- STYLE SIRENE - PREVIOUS
    if IsControlJustPressed(0, stylePrevKey) then
        if sirenStyle == 1 then
            sirenStyle = maxSirenStyle
        else
            sirenStyle = sirenStyle - 1
        end

        if sirenSoundActive then
            TriggerServerEvent("Sirene:changeSiren", vehid, sirenStyle)
        end
    end

end



if showGyroHelp then
    DrawGyroHelp()
end

            end
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        DisableControlAction(0, 80, true)
        DisableControlAction(0, 86, true)
    end
end)