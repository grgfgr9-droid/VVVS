local ESX = exports[Config.Framework]:getSharedObject()
local fourrieres = {}
local isNearFourriere = false
local currentFourriere = nil
local lastInteraction = 0
local refreshFourrieres = true
local fourrieresPeds = {}
local fourrieresBlips = {}

local fourriereMenu = nil
local isMenuFourriereOpen = false
local fourriereBuildData = {
    name = "Non défini",
    position = "Non défini",
    spawn_point = "Non défini",
    price = 500
}

local RMenuF = {}
local currentFourriereMenu = nil

RMenuF.Builder = nil
RMenuF.Manager = nil
RMenuF.Editor = nil

local editedFourriereData = nil
local isEditorMenuOpen = false

local selectedVehicle = nil
local selectedFourriere = nil

-- Utilitaire: résout un nom lisible pour un véhicule
local function ResolveVehicleName(vehicle)
    -- Priorité au label stocké en DB
    if vehicle and vehicle.label and vehicle.label ~= '' and vehicle.label ~= 'NULL' and vehicle.label ~= 'CARNOTFOUND' then
        return vehicle.label
    end
    -- Puis displayname éventuel (clé de dictionnaire)
    if vehicle and vehicle.displayname and vehicle.displayname ~= '' and vehicle.displayname ~= 'NULL' and vehicle.displayname ~= 'CARNOTFOUND' then
        local l = GetLabelText(string.upper(vehicle.displayname))
        if l and l ~= 'NULL' and l ~= 'CARNOTFOUND' then return l end
        return string.upper(vehicle.displayname)
    end
    -- Sinon calcul à partir du modèle (hash ou nom)
    local model = vehicle and vehicle.model
    local modelHash
    if type(model) == 'number' then
        modelHash = model
    elseif type(model) == 'string' then
        local maybeNumber = tonumber(model)
        if maybeNumber then
            modelHash = maybeNumber
        else
            modelHash = GetHashKey(model)
        end
    end
    if modelHash then
        local code = GetDisplayNameFromVehicleModel(modelHash)
        if code and code ~= '' and code ~= 'NULL' and code ~= 'CARNOTFOUND' then
            local label = GetLabelText(code)
            if label and label ~= 'NULL' and label ~= 'CARNOTFOUND' then
                return label
            end
            return code
        end
    end
    -- Fallback
    return 'Véhicule'
end

function InitializeFourriereMenuSystem()
    if Config.StyleMenu == 'rageui' and RMenuF.Builder == nil then
        RMenuF.Builder = RageUI.CreateMenu('Création de fourrière', 'BUILDER')
        RMenuF.Manager = RageUI.CreateMenu('Gestion des fourrières', 'MANAGER')
        
        RMenuF.Builder.Closed = function()
            isMenuFourriereOpen = false
        end
        
        RMenuF.Manager.Closed = function()
        end
        
    end
end

function CloseFourriereMenu()
    if Config.StyleMenu == 'menulib' then
        Menu.Close()
    elseif Config.StyleMenu == 'rageui' then
        RageUI.CloseAll()
        currentFourriereMenu = nil
    end
end

local function IsNearFourriere()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    for _, fourriere in pairs(fourrieres) do
        local distance = #(playerCoords - vector3(fourriere.position.x, fourriere.position.y, fourriere.position.z))
        local interactionDistance = 3.0
        if Config.Fourriere.UsePed then
            interactionDistance = Config.Fourriere.Ped.Distance
        end
        
        if distance < interactionDistance then
            return true, fourriere.id, fourriere.name
        end
    end
    
    return false, nil, nil
end

CreateThread(function()
    while true do
        if refreshFourrieres then
            ESX.TriggerServerCallback('fourriere:getFourrieres', function(result)
                CleanupFourrierePeds()
                CleanupFourriereBlips()
                
                fourrieres = result or {}
                refreshFourrieres = false
                
                if Config.Fourriere.UsePed then
                    for _, fourriere in pairs(fourrieres) do
                        local position = vector3(fourriere.position.x, fourriere.position.y, fourriere.position.z)
                        CreateFourrierePed(position, fourriere.id)
                    end
                end

                if Config.Fourriere.Blips and Config.Fourriere.Blips.Show then
                    for _, fourriere in pairs(fourrieres) do
                        local blip = AddBlipForCoord(fourriere.position.x, fourriere.position.y, fourriere.position.z)
                        SetBlipSprite(blip, Config.Fourriere.Blips.Sprite or 524)
                        SetBlipColour(blip, Config.Fourriere.Blips.Color or 1)
                        SetBlipScale(blip, Config.Fourriere.Blips.Scale or 0.8)
                        SetBlipAsShortRange(blip, true)
                        BeginTextCommandSetBlipName("STRING")
                        AddTextComponentSubstringPlayerName(fourriere.name or "Fourrière")
                        EndTextCommandSetBlipName(blip)
                        fourrieresBlips[fourriere.id] = blip
                    end
                end
            end)
        end
        Wait(1000)
    end
end)

CreateThread(function()
    while true do
        local isNear, id, name = IsNearFourriere()
        
        if isNear and not isNearFourriere then
            isNearFourriere = true
            currentFourriere = {id = id, name = name}
            ESX.ShowHelpNotification(Config.Fourriere.NotificationText)
        elseif not isNear and isNearFourriere then
            isNearFourriere = false
            currentFourriere = nil
        end
        
        Wait(1000)
    end
end)

CreateThread(function()
    while true do
        if isNearFourriere then
            if IsControlJustReleased(0, 38) then 
                local currentTime = GetGameTimer()
                if currentTime - lastInteraction > (2 * 1000) then
                    lastInteraction = currentTime
                    OpenFourriereMenu(currentFourriere.id)
                end
            end
        end
        Wait(0)
    end
end)

function OpenFourriereMenu(fourriereId)
    ESX.TriggerServerCallback('fourriere:getImpoundedVehicles', function(vehicles)
        if Config.StyleMenu == 'menulib' then
            local impoundMenu = Menu.Create('Fourrière', 'Véhicules disponibles')
            
            if #vehicles == 0 then
                impoundMenu:Button('Aucun véhicule', 'Aucun véhicule en fourrière', {
                    disabled = true
                }, function() end)
            else
                local currentFourriere = nil
                for _, fourriere in pairs(fourrieres) do
                    if fourriere.id == fourriereId then
                        currentFourriere = fourriere
                        break
                    end
                end
                
                if not currentFourriere then return end
                
                for _, vehicle in ipairs(vehicles) do
                    local vehicleName = ResolveVehicleName(vehicle)
                    local plate = vehicle.plate or "INCONNU"
                    local price = vehicle.final_price or vehicle.fourriere_price or 500
                    
                    impoundMenu:Button(vehicleName .. ' - ' .. plate, 'Prix: ' .. price .. '$', {
                        rightlabel = "→"
                    }, function(_, _, Selected)
                        if Selected then
                            local confirmMenu = Menu.CreateSubmenu(impoundMenu, 'Confirmation', 'Récupérer ce véhicule?')
                            
                            confirmMenu:Button('Informations', 'Détails du véhicule', {
                                disabled = true
                            }, function() end)
                            
                            confirmMenu:Button('Véhicule: ' .. vehicleName, '', {
                                disabled = true
                            }, function() end)
                            
                            confirmMenu:Button('Plaque: ' .. plate, '', {
                                disabled = true
                            }, function() end)
                            
                            confirmMenu:Button('Prix: ' .. price .. '$', '', {
                                disabled = true
                            }, function() end)
                            
                            confirmMenu:Separator()
                            
                            confirmMenu:Button('Récupérer', 'Payer et récupérer le véhicule', {
                                rightlabel = "💰"
                            }, function(_, _, Selected)
                                if Selected then
                                    exports['fb_ui']:displayPrompt('Achat véhicule', 'Choisissez votre moyen de paiement', false, {
                                        {
                                            text = 'Payer en espèces',
                                            style = { color = 'green', active = true, icon = 'money' },
                                            cb = function()
                                                ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
                                                    if success then
                                                        ESX.ShowNotification('Véhicule récupéré')
                                                        Menu.Close()
                                                    else
                                                        ESX.ShowNotification('Paiement refusé')
                                                    end
                                                end, vehicle.id, fourriereId, currentFourriere.spawn_point, 'cash')
                                            end
                                        },
                                        {
                                            text = 'Payer par carte bancaire',
                                            style = { color = 'blue', active = true, icon = 'credit_card' },
                                            cb = function()
                                                exports['fb_ui']:OpenKeypad(function(pin)
                                                    if not pin or type(pin) ~= 'string' then return end
                                                    ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
                                                        if success then
                                                            ESX.ShowNotification('Véhicule récupéré')
                                                            Menu.Close()
                                                        else
                                                            ESX.ShowNotification('Paiement refusé')
                                                        end
                                                    end, vehicle.id, fourriereId, currentFourriere.spawn_point, 'bank', pin)
                                                end, 'Entrez le code de la carte')
                                            end
                                        },
                                        {
                                            text = 'Annuler',
                                            style = { color = 'red', active = true, icon = 'cancel' },
                                            cb = function() end
                                        }
                                    })
                                end
                            end)
                            
                            confirmMenu:Button('Annuler', 'Retour au menu', {
                                rightlabel = "❌"
                            }, function(_, _, Selected)
                                if Selected then
                                    Menu.SwitchTo(impoundMenu)
                                end
                            end)
                            
                            Menu.SwitchTo(confirmMenu)
                        end
                    end)
                end
            end
            
            Menu.SwitchTo(impoundMenu)
        elseif Config.StyleMenu == 'rageui' then
            local currentFourriere = nil
            for _, fourriere in pairs(fourrieres) do
                if fourriere.id == fourriereId then
                    currentFourriere = fourriere
                    break
                end
            end
            
            if currentFourriere then
                OpenImpoundMenu(currentFourriere)
            else
                ESX.ShowNotification('Fourrière introuvable')
            end
        end
    end, fourriereId)
end

function BuilderFourriere()
    local builderMenu = Menu.Create('Création de fourrière', 'BUILDER')
    
    builderMenu:Button('Nom', 'Définir le nom de la fourrière', {
        rightlabel = fourriereBuildData.name ~= "Non défini" and fourriereBuildData.name or "→"
    }, function(_, _, Selected)
        if Selected then
            local input = lib.inputDialog('Nom', {'Entrez le nom de la fourrière'})
            if input and input[1] then
                fourriereBuildData.name = input[1]
                Menu.SwitchTo(BuilderFourriere())
            end
        end
    end)
    
    builderMenu:Button('Position', 'Définir la position principale de la fourrière', {
        rightlabel = fourriereBuildData.position ~= "Non défini" and "✓" or "→"
    }, function(_, _, Selected)
        if Selected then
            local pos = GetEntityCoords(PlayerPedId())
            fourriereBuildData.position = pos
            ESX.ShowNotification('Position définie')
            Menu.SwitchTo(BuilderFourriere())
        end
    end)
    
    builderMenu:Button('Point de spawn', 'Définir le point de spawn des véhicules', {
        rightlabel = fourriereBuildData.spawn_point ~= "Non défini" and "✓" or "→"
    }, function(_, _, Selected)
        if Selected then
            local pos = GetEntityCoords(PlayerPedId())
            local heading = GetEntityHeading(PlayerPedId())
            fourriereBuildData.spawn_point = {
                x = pos.x,
                y = pos.y,
                z = pos.z,
                w = heading
            }
            ESX.ShowNotification('Point de spawn défini')
            Menu.SwitchTo(BuilderFourriere())
        end
    end)
    
    builderMenu:Button('Prix', 'Définir le prix de récupération des véhicules', {
        rightlabel = fourriereBuildData.price .. "$"
    }, function(_, _, Selected)
        if Selected then
            local input = lib.inputDialog('Prix', {'Entrez le prix (en $)'})
            if input and input[1] then
                local price = tonumber(input[1])
                if price and price > 0 then
                    fourriereBuildData.price = price
                    ESX.ShowNotification('Prix défini: ' .. price .. '$')
                    Menu.SwitchTo(BuilderFourriere())
                else
                    ESX.ShowNotification('Prix invalide, doit être un nombre positif')
                end
            end
        end
    end)
    
    local isDisabled = fourriereBuildData.name == "Non défini" or 
                      fourriereBuildData.position == "Non défini" or 
                      fourriereBuildData.spawn_point == "Non défini"
    
    builderMenu:Button('Créer', 'Créer la fourrière avec les paramètres définis', {
        rightlabel = "→",
        disabled = isDisabled
    }, function(_, _, Selected)
        if Selected then
            ESX.TriggerServerCallback('fourriere:createFourriere', function(success)
                if success then
                    ESX.ShowNotification('Fourrière créée avec succès')
                    Menu.Close()
                    refreshFourrieres = true
                    fourriereBuildData = {
                        name = "Non défini",
                        position = "Non défini",
                        spawn_point = "Non défini",
                        price = 500
                    }
                else
                    ESX.ShowNotification('Erreur lors de la création de la fourrière')
                end
            end, fourriereBuildData)
        end
    end)
    
    builderMenu:Separator()
    builderMenu:Button('Gestion des fourrières', 'Gérer les fourrières existantes', {
        rightlabel = "→"
    }, function(_, _, Selected)
        if Selected then
            FourriereManager()
        end
    end)
    
    Menu.SwitchTo(builderMenu)
    return builderMenu
end

function FourriereManager()
    ESX.TriggerServerCallback('fourriere:getFourrieres', function(result)
        fourrieres = result or {}
        
        local managerMenu = Menu.Create('Gestion des fourrières', 'MANAGER')
        
        if #fourrieres == 0 then
            managerMenu:Button('Aucune fourrière', 'Aucune fourrière disponible', {
                disabled = true
            }, function() end)
        else
            for _, fourriere in pairs(fourrieres) do
                managerMenu:Button(fourriere.name, 'ID: ' .. fourriere.id, {
                    rightlabel = "→"
                }, function(_, _, Selected)
                    if Selected then
                        FourriereEditor(fourriere)
                    end
                end)
            end
        end
        
        Menu.SwitchTo(managerMenu)
    end)
end

function FourriereEditor(fourriere)
    local editorMenu = Menu.Create('Édition: ' .. fourriere.name, 'EDITOR')
    
    editorMenu:Button('Supprimer', 'Supprimer cette fourrière', {
        rightlabel = "❌"
    }, function(_, _, Selected)
        if Selected then
            local confirmMenu = Menu.CreateSubmenu(editorMenu, 'Confirmation', 'Êtes-vous sûr?')
            
            confirmMenu:Button('Confirmer', 'Supprimer définitivement la fourrière', {
                rightlabel = "→"
            }, function(_, _, Selected)
                if Selected then
                    TriggerServerEvent('fourriere:deleteFourriere', fourriere.id)
                    ESX.ShowNotification('Fourrière supprimée')
                    refreshFourrieres = true
                    Menu.SwitchTo(FourriereManager())
                end
            end)
            
            confirmMenu:Button('Annuler', 'Ne pas supprimer', {
                rightlabel = "←"
            }, function(_, _, Selected)
                if Selected then
                    Menu.SwitchTo(editorMenu)
                end
            end)
            
            Menu.SwitchTo(confirmMenu)
        end
    end)
    
    Menu.SwitchTo(editorMenu)
end

function BuilderFourriereRageUI()
    if not isMenuFourriereOpen then
        isMenuFourriereOpen = true
        RageUI.Visible(RMenuF.Builder, true)
        
        Citizen.CreateThread(function()
            while isMenuFourriereOpen do
                RageUI.IsVisible(RMenuF.Builder, function()
                    RageUI.Button("Nom", "Nom de la fourrière", { RightLabel = fourriereBuildData.name ~= "Non défini" and fourriereBuildData.name or "Non défini" }, true, {
                        onSelected = function()
                            local input = lib.inputDialog('Nom', {'Entrez le nom de la fourrière'})
                            if input and input[1] then
                                fourriereBuildData.name = input[1]
                            end
                        end
                    })
                    
                    RageUI.Button("Position", "Position du point principal", { RightLabel = fourriereBuildData.position ~= "Non défini" and "✓" or "Non défini" }, true, {
                        onSelected = function()
                            local pos = GetEntityCoords(PlayerPedId())
                            fourriereBuildData.position = pos
                            ESX.ShowNotification('Position définie')
                        end
                    })
                    
                    RageUI.Button("Point de spawn", "Position du point de spawn des véhicules", { RightLabel = fourriereBuildData.spawn_point ~= "Non défini" and "✓" or "Non défini" }, true, {
                        onSelected = function()
                            local pos = GetEntityCoords(PlayerPedId())
                            local heading = GetEntityHeading(PlayerPedId())
                            fourriereBuildData.spawn_point = {
                                x = pos.x,
                                y = pos.y,
                                z = pos.z,
                                w = heading
                            }
                            ESX.ShowNotification('Point de spawn défini')
                        end
                    })
                    
                    RageUI.Button("Prix", "Prix pour récupérer un véhicule", { RightLabel = fourriereBuildData.price .. "$" }, true, {
                        onSelected = function()
                            local input = lib.inputDialog('Prix', {'Entrez le prix (en $)'})
                            if input and input[1] then
                                local price = tonumber(input[1])
                                if price and price > 0 then
                                    fourriereBuildData.price = price
                                    ESX.ShowNotification('Prix défini: ' .. price .. '$')
                                else
                                    ESX.ShowNotification('Prix invalide, doit être un nombre positif')
                                end
                            end
                        end
                    })
                    
                    local isDisabled = fourriereBuildData.name == "Non défini" or 
                                      fourriereBuildData.position == "Non défini" or 
                                      fourriereBuildData.spawn_point == "Non défini"
                    
                    RageUI.Button("Créer", "Créer la fourrière", { RightLabel = "" }, not isDisabled, {
                        onSelected = function()
                            ESX.TriggerServerCallback('fourriere:createFourriere', function(success)
                                if success then
                                    ESX.ShowNotification('Fourrière créée avec succès')
                                    RageUI.CloseAll()
                                    refreshFourrieres = true
                                    fourriereBuildData = {
                                        name = "Non défini",
                                        position = "Non défini",
                                        spawn_point = "Non défini",
                                        price = 500
                                    }
                                    isMenuFourriereOpen = false
                                else
                                    ESX.ShowNotification('Erreur lors de la création de la fourrière')
                                end
                            end, fourriereBuildData)
                        end
                    })
                    
                    RageUI.Button("Gestion des fourrières", "Gérer les fourrières existantes", { RightLabel = "→" }, true, {
                        onSelected = function()
                            OpenFourriereManagerRageUI()
                        end
                    })
                end)
                
                Wait(0)
                
                if not RageUI.Visible(RMenuF.Builder) then
                    isMenuFourriereOpen = false
                    break
                end
            end
        end)
    end
end

function OpenFourriereManagerRageUI()
    ESX.TriggerServerCallback('fourriere:getFourrieres', function(allFourrieres)
        RageUI.Visible(RMenuF.Manager, true)
        
        Citizen.CreateThread(function()
            while RageUI.Visible(RMenuF.Manager) do
                Wait(0)
                
                RageUI.IsVisible(RMenuF.Manager, function()
                    local hasFourrieres = false
                    
                    if allFourrieres then
                        for _, fourriere in pairs(allFourrieres) do
                            hasFourrieres = true
                            RageUI.Button(fourriere.name or "Fourrière sans nom", "Gérer la fourrière", { RightLabel = "→" }, true, {
                                onSelected = function()
                                    OpenFourriereEditorRageUI(fourriere)
                                end
                            })
                        end
                    end
                    
                    if not hasFourrieres then
                        RageUI.Button('Aucune fourrière créée', "Retournez en arrière pour créer une fourrière", {}, false, {
                            onSelected = function() end
                        })
                    end
                end)
            end
        end)
    end)
end

function OpenFourriereEditorRageUI(fourriere)
    if not fourriere then return end
    
    editedFourriereData = table.copy(fourriere)
    RMenuF.Editor = RageUI.CreateSubMenu(RMenuF.Manager, editedFourriereData.name or "Fourrière sans nom", 'Éditer la fourrière')
    
    RageUI.Visible(RMenuF.Editor, true)
    isEditorMenuOpen = true
    
    Citizen.CreateThread(function()
        while isEditorMenuOpen do
            Wait(0)
            
            RageUI.IsVisible(RMenuF.Editor, function()
                RageUI.Button("Nom", "Modifier le nom", { RightLabel = editedFourriereData.name }, true, {
                    onSelected = function()
                        local input = lib.inputDialog('Modifier le nom', {'Nouveau nom'})
                        if input and input[1] then
                            editedFourriereData.name = input[1]
                        end
                    end
                })
                
                RageUI.Button("Position principale", "Modifier la position", { RightLabel = "→" }, true, {
                    onSelected = function()
                        local pos = GetEntityCoords(PlayerPedId())
                        editedFourriereData.position = pos
                        ESX.ShowNotification('Position mise à jour')
                    end
                })
                
                RageUI.Button("Point de spawn", "Modifier le point de spawn", { RightLabel = "→" }, true, {
                    onSelected = function()
                        local pos = GetEntityCoords(PlayerPedId())
                        local heading = GetEntityHeading(PlayerPedId())
                        editedFourriereData.spawn_point = {
                            x = pos.x,
                            y = pos.y,
                            z = pos.z,
                            w = heading
                        }
                        ESX.ShowNotification('Point de spawn mis à jour')
                    end
                })
                
                RageUI.Button("Prix", "Modifier le prix", { RightLabel = tostring(editedFourriereData.price) .. "$" }, true, {
                    onSelected = function()
                        local input = lib.inputDialog('Modifier le prix', {'Nouveau prix (en $)'})
                        if input and input[1] then
                            local price = tonumber(input[1])
                            if price and price > 0 then
                                editedFourriereData.price = price
                                ESX.ShowNotification('Prix mis à jour: ' .. price .. '$')
                            else
                                ESX.ShowNotification('Prix invalide, doit être un nombre positif')
                            end
                        end
                    end
                })
                
                RageUI.Separator()
                
                RageUI.Button("Sauvegarder", "Sauvegarder les modifications", { RightLabel = "💾" }, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback('fourriere:updateFourriere', function(success)
                            if success then
                                ESX.ShowNotification('Fourrière mise à jour')
                                refreshFourrieres = true
                            else
                                ESX.ShowNotification('Erreur lors de la mise à jour')
                            end
                        end, editedFourriereData)
                    end
                })
                
                RageUI.Button("Supprimer", "Supprimer cette fourrière", { RightLabel = "❌" }, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback('fourriere:deleteFourriere', function(success)
                            if success then
                                ESX.ShowNotification('Fourrière supprimée')
                                refreshFourrieres = true
                                RageUI.Visible(RMenuF.Manager, true)
                                isEditorMenuOpen = false
                            else
                                ESX.ShowNotification('Erreur lors de la suppression')
                            end
                        end, editedFourriereData.id)
                    end
                })
            end)
            
            if not RageUI.Visible(RMenuF.Editor) then
                isEditorMenuOpen = false
                break
            end
        end
    end)
end

RegisterCommand('builderfouriere', function()
    local playerGroup = ESX.GetPlayerData().group
    local playerIdentifier = ESX.GetPlayerData().identifier
    local hasPermission = false
    
    -- Vérification par groupe admin
    if Config.Locker.AdminGroups[playerGroup] then
        hasPermission = true
    end
    
    -- Vérification par identifiant
    if not hasPermission and Config.Locker.AuthorizedIdentifiers[playerIdentifier] then
        hasPermission = true
    end
    
    if hasPermission then
        fourriereBuildData = {
            name = "Non défini",
            position = "Non défini",
            spawn_point = "Non défini",
            price = 500
        }
        
        InitializeFourriereMenuSystem()
        
        if Config.StyleMenu == 'menulib' then
            fourriereMenu = nil
            BuilderFourriere()
        elseif Config.StyleMenu == 'rageui' then
            BuilderFourriereRageUI()
        end
    end
end)

CreateThread(function()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        
        for _, fourriere in pairs(fourrieres) do
            local mainPos = vector3(fourriere.position.x, fourriere.position.y, fourriere.position.z)
            local distanceMain = #(playerCoords - mainPos)
            
            if not Config.Fourriere.UsePed then
                if distanceMain < Config.Fourriere.Markers.DrawDistance then
                    sleep = 0
                    DrawMarker(
                        Config.Fourriere.Markers.Type,
                        mainPos.x, mainPos.y, mainPos.z + Config.Fourriere.Markers.Height,
                        0.0, 0.0, 0.0,
                        0.0, 0.0, 0.0,
                        Config.Fourriere.Markers.Size.x, Config.Fourriere.Markers.Size.y, Config.Fourriere.Markers.Size.z,
                        Config.Fourriere.Markers.Color.r, Config.Fourriere.Markers.Color.g, Config.Fourriere.Markers.Color.b, Config.Fourriere.Markers.Color.a,
                        Config.Fourriere.Markers.BobUpAndDown, Config.Fourriere.Markers.FaceCamera, 2, Config.Fourriere.Markers.Rotate, nil, nil, Config.Fourriere.Markers.RotationSpeed
                    )
                end
            end
        end
        
        Wait(sleep)
    end
end)

function ImpoundVehicle(vehicle, fourriereId)
    if not DoesEntityExist(vehicle) then
        ESX.ShowNotification('Véhicule introuvable')
        return
    end
    
    local plate = GetVehicleNumberPlateText(vehicle)
    if not plate then
        ESX.ShowNotification('Impossible de lire la plaque du véhicule')
        return
    end
    -- Normalisation de la plaque pour éviter les écarts (espaces, casse)
    local normalizedPlate = string.upper(string.gsub(plate, "^%s*(.-)%s*$", "%1"))
    
    ESX.TriggerServerCallback('fourriere:isVehicleOccupied', function(isOccupied)
        if isOccupied then
            ESX.ShowNotification('Ce véhicule est occupé')
            return
        end
        
        local model = GetEntityModel(vehicle)
        local displayName = GetDisplayNameFromVehicleModel(model):lower()
        local make = GetMakeNameFromVehicleModel(model)
        
        local label = ""
        if make ~= "" and make ~= "CARNOTFOUND" then
            label = make .. " " .. GetLabelText(displayName:upper())
        else
            label = GetLabelText(displayName:upper())
        end
        
        if label == "NULL" or label == "CARNOTFOUND" then
            label = displayName:upper()
        end
        
        local mods = {}
        for i = 0, 49 do
            local modValue = GetVehicleMod(vehicle, i)
            if modValue ~= -1 then
                mods[tostring(i)] = modValue
            end
        end
        
        local etat = {
            engine_health = GetVehicleEngineHealth(vehicle),
            body_health = GetVehicleBodyHealth(vehicle),
            fuel_level = GetVehicleFuelLevel(vehicle)
        }
        
        TriggerServerEvent('fourriere:impoundVehicle', {
            plate = normalizedPlate,
            model = model,
            displayName = displayName,
            label = label,
            mods = json.encode(mods),
            etat = json.encode(etat)
        }, fourriereId)
        
        ESX.Game.DeleteVehicle(vehicle)
    end, normalizedPlate)
end

local function FindClosestFourriere()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local closest, closestDist = nil, 100000.0
    for _, f in pairs(fourrieres) do
        local dist = #(playerCoords - vector3(f.position.x, f.position.y, f.position.z))
        if dist < closestDist then
            closestDist = dist
            closest = f
        end
    end
    return closest
end

RegisterCommand('impound', function(source, args, raw)
    local playerPed = PlayerPedId()
    local vehicle = ESX.Game.GetVehicleInDirection()

    if not vehicle or vehicle == 0 then
        ESX.ShowNotification('Aucun véhicule trouvé à proximité')
        return
    end

    if args and args[1] and tostring(args[1]):lower() == 'list' then
        ESX.TriggerServerCallback('fourriere:getFourrieres', function(all)
            fourrieres = all or fourrieres or {}
            if not all or #all == 0 then
                ESX.ShowNotification('Aucune fourrière définie')
                return
            end
            for _, f in pairs(all) do
                ESX.ShowNotification(('Fourrière ID %s: %s'):format(f.id, f.name))
            end
        end)
        return
    end

    local chosenFourriere = nil

    if args and args[1] then
        local targetId = tonumber(args[1])
        if targetId then
            ESX.TriggerServerCallback('fourriere:getFourrieres', function(all)
                fourrieres = all or fourrieres or {}
                for _, f in pairs(fourrieres) do
                    if f.id == targetId then
                        chosenFourriere = f
                        break
                    end
                end
                if not chosenFourriere then
                    ESX.ShowNotification('Fourrière ID ' .. tostring(args[1]) .. ' introuvable, sélection de la plus proche')
                    chosenFourriere = FindClosestFourriere()
                end

                if not chosenFourriere then
                    ESX.ShowNotification('Aucune fourrière à proximité')
                    return
                end

                ImpoundVehicle(vehicle, chosenFourriere.id)
            end)
            return
        end
    end

    -- Sans argument ou argument invalide: utilise la plus proche (liste actuelle)
    chosenFourriere = FindClosestFourriere()
    if not chosenFourriere then
        -- tente une actualisation si la liste est vide
        ESX.TriggerServerCallback('fourriere:getFourrieres', function(all)
            fourrieres = all or {}
            chosenFourriere = FindClosestFourriere()
            if not chosenFourriere then
                ESX.ShowNotification('Aucune fourrière à proximité')
                return
            end
            ImpoundVehicle(vehicle, chosenFourriere.id)
        end)
        return
    end
    ImpoundVehicle(vehicle, chosenFourriere.id)
end)

RegisterNetEvent('fourriere:deleteWorldVehicle')
AddEventHandler('fourriere:deleteWorldVehicle', function(plate)
    local vehicles = ESX.Game.GetVehicles()
    
    for _, vehicle in ipairs(vehicles) do
        local vehiclePlate = GetVehicleNumberPlateText(vehicle)
        
        if vehiclePlate ~= nil then
            vehiclePlate = string.gsub(vehiclePlate, "^%s*(.-)%s*$", "%1")
            local targetPlate = string.gsub(plate, "^%s*(.-)%s*$", "%1")
            
            if string.upper(vehiclePlate) == string.upper(targetPlate) then
                local occupied = false
                for i = -1, 6 do
                    if GetPedInVehicleSeat(vehicle, i) ~= 0 then
                        occupied = true
                        break
                    end
                end
                
                if not occupied then
                    NetworkRequestControlOfEntity(vehicle)
                    
                    local timeout = 0
                    while not NetworkHasControlOfEntity(vehicle) and timeout < 50 do
                        timeout = timeout + 1
                        Wait(100)
                        NetworkRequestControlOfEntity(vehicle)
                    end
                    
                    if NetworkHasControlOfEntity(vehicle) then
                        ESX.Game.DeleteVehicle(vehicle)
                    end
                end
            end
        end
    end
end)

function CreateFourrierePed(position, fourriereId)
    local model = GetHashKey(Config.Fourriere.Ped.Model)
    
    if not HasModelLoaded(model) then
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end
    end
    
    local ped = CreatePed(4, model, position.x, position.y, position.z - 1.0, Config.Fourriere.Ped.Heading, false, true)
    
    SetEntityAsMissionEntity(ped, true, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedCanBeTargetted(ped, false)
    SetPedCanRagdoll(ped, false)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    
    if Config.Fourriere.Ped.Animation and Config.Fourriere.Ped.Animation.Dict and Config.Fourriere.Ped.Animation.Name then
        RequestAnimDict(Config.Fourriere.Ped.Animation.Dict)
        while not HasAnimDictLoaded(Config.Fourriere.Ped.Animation.Dict) do
            Wait(10)
        end
        TaskPlayAnim(ped, Config.Fourriere.Ped.Animation.Dict, Config.Fourriere.Ped.Animation.Name, 8.0, -8.0, -1, Config.Fourriere.Ped.Animation.Flag or 1, 0, false, false, false)
    elseif Config.Fourriere.Ped.Scenario then
        TaskStartScenarioInPlace(ped, Config.Fourriere.Ped.Scenario, 0, true)
    end
    
    fourrieresPeds[fourriereId] = ped
    return ped
end

function CleanupFourrierePeds()
    for id, ped in pairs(fourrieresPeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
    fourrieresPeds = {}
end

-- Nettoie tous les blips de fourrière existants
function CleanupFourriereBlips()
    for id, blip in pairs(fourrieresBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    fourrieresBlips = {}
end

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        CleanupFourrierePeds()
        for id, blip in pairs(fourrieresBlips) do
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
        end
        fourrieresBlips = {}
    end
end)

function OpenImpoundMenu(fourriereData)
    if not fourriereData then return end
    
    ESX.TriggerServerCallback('fourriere:getImpoundedVehicles', function(impoundedVehicles)
        if Config.StyleMenu == 'menulib' then
            local impoundMenu = Menu.Create('Fourrière: ' .. fourriereData.name, 'IMPOUND')
            
            if impoundedVehicles and #impoundedVehicles > 0 then
                for _, vehicle in ipairs(impoundedVehicles) do
                    local vehicleName = ResolveVehicleName(vehicle)
                    
                    impoundMenu:Button(vehicleName, 'Plaque: ' .. vehicle.plate, {
                        rightlabel = ((vehicle.final_price or fourriereData.price) .. "$"),
                        disabled = false
                    }, function(_, _, Selected)
                        if Selected then
                            local priceLabel = tostring(vehicle.final_price or fourriereData.price) .. "$"
                            exports['fb_ui']:displayPrompt('Récupération', 'Payer ' .. priceLabel .. ' — choisissez votre moyen de paiement', false, {
                                {
                                    text = 'Payer en espèces',
                                    style = { color = 'green', active = true, icon = 'money' },
                                    cb = function()
                                        ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
                                            if success then
                                                ESX.ShowNotification('Véhicule récupéré')
                                                Menu.Close()
                                            else
                                                ESX.ShowNotification('Paiement refusé')
                                            end
                                        end, vehicle.id, fourriereData.id, fourriereData.spawn_point, 'cash')
                                    end
                                },
                                {
                                    text = 'Payer par carte bancaire',
                                    style = { color = 'blue', active = true, icon = 'credit_card' },
                                    cb = function()
                                        exports['fb_ui']:OpenKeypad(function(pin)
                                            if not pin or type(pin) ~= 'string' then return end
                                            ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
                                                if success then
                                                    ESX.ShowNotification('Véhicule récupéré')
                                                    Menu.Close()
                                                else
                                                    ESX.ShowNotification('Paiement refusé')
                                                end
                                            end, vehicle.id, fourriereData.id, fourriereData.spawn_point, 'bank', pin)
                                        end, 'Entrez le code de la carte')
                                    end
                                },
                                {
                                    text = 'Annuler',
                                    style = { color = 'red', active = true, icon = 'cancel' },
                                    cb = function() end
                                }
                            })
                        end
                    end)
                end
            else
                impoundMenu:Button('Aucun véhicule', 'Il n\'y a aucun véhicule dans cette fourrière', {
                    disabled = true
                }, function() end)
            end
            
            Menu.SwitchTo(impoundMenu)
        elseif Config.StyleMenu == 'rageui' then
            if not RMenuF.Impound then
                RMenuF.Impound = RageUI.CreateMenu('Fourrière: ' .. fourriereData.name, 'IMPOUND')
                RMenuF.Confirm = RageUI.CreateSubMenu(RMenuF.Impound, 'Confirmation', 'Récupérer ce véhicule?')
            end
            
            RageUI.Visible(RMenuF.Impound, true)
            
            Citizen.CreateThread(function()
                local hasVehicles = false
                
                while RageUI.Visible(RMenuF.Impound) do
                    Wait(0)
                    
                    RageUI.IsVisible(RMenuF.Impound, function()
                        if impoundedVehicles and #impoundedVehicles > 0 then
                            hasVehicles = true
                            for _, vehicle in ipairs(impoundedVehicles) do
                                local vehicleName = ResolveVehicleName(vehicle)
                                
                                RageUI.Button(vehicleName, 'Plaque: ' .. vehicle.plate, { RightLabel = ((vehicle.final_price or fourriereData.price) .. "$") }, true, {
                                    onSelected = function()
                                        local priceLabel = tostring(vehicle.final_price or fourriereData.price) .. "$"
                                        exports['fb_ui']:displayPrompt('Achat véhicule', 'Payer ' .. priceLabel .. ' — choisissez votre moyen de paiement', false, {
                                            {
                                                text = 'Payer en espèces',
                                                style = { color = 'green', active = true, icon = 'money' },
                                                cb = function()
                                                    ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
                                                        if success then
                                                            ESX.ShowNotification('Véhicule récupéré')
                                                            RageUI.CloseAll()
                                                        else
                                                            ESX.ShowNotification('Paiement refusé')
                                                        end
                                                    end, vehicle.id, fourriereData.id, fourriereData.spawn_point, 'cash')
                                                end
                                            },
                                            {
                                                text = 'Payer par carte bancaire',
                                                style = { color = 'blue', active = true, icon = 'credit_card' },
                                                cb = function()
                                                    exports['fb_ui']:OpenKeypad(function(pin)
                                                        if not pin or type(pin) ~= 'string' then return end
                                                        ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
                                                            if success then
                                                                ESX.ShowNotification('Véhicule récupéré')
                                                                RageUI.CloseAll()
                                                            else
                                                                ESX.ShowNotification('Paiement refusé')
                                                            end
                                                        end, vehicle.id, fourriereData.id, fourriereData.spawn_point, 'bank', pin)
                                                    end, 'Entrez le code de la carte')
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
                        else
                            RageUI.Button('Aucun véhicule', 'Il n\'y a aucun véhicule dans cette fourrière', {}, false, {
                                onSelected = function() end
                            })
                        end
                    end)
                    
                    RageUI.IsVisible(RMenuF.Confirm, function()
                        if selectedVehicle and selectedFourriere then
                            local priceLabel = tostring(selectedVehicle.final_price or selectedFourriere.price) .. "$"
                            RageUI.Button('Confirmer', 'Payer ' .. priceLabel .. " pour récupérer votre véhicule", { RightLabel = "→" }, true, {
                                onSelected = function()
                                    exports['fb_ui']:displayPrompt('Achat véhicule', 'Choisissez votre moyen de paiement', false, {
                                        {
                                            text = 'Payer en espèces',
                                            style = { color = 'green', active = true, icon = 'money' },
                                            cb = function()
                                                ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
                                                    if success then
                                                        ESX.ShowNotification('Véhicule récupéré')
                                                        RageUI.CloseAll()
                                                    else
                                                        ESX.ShowNotification('Paiement refusé')
                                                    end
                                                end, selectedVehicle.id, selectedFourriere.id, selectedFourriere.spawn_point, 'cash')
                                            end
                                        },
                                        {
                                            text = 'Payer par carte bancaire',
                                            style = { color = 'blue', active = true, icon = 'credit_card' },
                                            cb = function()
                                                exports['fb_ui']:OpenKeypad(function(pin)
                                                    if not pin or type(pin) ~= 'string' then return end
                                                    ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
                                                        if success then
                                                            ESX.ShowNotification('Véhicule récupéré')
                                                            RageUI.CloseAll()
                                                        else
                                                            ESX.ShowNotification('Paiement refusé')
                                                        end
                                                    end, selectedVehicle.id, selectedFourriere.id, selectedFourriere.spawn_point, 'bank', pin)
                                                end, 'Entrez le code de la carte')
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
                            
                            RageUI.Button('Annuler', 'Retour à la liste des véhicules', { RightLabel = "→" }, true, {
                                onSelected = function()
                                    RageUI.Visible(RMenuF.Impound, true)
                                end
                            })
                        end
                    end)
                end
            end)
        end
    end, fourriereData.id)
end

function OpenFourriere(fourriereData)
    if not fourriereData then return end
    
    if Config.StyleMenu == 'menulib' then
        local impoundMenu = Menu.Create('Fourrière: ' .. fourriereData.name, 'IMPOUND')
        
        ESX.TriggerServerCallback('fourriere:getImpoundedVehicles', function(impoundedVehicles)
            if impoundedVehicles and #impoundedVehicles > 0 then
                for _, vehicle in ipairs(impoundedVehicles) do
                    local vehicleName = ResolveVehicleName(vehicle)
                    
                    impoundMenu:Button(vehicleName, 'Plaque: ' .. vehicle.plate, {
                        rightlabel = ((vehicle.final_price or fourriereData.price) .. "$"),
                        disabled = false
                    }, function(_, _, Selected)
                        if Selected then
                            local confirmMenu = Menu.CreateSubmenu(impoundMenu, 'Confirmation', 'Récupérer ce véhicule?')
                            
                            local priceLabel = tostring(vehicle.final_price or fourriereData.price) .. "$"
                            confirmMenu:Button('Confirmer', 'Payer ' .. priceLabel .. " pour récupérer votre véhicule", {
                                rightlabel = "→",
                                disabled = false
                            }, function(_, _, Selected)
                                if Selected then
                                    ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
                                        if success then
                                            ESX.ShowNotification('Véhicule récupéré')
                                            Menu.Close()
                                        else
                                            ESX.ShowNotification('Paiement refusé')
                                        end
                                    end, vehicle.id, fourriereData.id, fourriereData.spawn_point)
                                end
                            end)
                            
                            confirmMenu:Button('Annuler', 'Retour à la liste des véhicules', {
                                rightlabel = "→",
                                disabled = false
                            }, function(_, _, Selected)
                                if Selected then
                                    Menu.SwitchTo(impoundMenu)
                                end
                            end)
                            
                            Menu.SwitchTo(confirmMenu)
                        end
                    end)
                end
            else
                impoundMenu:Button('Aucun véhicule', 'Il n\'y a aucun véhicule dans cette fourrière', {
                    disabled = true
                }, function() end)
            end
            
            Menu.SwitchTo(impoundMenu)
        end, fourriereData.id)
    elseif Config.StyleMenu == 'rageui' then
        OpenImpoundMenu(fourriereData)
    end
end

RegisterNetEvent('fb_garage:fourriere:pinbad')
AddEventHandler('fb_garage:fourriere:pinbad', function(remaining, payload)
    if remaining and remaining <= 0 then return end
    local vid = payload and payload.vehicleId
    local fid = payload and payload.fourriereId
    local sp = payload and payload.spawn_point
    exports['fb_ui']:OpenKeypad(function(pin)
        if not pin or type(pin) ~= 'string' then return end
        ESX.TriggerServerCallback('fourriere:payAndRetrieveVehicle', function(success)
            if success then
                ESX.ShowNotification('Véhicule récupéré')
                if Config.StyleMenu == 'rageui' then
                    RageUI.CloseAll()
                else
                    Menu.Close()
                end
            else
                ESX.ShowNotification('Paiement refusé')
            end
        end, vid, fid, sp, 'bank', pin)
    end, 'Entrez le code de la carte')
end)
