-- Décrypted by https://discord.gg/s4nadev

local driveByClipsets = {}
local blockOutsideDriveby = false
local blockDriveby = false
local currentClipset = nil
local currentWeapon = nil
local debugYPosition = 0.1

driveByClipsets[0] = "eki@drive_by@std_ps_1h"
driveByClipsets[1] = "eki@drive_by@std_rds_1h"
driveByClipsets[2] = "eki@drive_by@std_rps_1h"

local function getPlayerVehicle()
    return GetVehiclePedIsIn(PlayerPedId(), false)
end

local function drawText(textData)
    SetTextScale(textData.size or 1.0, textData.size or 1.0)
    SetTextFont(textData.font or 4)
    SetTextProportional(1)
    BeginTextCommandDisplayText("CELL_EMAIL_BCON")

    local r = (textData.color and textData.color.r) or 255
    local g = (textData.color and textData.color.g) or 255
    local b = (textData.color and textData.color.b) or 255
    local a = (textData.color and textData.color.a) or 255
    SetTextColour(r, g, b, a)

    textData.text = tostring(textData.text)

    if #textData.text <= 100 then
        AddTextComponentSubstringPlayerName(textData.text)
    else
        local chunkSize = 100
        for i = 1, #textData.text, chunkSize do
            local chunk = string.sub(textData.text, i, i + chunkSize - 1)
            AddTextComponentSubstringPlayerName(chunk)
        end
    end

    EndTextCommandDisplayText(textData.x, textData.y)
end

local function debugText(text, r, g, b)
    if Config.Debug then
        drawText({
            text = text,
            x = debugYPosition,
            y = debugYPosition,
            color = {
                r = r or 0,
                g = g or 255,
                b = b or 0
            },
            size = 0.3,
            font = 0
        })
        debugYPosition = debugYPosition + 0.02
    end
end

CreateThread(function()
    OverridePedsUseDefaultDriveByClipset(true)

    for _, clipset in pairs(driveByClipsets) do
        RequestAnimSet(clipset)
    end

    local function setClipset(ped, clipset)
        if currentClipset ~= clipset then
            Entity(ped).state:set("clipsetOverride", clipset, true)
            if Config.Debug then
                print("Changement de clipset local : " .. tostring(clipset))
                print("Decrypted by https://discord.gg/s4nadev")
            end
            currentClipset = clipset
        end
    end

    local function clearWeapon(ped)
        if currentWeapon then
            Entity(ped).state:set("weaponObject", nil, true)
            currentWeapon = nil
        end
    end

    local function mainLoop()
        if Config.Debug then
            local pauseMenuStatus = IsPauseMenuActive() and "Non" or "Ok"
            debugText("Menu de pause : " .. pauseMenuStatus,
                IsPauseMenuActive() and 255 or 0,
                IsPauseMenuActive() and 0 or 255, 0)

            local vehicle = getPlayerVehicle()
            local vehicleStatus = (vehicle ~= 0) and "Ok" or "Non"
            debugText("Véhicule : " .. tostring(vehicle) .. "/" .. vehicleStatus,
                (vehicle ~= 0) and 0 or 255,
                (vehicle ~= 0) and 255 or 0, 0)

            local carModel = GetEntityModel(vehicle)
            local isCarStatus = IsThisModelACar(carModel) and "Ok" or "Non"
            debugText("Voiture : " .. tostring(carModel) .. "/" .. isCarStatus,
                IsThisModelACar(carModel) and 0 or 255,
                IsThisModelACar(carModel) and 255 or 0, 0)
        end

        local playerPed = PlayerPedId()
        local vehicle = getPlayerVehicle()

        if vehicle == 0 then
            Wait(300)
            return
        end

        if IsPauseMenuActive() then
            Wait(300)
            return
        end

        if not IsThisModelACar(GetEntityModel(vehicle)) then
            Wait(300)
            return
        end

        if blockDriveby then
            DisableControlAction(0, 25, true)
        end

        if blockOutsideDriveby then
            clearWeapon(playerPed)
            setClipset(playerPed, nil)
            Wait(300)
            return
        end

        local _, currentWeaponHash = GetCurrentPedWeapon(playerPed)

        if not Config.OutsideByDefault then
            local shiftPressed = IsDisabledControlPressed(0, 21)
            if not shiftPressed then
                if not Config.AllowWithoutWeapon or currentWeaponHash == -1569615261 then
                    debugText("Appuie sur SHIFT? : Non", 255, 0, 0)
                    clearWeapon(playerPed)
                    setClipset(playerPed, nil)
                    return
                end
            end
        end

        debugText("Appuie sur SHIFT? : OK", 0, 255, 0)

        local speed = GetEntitySpeed(vehicle) * 3.6
        debugText("Vitesse : " .. tostring(speed) .. " km/h",
            speed > Config.MinimumSpeed and 0 or 255,
            speed > Config.MinimumSpeed and 255 or 0, 0)

        debugText("Vitesse max : " .. tostring(Config.MaximumSpeed) .. " km/h",
            speed < Config.MaximumSpeed and 0 or 255,
            speed < Config.MaximumSpeed and 255 or 0, 0)

        if speed < Config.MinimumSpeed or speed > Config.MaximumSpeed then
            clearWeapon(playerPed)
            setClipset(playerPed, nil)
            return
        end

        local seatIndex = nil
        for i = -1, 6 do
            if GetPedInVehicleSeat(vehicle, i) == playerPed then
                seatIndex = i
                break
            end
        end

        debugText("Dans un siège : " .. tostring(seatIndex),
            driveByClipsets[seatIndex] and 0 or 255,
            driveByClipsets[seatIndex] and 255 or 0, 0)

        if not seatIndex then
            clearWeapon(playerPed)
            setClipset(playerPed, nil)
            return
        end

        setClipset(playerPed, driveByClipsets[seatIndex])

        local numberOfSeats = GetVehicleModelNumberOfSeats(GetEntityModel(vehicle))
        if (seatIndex == 2 and numberOfSeats >= 4) or (seatIndex == 0 and numberOfSeats == 2) then
            if IsControlJustPressed(0, 25) then
                _, currentWeapon = GetCurrentPedWeapon(playerPed)
                Entity(playerPed).state:set("weaponObject", currentWeapon, true)
            end

            if IsControlJustReleased(0, 25) then
                clearWeapon(playerPed)
            end

            if IsControlPressed(0, 25) then
                local _, weaponHash = GetCurrentPedWeapon(playerPed)
                if weaponHash ~= currentWeapon then
                    currentWeapon = weaponHash
                    Entity(playerPed).state:set("weaponObject", weaponHash, true)
                end
            end
        else
            clearWeapon(playerPed)
        end

        debugText("Clipset : " .. tostring(currentClipset),
            currentClipset and 0 or 255,
            currentClipset and 255 or 0, 0)
    end

    while true do
        mainLoop()
        debugYPosition = 0.1
        Wait(0)
    end
end)

local weaponObjects = {}

local function createWeaponObject(ped)
    if weaponObjects[ped] then
        DeleteEntity(weaponObjects[ped])
        weaponObjects[ped] = nil
    end

    local _, weaponHash = GetCurrentPedWeapon(ped)
    if weaponHash ~= 0 then
        local weaponModel = GetWeapontypeModel(weaponHash)
        if weaponModel == 0 then
            return
        end

        RequestModel(weaponModel)
        repeat
            Wait(0)
        until HasModelLoaded(weaponModel)

        local weaponObject = CreateWeaponObject(weaponHash, 100, 0.0, 0.0, 0.0, true, 1.0, 0)
        SetModelAsNoLongerNeeded(weaponModel)

        if DoesEntityExist(weaponObject) then
            weaponObjects[ped] = weaponObject
            AttachEntityToEntity(weaponObject, ped, GetPedBoneIndex(ped, 28422),
                0.12, 0.03, 0.0, -90.0, 0.0, 0.0,
                true, true, false, false, 2, true)
        end
    end
end

AddStateBagChangeHandler("weaponObject", nil, function(bagName, key, value)
    local entity = GetEntityFromStateBagName(bagName)
    if entity == 0 then
        return
    end

    if value then
        createWeaponObject(entity)
    else
        if weaponObjects[entity] then
            DeleteEntity(weaponObjects[entity])
            weaponObjects[entity] = nil
        end
    end
end)

AddStateBagChangeHandler("clipsetOverride", nil, function(bagName, key, value)
    local entity = GetEntityFromStateBagName(bagName)
    if entity == 0 then
        return
    end

    if Config.Debug then
        local entityInfo = (entity == PlayerPedId()) and "moi-même" or entity
        print("Reception d'un clipset pour (" .. tostring(entityInfo) .. ") : " .. tostring(value))
        print("Decrypted by https://discord.gg/s4nadev")
    end

    if value then
        for _, clipset in pairs(driveByClipsets) do
            RequestAnimSet(clipset)
        end
        SetPedDriveByClipsetOverride(entity, value)
    else
        ClearPedDriveByClipsetOverride(entity)
    end
end)

exports("blockOutsideDriveby", function(block)
    blockOutsideDriveby = block
end)

exports("blockDriveby", function(block)
    blockDriveby = block
end)
