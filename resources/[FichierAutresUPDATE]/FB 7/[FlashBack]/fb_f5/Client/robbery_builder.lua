local Robberies = {}
local InBuilderMode = false
local BuilderCoords = nil

RegisterNetEvent('fb_f5:syncRobberies')
AddEventHandler('fb_f5:syncRobberies', function(data)
    Robberies = data
end)

Citizen.CreateThread(function()
    TriggerServerEvent('fb_f5:requestRobberies')
end)

-- Main Loop for Markers and Interaction
Citizen.CreateThread(function()
    while true do
        local wait = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        for _, robbery in ipairs(Robberies) do
            local dist = #(playerCoords - vector3(robbery.coords.x, robbery.coords.y, robbery.coords.z))
            if dist < 10.0 then
                wait = 0
                DrawMarker(29, robbery.coords.x, robbery.coords.y, robbery.coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 0, 0, 100, false, true, 2, nil, nil, false)
                
                if dist < 1.5 then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour braquer")
                    if IsControlJustPressed(0, 38) then
                        TriggerServerEvent('fb_f5:startRobbery', robbery.id)
                    end
                end
            end
        end
        
        -- Debug / Builder Display
        if InBuilderMode then
            wait = 0
            local hit, coords = RayCastGamePlayCamera(20.0)
            if hit then
                DrawMarker(28, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 255, 0, 150, false, false, 2, nil, nil, false)
                BuilderCoords = coords
            end
        end

        Citizen.Wait(wait)
    end
end)

function RayCastGamePlayCamera(distance)
    local cameraRotation = GetGameplayCamRot()
    local cameraCoord = GetGameplayCamCoord()
    local direction = RotationToDirection(cameraRotation)
    local destination = { 
        x = cameraCoord.x + direction.x * distance, 
        y = cameraCoord.y + direction.y * distance, 
        z = cameraCoord.z + direction.z * distance 
    }
    local a, b, c, d, e = GetShapeTestResult(StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x, destination.y, destination.z, -1, PlayerPedId(), 0))
    return b, c, e
end

function RotationToDirection(rotation)
    local adjustedRotation = 
    { 
        x = (math.pi / 180) * rotation.x, 
        y = (math.pi / 180) * rotation.y, 
        z = (math.pi / 180) * rotation.z 
    }
    local direction = 
    { 
        x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), 
        y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), 
        z = math.sin(adjustedRotation.x) 
    }
    return direction
end

RegisterNetEvent('fb_f5:startRobberyClient')
AddEventHandler('fb_f5:startRobberyClient', function(id, duration)
    local playerPed = PlayerPedId()
    
    -- Animation
    local animDict = "missexile3"
    local animName = "ex03_dingy_search_case_a_michael"
    
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do Citizen.Wait(100) end
    
    TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, -1, 1, 0, false, false, false)
    
    -- Progress Bar
    Citizen.CreateThread(function()
        local success = exports['fb_progressbar']:Progress({
            duration = duration * 1000,
            label = "Fouille en cours...",
            anim = {
                dict = "missexile3",
                clip = "ex03_dingy_search_case_a_michael",
            },
            disable = {
                mouse = false,
                move = true,
                combat = true,
                car = true
            }
        })

        if success then
            ClearPedTasks(PlayerPedId())
            TriggerServerEvent('fb_f5:robberySuccess', id)
        end
    end)
end)

-- Builder Menu Logic
local RMenu = RMenu or {}
local RageUI = RageUI or {}

RMenu.Add('robbery_builder', 'main', RageUI.CreateMenu("Builder Braquage", "Créer une zone de braquage"))
RMenu.Add('robbery_builder', 'list', RageUI.CreateSubMenu(RMenu:Get('robbery_builder', 'main'), "Liste", "Gérer les braquages existants"))

local builderData = {
    rewardItem = "bread",
    rewardCount = 1,
    rewardMoney = 0,
    copsRequired = 0,
    duration = 60
}

function OpenRobberyBuilder()
    RageUI.Visible(RMenu:Get('robbery_builder', 'main'), true)
    InBuilderMode = true
    
    Citizen.CreateThread(function()
        while InBuilderMode do
            RageUI.IsVisible(RMenu:Get('robbery_builder', 'main'), function()
                
                RageUI.Button("Placer le point (Viser)", "Regardez où vous voulez placer le point", {}, true, {
                    onSelected = function()
                        -- Just purely visual help, coords are grabbed when saving
                    end
                })

                RageUI.Button("Item Récompense", "Nom de l'item (ex: bread)", {RightLabel = builderData.rewardItem}, true, {
                    onSelected = function()
                        local result = KeyboardInput("Nom de l'item", builderData.rewardItem, 20)
                        if result then builderData.rewardItem = result end
                    end
                })

                RageUI.Button("Quantité Item", "Combien d'items ?", {RightLabel = tostring(builderData.rewardCount)}, true, {
                    onSelected = function()
                        local result = KeyboardInput("Quantité", tostring(builderData.rewardCount), 5)
                        if result then builderData.rewardCount = tonumber(result) end
                    end
                })

                RageUI.Button("Policiers Requis", "Nombre de policiers", {RightLabel = tostring(builderData.copsRequired)}, true, {
                    onSelected = function()
                        local result = KeyboardInput("Policiers", tostring(builderData.copsRequired), 5)
                        if result then builderData.copsRequired = tonumber(result) end
                    end
                })
                
                RageUI.Button("Durée (secondes)", "Temps du braquage", {RightLabel = tostring(builderData.duration)}, true, {
                    onSelected = function()
                        local result = KeyboardInput("Durée", tostring(builderData.duration), 5)
                        if result then builderData.duration = tonumber(result) end
                    end
                })

                RageUI.Button("~g~CONFIRMER & CRÉER", "Sauvegarder le braquage à la position visée", {}, true, {
                    onSelected = function()
                        if BuilderCoords then
                            TriggerServerEvent('fb_f5:createRobbery', {
                                coords = BuilderCoords,
                                rewardItem = builderData.rewardItem,
                                rewardCount = builderData.rewardCount,
                                rewardMoney = builderData.rewardMoney,
                                copsRequired = builderData.copsRequired,
                                duration = builderData.duration
                            })
                            InBuilderMode = false
                            RageUI.CloseAll()
                        else
                            ESX.ShowNotification("~r~Aucune position valide visée !")
                        end
                    end
                })

                RageUI.Button("Gérer les braquages existants", nil, {RightLabel = "→"}, true, {}, RMenu:Get('robbery_builder', 'list'))

            end, function() end)

            RageUI.IsVisible(RMenu:Get('robbery_builder', 'list'), function()
                for i, robbery in ipairs(Robberies) do
                    RageUI.Button("Braquage #"..robbery.id, "Policiers: "..robbery.copsRequired.." | Item: "..robbery.rewardItem, {RightLabel = "~r~Supprimer"}, true, {
                        onSelected = function()
                            TriggerServerEvent('fb_f5:deleteRobbery', robbery.id)
                        end
                    })
                end
            end, function() end)

            if not RageUI.Visible(RMenu:Get('robbery_builder', 'main')) and not RageUI.Visible(RMenu:Get('robbery_builder', 'list')) then
                InBuilderMode = false
            end
            
            Citizen.Wait(0)
        end
    end)
end

function KeyboardInput(entryTitle, textEntry, maxLength)
    AddTextEntry('FMMC_KEY_TIP1', entryTitle)
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", textEntry, "", "", "", maxLength)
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

