ESX = exports['es_extended']:getSharedObject()

local MainMenu = RageUI.CreateMenu("Rendez-Vous", "Script de Rendez-Vous")
local CreateMenu = RageUI.CreateSubMenu(MainMenu, "Création", "Création de markers rendez-vous")
local GestionMenu = RageUI.CreateSubMenu(MainMenu, "Gestion", "Gestion des markers rendez-vous")
local SubMenuMarker = RageUI.CreateSubMenu(GestionMenu, "Marker", "Gestion d'un marker")

local RDVMenu = RageUI.CreateMenu("Rendez-Vous", "Rendez-Vous")
local AppointmentMenu = RageUI.CreateSubMenu(RDVMenu, "Rendez-vous", "Prendre un rendez-vous")


local jobLabel, coordsLabel, webhookLabel = '❌', '❌', '❌'
local nom, prenom, numero, raisonLabel, descriptionLabel, webhookState = '❌', '❌', '❌', '❌', '❌', '❌'
local markersList = {}
local selectedStaffMarker = nil
local currentMarker = nil
local currentJobLabel = nil

function ReloadMarkers()
    ESX.TriggerServerCallback('exost:rdvbuilder:getMarkers', function(markers)
        for i, marker in ipairs(markers) do
            if marker.coordsLabel then
                local x, y, z = marker.coordsLabel:match("X: ([%d%.%-]+), Y: ([%d%.%-]+), Z: ([%d%.%-]+)")
                if x and y and z then
                    marker.position = vector3(tonumber(x), tonumber(y), tonumber(z))
                end
            end
        end
        markersList = markers
    end)
end

-- ############################################################################################################
-- #                                                                                                          #
-- #                                          Création des markers                                            #
-- #                                                                                                          #
-- ############################################################################################################

Citizen.CreateThread(function()
    while true do
        ReloadMarkers()
        Citizen.Wait(5000) -- Wait for 5 seconds
    end
end)

-- ############################################################################################################
-- #                                                                                                          #
-- #                                          Création des markers                                            #
-- #                                                                                                          #
-- ############################################################################################################


Citizen.CreateThread(function()
    while true do
        local wait = 1000

        local isAnyMenuOpen = RageUI.Visible(MainMenu) or 
                              RageUI.Visible(CreateMenu) or 
                              RageUI.Visible(GestionMenu) or 
                              RageUI.Visible(SubMenuMarker) or 
                              RageUI.Visible(RDVMenu) or 
                              RageUI.Visible(AppointmentMenu)

        if isAnyMenuOpen then
            wait = 0

            RageUI.IsVisible(MainMenu, function()
                RageUI.Button("Créer un marker", "Créer un marker de rendez-vous", {RightLabel = "→"}, true, {}, CreateMenu)
                RageUI.Button("Gérer les markers", "Gérer les markers de rendez-vous", {RightLabel = "→"}, true, {}, GestionMenu)
            end)

            RageUI.IsVisible(CreateMenu, function()
                RageUI.Separator('Création de markers')

                RageUI.Button("Métier", "Définition du métier", {RightLabel = jobLabel}, true, {
                    onSelected = function()
                        if Config.InputType == 'input' then 
                            jobLabel = exports["input"]:ShowSync("Nom du Job", true, 30, "small_text")
                            if jobLabel ~= nil then
                                jobLabel = jobLabel
                            else 
                                ESX.ShowNotification("Nom de métier ~r~invalide~w~.")
                            end
                        elseif Config.InputType == 'ox_lib' then 
                            local input = lib.inputDialog('Dialog title', {
                                {type = 'input', label = 'Métier', description = 'Setjob du métier', required = true, min = 1, max = 30},
                            })
                            if input then
                                jobLabel = input[1]
                            end
                        else 
                            ESX.ShowNotification("Type de ~r~saisie invalide")
                        end
                    end
                })

                RageUI.Button("Coordonnées", "Définition des coordonnées", {RightLabel = coordsLabel}, true, {
                    onSelected = function()
                        local playerPed = PlayerPedId()
                        local coords = GetEntityCoords(playerPed)
                        coordsLabel = string.format("X: %.2f, Y: %.2f, Z: %.2f", coords.x, coords.y, coords.z)
                    end
                })

                RageUI.Button("Webhook Discord", "Définition du webhook Discord", {RightLabel = webhookState}, true, {
                    onSelected = function()
                        if Config.InputType == 'input' then 
                            webhookLabel = exports["input"]:ShowSync("URL du Webhook", true, 255, "small_text")
                            if webhookLabel ~= nil then
                                webhookLabel = webhookLabel
                            else 
                                ESX.ShowNotification("URL du webhook ~r~invalide~w~.")
                            end
                        elseif Config.InputType == 'ox_lib' then 
                            local input = lib.inputDialog('Dialog title', {
                                {type = 'input', label = 'Webhook Discord', description = 'URL du webhook', required = true, min = 1, max = 255},
                            })
                            if input then
                                webhookLabel = input[1]
                                webhookState = "✅"
                            end
                        else 
                            ESX.ShowNotification("Type de ~r~saisie invalide")
                        end
                    end
                })

                RageUI.Button("Créer le marker", "Créer le marker de rendez-vous", {RightLabel = "→"}, true, {
                    onSelected = function()
                        if jobLabel == '❌' or coordsLabel == '❌' or webhookLabel == '❌' then
                            ESX.ShowNotification("Veuillez remplir tous les champs.")
                        else
                            TriggerServerEvent('exost:rdvbuilder:createMarker', jobLabel, coordsLabel, webhookLabel)
                            ESX.ShowNotification("Marker créé avec succès.")
                            ReloadMarkers()
                        end
                    end
                })

            end)

            RageUI.IsVisible(GestionMenu, function()
                RageUI.Separator('Liste des Markers')

                for i, marker in ipairs(markersList) do
                    RageUI.Button(marker.jobLabel, "Coordonnées: " .. marker.coordsLabel, {RightLabel = "→"}, true, {
                        onSelected = function()
                            selectedStaffMarker = marker
                        end
                    }, SubMenuMarker)
                end
            end)

            RageUI.IsVisible(SubMenuMarker, function()
                if selectedStaffMarker then

                    RageUI.Button("Se téléporter", "Se téléporter au marker", {RightLabel = "→"}, true, {
                        onSelected = function()
                            local coords = selectedStaffMarker.coordsLabel
                            if coords then
                                local x, y, z = coords:match("X: ([%d%.%-]+), Y: ([%d%.%-]+), Z: ([%d%.%-]+)")
                                x, y, z = tonumber(x), tonumber(y), tonumber(z)
                                if x and y and z then
                                    SetEntityCoords(PlayerPedId(), x, y, z, false, false, false, true)
                                    ESX.ShowNotification("Téléporté au marker avec succès.")
                                else
                                    ESX.ShowNotification("Coordonnées du marker ~r~invalides~w~.")
                                end
                            end
                        end
                    })

                    RageUI.Button("Supprimer", "Supprimer le marker", {RightLabel = "→"}, true, {
                        onSelected = function()
                            exports['fb_ui']:displayPrompt("Marker", "Supprimer ce marker ?", false, {
                                {
                                    text = 'Supprimer',
                                    style = { color = 'green', active = true, icon = 'trash' },
                                    cb = function()
                                        TriggerServerEvent('exost:rdvbuilder:deleteMarker', selectedStaffMarker.id)
                                        ESX.ShowNotification("Marker supprimé avec succès.")
                                        selectedStaffMarker = nil
                                        Citizen.Wait(500)
                                        ReloadMarkers()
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
                end
            end)

            RageUI.IsVisible(RDVMenu, function()
                if currentMarker then
                    currentJobLabel = currentMarker.jobLabel
                    RageUI.Separator('Job : ' .. (currentMarker.jobLabel or '❌'))
                else
                    RageUI.Separator('Aucune information de marker')
                end
                RageUI.Button("Appeler un employé", "Appeler un employé disponible", {RightLabel = "→"}, true, {
                    onSelected = function()
                        if currentMarker then
                            if not callCooldown or (GetGameTimer() - callCooldown) > (Config.CallCooldown * 1000) then
                                TriggerServerEvent('exost:rdvbuilder:callEmployee', currentMarker.jobLabel)
                                callCooldown = GetGameTimer()
                            else
                                ESX.ShowNotification("Veuillez attendre avant de réessayer.")
                            end
                        end
                    end
                })
                RageUI.Button("Prendre rendez-vous", "Prendre un rendez-vous avec un employé", {RightLabel = "→"}, true, {}, AppointmentMenu)
            end)

            RageUI.IsVisible(AppointmentMenu, function()
                RageUI.Separator('Prendre un rendez-vous')

                RageUI.Button("Nom", "Votre nom", {RightLabel = nom}, true, {
                    onSelected = function()
                        local input = lib.inputDialog('Prendre un rendez-vous', {
                            {type = 'input', label = 'Nom', description = 'Votre nom', required = true, min = 1, max = 30},
                        })
                        if input then
                            nom = input[1]
                        end
                    end
                })

                RageUI.Button("Prenom", "Votre prénom", {RightLabel = prenom}, true, {
                    onSelected = function()
                        local input = lib.inputDialog('Prendre un rendez-vous', {
                            {type = 'input', label = 'Prenom', description = 'Votre prénom', required = true, min = 1, max = 30},
                        })
                        if input then
                            prenom = input[1]
                        end
                    end
                })

                RageUI.Button("Numéro de téléphone", "Votre numéro de téléphone", {RightLabel = numero}, true, {
                    onSelected = function()
                        local input = lib.inputDialog('Prendre un rendez-vous', {
                            {type = 'input', label = 'Numéro de téléphone', description = 'Votre numéro de téléphone', required = true, min = 1, max = 15},
                        })
                        if input then
                            numero = input[1]
                        end
                    end
                })

                RageUI.Button("Raison", "Raison du rendez-vous", {RightLabel = raisonLabel}, true, {
                    onSelected = function()
                        local input = lib.inputDialog('Prendre un rendez-vous', {
                            {type = 'input', label = 'Raison', description = 'Raison du rendez-vous', required = true, min = 1, max = 50},
                        })
                        if input then
                            raison = input[1]
                            raisonLabel = "✅"
                        end
                    end
                })

                RageUI.Button("Description", "Description de la demande", {RightLabel = descriptionLabel}, true, {
                    onSelected = function()
                        local input = lib.inputDialog('Prendre un rendez-vous', {
                            {type = 'input', label = 'Description', description = 'Description de la demande', required = true, min = 1, max = 255},
                        })
                        if input then
                            description = input[1]
                            descriptionLabel = "✅"
                        end
                    end
                })

                RageUI.Button("Confirmer", "Confirmer le rendez-vous", {RightLabel = "→"}, true, {
                    onSelected = function()
                        if nom and prenom and numero and raison and description then
                            TriggerServerEvent('exost:rdvbuilder:takeAppointment', currentJobLabel, nom, prenom, numero, raison, description)
                        else
                            ESX.ShowNotification("Veuillez remplir tous les champs.")
                        end
                    end
                })
            end)
        end
        
        Wait(wait)
    end
end)

-- ############################################################################################################
-- #                                                                                                          #
-- #                                          Gestion des markers                                             #
-- #                                                                                                          #
-- ############################################################################################################



-- ############################################################################################################
-- #                                                                                                          #
-- #                                          Affichage des markers                                           #
-- #                                                                                                          #
-- ############################################################################################################

Citizen.CreateThread(function()
    while true do
        local wait = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local isInMarker = false
        
        for _, marker in ipairs(markersList) do
            if marker.position then
                local distance = #(playerCoords - marker.position)

                if distance < 10.0 then
                    wait = 0
                    DrawMarker(23, marker.position.x, marker.position.y, marker.position.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 255, 255, 150, false, true, 2, nil, nil, false)
                end

                if distance < 1.5 then
                    wait = 0
                    isInMarker = true
                    currentMarker = marker
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le menu des rendez-vous")
                    if IsControlJustReleased(0, 38) then -- Touche E
                        RageUI.Visible(RDVMenu, not RageUI.Visible(RDVMenu))
                    end
                end
            end
        end
        
        if not isInMarker then
            currentMarker = nil
        end
        
        Wait(wait)
    end
end)

-- ############################################################################################################
-- #                                                                                                          #
-- #                                          Menu d'appel                                                    #
-- #                                                                                                          #
-- ############################################################################################################



-- ############################################################################################################
-- #                                                                                                          #
-- #                                          Commande pour ouvrir le menu                                    #
-- #                                                                                                          #
-- ############################################################################################################

RegisterCommand(Config.CommandName, function()
    RageUI.Visible(MainMenu, not RageUI.Visible(MainMenu))
end, false)