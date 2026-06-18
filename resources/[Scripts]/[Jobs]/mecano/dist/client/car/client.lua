-- Dépendances et framework
local liftModel = "xs_prop_x18_engine_hoist_02a"
local liftEntity = nil
local liftSpawned = false
local engineEntity = nil
local isHoldingEngine = false
local isHoldingHoist = false
local hoistRotation = 0.0
local enginesList = {}
local vehicleToRepair = nil
local vehiclesEngineRemoved = {}

Mecano = {}

-- Énumérateur de véhicules pour parcourir les entités côté client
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

-- Initialisation ESX pour notifications et vérification du job
local ESXFramework = exports[Config.Framework]
ESX = ESXFramework.getSharedObject()

-- Utilisation de l'item chèvre de levage
RegisterNetEvent("benewww:mechanic:usechevre")
AddEventHandler("benewww:mechanic:usechevre", function()
    local playerJob = ESX.GetPlayerData().job.name
    local authorized = false

    for _, jobName in ipairs(Config.Jobs) do
        if playerJob == jobName then
            authorized = true
            break
        end
    end

    if not authorized then
        ESX.ShowNotification("~r~Vos compétences sont limitées, vous ne pouvez pas utiliser cet item")
        return
    end

    -- Si une chèvre est déjà présente, la retirer
    if Mecano.RemoveChevreIfExists(_) then
        TriggerServerEvent("items:usedd", "chlevage")
        return
    end

    -- Sinon, poser une chèvre de levage
    local playerPed = PlayerPedId()
    Mecano.SpawnChevre(_, playerPed)
    TriggerServerEvent("items:used", "chlevage")
end)

-- Vérifie si un moteur est déjà réparé
function Mecano.IsEngineRepaired(_, engine)
    if not engine then return false end
    for _, v in ipairs(enginesList) do
        if v.entity == engine then
            return v.repaired == true
        end
    end
    return false
end

-- Récupère le véhicule devant le joueur
function Mecano.GetFrontVehicle(_, playerPed)
    local veh = GetVehiclePedIsIn(playerPed, false)
    if veh == 0 then
        local playerCoords = GetEntityCoords(playerPed)
        local forwardVector = GetEntityForwardVector(playerPed)
        local checkPos = playerCoords + forwardVector * 3.0
        veh = GetClosestVehicle(checkPos.x, checkPos.y, checkPos.z, 3.0, 0, 71)
    end
    return veh
end

-- État moteur retiré pour un véhicule
function Mecano.SetVehicleEngineRemoved(_, vehicle, removed)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return end
    vehiclesEngineRemoved[vehicle] = removed and true or false
end

function Mecano.IsVehicleEngineRemoved(_, vehicle)
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return false end
    return vehiclesEngineRemoved[vehicle] == true
end

-- Applique en continu l'inconduisibilité pour les véhicules au moteur retiré
Citizen.CreateThread(function()
    local tipShownForVeh = nil
    while true do
        local playerPed = PlayerPedId()
        local currentVeh = GetVehiclePedIsIn(playerPed, false)
        for veh, removed in pairs(vehiclesEngineRemoved) do
            if removed and DoesEntityExist(veh) then
                SetVehicleEngineOn(veh, false, true, true)
                SetVehicleUndriveable(veh, true)
                SetVehicleEngineHealth(veh, 0.0)
                -- Si le joueur est conducteur, neutraliser les contrôles
                if currentVeh == veh and GetPedInVehicleSeat(veh, -1) == playerPed then
                    DisableControlAction(0, 71, true) -- accélérer
                    DisableControlAction(0, 72, true) -- freiner
                    DisableControlAction(0, 59, true) -- direction gauche/droite
                    DisableControlAction(0, 60, true) -- direction haut/bas
                    SetVehicleHandbrake(veh, true)
                    if tipShownForVeh ~= veh then
                        ESX.ShowNotification("~r~Moteur retiré: véhicule inconduisible")
                        tipShownForVeh = veh
                    end
                end
            end
        end
        if currentVeh == 0 then tipShownForVeh = nil end
        Citizen.Wait(0)
    end
end)

-- Animation du moteur lors du levage
function Mecano.AnimateEngine(_, startHeight, endHeight)
    local steps = 500
    local waitTime = 10
    for i = 0, steps do
        local posZ = startHeight + (endHeight - startHeight) / steps * i
        AttachEntityToEntity(
            engineEntity, liftEntity, 0,
            -0.15, -1.0, posZ,
            0.0, 0.0, 0.0,
            false, false, false, false,
            2, true
        )
        Citizen.Wait(waitTime)
    end
end

-- Distance entre le moteur et le véhicule
function Mecano.GetVehicleEngineDistance(_, vehicle)
    if vehicle ~= 0 and DoesEntityExist(vehicle) then
        local boneIndex = GetEntityBoneIndexByName(vehicle, "engine")
        local enginePos = boneIndex ~= -1 and GetWorldPositionOfEntityBone(vehicle, boneIndex) or GetEntityCoords(vehicle)
        local liftPos = GetEntityCoords(liftEntity)
        return #(enginePos - liftPos)
    end
    return nil
end

-- Cherche un moteur réparé à proximité
function Mecano.GetNearbyRepairedEngine(_)
    if not isHoldingEngine and #enginesList > 0 then
        local liftCoords = GetEntityCoords(liftEntity)
        for i, engine in ipairs(enginesList) do
            if engine.repaired and not engine.broken and DoesEntityExist(engine.entity) then
                local distance = #(liftCoords - GetEntityCoords(engine.entity))
                if distance < 2.0 then
                    return i
                end
            end
        end
    end
    return nil
end

-- Cherche n'importe quel moteur au sol (non tenu) à proximité
function Mecano.GetNearbyEngine(_)
    if #enginesList > 0 then
        local liftCoords = GetEntityCoords(liftEntity)
        for i, engine in ipairs(enginesList) do
            if not engine.hold and DoesEntityExist(engine.entity) then
                local distance = #(liftCoords - GetEntityCoords(engine.entity))
                if distance < 2.0 then
                    return i
                end
            end
        end
    end
    return nil
end

-- Supprime la chèvre si elle existe
function Mecano.DeleteChevre(_)
    if not isHoldingEngine then
        DeleteEntity(liftEntity)
        liftEntity = nil
        liftSpawned = false
        TriggerServerEvent("items:usedd", "chlevage")
    end
end

-- Supprime la chèvre si elle est déjà active
function Mecano.RemoveChevreIfExists(_)
    if liftSpawned then
        if DoesEntityExist(liftEntity) then
            ClearPedTasksImmediately(PlayerPedId())
            DetachEntity(liftEntity, true, true)
            DeleteEntity(liftEntity)
        end
        if DoesEntityExist(engineEntity) then DeleteEntity(engineEntity) end
        liftSpawned = false
        liftEntity = nil
        engineEntity = nil
        isHoldingHoist = false
        return true
    end
    return false
end

-- Spawne la chèvre de levage
function Mecano.SpawnChevre(_, playerPed)
    RequestModel(liftModel)
    while not HasModelLoaded(liftModel) do
        Wait(10)
    end

    local pos = GetEntityCoords(playerPed)
    local forward = GetEntityForwardVector(playerPed) * 1.5
    liftEntity = CreateObject(GetHashKey(liftModel), pos.x + forward.x, pos.y + forward.y, pos.z + 0.1, true, true, true)

    -- Oriente la chèvre dans le sens opposé au joueur (180°)
    SetEntityHeading(liftEntity, GetEntityHeading(playerPed) + 180.0)
    SetEntityInvincible(liftEntity, true)
    FreezeEntityPosition(liftEntity, false)
    SetEntityCollision(liftEntity, false, false)
    SetEntityVisible(liftEntity, true)
    SetEntityAsMissionEntity(liftEntity, true, true)
    SetModelAsNoLongerNeeded(liftModel)

    -- Mode "poussée au sol": collision active, suivi de la position du joueur
    SetEntityCollision(liftEntity, true, true)
    FreezeEntityPosition(liftEntity, false)
    PlaceObjectOnGroundProperly(liftEntity)

    -- Animation de tenue (mains sur la barre)
    RequestAnimDict('anim@heists@box_carry@')
    while not HasAnimDictLoaded('anim@heists@box_carry@') do Wait(10) end
    TaskPlayAnim(playerPed, 'anim@heists@box_carry@', 'idle', 8.0, -8.0, -1, 49, 0, false, false, false)

    isHoldingHoist = true
    liftSpawned = true

    Citizen.CreateThread(function()
        local hasShownExtractTip = false
        local hasShownInstallTip = false
        local hasShownPickupTip = false
        while DoesEntityExist(liftEntity) do
            local ped = PlayerPedId()
            local pedPos = GetEntityCoords(ped)
            local forward = GetEntityForwardVector(ped)
            
            if isHoldingHoist then

            -- Cible devant le joueur, légèrement décalée
            local targetX = pedPos.x + forward.x * 1.4
            local targetY = pedPos.y + forward.y * 1.4
            local targetZ = pedPos.z

            local current = GetEntityCoords(liftEntity)
            local newX = current.x + (targetX - current.x) * 0.35
            local newY = current.y + (targetY - current.y) * 0.35

            -- Ajuste Z au sol
            local _, groundZ = GetGroundZFor_3dCoord(newX, newY, pedPos.z + 2.0, false)
            local newZ = groundZ ~= 0.0 and groundZ or (pedPos.z - 1.0)

            SetEntityCoordsNoOffset(liftEntity, newX, newY, newZ, false, false, false)
            -- Maintient une orientation inversée par rapport au joueur (base 180°) + rotation manuelle
            SetEntityHeading(liftEntity, GetEntityHeading(ped) + 180.0 + hoistRotation)

            -- Désactiver collision entre la chèvre et les véhicules proches (<= 12m)
            local liftPosForCol = vector3(newX, newY, newZ)
            for veh in EnumerateVehicles() do
                if DoesEntityExist(veh) then
                    local dist = #(liftPosForCol - GetEntityCoords(veh))
                    if dist < 12.0 then
                        SetEntityNoCollisionEntity(liftEntity, veh, true)
                        SetEntityNoCollisionEntity(veh, liftEntity, true)
                    end
                end
            end

            -- Détection du véhicule et de la proximité du compartiment moteur
            local vehicle = Mecano.GetFrontVehicle(_, ped)
            local distance = Mecano.GetVehicleEngineDistance(_, vehicle)
            local holdingEngine = isHoldingEngine
            local inFrontOfBay = (vehicle ~= 0) and distance and distance < 1.6
            local canExtract = inFrontOfBay and not holdingEngine
            local canInstall = inFrontOfBay and holdingEngine
            local nearEngineIndex = Mecano.GetNearbyEngine(_)

            -- Notifications dynamiques selon le contexte
            if canExtract then
                ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour DÉPOSER (retirer) le moteur\n~INPUT_FRONTEND_RRIGHT~ pour annuler\n~INPUT_CELLPHONE_LEFT~/~INPUT_CELLPHONE_RIGHT~ pour pivoter")
                if not hasShownExtractTip then
                    ESX.ShowNotification("~g~Dépose possible: appuyez sur E pour retirer le moteur")
                    hasShownExtractTip = true
                end
                hasShownInstallTip = false
                hasShownPickupTip = false
            elseif canInstall then
                local repaired = Mecano.IsEngineRepaired(_, engineEntity)
                if repaired then
                    ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour DÉPOSER le moteur dans le véhicule\n~INPUT_FRONTEND_RRIGHT~ pour annuler\n~INPUT_CELLPHONE_LEFT~/~INPUT_CELLPHONE_RIGHT~ pour pivoter")
                    if not hasShownInstallTip then
                        ESX.ShowNotification("~g~Installation possible: appuyez sur E pour remettre le moteur")
                        hasShownInstallTip = true
                    end
                else
                    ESX.ShowHelpNotification("Réparez le moteur avant de l’installer\n~INPUT_CONTEXT~ pour POSER au sol\n~INPUT_FRONTEND_RRIGHT~ pour annuler")
                    hasShownInstallTip = false
                end
                hasShownExtractTip = false
                hasShownPickupTip = false
            elseif nearEngineIndex then
                local eng = enginesList[nearEngineIndex]
                if eng and (not eng.repaired or eng.broken) then
                    ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour PRENDRE le moteur au sol\n~INPUT_FRONTEND_RRIGHT~ pour annuler")
                    if not hasShownPickupTip then
                        ESX.ShowNotification("~y~Réparation possible: E pour prendre")
                        hasShownPickupTip = true
                    end
                else
                    ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour PRENDRE le moteur au sol\n~INPUT_FRONTEND_RRIGHT~ pour annuler\n~INPUT_CELLPHONE_LEFT~/~INPUT_CELLPHONE_RIGHT~ pour pivoter")
                    if not hasShownPickupTip then
                        ESX.ShowNotification("~g~Pickup possible: appuyez sur E pour charger le moteur")
                        hasShownPickupTip = true
                    end
                end
                hasShownExtractTip = false
                hasShownInstallTip = false
            else
                if holdingEngine then
                    ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour POSER le moteur au sol\n~INPUT_FRONTEND_RRIGHT~ pour annuler\n~INPUT_CELLPHONE_LEFT~/~INPUT_CELLPHONE_RIGHT~ pour pivoter")
                else
                    ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour poser\n~INPUT_FRONTEND_RRIGHT~ pour annuler\n~INPUT_CELLPHONE_LEFT~/~INPUT_CELLPHONE_RIGHT~ pour pivoter")
                end
                hasShownExtractTip = false
                hasShownInstallTip = false
                hasShownPickupTip = false
            end

            -- Pivoter gauche/droite
            if IsControlJustPressed(0, 174) or IsControlPressed(0, 174) then
                hoistRotation = hoistRotation - 2.0
            end
            if IsControlJustPressed(0, 175) or IsControlPressed(0, 175) then
                hoistRotation = hoistRotation + 2.0
            end

            -- Annuler et supprimer (Backspace)
            if IsControlJustReleased(0, 194) then
                ClearPedTasksImmediately(ped)
                DeleteEntity(liftEntity)
                liftEntity = nil
                isHoldingHoist = false
                liftSpawned = false
                hoistRotation = 0.0
                TriggerServerEvent("items:usedd", "chlevage")
                break
            end

            -- Action contextuelle sur E/G: extraire / installer / réparer / prendre / poser au sol
            if IsControlJustReleased(0, 51) then
                ClearPedTasksImmediately(ped)
                if canExtract then
                    Mecano.ExtractEngineFromVehicle(_, vehicle)
                    hasShownExtractTip = false
                elseif canInstall and Mecano.IsEngineRepaired(_, engineEntity) then
                    Mecano.InstallEngineInVehicle(_, vehicle)
                    hasShownInstallTip = false
                elseif nearEngineIndex and not holdingEngine then
                    Mecano.PickupEngineFromGround(_, nearEngineIndex)
                    hasShownPickupTip = false
                elseif holdingEngine then
                    Mecano.PlaceEngineOnGround(_)
                    hasShownInstallTip = false
                else
                    PlaceObjectOnGroundProperly(liftEntity)
                    SetEntityCollision(liftEntity, true, true)
                    FreezeEntityPosition(liftEntity, true)
                    isHoldingHoist = false
                    hoistRotation = 0.0
                    -- Ne pas quitter la boucle: permettre de REPRENDRE la chèvre ensuite
                end
            end

            -- Réparer le moteur au sol (G)
            if IsControlJustReleased(0, 47) and nearEngineIndex and not holdingEngine then
                local eng = enginesList[nearEngineIndex]
                if eng and (not eng.repaired or eng.broken) then
                    Mecano.RepairEngineOnGround(_, nearEngineIndex)
                    hasShownPickupTip = false
                end
            end

            Citizen.Wait(0)
            
            else
                -- isHoldingHoist == false : permettre de REPRENDRE la chèvre posée
                local liftPos = GetEntityCoords(liftEntity)

                -- Désactiver collision entre la chèvre posée et les véhicules proches (<= 12m)
                for veh in EnumerateVehicles() do
                    if DoesEntityExist(veh) then
                        local dist = #(liftPos - GetEntityCoords(veh))
                        if dist < 12.0 then
                            SetEntityNoCollisionEntity(liftEntity, veh, true)
                            SetEntityNoCollisionEntity(veh, liftEntity, true)
                        end
                    end
                end
                local distToLift = #(liftPos - pedPos)
                if distToLift < 2.0 then
                    ESX.ShowHelpNotification("~INPUT_CONTEXT~ pour REPRENDRE la chèvre\n~INPUT_FRONTEND_RRIGHT~ pour supprimer")
                    if IsControlJustReleased(0, 51) then
                        -- Reprendre la chèvre: animation et déverrouillage
                        RequestAnimDict('anim@heists@box_carry@')
                        while not HasAnimDictLoaded('anim@heists@box_carry@') do Wait(10) end
                        TaskPlayAnim(ped, 'anim@heists@box_carry@', 'idle', 8.0, -8.0, -1, 49, 0, false, false, false)
                        FreezeEntityPosition(liftEntity, false)
                        SetEntityCollision(liftEntity, true, true)
                        isHoldingHoist = true
                        ESX.ShowNotification("~g~Chèvre reprise")
                    elseif IsControlJustReleased(0, 194) then
                        -- Supprimer la chèvre posée
                        DeleteEntity(liftEntity)
                        liftEntity = nil
                        isHoldingHoist = false
                        liftSpawned = false
                        hoistRotation = 0.0
                        TriggerServerEvent("items:usedd", "chlevage")
                        break
                    end
                end
                Citizen.Wait(0)
            end
        end
    end)
end

-- Prendre un moteur depuis le sol
function Mecano.PickupEngineFromGround(_, engineIndex)
    local engine = enginesList[engineIndex]
    if engine.hold then return end
    engine.hold = true
    isHoldingEngine = true
    engineEntity = engine.entity

    FreezeEntityPosition(engineEntity, false)
    SetEntityCollision(engineEntity, true, true)
    AttachEntityToEntity(engineEntity, liftEntity, 0, -0.15, -1.0, 0.2, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
    Mecano.AnimateEngine(_, 0.3, 1.2)
end

-- Extraire un moteur depuis un véhicule
function Mecano.ExtractEngineFromVehicle(_, vehicle)
    if DoesEntityExist(engineEntity) then DeleteEntity(engineEntity) end

    RequestModel("prop_car_engine_01")
    while not HasModelLoaded("prop_car_engine_01") do Wait(10) end

    local pos = GetEntityCoords(liftEntity)
    local heading = GetEntityHeading(liftEntity)
    engineEntity = CreateObject(GetHashKey("prop_car_engine_01"), pos.x, pos.y, pos.z + 0.5, true, true, true)

    SetEntityHeading(engineEntity, heading)
    SetEntityInvincible(engineEntity, true)
    FreezeEntityPosition(engineEntity, false)
    SetEntityCollision(engineEntity, false, false)
    SetEntityVisible(engineEntity, true)
    SetEntityAsMissionEntity(engineEntity, true, true)
    SetModelAsNoLongerNeeded("prop_car_engine_01")

    AttachEntityToEntity(engineEntity, liftEntity, 0, -0.15, -1.0, 0.1, 0.0, 0.0, 0.0, false, false, false, false, 2, true)

    -- Le moteur est désormais tenu par la chèvre
    isHoldingEngine = true

    -- Marquer le moteur comme retiré côté véhicule et le rendre indisponible à la conduite
    if DoesEntityExist(vehicle) then
        Mecano.SetVehicleEngineRemoved(_, vehicle, true)
        SetVehicleEngineOn(vehicle, false, false, true)
        SetVehicleUndriveable(vehicle, true)
        SetVehicleEngineHealth(vehicle, 0.0)
        -- Ouvrir le capot pour visualiser l'absence
        SetVehicleDoorOpen(vehicle, 4, false, false)
    end

    -- Affiche la barre de progression DUI pendant l'extraction du moteur
    if DUI and DUI.StartDUI and liftEntity then
        local pos = GetEntityCoords(liftEntity)
        DUI.StartDUI(GetCurrentResourceName(), 8000, pos)
    end

    Citizen.SetTimeout(8100, function()
        local foundEngine = nil
        for _, v in ipairs(enginesList) do
            if v.entity == engineEntity then
                foundEngine = v
                break
            end
        end
        if not foundEngine then
            table.insert(enginesList, {
                entity = engineEntity,
                coords = GetEntityCoords(engineEntity),
                repaired = false,
                broken = true,
                hold = true
            })
        else
            foundEngine.hold = true
        end
    end)

    Citizen.Wait(200)
    Mecano.AnimateEngine(_, 0.3, 1.2)
end

-- Poser le moteur au sol depuis la chèvre
function Mecano.PlaceEngineOnGround(_)
    if not DoesEntityExist(engineEntity) then return end
    local liftPos = GetEntityCoords(liftEntity)
    local heading = GetEntityHeading(liftEntity)

    DetachEntity(engineEntity, true, true)
    SetEntityCollision(engineEntity, true, true)
    SetEntityCoords(engineEntity, liftPos.x, liftPos.y, liftPos.z + 0.3, false, false, false, true)
    PlaceObjectOnGroundProperly(engineEntity)
    SetEntityHeading(engineEntity, heading)
    FreezeEntityPosition(engineEntity, true)

    -- Met à jour l’état dans la liste des moteurs
    for _, v in ipairs(enginesList) do
        if v.entity == engineEntity then
            v.hold = false
            v.coords = GetEntityCoords(engineEntity)
            break
        end
    end

    isHoldingEngine = false
    ESX.ShowNotification("~g~Moteur déposé au sol")
end

-- Installer un moteur dans un véhicule
function Mecano.InstallEngineInVehicle(_, vehicle)
    if Mecano.IsEngineRepaired(_, engineEntity) then
        local pos = GetEntityCoords(liftEntity)

        -- Affiche la barre de progression DUI pendant l'installation du moteur
        if DUI and DUI.StartDUI then
            DUI.StartDUI(GetCurrentResourceName(), 8000, pos)
        end

        -- Éviter les heurts avec le véhicule pendant la descente d'animation
        if DoesEntityExist(engineEntity) then
            SetEntityCollision(engineEntity, false, false)
        end

        Citizen.SetTimeout(8100, function()
            if DoesEntityExist(engineEntity) then DeleteEntity(engineEntity) end
            for i = #enginesList, 1, -1 do
                if enginesList[i].entity == engineEntity then table.remove(enginesList, i) break end
            end
            if DoesEntityExist(vehicle) then
                -- Moteur remis: réparation et remise en état de conduite
                SetVehicleEngineHealth(vehicle, 1000.0)
                -- Ne pas réparer la carrosserie pour éviter de remettre le capot
                SetVehicleUndriveable(vehicle, false)
                SetVehicleHandbrake(vehicle, false)
                SetVehicleEngineOn(vehicle, true, false, true) -- démarre le moteur après installation
                -- Lever toute éventuelle limite de vitesse résiduelle
                SetVehicleMaxSpeed(vehicle, 999.0)
                Mecano.SetVehicleEngineRemoved(_, vehicle, false)
                -- Laisser l'état du capot tel qu'il était (ouvert / retiré)
            end
            engineEntity = nil
            isHoldingEngine = false
            ESX.ShowNotification("~g~Moteur installé avec succès !")
        end)
        Mecano.AnimateEngine(_, 1.2, 0.2)
        -- Ne pas toucher aux collisions de la chèvre ici
    end
end

-- Le script contient d’autres fonctions pour poser le moteur, suivre la chèvre et afficher les aides à l’écran.
-- Elles peuvent être renommées de façon similaire avec des noms explicites et les commentaires appropriés.
-- Réparer un moteur posé au sol à proximité de la chèvre
function Mecano.RepairEngineOnGround(_, engineIndex)
    local engine = enginesList[engineIndex]
    if not engine or not DoesEntityExist(engine.entity) then return end

    -- Vérif job
    local playerJob = ESX.GetPlayerData().job.name
    local authorized = false
    for _, jobName in ipairs(Config.Jobs) do
        if playerJob == jobName then authorized = true break end
    end
    if not authorized then
        ESX.ShowNotification("~r~Vous n'avez pas l'autorisation de réparer ce moteur")
        return
    end

    -- Lancer animation et DUI
    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_WELDING', 0, true)
    local pos = GetEntityCoords(engine.entity)
    if DUI and DUI.StartDUI then
        DUI.StartDUI(GetCurrentResourceName(), 8000, pos)
    end

    Citizen.SetTimeout(8100, function()
        ClearPedTasksImmediately(ped)
        engine.repaired = true
        engine.broken = false
        ESX.ShowNotification("~g~Moteur réparé. Vous pouvez l'installer")
    end)
end

-- Marquer un moteur comme réparé via son entity (pour context menu externe)
function Mecano.MarkEngineRepairedByEntity(_, entity)
    if not entity or not DoesEntityExist(entity) then return end
    local found = false
    for _, v in ipairs(enginesList) do
        if v.entity == entity then
            v.repaired = true
            v.broken = false
            found = true
            break
        end
    end
    if not found then
        table.insert(enginesList, {
            entity = entity,
            coords = GetEntityCoords(entity),
            repaired = true,
            broken = false,
            hold = false
        })
    end
    ESX.ShowNotification("~g~Moteur marqué réparé.")
end

RegisterNetEvent("benewww:mechanic:markEngineRepaired")
AddEventHandler("benewww:mechanic:markEngineRepaired", function(entity)
    Mecano.MarkEngineRepairedByEntity(_, entity)
end)
