ESX = exports['es_extended']:getSharedObject()
local markers = {}
local currentMarker = nil
local inMarker = false
local CasiersShowMarkers = false
local multiChests = {}

local modes = {"Automatique", "Avec Clé Maître"}
local selectedModeIndex = 1
local numberOfSlots = 32

function createMultiChestMarker(useType, x, y, z, mode, slots)
    TriggerServerEvent('fb_MultiChestMarkers:addMarker', useType, x, y, z, mode, slots)
end

function manageMultiChestMarkers()
    for _, marker in ipairs(markers) do
        DrawMarker(23, marker.x, marker.y, marker.z - 1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 0, 0, 100, false, true, 2, nil, nil, false)
    end
end

function loadMarkers()
    ESX.TriggerServerCallback('fb_MultiChestMarkers:getMarkers', function(result)
        markers = result
    end)
end

function loadMultiChests()
    ESX.TriggerServerCallback('fb_MultiChestMarkers:getMarkers', function(result)
        multiChests = result
    end)
end

function isNearMarker(marker)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local distance = #(playerCoords - vector3(marker.x, marker.y, marker.z))
    return distance < 1.5
end

local mainMenu = RageUI.CreateMenu("Multi-Chest", "Gestion des Multi-Chest")
local createMenu = RageUI.CreateSubMenu(mainMenu, "Créer un Multi-Chest", "Créer un nouveau Multi-Chest")
local manageMenu = RageUI.CreateSubMenu(mainMenu, "Gérer les Multi-Chest", "Liste des Multi-Chest")
local chestMenu = RageUI.CreateSubMenu(manageMenu, "Actions", "Actions sur le Multi-Chest")

CreateThread(function()
    while true do
        RageUI.IsVisible(mainMenu, function()
            loadMarkers()
            RageUI.Checkbox("Afficher les infos staff", nil, CasiersShowMarkers, {}, {
                onChecked = function()
                    CasiersShowMarkers = true
                end,
                onUnChecked = function()
                    CasiersShowMarkers = false
                end
            })

            RageUI.Button("Créer un Multi-Chest", nil, {}, true, {
                onSelected = function()
                    RageUI.Visible(createMenu, true)
                end
            })

            RageUI.Button("Gérer les Multi-Chest", nil, {}, true, {
                onSelected = function()
                    loadMultiChests()
                    RageUI.Visible(manageMenu, true)
                end
            })
        end, function()
            -- Fermeture du menu
        end)

        RageUI.IsVisible(createMenu, function()
            RageUI.List("Mode de fonctionnement", modes, selectedModeIndex, nil, {}, true, {
                onListChange = function(Index, Item)
                    selectedModeIndex = Index
                end,
                onSelected = function(Index, Item)
                end
            })
            
            if selectedModeIndex == 1 then
                RageUI.Button("Nombre de casiers", "Définir le nombre de casiers à générer", {RightLabel = tostring(numberOfSlots)}, true, {
                    onSelected = function()
                         local input = exports["input"]:ShowSync("Nombre de casiers (1-100)", true, 3, "number")
                         if input then
                             local slots = tonumber(input)
                             if slots and slots > 0 and slots <= 100 then
                                 numberOfSlots = slots
                             else
                                 ESX.ShowNotification("~r~Nombre invalide. Max 100.")
                             end
                         end
                    end
                })
            end

            RageUI.Button("Confirmer la création", nil, {}, true, {
                onSelected = function()
                    local x, y, z = table.unpack(GetEntityCoords(PlayerPedId()))
                    local mode = selectedModeIndex == 1 and "auto" or "key"
                    local slots = selectedModeIndex == 1 and numberOfSlots or 0
                    createMultiChestMarker("Multichest", x, y, z, mode, slots)
                    ESX.ShowNotification("Multi-Chest créé avec succès (Mode: " .. modes[selectedModeIndex] .. ", Slots: " .. slots .. ") !")
                    loadMarkers()
                end
            })
        end, function()
            -- Fermeture du menu
        end)

        RageUI.IsVisible(manageMenu, function()
            for _, chest in ipairs(multiChests) do
                RageUI.Button("Multi-Chest ID: " .. chest.id, nil, {}, true, {
                    onSelected = function()
                        currentMarker = chest
                        RageUI.Visible(chestMenu, true)
                    end
                })
            end
        end, function()
            -- Fermeture du menu
        end)

        RageUI.IsVisible(chestMenu, function()
            RageUI.Button("Téléporter", nil, {}, true, {
                onSelected = function()
                    SetEntityCoords(PlayerPedId(), currentMarker.x, currentMarker.y, currentMarker.z)
                    ESX.ShowNotification("Téléporté au Multi-Chest ID: " .. currentMarker.id)
                end
            })

            RageUI.Button("Donner une clé", nil, {}, true, {
                onSelected = function()
                    TriggerServerEvent('multichest:createCard', currentMarker.id)
                    ESX.ShowNotification("Clé Multi-Chest créée avec succès !")
                end
            })

            RageUI.Button("Supprimer", nil, {RightLabel = "❌"}, true, {
                onSelected = function()
                    exports['fb_ui']:displayPrompt("Multi-Chest", "Voulez-vous supprimer ce Multi-Chest ?", false, {
                        {
                            text = 'Supprimer',
                            style = { color = 'green', active = true, icon = 'trash' },
                            cb = function()
                                TriggerServerEvent('multichest:delete', currentMarker.id)
                                ESX.ShowNotification("Multi-Chest supprimé avec succès !")
                                RageUI.GoBack()
                                loadMultiChests()
                            end
                        },
                        {
                            text = 'Annuler',
                            style = { color = 'red', active = true, icon = 'cancel' },
                            cb = function() end
                        }
                    })
                end
            })
        end, function()
            -- Fermeture du menu
        end)

        inMarker = false
        for _, marker in ipairs(markers) do
            if isNearMarker(marker) then
                inMarker = true
                currentMarker = marker

                if currentMarker.useType == 'Multichest' then
                    if CasiersShowMarkers then
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder au multi-chest.\n~INPUT_VEH_HEADLIGHT~ ~r~- Obtenir Clef")
                    else
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder au multi-chest.")
                    end
                end
                break
            end
        end

        if inMarker and IsControlJustPressed(0, 38) then -- Touche E
            if currentMarker.useType == 'Multichest' then
                local mode = currentMarker.mode or 'auto' -- Default to auto if nil
                ESX.TriggerServerCallback('multichest:getOrCreate', function(data)
                    TriggerEvent('multichest:openUI', data, currentMarker.id, mode)
                end, currentMarker.id, mode)
            end
        end

        if inMarker and IsControlJustPressed(0, 74) then -- Touche H
            if currentMarker.useType == 'Multichest' then
                TriggerServerEvent('multichest:createCard', currentMarker.id)
                ESX.ShowNotification("Clé Multi-Chest créée avec succès !")
            end
        end

        Wait(0)
    end
end)

function openMultiChestMenu()
    RageUI.Visible(mainMenu, not RageUI.Visible(mainMenu))
end

RegisterCommand(Config.CommandName, function()
    openMultiChestMenu()
end, false)

CreateThread(function()
    while true do
        manageMultiChestMarkers()
        Wait(0)
    end
end)

CreateThread(function()
    while true do
        loadMarkers()
        Wait(1000)
    end
end)

CreateThread(function()
    loadMarkers()
end)