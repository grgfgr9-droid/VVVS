    ESX = exports['es_extended']:getSharedObject()

    local inCreator = false
    local creatorCheckpoints = {}
    local races = {}
    local currentRace = nil
    local raceStatus = nil -- 'countdown', 'running', 'finished'
    local currentCheckpointIndex = 1
    local raceStartTime = 0
    local racePenaltyTime = 0
    local lastCollisionTime = 0
    local currentLap = 1
    local totalLaps = 1
    local lapTimes = {}
    local scaleform = nil
    local raceBestTime = nil
    local currentTabletProp = nil

    -- SCALEFORM HELPERS
    local sf_race_hud = nil
    local sf_car_stats = nil

    function LoadScaleforms()
        -- Request all potentially useful scaleforms
        sf_race_hud = RequestScaleformMovie("mp_race_hud")
        sf_car_stats = RequestScaleformMovie("mp_car_stats")
        sf_timer = RequestScaleformMovie("mp_timer") -- Potential backup or extra
        
        -- We do NOT wait here anymore to avoid blocking the script if one fails.
        -- The race loop will handle checking if they are loaded.
    end

    -- Helper functions for Scaleforms
    function ScaleformMovieMethodAddParamInt(value)
        PushScaleformMovieMethodParameterInt(value)
    end

    function ScaleformMovieMethodAddParamFloat(value)
        PushScaleformMovieMethodParameterFloat(value)
    end

    function ScaleformMovieMethodAddParamBool(value)
        PushScaleformMovieMethodParameterBool(value)
    end

    function ScaleformMovieMethodAddParamString(value)
        PushScaleformMovieMethodParameterString(value)
    end

    -- Update Race HUD (Laps, Time, Position, Checkpoints)
    function SetupRaceHud(totalLaps, totalCheckpoints)
        -- On utilise fb_timerbars, donc pas besoin de setup scaleform
        return true
    end

    -- Fallback HUD (Text-based) if Scaleform fails
    function DrawText2D(x, y, text, scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextScale(scale, scale)
        SetTextColour(255, 255, 255, 255)
        SetTextDropShadow()
        SetTextEdge(1, 0, 0, 0, 255)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        AddTextComponentString(text)
        DrawText(x, y)
    end

    function DrawFallbackHud(currentLap, totalLaps, currentCheckpoint, totalCheckpoints, time, position, totalPlayers, bestLap)
        local x = 0.85
        local y = 0.80
        
        DrawText2D(x, y, "TOUR: " .. currentLap .. " / " .. totalLaps, 0.5)
        DrawText2D(x, y + 0.03, "CHECKPOINT: " .. currentCheckpoint .. " / " .. totalCheckpoints, 0.5)
        -- DrawText2D(x, y + 0.06, "POS: " .. position .. " / " .. totalPlayers, 0.5)
        
        local bestLapStr = "--:--.---"
        if bestLap then
            local min = math.floor(bestLap / 60000)
            local sec = math.floor((bestLap % 60000) / 1000)
            local csec = math.floor((bestLap % 1000) / 10)
            bestLapStr = string.format("%02d:%02d.%02d", min, sec, csec)
        end
        DrawText2D(x, y + 0.06, "MEILLEUR TOUR: " .. bestLapStr, 0.5)
        
        local minutes = math.floor(time / 60000)
        local seconds = math.floor((time % 60000) / 1000)
        local centiseconds = math.floor((time % 1000) / 10)
        local timeStr = string.format("%02d:%02d.%02d", minutes, seconds, centiseconds)
        
        DrawText2D(x, y + 0.09, "TEMPS: " .. timeStr, 0.5)
    end

    function UpdateRaceHud(currentLap, totalLaps, currentCheckpoint, totalCheckpoints, time, position, totalPlayers, bestLap)
        -- Format Time
        local minutes = math.floor(time / 60000)
        local seconds = math.floor((time % 60000) / 1000)
        local centiseconds = math.floor((time % 1000) / 10)
        local timeStr = string.format("%02d:%02d.%02d", minutes, seconds, centiseconds)

        local bestLapStr = "--:--.---"
        if bestLap then
            local min = math.floor(bestLap / 60000)
            local sec = math.floor((bestLap % 60000) / 1000)
            local csec = math.floor((bestLap % 1000) / 10)
            bestLapStr = string.format("%02d:%02d.%02d", min, sec, csec)
        end

        -- fb_timerbars integration
        -- Note: L'ordre des appels détermine l'ordre d'affichage (souvent de bas en haut ou inversement selon la lib)
        -- On affiche les infos principales
        exports['fb_timerbars']:DrawTextTimerBar("TEMPS", timeStr)
        exports['fb_timerbars']:DrawTextTimerBar("MEILLEUR TOUR", bestLapStr)
        -- exports['fb_timerbars']:DrawTextTimerBar("POS", position .. " / " .. totalPlayers)
        exports['fb_timerbars']:DrawTextTimerBar("CHECKPOINT", currentCheckpoint .. " / " .. totalCheckpoints)
        exports['fb_timerbars']:DrawTextTimerBar("TOUR", currentLap .. " / " .. totalLaps)
    end

    -- Update Car Stats (Vitesse, Santé) - REMOVED
    -- function UpdateCarStats(speed, health) ... end

    local raceScaleform = nil
    local showScaleform = false
    local scaleformStart = 0
    local scaleformDuration = 5000

    function LoadRaceScaleform()
        raceScaleform = RequestScaleformMovie("MP_BIG_MESSAGE_FREEMODE")
        while not HasScaleformMovieLoaded(raceScaleform) do
            Citizen.Wait(0)
        end
    end

    function ShowRaceMessage(title, subtitle, duration)
        if not raceScaleform then LoadRaceScaleform() end
        
        BeginScaleformMovieMethod(raceScaleform, "SHOW_SHARD_CENTERED_TOP_MP_MESSAGE")
        ScaleformMovieMethodAddParamString(title)
        ScaleformMovieMethodAddParamString(subtitle)
        EndScaleformMovieMethod()
        
        scaleformStart = GetGameTimer()
        scaleformDuration = duration
        showScaleform = true
    end

    function DrawRaceScaleform()
        if showScaleform and (GetGameTimer() - scaleformStart < scaleformDuration) then
            DrawScaleformMovieFullscreen(raceScaleform, 255, 255, 255, 255)
        else
            showScaleform = false
        end
    end

    -- ... SetupCreatorScaleform ... (Keep as is)
    function SetupCreatorScaleform()
        scaleform = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
        local timeout = 0
        while not HasScaleformMovieLoaded(scaleform) and timeout < 50 do
            Citizen.Wait(50)
            timeout = timeout + 1
        end
        if not HasScaleformMovieLoaded(scaleform) then return end

        PushScaleformMovieFunction(scaleform, "CLEAR_ALL")
        PopScaleformMovieFunctionVoid()
        
        PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
        PushScaleformMovieFunctionParameterInt(0)
        PushScaleformMovieMethodParameterString("~INPUT_PICKUP~")
        PushScaleformMovieFunctionParameterString("Ajouter Checkpoint")
        PopScaleformMovieFunctionVoid()
        
        PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
        PushScaleformMovieFunctionParameterInt(1)
        PushScaleformMovieMethodParameterString("~INPUT_DETONATE~")
        PushScaleformMovieFunctionParameterString("Sauvegarder")
        PopScaleformMovieFunctionVoid()
        
        PushScaleformMovieFunction(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
        PushScaleformMovieFunctionParameterInt(-1)
        PopScaleformMovieFunctionVoid()
    end

    -- Menu Command
    RegisterCommand(Config.MenuCommand, function()
        ESX.TriggerServerCallback('ex_racing:getUserGroup', function(group)
            if group == Config.MenuRank then
                OpenCreatorMenu()
            else
                ESX.ShowNotification('~r~Vous n\'avez pas la permission.')
            end
        end)
    end)

    function OpenCreatorMenu()
        inCreator = not inCreator
        if inCreator then
            ESX.ShowNotification('~g~Mode Créateur Activé.')
            SetupCreatorScaleform()
            Citizen.CreateThread(function()
                while inCreator do
                    Citizen.Wait(0)
                    DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255, 0)
                    local coords = GetEntityCoords(PlayerPedId())
                    
                    -- Draw Marker for next potential checkpoint
                    DrawMarker(Config.Marker.Type, coords.x, coords.y, coords.z - 1.0, 0, 0, 0, 0, 0, 0, Config.Marker.Size.x, Config.Marker.Size.y, Config.Marker.Size.z, Config.Marker.Color.r, Config.Marker.Color.g, Config.Marker.Color.b, Config.Marker.Color.a, false, true, 2, false, nil, nil, false)
                    
                    if IsControlJustPressed(0, 38) then -- E
                        table.insert(creatorCheckpoints, {x = coords.x, y = coords.y, z = coords.z})
                        ESX.ShowNotification('Checkpoint ' .. #creatorCheckpoints .. ' ajouté.')
                    end

                    if IsControlJustPressed(0, 47) then -- G
                        if #creatorCheckpoints > 1 then
                            local name = KeyboardInput('Nom de la course:', '', 50)
                            if name then
                                local typeInput = KeyboardInput('Type (1: Sprint, 2: Circuit):', '1', 1)
                                local raceType = (typeInput == '2') and 'circuit' or 'sprint'
                                local laps = 1
                                
                                if raceType == 'circuit' then
                                    local lapsInput = KeyboardInput('Nombre de tours:', '3', 2)
                                    laps = tonumber(lapsInput) or 1
                                end

                                TriggerServerEvent('ex_racing:saveRace', name, creatorCheckpoints, raceType, laps)
                                inCreator = false
                                creatorCheckpoints = {}
                                SetScaleformMovieAsNoLongerNeeded(scaleform)
                                scaleform = nil
                            end
                        else
                            ESX.ShowNotification('~r~Il faut au moins 2 checkpoints.')
                        end
                    end
                    
                    -- Draw existing checkpoints
                    for i, cp in ipairs(creatorCheckpoints) do
                        DrawMarker(1, cp.x, cp.y, cp.z - 1.0, 0, 0, 0, 0, 0, 0, 5.0, 5.0, 1.0, 0, 255, 0, 100, false, true, 2, false, nil, nil, false)
                    end
                end
            end)
        else
            ESX.ShowNotification('~r~Mode Créateur Désactivé.')
            creatorCheckpoints = {}
            if scaleform then
                SetScaleformMovieAsNoLongerNeeded(scaleform)
                scaleform = nil
            end
        end
    end

    function KeyboardInput(text, entry, maxStringLength)
        AddTextEntry('FMMC_KEY_TIP1', text)
        DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', '', entry, '', '', '', maxStringLength)
        while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
            Citizen.Wait(0)
        end
        if UpdateOnscreenKeyboard() ~= 2 then
            local result = GetOnscreenKeyboardResult()
            Citizen.Wait(500)
            return result
        else
            Citizen.Wait(500)
            return nil
        end
    end

    -- Load Races
    Citizen.CreateThread(function()
        TriggerServerEvent('ex_racing:loadRaces')
    end)

    RegisterNetEvent('ex_racing:updateRaces')
    AddEventHandler('ex_racing:updateRaces', function(serverRaces)
        races = serverRaces
        RefreshBlips()
    end)

    function RefreshBlips()
        for _, race in pairs(races) do
            local start = race.checkpoints[1]
            local blip = AddBlipForCoord(start.x, start.y, start.z)
            SetBlipSprite(blip, 315)
            SetBlipScale(blip, 0.8)
            SetBlipColour(blip, 4)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString('Course: ' .. race.name)
            EndTextCommandSetBlipName(blip)
        end
    end

    -- Race Logic
    Citizen.CreateThread(function()
        while true do
            local sleep = 1000
            local playerPed = PlayerPedId()
            local coords = GetEntityCoords(playerPed)

            if not raceStatus then
                for _, race in pairs(races) do
                    local start = race.checkpoints[1]
                    local dist = GetDistanceBetweenCoords(coords, start.x, start.y, start.z, true)
                    if dist < 10.0 then
                        sleep = 0
                        DrawMarker(1, start.x, start.y, start.z - 1.0, 0, 0, 0, 0, 0, 0, 5.0, 5.0, 1.0, 0, 255, 255, 100, false, true, 2, false, nil, nil, false)
                        if dist < 3.0 then
                            ESX.ShowHelpNotification('~INPUT_CONTEXT~ Lancer ~b~' .. race.name .. '~w~')
                            if IsControlJustPressed(0, 38) then
                                StartRace(race)
                            end
                        end
                    end
                end
            elseif raceStatus == 'running' then
                sleep = 0
                -- Disable other HUD components to mimic GTA Online race mode
                -- HideHudAndRadarThisFrame() -- Commented out to keep Minimap
                -- But keep minimap? Usually races have minimap.
                -- ShowHudComponentThisFrame(1) -- Wanted Stars

                local race = currentRace
                
                -- Check if HUD is setup
                if not race.isHudSetup then
                     -- Try to setup HUD if loaded
                     if SetupRaceHud(totalLaps, #race.checkpoints) then
                         race.isHudSetup = true
                     else
                         -- Check if we should give up and use fallback
                         if not race.hudRetryStart then race.hudRetryStart = GetGameTimer() end
                         
                         if GetGameTimer() - race.hudRetryStart > 10000 then -- Give up after 10 seconds
                             race.isHudSetup = true -- Stop retrying
                         end
                     end
                end

                local cp = race.checkpoints[currentCheckpointIndex]
                local dist = GetDistanceBetweenCoords(coords, cp.x, cp.y, cp.z, true)
                
                -- Draw checkpoint (Using Native Checkpoints now, handled via CreateRaceCheckpoint)
                -- DrawMarker(1, cp.x, cp.y, cp.z - 1.0, 0, 0, 0, 0, 0, 0, 10.0, 10.0, 2.0, 255, 0, 0, 150, false, true, 2, false, nil, nil, false)
                
                if dist < 10.0 then
                    if currentCheckpointIndex == #race.checkpoints then
                        if race.type == 'circuit' and currentLap < totalLaps then
                            -- Fin du tour
                            local lapTime = (GetGameTimer() - raceStartTime) + racePenaltyTime
                            table.insert(lapTimes, lapTime)
                            
                            -- Reset pour le nouveau tour
                            raceStartTime = GetGameTimer()
                            racePenaltyTime = 0 
                            
                            currentLap = currentLap + 1
                            currentCheckpointIndex = 1 
                            
                            -- Update Checkpoint (Next is 1, NextNext is 2)
                            local nextCp = race.checkpoints[1]
                            local nextNextCp = race.checkpoints[2]
                            CreateRaceCheckpoint(5, nextCp, nextNextCp, 8.0, {r=255, g=200, b=0, a=200})

                            PlaySoundFrontend(-1, 'CHECKPOINT_NORMAL', 'HUD_MINI_GAME_SOUNDSET', 1)
                            ShowRaceMessage("TOUR " .. currentLap, FormatTime(lapTime), 3000)
                        else
                            -- Fin de la course (dernier tour)
                            local lapTime = (GetGameTimer() - raceStartTime) + racePenaltyTime
                            table.insert(lapTimes, lapTime)
                            FinishRace()
                        end
                    else
                        currentCheckpointIndex = currentCheckpointIndex + 1
                        
                        -- Update Checkpoint
                        local nextCp = race.checkpoints[currentCheckpointIndex]
                        local nextNextCp = race.checkpoints[currentCheckpointIndex + 1]
                        
                        -- If last checkpoint and circuit
                        if not nextNextCp and race.type == 'circuit' then
                            nextNextCp = race.checkpoints[1]
                        end
                        
                        -- If last checkpoint and sprint (Finish Line)
                        local cpType = 1 -- Cylinder (Clean)
                        local cpColor = {r=255, g=200, b=0, a=200}
                        
                        if currentCheckpointIndex == #race.checkpoints and race.type == 'sprint' then
                             cpType = 4 -- Finish Line (Checkered Cylinder)
                             cpColor = {r=255, g=255, b=255, a=200}
                             nextNextCp = nextCp -- Point to itself or valid coord
                        elseif currentCheckpointIndex == #race.checkpoints and race.type == 'circuit' and currentLap == totalLaps then
                             cpType = 4 -- Finish Line for last lap
                             cpColor = {r=255, g=255, b=255, a=200}
                        end
                        
                        if nextCp then
                            -- Ensure nextNextCp is not nil for CreateCheckpoint
                            if not nextNextCp then nextNextCp = nextCp end
                            CreateRaceCheckpoint(cpType, nextCp, nextNextCp, 8.0, cpColor)
                        end

                        PlaySoundFrontend(-1, 'CHECKPOINT_NORMAL', 'HUD_MINI_GAME_SOUNDSET', 1)
                    end
                end

                -- Collision Detection (Penalty)
                local myVeh = GetVehiclePedIsIn(playerPed, false)
                if myVeh ~= 0 and DoesEntityExist(myVeh) then
                    local gameTimer = GetGameTimer()
                    if (gameTimer - lastCollisionTime) > 1000 then -- 1 second cooldown
                        if HasEntityCollidedWithAnything(myVeh) then
                            racePenaltyTime = racePenaltyTime + 1000 -- Add 1 second
                            lastCollisionTime = gameTimer
                            PlaySoundFrontend(-1, 'ERROR', 'HUD_MINI_GAME_SOUNDSET', 1)
                            ESX.ShowNotification('~r~Collision ! +1 sec')
                            ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', 0.05)
                        end
                    end
                    
                    -- Ghost Mode
                    local vehicles = GetGamePool('CVehicle')
                    for _, veh in ipairs(vehicles) do
                        if veh ~= myVeh then
                            SetEntityNoCollisionEntity(myVeh, veh, true)
                        end
                    end
                end

                -- HUD (NATIVE SCALEFORMS)
                local currentTime = (GetGameTimer() - raceStartTime) + racePenaltyTime
                
                -- Gather stats
                local vehicleHealth = 1000
                local currentSpeed = 0
                if myVeh ~= 0 then
                    vehicleHealth = GetVehicleEngineHealth(myVeh)
                    currentSpeed = GetEntitySpeed(myVeh) * 3.6
                end
                
                -- Calculate Best Lap (Session or Overall)
                local currentBest = raceBestTime
                if lapTimes and #lapTimes > 0 then
                    for _, t in ipairs(lapTimes) do
                        if not currentBest or t < currentBest then
                            currentBest = t
                        end
                    end
                end

                -- Update Scaleforms
                UpdateRaceHud(currentLap, totalLaps, currentCheckpointIndex, #race.checkpoints, currentTime, 1, 1, currentBest) -- Pos 1/1 for now (Singleplayer)
                
                -- Big Message (Start/Finish/Tour)
                DrawRaceScaleform()

            end
            Citizen.Wait(sleep)
        end
    end)

    -- Checkpoint Logic
    local currentCheckpointHandle = nil
    
    function CreateRaceCheckpoint(type, pos, nextPos, radius, color)
        if currentCheckpointHandle then
            DeleteCheckpoint(currentCheckpointHandle)
        end
        currentCheckpointHandle = CreateCheckpoint(type, pos.x, pos.y, pos.z, nextPos.x, nextPos.y, nextPos.z, radius, color.r, color.g, color.b, color.a, 0)
        SetCheckpointCylinderHeight(currentCheckpointHandle, 5.0, 5.0, 5.0)
    end
    
    function ClearRaceCheckpoint()
        if currentCheckpointHandle then
            DeleteCheckpoint(currentCheckpointHandle)
            currentCheckpointHandle = nil
        end
    end

    function StartRace(race)
        currentRace = race
        currentRace.isHudSetup = false -- Reset HUD setup flag
        currentCheckpointIndex = 2 -- Target the NEXT checkpoint
        currentLap = 1
        totalLaps = race.laps or 1
        raceBestTime = nil
        racePenaltyTime = 0
        lapTimes = {}
        lastCollisionTime = GetGameTimer()

        -- Initial Checkpoint Creation
        local firstCp = race.checkpoints[2]
        local nextCp = race.checkpoints[3] or race.checkpoints[1] -- If loop or finish
        if firstCp then
            CreateRaceCheckpoint(1, firstCp, nextCp, 8.0, {r=255, g=200, b=0, a=200})
        end

        ESX.TriggerServerCallback('ex_racing:getPersonalBestTime', function(time)
            raceBestTime = time
        end, race.id)
        
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        
        if veh ~= 0 then
            FreezeEntityPosition(veh, true)
            
            -- Load Scaleforms (non-blocking now)
            LoadScaleforms()
            
            -- Countdown
            for i = 3, 1, -1 do
                PlaySoundFrontend(-1, 'GET_READY', 'HUD_MINI_GAME_SOUNDSET', 1)
                ShowRaceMessage(tostring(i), "", 1000)
                local timestamp = GetGameTimer()
                while GetGameTimer() - timestamp < 1000 do
                    Citizen.Wait(0)
                    DrawRaceScaleform()
                end
            end
            
            PlaySoundFrontend(-1, 'GO', 'HUD_MINI_GAME_SOUNDSET', 1)
            ShowRaceMessage("GO !", "", 2000)
            local timestamp = GetGameTimer()
            while GetGameTimer() - timestamp < 1000 do
                Citizen.Wait(0)
                DrawRaceScaleform()
            end
            FreezeEntityPosition(veh, false)
        end

        raceStatus = 'running'
        raceStartTime = GetGameTimer()
    end

    function FinishRace()
        local raceId = currentRace.id
        raceStatus = nil
        currentRace = nil
        ClearRaceCheckpoint()
        
        PlaySoundFrontend(-1, 'CHECKPOINT_PERFECT', 'HUD_MINI_GAME_SOUNDSET', 1)

        -- Calcul du temps total et affichage des tours
        local finalTime = 0
        local msg = ""
        for i, time in ipairs(lapTimes) do
            finalTime = finalTime + time
            -- msg = msg .. "Tour " .. i .. ": " .. FormatTime(time) .. "\n"
        end
        -- msg = msg .. "~g~Total: " .. FormatTime(finalTime)

        -- Use Scaleform for finish
        ShowRaceMessage("TERMINE", "Temps Total: " .. FormatTime(finalTime), 5000)
        
        -- Need a thread to draw the finish message since raceStatus is nil
        Citizen.CreateThread(function()
            local start = GetGameTimer()
            while GetGameTimer() - start < 5000 do
                Citizen.Wait(0)
                DrawRaceScaleform()
            end
        end)

        -- Celebration (Fireworks)
        Citizen.CreateThread(function()
            local asset = "scr_indep_fireworks"
            RequestNamedPtfxAsset(asset)
            while not HasNamedPtfxAssetLoaded(asset) do
                Citizen.Wait(10)
            end
            
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            
            for i=1, 5 do
                UseParticleFxAssetNextCall(asset)
                StartParticleFxNonLoopedAtCoord("scr_indep_firework_starburst", coords.x, coords.y, coords.z + 5.0 + i, 0.0, 0.0, 0.0, 1.0, false, false, false)
                Citizen.Wait(500)
            end
        end)

        -- Get Vehicle Name
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        local vehicleName = "Inconnu"
        if vehicle ~= 0 then
            local model = GetEntityModel(vehicle)
            local displayName = GetDisplayNameFromVehicleModel(model)
            vehicleName = GetLabelText(displayName)
            if vehicleName == "NULL" then vehicleName = displayName end
        end

        -- ESX.ShowNotification('Course terminée !\n' .. msg)
        TriggerServerEvent('ex_racing:finishRace', raceId, finalTime, vehicleName)
    end

    function FormatTime(ms)
        local seconds = math.floor(ms / 1000)
        local minutes = math.floor(seconds / 60)
        local remainingSeconds = seconds % 60
        local milliseconds = ms % 1000
        return string.format('%02d:%02d.%03d', minutes, remainingSeconds, milliseconds)
    end

    -- TABLET ZONE LOGIC
    Citizen.CreateThread(function()
        while true do
            local sleep = 1000
            local coords = GetEntityCoords(PlayerPedId())
            
            if Config.LeaderboardZone then
                local dist = GetDistanceBetweenCoords(coords, Config.LeaderboardZone, true)
                if dist < 10.0 then
                    sleep = 0
                    DrawMarker(21, Config.LeaderboardZone.x, Config.LeaderboardZone.y, Config.LeaderboardZone.z, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 255, 255, 255, 100, false, true, 2, false, nil, nil, false)
                    
                    if dist < 2.0 then
                        ESX.ShowHelpNotification('~INPUT_CONTEXT~ Consulter les classements')
                        if IsControlJustPressed(0, 38) then
                            OpenRacingTablet()
                        end
                    end
                end
            end
            Citizen.Wait(sleep)
        end
    end)

    function OpenRacingTablet()
        SetNuiFocus(true, true)
        
        local raceList = {}
        for id, race in pairs(races) do
            table.insert(raceList, {
                id = race.id,
                name = race.name,
                type = race.type,
                laps = race.laps
            })
        end

        SendNUIMessage({
            action = "openTablet",
            races = raceList
        })

        local ped = PlayerPedId()
        local dict = "amb@world_human_seat_wall_tablet@female@base"
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do Citizen.Wait(100) end
        
        if not currentTabletProp then
            local tabletProp = CreateObject(GetHashKey("prop_cs_tablet"), 0, 0, 0, true, true, true)
            AttachEntityToEntity(tabletProp, ped, GetPedBoneIndex(ped, 60309), 0.03, 0.002, -0.0, 10.0, 160.0, 0.0, true, true, false, true, 1, true)
            currentTabletProp = tabletProp
        end
        TaskPlayAnim(ped, dict, "base", 8.0, -8.0, -1, 50, 0, false, false, false)
    end

    RegisterNUICallback('viewRaceLeaderboard', function(data, cb)
        local raceId = data.raceId
        local race = nil
        for _, r in pairs(races) do
            if r.id == raceId then race = r break end
        end

        if race then
            ESX.TriggerServerCallback('ex_racing:getRaceLeaderboard', function(results)
                SendNUIMessage({
                    action = "showLeaderboard",
                    raceName = race.name,
                    results = results or {}
                })
            end, race.id)
        end
        cb('ok')
    end)

    RegisterNUICallback('closeLeaderboard', function(data, cb)
        SetNuiFocus(false, false)
        SendNUIMessage({
            action = "close"
        })
        
        local ped = PlayerPedId()
        ClearPedTasks(ped)
        if currentTabletProp then
            DeleteObject(currentTabletProp)
            currentTabletProp = nil
        end
        cb('ok')
    end)
