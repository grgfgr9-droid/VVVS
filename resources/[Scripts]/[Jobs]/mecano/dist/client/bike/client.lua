-- Variables globales
local bikeLiftObject = nil
local bikeSupportObject = nil
local vehicleBodyObject = nil
local isLiftActive = false
local isRepairing = false
local isProcessing = false
local nearbyLifts = {}
local bikeEngineEntity = nil
local isBikeEngineRemoved = false
local isBikeEngineRepaired = false
local isHoldingTLift = false
local tLiftRotation = 0.0
local tLiftLastAction = 0
local bikeSmokeFx = nil

Benewmoto = nearbyLifts

-- Initialisation ESX pour notifications et vérification du job
local ESXFramework = exports[Config.Framework]
ESX = ESXFramework.getSharedObject()

local function EnumerateVehicles()
    return coroutine.wrap(function()
        local handle, veh = FindFirstVehicle()
        if handle == -1 then return end
        local ok = true
        repeat
            if veh and veh ~= 0 then
                coroutine.yield(veh)
            end
            ok, veh = FindNextVehicle(handle)
        until not ok
        EndFindVehicle(handle)
    end)
end

-- �v�nement serveur pour v�rifier la proximit� d'un lift
RegisterNetEvent("lift:checkNearbyLiftResult")
AddEventHandler("lift:checkNearbyLiftResult", function(lift)
    local playerPed = PlayerPedId()
    if vehicleBodyObject and DoesEntityExist(vehicleBodyObject) then
        -- Rien ici pour l'instant, placeholder
    else
        return
    end
end)

-- Supprime le pont de levage
function Benewmoto.DeletePont()
    if bikeLiftObject and DoesEntityExist(bikeLiftObject) then
        DetachEntity(bikeLiftObject, true, true)
    end

    if bikeSupportObject then
        DeleteEntity(bikeSupportObject)
        bikeSupportObject = nil
    end

    bikeLiftObject = nil
    isLiftActive = false
    isRepairing = false

    TriggerServerEvent("items:usedd", "pontlevage")
    if bikeSmokeFx then StopParticleFxLooped(bikeSmokeFx, false) bikeSmokeFx = nil end
end

-- Supprime la ch�vre de levage
function Benewmoto.DeleteChevre(liftObject)
    if liftObject and DoesEntityExist(liftObject) then
        DeleteEntity(liftObject)
        TriggerServerEvent("lift:removeLift", GetEntityCoords(liftObject))
        TriggerServerEvent("items:usedd", "tlift")
    end
    if bikeEngineEntity and DoesEntityExist(bikeEngineEntity) then
        DeleteEntity(bikeEngineEntity)
        bikeEngineEntity = nil
        isBikeEngineRemoved = false
        isBikeEngineRepaired = false
    end
    if bikeSmokeFx then StopParticleFxLooped(bikeSmokeFx, false) bikeSmokeFx = nil end
end

-- Utilisation du lift par un m�cano
RegisterNetEvent("benewww:mechanic:uselift")
AddEventHandler("benewww:mechanic:uselift", function()
    local playerJob = ESX.GetPlayerData().job.name
    local authorized = false

    for _, jobName in ipairs(Config.Jobs) do
        if playerJob == jobName then
            authorized = true
            break
        end
    end

    if authorized then
        Benewmoto.uselift()
    else
        ESX.ShowNotification("~r~Vos compétences sont limitées, vous ne pouvez pas utiliser cet item")
    end
end)

-- Fonction pour poser le lift
function Benewmoto.uselift()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local forwardVector = GetEntityForwardVector(playerPed)

    local liftX = playerCoords.x + forwardVector.x * 0.2
    local liftY = playerCoords.y + forwardVector.y * 0.2
    local liftZ = playerCoords.z

    if nearbyLifts[1] and DoesEntityExist(nearbyLifts[1]) then
        DeleteEntity(nearbyLifts[1])
        TriggerServerEvent("lift:removeLift", GetEntityCoords(nearbyLifts[1]))
        nearbyLifts[1] = nil
    end

    local liftModel = GetHashKey("imp_prop_transmission_lift_01a")
    RequestModel(liftModel)
    while not HasModelLoaded(liftModel) do Wait(10) end

    nearbyLifts[1] = CreateObject(liftModel, liftX, liftY, liftZ, true, true, false)
    SetEntityHeading(nearbyLifts[1], GetEntityHeading(playerPed) + 180.0)
    SetEntityInvincible(nearbyLifts[1], true)
    SetEntityCollision(nearbyLifts[1], true, true)
    FreezeEntityPosition(nearbyLifts[1], false)
    PlaceObjectOnGroundProperly(nearbyLifts[1])
    SetEntityAsMissionEntity(nearbyLifts[1], true, true)
    SetModelAsNoLongerNeeded(liftModel)

    RequestAnimDict('anim@heists@box_carry@')
    while not HasAnimDictLoaded('anim@heists@box_carry@') do Wait(10) end
    TaskPlayAnim(playerPed, 'anim@heists@box_carry@', 'idle', 8.0, -8.0, -1, 49, 0, false, false, false)

    isHoldingTLift = true

    Citizen.CreateThread(function()
        while nearbyLifts[1] and DoesEntityExist(nearbyLifts[1]) do
            local ped = PlayerPedId()
            local pedPos = GetEntityCoords(ped)
            local forward = GetEntityForwardVector(ped)
            if isHoldingTLift then
                local targetX = pedPos.x + forward.x * 1.4
                local targetY = pedPos.y + forward.y * 1.4
                local targetZ = pedPos.z
                local current = GetEntityCoords(nearbyLifts[1])
                local newX = current.x + (targetX - current.x) * 0.35
                local newY = current.y + (targetY - current.y) * 0.35
                local _, groundZ = GetGroundZFor_3dCoord(newX, newY, pedPos.z + 2.0, false)
                local newZ = groundZ ~= 0.0 and groundZ or (pedPos.z - 1.0)
                SetEntityCoordsNoOffset(nearbyLifts[1], newX, newY, newZ, false, false, false)
                SetEntityHeading(nearbyLifts[1], GetEntityHeading(ped) + 180.0 + tLiftRotation)
                SetEntityCollision(nearbyLifts[1], false, false)
                local liftPosForCol = vector3(newX, newY, newZ)
                for veh in EnumerateVehicles() do
                    if DoesEntityExist(veh) then
                        local dist = #(liftPosForCol - GetEntityCoords(veh))
                        if dist < 12.0 then
                            SetEntityNoCollisionEntity(nearbyLifts[1], veh, true)
                            SetEntityNoCollisionEntity(veh, nearbyLifts[1], true)
                        end
                    end
                end
                if not (isBikeEngineRemoved and not isBikeEngineRepaired) then
                    ESX.ShowHelpNotification("~INPUT_FRONTEND_ACCEPT~ pour POSER le tlift au sol\n~INPUT_FRONTEND_RRIGHT~ pour annuler\n~INPUT_CELLPHONE_LEFT~/~INPUT_CELLPHONE_RIGHT~ pour pivoter")
                    if IsControlJustReleased(0, 191) and (GetGameTimer() - tLiftLastAction) > 500 then
                        ClearPedTasksImmediately(ped)
                        PlaceObjectOnGroundProperly(nearbyLifts[1])
                        FreezeEntityPosition(nearbyLifts[1], true)
                        SetEntityCollision(nearbyLifts[1], true, true)
                        isHoldingTLift = false
                        tLiftRotation = 0.0
                        tLiftLastAction = GetGameTimer()
                    end
                end
                if IsControlJustPressed(0, 174) or IsControlPressed(0, 174) then
                    tLiftRotation = tLiftRotation - 2.0
                end
                if IsControlJustPressed(0, 175) or IsControlPressed(0, 175) then
                    tLiftRotation = tLiftRotation + 2.0
                end
                if IsControlJustReleased(0, 194) then
                    ClearPedTasksImmediately(ped)
                    DeleteEntity(nearbyLifts[1])
                    nearbyLifts[1] = nil
                    isHoldingTLift = false
                    tLiftRotation = 0.0
                    TriggerServerEvent("items:usedd", "tlift")
                    break
                end
            end
            Citizen.Wait(0)
        end
    end)

    TriggerServerEvent("lift:addLift", GetEntityCoords(nearbyLifts[1]))
    TriggerServerEvent("items:used", "tlift")
end

-- Utilisation du pont de levage
RegisterNetEvent("benewww:mechanic:usepontlevage")
AddEventHandler("benewww:mechanic:usepontlevage", function()
    local playerJob = ESX.GetPlayerData().job.name
    local authorized = false

    for _, jobName in ipairs(Config.Jobs) do
        if playerJob == jobName then
            authorized = true
            break
        end
    end

    if authorized then
        Benewmoto.pont()
    else
        ESX.ShowNotification("~r~Vos compétences sont limitées, vous ne pouvez pas utiliser cet item")
    end
end)

-- Fonction pour poser le pont de levage
function Benewmoto.pont()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local vehicle = GetClosestVehicle(playerCoords.x, playerCoords.y, playerCoords.z, 5.0, 0, 70)

    if not DoesEntityExist(vehicle) then return end
    if GetVehicleNumberOfWheels(vehicle) ~= 2 then return end

    if bikeSupportObject and DoesEntityExist(bikeSupportObject) then
        DeleteEntity(bikeSupportObject)
        bikeSupportObject = nil
    end

    local liftModel = GetHashKey("benewww_bikelift")
    RequestModel(liftModel)
    while not HasModelLoaded(liftModel) do Wait(10) end

    local vehicleCoords = GetEntityCoords(vehicle)
    local vehicleHeading = GetEntityHeading(vehicle)
    bikeSupportObject = CreateObject(liftModel, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z, true, true, false)
    SetEntityHeading(bikeSupportObject, vehicleHeading)
    FreezeEntityPosition(bikeSupportObject, true)
    PlaceObjectOnGroundProperly(bikeSupportObject)
    SetModelAsNoLongerNeeded(liftModel)

    local newCoords = GetEntityCoords(bikeSupportObject)
    local forwardVec = GetEntityForwardVector(bikeSupportObject)
    local posX = newCoords.x + forwardVec.x * 0.8
    local posY = newCoords.y + forwardVec.y * 0.8
    local posZ = newCoords.z + 1.3

    SetEntityCoords(vehicle, posX, posY, posZ, false, false, false, true)
    SetEntityHeading(vehicle, vehicleHeading)
    AttachEntityToEntity(vehicle, bikeSupportObject, 0, 0.0, 0.7, 1.3, 0.0, 0.0, 0.0, false, false, false, false, 2, true)

    bikeLiftObject = vehicle
    TriggerServerEvent("items:used", "pontlevage")
end

function Benewmoto.ExtractBikeEngine()
    if not nearbyLifts[1] or not DoesEntityExist(nearbyLifts[1]) then return end
    if not bikeLiftObject or not DoesEntityExist(bikeLiftObject) then return end
    if bikeEngineEntity and DoesEntityExist(bikeEngineEntity) then DeleteEntity(bikeEngineEntity) end
    local modelName = "bodyshell"
    local modelHash = GetHashKey(modelName)
    RequestModel(modelHash)
    local t = GetGameTimer()
    while not HasModelLoaded(modelHash) and GetGameTimer() - t < 5000 do Wait(10) end
    if not HasModelLoaded(modelHash) then
        modelName = "prop_car_engine_01"
        modelHash = GetHashKey(modelName)
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do Wait(10) end
    end
    local bone = GetEntityBoneIndexByName(bikeLiftObject, "engine")
    local startPos = (bone ~= -1) and GetWorldPositionOfEntityBone(bikeLiftObject, bone) or GetEntityCoords(bikeLiftObject)
    local heading = GetEntityHeading(nearbyLifts[1])
    bikeEngineEntity = CreateObject(modelHash, startPos.x, startPos.y, startPos.z + 0.2, true, true, true)
    SetEntityHeading(bikeEngineEntity, heading)
    SetEntityInvincible(bikeEngineEntity, true)
    FreezeEntityPosition(bikeEngineEntity, false)
    SetEntityCollision(bikeEngineEntity, false, false)
    SetEntityVisible(bikeEngineEntity, true)
    SetEntityAsMissionEntity(bikeEngineEntity, true, true)
    SetModelAsNoLongerNeeded(modelName)
    isBikeEngineRemoved = true
    SetVehicleEngineOn(bikeLiftObject, false, false, true)
    SetVehicleUndriveable(bikeLiftObject, true)
    Benewmoto.StartBikeSmoke()
    if DUI and DUI.StartDUI then
        local dpos = GetEntityCoords(nearbyLifts[1])
        DUI.StartDUI(GetCurrentResourceName(), 8000, dpos)
    end
    Citizen.Wait(200)
    Benewmoto.AnimateBikeEngine()
end

function Benewmoto.RepairBikeEngine()
    if not bikeEngineEntity or not DoesEntityExist(bikeEngineEntity) then return end
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_WELDING', 0, true)
    local pos = GetEntityCoords(bikeEngineEntity)
    if DUI and DUI.StartDUI then
        DUI.StartDUI(GetCurrentResourceName(), 8000, pos)
    end
    Citizen.Wait(8000)
    ClearPedTasksImmediately(ped)
    isBikeEngineRepaired = true
    ESX.ShowNotification("~g~Moteur de moto réparé. Vous pouvez le réinstaller")
end

function Benewmoto.InstallBikeEngine()
    if not isBikeEngineRemoved or not isBikeEngineRepaired then return end
    if not bikeLiftObject or not DoesEntityExist(bikeLiftObject) then return end
    local pos = nearbyLifts[1] and GetEntityCoords(nearbyLifts[1]) or GetEntityCoords(bikeLiftObject)
    if DUI and DUI.StartDUI then
        DUI.StartDUI(GetCurrentResourceName(), 8000, pos)
    end
    if bikeEngineEntity and DoesEntityExist(bikeEngineEntity) then
        DetachEntity(bikeEngineEntity, true, true)
        SetEntityCollision(bikeEngineEntity, false, false)
        Benewmoto.AnimateBikeEngineToMoto()
        DeleteEntity(bikeEngineEntity)
        bikeEngineEntity = nil
    end
    SetVehicleEngineHealth(bikeLiftObject, 1000.0)
    SetVehicleUndriveable(bikeLiftObject, false)
    SetVehicleHandbrake(bikeLiftObject, false)
    SetVehicleEngineOn(bikeLiftObject, true, false, true)
    isBikeEngineRemoved = false
    isBikeEngineRepaired = false
    ESX.ShowNotification("~g~Moteur de moto installé avec succès !")
    if bikeSmokeFx then StopParticleFxLooped(bikeSmokeFx, false) bikeSmokeFx = nil end
end

-- Thread principal pour interaction avec les objets
Citizen.CreateThread(function()
    while true do
        local waitTime = 1000
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local helpShown = false

        if nearbyLifts[1] and DoesEntityExist(nearbyLifts[1]) and bikeLiftObject and DoesEntityExist(bikeLiftObject) then
            local liftCoords = GetEntityCoords(nearbyLifts[1])
            local bone = GetEntityBoneIndexByName(bikeLiftObject, "engine")
            local enginePos = bone ~= -1 and GetWorldPositionOfEntityBone(bikeLiftObject, bone) or GetEntityCoords(bikeLiftObject)
            local inFrontOfBay = #(enginePos - liftCoords) < 2.0
            local nearLift = #(playerCoords - liftCoords) < 2.4
            local canExtract = inFrontOfBay and not isBikeEngineRemoved
            local canInstall = inFrontOfBay and isBikeEngineRemoved and isBikeEngineRepaired
            local canRepair = nearLift and isBikeEngineRemoved and not isBikeEngineRepaired
            if canExtract then
                waitTime = 3
                if not helpShown then ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour enlever le moteur\n~INPUT_FRONTEND_RRIGHT~ pour annuler"); helpShown = true end
                if IsControlJustReleased(0, 51) then
                    Benewmoto.ExtractBikeEngine()
                end
            elseif canInstall then
                waitTime = 3
                if not helpShown then ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour remettre le moteur\n~INPUT_FRONTEND_RRIGHT~ pour annuler"); helpShown = true end
                if IsControlJustReleased(0, 51) then
                    Benewmoto.InstallBikeEngine()
                end
            elseif canRepair then
                waitTime = 3
                if not helpShown then ESX.ShowHelpNotification("~INPUT_THROW_GRENADE~ pour réparer le moteur\n~INPUT_FRONTEND_RRIGHT~ pour annuler"); helpShown = true end
                if IsControlJustReleased(0, 47) then
                    Benewmoto.RepairBikeEngine()
                end
            end
        end

        if nearbyLifts[1] and DoesEntityExist(nearbyLifts[1]) and isHoldingTLift then
            waitTime = 3
            if not helpShown then ESX.ShowHelpNotification("~INPUT_FRONTEND_ACCEPT~ pour POSER le tlift au sol\n~INPUT_FRONTEND_RRIGHT~ pour annuler\n~INPUT_CELLPHONE_LEFT~/~INPUT_CELLPHONE_RIGHT~ pour pivoter"); helpShown = true end
            if IsControlJustReleased(0, 191) and (GetGameTimer() - tLiftLastAction) > 500 then
                ClearPedTasksImmediately(playerPed)
                PlaceObjectOnGroundProperly(nearbyLifts[1])
                FreezeEntityPosition(nearbyLifts[1], true)
                SetEntityCollision(nearbyLifts[1], true, true)
                isHoldingTLift = false
                tLiftRotation = 0.0
                tLiftLastAction = GetGameTimer()
            end
        end

        -- Gestion de la ch�vre de levage
        if nearbyLifts[1] and DoesEntityExist(nearbyLifts[1]) then
            local liftCoords = GetEntityCoords(nearbyLifts[1])
            local nearLift = #(playerCoords - liftCoords) < 2.4
            if nearLift and not isHoldingTLift then
                waitTime = 3
                if not helpShown then ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour REPRENDRE le tlift\n~INPUT_FRONTEND_RRIGHT~ pour supprimer"); helpShown = true end
                if IsControlJustReleased(0, 51) then
                    RequestAnimDict('anim@heists@box_carry@')
                    while not HasAnimDictLoaded('anim@heists@box_carry@') do Wait(10) end
                    TaskPlayAnim(playerPed, 'anim@heists@box_carry@', 'idle', 8.0, -8.0, -1, 49, 0, false, false, false)
                FreezeEntityPosition(nearbyLifts[1], false)
                SetEntityCollision(nearbyLifts[1], false, false)
                isHoldingTLift = true
                tLiftLastAction = GetGameTimer()
                elseif IsControlJustReleased(0, 194) then
                    Benewmoto.DeleteChevre(nearbyLifts[1])
                    nearbyLifts[1] = nil
                end
            end
        end

        -- Gestion du pont de levage
        if bikeSupportObject and DoesEntityExist(bikeSupportObject) and not helpShown and not (isBikeEngineRemoved and not isBikeEngineRepaired) then
            local supportCoords = GetEntityCoords(bikeSupportObject)
            if #(playerCoords - supportCoords) < 2.0 then
                waitTime = 3
                ESX.ShowHelpNotification("~INPUT_FRONTEND_RRIGHT~ pour récupérer le support de moto")
                if IsControlJustReleased(0, 194) and not isRepairing then
                    Benewmoto.DeletePont()
                end
            end
        end

        Wait(waitTime)
    end
end)

-- Cleanup lors de l'arr�t de la ressource
AddEventHandler("onResourceStop", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    if bikeLiftObject and DoesEntityExist(bikeLiftObject) then
        DetachEntity(bikeLiftObject, true, true)
    end
    if bikeSupportObject and DoesEntityExist(bikeSupportObject) then DeleteEntity(bikeSupportObject) end
    if vehicleBodyObject and DoesEntityExist(vehicleBodyObject) then DeleteEntity(vehicleBodyObject) end
    if bikeEngineEntity and DoesEntityExist(bikeEngineEntity) then DeleteEntity(bikeEngineEntity) end
    if nearbyLifts[1] and DoesEntityExist(nearbyLifts[1]) then
        TriggerServerEvent("lift:removeLift", GetEntityCoords(nearbyLifts[1]))
        DeleteEntity(nearbyLifts[1])
    end

    isLiftActive = false
end)
function Benewmoto.StartBikeSmoke()
    if bikeSmokeFx then return end
    if not bikeLiftObject or not DoesEntityExist(bikeLiftObject) then return end
    local bone = GetEntityBoneIndexByName(bikeLiftObject, "engine")
    local pos = (bone ~= -1) and GetWorldPositionOfEntityBone(bikeLiftObject, bone) or GetEntityCoords(bikeLiftObject)
    RequestNamedPtfxAsset("core")
    while not HasNamedPtfxAssetLoaded("core") do Wait(10) end
    UseParticleFxAsset("core")
    bikeSmokeFx = StartParticleFxLoopedAtCoord("exp_grd_grenade_smoke", pos.x, pos.y, pos.z + 0.2, 0.0, 0.0, 0.0, 1.0, false, false, false, false)
    if bikeSmokeFx then SetParticleFxLoopedScale(bikeSmokeFx, 0.6) end
end
function Benewmoto.AnimateBikeEngineToMoto()
    if not bikeEngineEntity or not DoesEntityExist(bikeEngineEntity) then return end
    if not bikeLiftObject or not DoesEntityExist(bikeLiftObject) then return end
    local steps = 300
    local waitTime = 10
    local start = GetEntityCoords(bikeEngineEntity)
    local bone = GetEntityBoneIndexByName(bikeLiftObject, "engine")
    local targetBase = (bone ~= -1) and GetWorldPositionOfEntityBone(bikeLiftObject, bone) or GetEntityCoords(bikeLiftObject)
    local target = vector3(targetBase.x, targetBase.y, targetBase.z + 0.25)
    for i = 0, steps do
        local t = i / steps
        local nx = start.x + (target.x - start.x) * t
        local ny = start.y + (target.y - start.y) * t
        local nz = start.z + (target.z - start.z) * t
        SetEntityCoordsNoOffset(bikeEngineEntity, nx, ny, nz, false, false, false)
        Citizen.Wait(waitTime)
    end
end
function Benewmoto.AnimateBikeEngine()
    if not bikeEngineEntity or not DoesEntityExist(bikeEngineEntity) then return end
    if not nearbyLifts[1] or not DoesEntityExist(nearbyLifts[1]) then return end
    local steps = 300
    local waitTime = 10
    local start = GetEntityCoords(bikeEngineEntity)

    local minDim, maxDim = GetModelDimensions(GetEntityModel(nearbyLifts[1]))
    local height = (maxDim.z - minDim.z)
    local depth = (maxDim.y - minDim.y)
    local zOffset = height > 0.0 and height * 0.9 or 1.1
    local yOffset = depth > 0.0 and -(depth * 0.15) or -0.25
    local xOffset = 0.0

    local target = GetOffsetFromEntityInWorldCoords(nearbyLifts[1], xOffset, yOffset, zOffset)
    for i = 0, steps do
        local t = i / steps
        local nx = start.x + (target.x - start.x) * t
        local ny = start.y + (target.y - start.y) * t
        local nz = start.z + (target.z - start.z) * t
        SetEntityCoordsNoOffset(bikeEngineEntity, nx, ny, nz, false, false, false)
        Citizen.Wait(waitTime)
    end
    AttachEntityToEntity(bikeEngineEntity, nearbyLifts[1], 0, xOffset, yOffset, zOffset, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
end
