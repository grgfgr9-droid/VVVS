ESX = exports['es_extended']:getSharedObject()

local inJail = false
local jailTime = 0
local jailTimer = 0
local currentTask = nil
local doingTask = false

-- Menu
local JailMenu = RageUI.CreateMenu("Prison", "Actions disponibles")
local open = false

JailMenu.Closed = function()
    open = false
end

function OpenJailMenu()
    if open then
        open = false
        RageUI.Visible(JailMenu, false)
        return
    else
        open = true
        RageUI.Visible(JailMenu, true)
        CreateThread(function()
            while open do
                RageUI.IsVisible(JailMenu, function()
                    RageUI.Separator("Temps restant: ~r~" .. jailTime .. " minutes")
                    
                    RageUI.Separator("↓ Travaux disponibles ↓")

                    for k, v in pairs(Config.Tasks) do
                        RageUI.Button(v.label, "Réduit la peine de " .. v.timeReduction .. " min", {RightLabel = "→"}, true, {
                            onSelected = function()
                                StartTask(v)
                                RageUI.CloseAll()
                                open = false
                            end
                        })
                    end

                end)
                Wait(0)
            end
        end)
    end
end

RegisterNUICallback('minigame_result', function(data, cb)
    SetNuiFocus(false, false)
    ClearPedTasks(PlayerPedId())
    doingTask = false
    
    if data.success then
        if currentTask then
             TriggerServerEvent('fb_jail:reduceTime', currentTask.timeReduction)
             ESX.ShowNotification("Bon travail. Peine réduite de " .. currentTask.timeReduction .. " minutes.")
             currentTask = nil -- Signal success
        end
    else
        ESX.ShowNotification("Vous avez échoué.")
    end
    cb('ok')
end)

-- Fonction pour démarrer une tâche
function StartTask(task)
    SetNewWaypoint(task.coords.x, task.coords.y)
    ESX.ShowNotification("Rendez-vous au point GPS pour travailler.")
    currentTask = task
    
    CreateThread(function()
        local working = false
        while inJail do
            local playerPed = PlayerPedId()
            local pCoords = GetEntityCoords(playerPed)
            local dist = #(pCoords - task.coords)

            if dist < 20.0 then
                DrawMarker(1, task.coords.x, task.coords.y, task.coords.z - 1.0, 0, 0, 0, 0, 0, 0, 1.5, 1.5, 1.0, 0, 255, 0, 200, false, true, 2, false, nil, nil, false)
                
                if dist < 2.0 then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour " .. task.label)
                    if IsControlJustPressed(0, 38) and not working then
                        working = true
                        
                        if task.type == "electric" then
                        doingTask = true
                        if task.animDict then
                            RequestAnimDict(task.animDict)
                            while not HasAnimDictLoaded(task.animDict) do Wait(10) end
                            TaskPlayAnim(playerPed, task.animDict, task.animName, 8.0, -8.0, -1, 1, 0, false, false, false)
                        end
                        
                        SetNuiFocus(true, true)
                        SendNUIMessage({
                            action = "start_minigame",
                            game = "wire_cut",
                            data = {
                                timer = 60000,
                                chances = 3
                            }
                        })
                    else
                            -- Animation
                            if string.find(task.animDict, "world_human") then
                                 TaskStartScenarioInPlace(playerPed, task.animDict, 0, true)
                            else
                                RequestAnimDict(task.animDict)
                                while not HasAnimDictLoaded(task.animDict) do Wait(10) end
                                TaskPlayAnim(playerPed, task.animDict, task.animName, 8.0, -8.0, task.duration, 1, 0, false, false, false)
                            end
    
                            -- Progress Bar (Simulé)
                            ESX.ShowNotification("Travail en cours...")
                            Wait(task.duration)
                            
                            ClearPedTasks(playerPed)
                            TriggerServerEvent('fb_jail:reduceTime', task.timeReduction)
                            ESX.ShowNotification("Bon travail. Peine réduite de " .. task.timeReduction .. " minutes.")
                            break -- Fin de la tâche
                        end
                    end
                end
            end
            
            if task.type == "electric" then
                if currentTask == nil then
                    break -- Success
                end
                if working and not doingTask then
                    working = false -- Retry allowed
                end
            end

            Wait(0)
        end
    end)
end

-- Gestion de la mise en prison
RegisterNetEvent('fb_jail:jailPlayer')
AddEventHandler('fb_jail:jailPlayer', function(time)
    jailTime = time
    inJail = true
    
    local playerPed = PlayerPedId()
    SetEntityCoords(playerPed, Config.JailCenter)

    -- Appliquer la tenue de prison
    TriggerEvent('skinchanger:getSkin', function(skin)
        if skin.sex == 0 then
            TriggerEvent('skinchanger:loadClothes', skin, Config.JailOutfit)
        else
            TriggerEvent('skinchanger:loadClothes', skin, Config.JailOutfit)
        end
    end)
    
    ESX.ShowNotification("Vous êtes en prison pour " .. time .. " minutes.")
    ESX.ShowNotification("Appuyez sur F7 pour voir les travaux disponibles.")

    -- Boucle principale de la prison
    CreateThread(function()
        while jailTime > 0 and inJail do
            Wait(60000) -- Chaque minute
            if jailTime > 0 then
                jailTime = jailTime - 1
                
                -- Sauvegarder le temps restant au serveur
                TriggerServerEvent('fb_jail:saveTime', jailTime)

                if jailTime == 0 then
                    inJail = false
                    TriggerServerEvent('fb_jail:server:finishJail')
                else
                    ESX.ShowNotification("Il vous reste " .. jailTime .. " minutes.")
                end
            end
        end
    end)

    -- Boucle anti-évasion simple
    CreateThread(function()
        while inJail do
            local playerPed = PlayerPedId()
            local pCoords = GetEntityCoords(playerPed)
            local dist = #(pCoords - Config.JailCenter)

            if dist > Config.JailRadius then
                SetEntityCoords(playerPed, Config.JailCenter)
                ESX.ShowNotification("~r~N'essayez pas de vous échapper !")
            end
            Wait(1000)
        end
    end)

    -- Boucle d'affichage du temps (Timer HUD)
    CreateThread(function()
        while inJail do
            SetTextFont(4)
            SetTextScale(0.45, 0.45)
            SetTextColour(255, 255, 255, 255)
            SetTextDropshadow(0, 0, 0, 0, 255)
            SetTextEdge(1, 0, 0, 0, 255)
            SetTextDropShadow()
            SetTextOutline()
            SetTextCentre(true)
            SetTextEntry("STRING")
            AddTextComponentString("Prison: ~r~" .. jailTime .. " minutes")
            DrawText(0.5, 0.95)
            Wait(0)
        end
    end)
end)

-- Libération
RegisterNetEvent('fb_jail:unjailPlayer')
AddEventHandler('fb_jail:unjailPlayer', function()
    inJail = false
    jailTime = 0
    SetEntityCoords(PlayerPedId(), Config.ReleasePoint)

    -- Restaurer la tenue civile
    ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
        TriggerEvent('skinchanger:loadSkin', skin)
    end)

    ESX.ShowNotification("Vous êtes libre !")
end)

-- Mise à jour du temps (réduction)
RegisterNetEvent('fb_jail:updateTime')
AddEventHandler('fb_jail:updateTime', function(reduction)
    jailTime = jailTime - reduction
    if jailTime < 0 then jailTime = 0 end
    
    if jailTime == 0 then
        TriggerEvent('fb_jail:unjailPlayer')
    end
end)

-- Touche Menu
Keys.Register('F7', 'F7', 'Menu Prison', function()
    if inJail then
        OpenJailMenu()
    end
end)

-- Check au chargement (au cas où le serveur n'a pas encore trigger ou restart script)
CreateThread(function()
    Wait(5000)
    TriggerServerEvent('fb_jail:checkJailStatus') -- New dedicated check
end)
