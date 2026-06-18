local pedModels = {
    "a_m_y_business_01",
    "a_f_y_business_01",
    "a_m_m_tourist_01",
    "a_f_m_tourist_01",
    "a_m_m_business_01",
    "g_m_y_famdnf_01",
    "a_m_y_student_01",
    "a_f_y_student_01",
    "a_m_y_vinewood_01",
    "a_f_y_vinewood_01"
}

function SpawnStationNPCs(train)
    Citizen.CreateThread(function()
        -- Chargement des modèles
        for _, model in ipairs(pedModels) do
            RequestModel(GetHashKey(model))
        end
        
        local timeout = 0
        while not HasModelLoaded(GetHashKey(pedModels[1])) and timeout < 100 do 
            Wait(10) 
            timeout = timeout + 1
        end

        local carriages = {}
        -- Moteur
        table.insert(carriages, train)
        -- Wagons (vérifier jusqu'à 12)
        for i = 1, 12 do
            local carriage = GetTrainCarriage(train, i)
            if carriage and DoesEntityExist(carriage) then
                table.insert(carriages, carriage)
            end
        end
        
        local spawnedStationNPCs = {}

        for _, carriage in ipairs(carriages) do
            local carriagePos = GetEntityCoords(carriage)
            local carriageHeading = GetEntityHeading(carriage)
            
            -- Essayer de trouver le côté du quai (Gauche ou Droite)
            -- Nous cherchons une coordonnée sûre à ~3-5 mètres sur le côté
            local leftOffset = GetOffsetFromEntityInWorldCoords(carriage, -4.5, 0.0, 0.0)
            local rightOffset = GetOffsetFromEntityInWorldCoords(carriage, 4.5, 0.0, 0.0)
            
            -- GetSafeCoordForPed(x, y, z, onGround, flags, 0)
            local foundLeft, leftSafe = GetSafeCoordForPed(leftOffset.x, leftOffset.y, leftOffset.z, false, 0, 16)
            local foundRight, rightSafe = GetSafeCoordForPed(rightOffset.x, rightOffset.y, rightOffset.z, false, 0, 16)
            
            local validSpawns = {}
            
            -- Validation simple : La coordonnée Z ne doit pas être trop différente du Z du wagon
            -- Les quais sont généralement au même niveau ou légèrement plus bas
            if foundLeft and math.abs(leftSafe.z - carriagePos.z) < 3.0 then
                table.insert(validSpawns, leftSafe)
            end
            if foundRight and math.abs(rightSafe.z - carriagePos.z) < 3.0 then
                table.insert(validSpawns, rightSafe)
            end
            
            if #validSpawns > 0 then
                -- Faire descendre les passagers existants (Immersif)
                local maxSeats = GetVehicleMaxNumberOfPassengers(carriage)
                for seat = 0, maxSeats - 1 do
                    if not IsVehicleSeatFree(carriage, seat) then
                        local ped = GetPedInVehicleSeat(carriage, seat)
                        if DoesEntityExist(ped) and not IsPedAPlayer(ped) then
                            -- 40% de chance de descendre à cette station
                            if math.random() > 0.6 then
                                local target = validSpawns[math.random(#validSpawns)]
                                local tx = target.x + math.random(-20, 20) / 10
                                local ty = target.y + math.random(-20, 20) / 10
                                
                                TaskLeaveVehicle(ped, carriage, 0)
                                table.insert(spawnedStationNPCs, { 
                                    ped = ped, 
                                    type = "exiting_real", 
                                    targetPos = vector3(tx, ty, target.z) 
                                })
                            end
                        end
                    end
                end

                -- Faire apparaître les PNJ entrants
                if math.random() > 0.3 then -- Augmenté un peu la chance d'entrée
                    local count = math.random(1, 3) -- 1 à 3 personnes
                    for i = 1, count do
                        local model = pedModels[math.random(#pedModels)]
                        local spawnPos = validSpawns[math.random(#validSpawns)]
                        
                        -- Décalage aléatoire sur le quai
                        local sx = spawnPos.x + math.random(-10, 10) / 10
                        local sy = spawnPos.y + math.random(-10, 10) / 10
                        
                        local ped = CreatePed(4, GetHashKey(model), sx, sy, spawnPos.z, carriageHeading, false, false)
                        SetPedRandomComponentVariation(ped, 0)
                        SetEntityAsMissionEntity(ped, true, true)
                        
                        -- Marcher vers le wagon
                        TaskGoToEntity(ped, carriage, -1, 1.0, 2.5, 1073741824, 0)
                        
                        table.insert(spawnedStationNPCs, { ped = ped, type = "entering", target = carriage })
                    end
                end
            end
        end
        
        -- Boucle de nettoyage
        local startTime = GetGameTimer()
        while GetGameTimer() - startTime < 25000 do -- Surveiller pendant 25 secondes
            Wait(1000)
            -- Vérifier si les piétons entrants ont atteint le train
            for i, data in ipairs(spawnedStationNPCs) do
                local ped = data.ped
                if DoesEntityExist(ped) and not data.safe then
                    if data.type == "exiting_real" then
                        -- Une fois sorti du véhicule, marcher vers la sortie
                        if not IsPedInAnyVehicle(ped, false) and not data.walkingAway then
                            TaskGoToCoordAnyMeans(ped, data.targetPos.x, data.targetPos.y, data.targetPos.z, 1.0, 0, 0, 786603, 0xbf800000)
                            data.walkingAway = true
                            data.safe = true
                            SetEntityAsNoLongerNeeded(ped)
                        end
                    elseif data.type == "entering" then
                        -- Vérifier la distance ou si la tâche est terminée
                        local dist = #(GetEntityCoords(ped) - GetEntityCoords(data.target))
                        if dist < 4.0 or GetScriptTaskStatus(ped, 0x4924437D) == 7 then
                            -- Essayer de faire asseoir
                            local seated = false
                            local maxSeats = GetVehicleMaxNumberOfPassengers(data.target)
                            
                            for seat = 0, maxSeats - 1 do
                                if IsVehicleSeatFree(data.target, seat) then
                                    TaskWarpPedIntoVehicle(ped, data.target, seat)
                                    seated = true
                                    break
                                end
                            end
                            
                            if seated then
                                data.safe = true
                                SetEntityAsNoLongerNeeded(ped) -- Laisser le jeu gérer le nettoyage
                            else
                                -- Pas de siège ? Disparaître en fondu
                                SetEntityAlpha(ped, 150, false)
                                Wait(500)
                                SetEntityAlpha(ped, 0, false)
                                DeleteEntity(ped)
                                data.safe = true
                            end
                        end
                    end
                end
            end
        end
        
        -- Nettoyage final
        for _, data in ipairs(spawnedStationNPCs) do
            local ped = data.ped
            if DoesEntityExist(ped) and not data.safe then
                -- Supprimer ceux qui n'ont pas réussi à entrer ou qui sont sortis
                DeleteEntity(ped)
            end
        end
    end)
end
