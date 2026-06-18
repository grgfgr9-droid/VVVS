ESX = exports['es_extended']:getSharedObject()

local inQuiz = false
local inDrive = false
local veh, blip
local checkpointIndex = 0
local faults = 0
local maxFaults = 5
local startPosition, startHeading

-- Création du Pédagogique Auto-école
CreateThread(function()
    local pedCfg = Config.SchoolPed
    RequestModel(joaat(pedCfg.model))
    while not HasModelLoaded(joaat(pedCfg.model)) do Wait(0) end
    local ped = CreatePed(4, joaat(pedCfg.model), pedCfg.coords.x, pedCfg.coords.y, pedCfg.coords.z-1, pedCfg.heading, false, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    FreezeEntityPosition(ped, true)

    while true do
        Wait(0)
        local dist = #(GetEntityCoords(PlayerPedId()) - pedCfg.coords)
        if dist < 2.0 then
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour parler au moniteur")
            if IsControlJustPressed(0, 38) then
                ESX.TriggerServerCallback('fb_drivingschool:hasDriverLicense', function(hasLicense)
                    if hasLicense then
                        ESX.ShowNotification("~b~Vous avez déjà un permis de conduire.")
                    else
                        -- Demande paiement avant de commencer le quiz
                        ESX.TriggerServerCallback('fb_drivingschool:payForDrivingTest', function(paid)
                            if paid then
                                SetNuiFocus(true, true)
                                SendNUIMessage({ action = "openQuiz" })
                                inQuiz = true
                            else
                                ESX.ShowNotification("~r~Vous n'avez pas assez d'argent pour passer le permis.")
                            end
                        end)
                    end
                end)
            end
        end
    end
end)

-- Réception du résultat du quiz depuis NUI
RegisterNUICallback("quizResult", function(data, cb)
    SetNuiFocus(false, false)
    inQuiz = false
    if data.passed then
        ESX.ShowNotification("~g~Bravo ! Vous avez réussi la théorie.")
        ESX.TriggerServerCallback('fb_drivingschool:setTheoryPassed', function() -- stocke côté serveur
            ESX.TriggerServerCallback('fb_drivingschool:chargeDrivingTest', function(charged)
                if charged then
                    Wait(500)
                    StartDrive()
                else
                    ESX.ShowNotification("~r~Vous n'avez pas assez d'argent pour poursuivre l'examen.")
                end
            end)
        end)
    else
        ESX.ShowNotification("~r~Échec ! Vous devrez réessayer.")
    end
    cb("ok")
end)

-- Fermeture du quiz depuis NUI
RegisterNUICallback("closeQuiz", function(data, cb)
    SetNuiFocus(false, false)
    inQuiz = false
    ESX.ShowNotification("~y~Examen annulé.")
    cb("ok")
end)


-- Mise à jour du HUD pendant la conduite
CreateThread(function()
    while true do
        if inDrive and veh then
           Wait(0)
           local speed = math.floor(GetEntitySpeed(veh) * 3.6)
           local elapsed = math.floor((GetGameTimer() - driveStartTime) / 1000)
           local minutes = string.format("%02d", math.floor(elapsed / 60))
           local seconds = string.format("%02d", elapsed % 60)

            exports['fb_timerbars']:DrawTextTimerBar("TEMPS", minutes .. ":" .. seconds)
            exports['fb_timerbars']:DrawTextTimerBar("CHECKPOINTS", checkpointIndex .. "/" .. #Config.Practical.checkpoints)
            exports['fb_timerbars']:DrawTextTimerBar("FAUTES", faults .. "/" .. maxFaults)
            exports['fb_timerbars']:DrawTextTimerBar("VITESSE", speed .. " km/h")
        else
            Wait(500)
        end
    end
end)

-- Démarrage de l'examen pratique
RegisterCommand("startdrive", function()
    StartDrive()
end, false)

function StartDrive()
    if inDrive then return end
    local cfg = Config.Practical
    ESX.Game.SpawnVehicle(cfg.vehicle, cfg.spawn.xyz, cfg.spawn.w, function(vehicle)
        veh = vehicle
        TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
        SetVehicleEngineOn(veh, true, true, false)
        faults = 0
        checkpointIndex = 0
        inDrive = true

        -- Sauvegarde de la position de départ
        startPosition = GetEntityCoords(PlayerPedId())
        startHeading = GetEntityHeading(PlayerPedId())

        -- Initialisation du timer de conduite
        driveStartTime = GetGameTimer()

        SendNUIMessage({ action = "openDrive", faults = maxFaults })
        NextCheckpoint()
    end)
end


-- Fin de l'examen pratique
function FinishDrive(success)
    inDrive = false
    if blip and DoesBlipExist(blip) then RemoveBlip(blip) end
    if veh and DoesEntityExist(veh) then
        ESX.Game.DeleteVehicle(veh)
    end

    if success then
        ESX.ShowNotification("~g~Examen pratique réussi !")
        StartLicensePhoto()
    else
        ESX.ShowNotification("~r~Échec de l'examen pratique.")
        -- Téléportation au point de départ
        if startPosition then
            SetEntityCoords(PlayerPedId(), startPosition.x, startPosition.y, startPosition.z, false, false, false, true)
            SetEntityHeading(PlayerPedId(), startHeading)
        end
    end
end

-- Gestion des checkpoints
function NextCheckpoint()
    checkpointIndex = checkpointIndex + 1
    local cfg = Config.Practical
    if checkpointIndex > #cfg.checkpoints then
        FinishDrive(true)
        return
    end

    local cp = cfg.checkpoints[checkpointIndex]
    if blip and DoesBlipExist(blip) then RemoveBlip(blip) end
    blip = AddBlipForCoord(cp.x, cp.y, cp.z)
    SetBlipRoute(blip, true)

    CreateThread(function()
        while inDrive do
            Wait(0)
            local dist = #(GetEntityCoords(PlayerPedId()) - cp)
            if dist < 5.0 then
                NextCheckpoint()
                return
            end
            CheckDrivingRules()
        end
    end)
end
local lastCollisionTime = 0
local collisionCooldown = 3000 -- 3 secondes entre fautes collisions

local lastSpeedFaultTime = 0
local speedFaultCooldown = 3000 -- 3 secondes entre fautes excès de vitesse

function CheckDrivingRules()
    if not veh or not inDrive then return end

    local speed = GetEntitySpeed(veh) * 3.6

    local currentTime = GetGameTimer()

    -- Gestion excès de vitesse avec cooldown
    if speed > Config.Practical.speedLimit + 8.0 then
        if currentTime - lastSpeedFaultTime > speedFaultCooldown then
            AddFault("Excès de vitesse")
            lastSpeedFaultTime = currentTime
        end
    end

    -- Gestion collision avec cooldown
    if HasEntityCollidedWithAnything(veh) then
        if currentTime - lastCollisionTime > collisionCooldown then
            AddFault("Collision")
            lastCollisionTime = currentTime
            ClearEntityLastDamageEntity(veh)
        end
    end
end

function AddFault(reason)
    faults = faults + 1
    local faultsLeft = maxFaults - faults

    -- SendNUIMessage({ action = "updateFaults", faults = faultsLeft })
    ESX.ShowNotification("~r~Faute:~s~ " .. reason)

    if faultsLeft <= 2 and faultsLeft > 0 then
        ESX.ShowNotification("~o~Attention ! Il vous reste seulement " .. faultsLeft .. " chance(s) avant l'échec.")
    end

    if faults >= maxFaults then
        FinishDrive(false)
    end
end

function StartLicensePhoto()
    local playerPed = PlayerPedId()
    local cam = nil
    local cameraActive = false
    local draw = false

    -- Coords où placer le joueur pour la photo
    local photoCoords = vector3(4.54, -664.56, 32.48)
    local heading = 181.84

    -- Téléportation du joueur et setup caméra
    SetEntityCoords(playerPed, photoCoords, false, false, false, true)
    SetEntityHeading(playerPed, heading)
    FreezeEntityPosition(playerPed, true)

    if not cam then
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    end

    local camOffset = 2.1
    local camHeight = 0.3
    local camCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, camOffset, 0.0)
    SetCamCoord(cam, camCoords.x - 0.1, camCoords.y, camCoords.z + camHeight)
    SetCamFov(cam, 35.0)
    RenderScriptCams(true, false, 1500, true, true)
    SetCamActive(cam, true)

    -- Affichage du cadre lumineux
    draw = true
    local playerPed = PlayerPedId()

    CreateThread(function()
        while draw do
            DrawBox(
                2.9374, -664.4868, 31.58,
                6.157, -664.1793, 38.1418,
                20, 20, 20, 255
            )

            local coords = GetEntityCoords(playerPed)
            DrawLightWithRange(
                coords.x, coords.y, coords.z + 1.0, -- position de la lumière
                255, 255, 255,                      -- couleur RGB
                10.0,                               -- portée
                1.0                                 -- intensité
            )

            Wait(0)
        end
    end)

    -- Prise de la photo
    ExecuteCommand("e crossarms5")
    Wait(1500)
    local playerPedID = GetPlayerServerId(PlayerId())
    TriggerServerEvent('_CH:_CH_ID_CARD_SCREENSHOT', playerPedID, "driver_license")
    ESX.ShowNotification("~g~Le permis vous a été délivré. Félicitations et bonne route !")

    -- Fin
    Wait(1500)
    draw = false
    RenderScriptCams(false, false, 0, true, true)
    DestroyCam(cam, false)
    FreezeEntityPosition(playerPed, false)
    SetEntityCoords(playerPed, startPosition.x, startPosition.y, startPosition.z, false, false, false, true)
    SetEntityHeading(playerPed, startHeading)
end

CreateThread(function()
    while true do
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)

        -- Ne dessiner que le checkpoint actuel si on est en conduite
        if inDrive and checkpointIndex > 0 and checkpointIndex <= #Config.Practical.checkpoints then
            local checkpoint = Config.Practical.checkpoints[checkpointIndex]
            DrawMarker(
                1,                                     -- type (cercle)
                checkpoint.x, checkpoint.y, checkpoint.z - 1.0, -- position
                0.0, 0.0, 0.0,                        -- offset
                0.0, 0.0, 0.0,                        -- rotation
                3.0, 3.0, 1.5,                        -- scale (plus grand)
                0, 150, 255, 220,                     -- couleur (bleu clair semi-transparent)
                false, true, 2, nil, nil, false       -- options
            )

            -- Affichage d'un message en bas de l'écran
            local instruction = "Avancez jusqu'au prochain checkpoint et respectez la vitesse !"
            SetTextFont(4)
            SetTextProportional(1)
            SetTextScale(0.5, 0.5) -- plus grand
            SetTextColour(255, 255, 255, 255)
            SetTextDropShadow()
            SetTextEdge(2, 0, 0, 0, 150)
            SetTextDropShadow()
            SetTextOutline()
            SetTextEntry("STRING")
            AddTextComponentString(instruction)
            DrawText(0.18, 0.93) -- plus à gauche et légèrement plus haut
            -- Vérifie si le joueur est dans le checkpoint
            if #(coords - vector3(checkpoint.x, checkpoint.y, checkpoint.z)) < 3.0 then
                -- Ici tu peux gérer la validation du checkpoint
                -- Exemple : print("Checkpoint atteint !")
            end
        end

        Wait(0)
    end
end)


-- Commande pour lancer la théorie ou la pratique selon l'état
theoryOrDrive = function()
    ESX.TriggerServerCallback('fb_drivingschool:hasTheoryPassed', function(passed)
        if passed then
            StartDrive()
        else
            SetNuiFocus(true, true)
            SendNUIMessage({ action = "openQuiz" })
            inQuiz = true
        end
    end)
end

RegisterCommand("startschool", function()
    theoryOrDrive()
end, false)
