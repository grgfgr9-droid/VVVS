local ESX = exports["es_extended"]:getSharedObject()
local PlayerData = {}
local currentOutfitPreview = nil
local lastOutfitSaveTick = 0
local originalAppearance = nil

local isMenuOpen = false
local currentMarker = nil

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    CreateThread(function()
        Wait(500)
        local data = ESX.GetPlayerData()
        if data and data.job then
            PlayerData = data
        end
    end)
end)

function ApplyJobOutfit(outfitData)
    local playerPed = PlayerPedId()
    local playerSex = GetEntityModel(playerPed) == GetHashKey("mp_f_freemode_01") and "female" or "male"
    
    local outfit = outfitData[playerSex]
    if not outfit then
        ESX.ShowNotification("~r~Erreur: Tenue non disponible pour votre sexe")
        return
    end

    if outfit.components then
        for _, component in pairs(outfit.components) do
            SetPedComponentVariation(playerPed, component.component_id, component.drawable, component.texture, 0)
        end
    end

    if outfit.props then
        for _, prop in pairs(outfit.props) do
            if prop.drawable == -1 then
                ClearPedProp(playerPed, prop.prop_id)
            else
                SetPedPropIndex(playerPed, prop.prop_id, prop.drawable, prop.texture, true)
            end
        end
    end

    if not currentOutfitPreview and GetResourceState and GetResourceState('illenium-appearance') == 'started' then
        local ok, appearance = pcall(function()
            return exports['illenium-appearance']:getPedAppearance(playerPed)
        end)
        if ok and appearance then
            TriggerServerEvent('esx_multicharacter:SaveAppearance', appearance)
        end
    end
    ESX.ShowNotification("~g~Tenue équipée avec succès!")
end

function PreviewJobOutfit(outfitData)
    -- On ferme le menu "visuellement" car on passe en mode aperçu
    isMenuOpen = false 
    
    if currentOutfitPreview and originalAppearance and GetResourceState and GetResourceState('illenium-appearance') == 'started' then
        pcall(function()
            exports['illenium-appearance']:setPedAppearance(PlayerPedId(), originalAppearance)
        end)
    end
    originalAppearance = nil
    if GetResourceState and GetResourceState('illenium-appearance') == 'started' then
        local ok, appearance = pcall(function()
            return exports['illenium-appearance']:getPedAppearance(PlayerPedId())
        end)
        if ok and appearance then
            originalAppearance = appearance
        end
    end
    currentOutfitPreview = true
    ApplyJobOutfit(outfitData)
    ESX.ShowNotification("~y~Mode aperçu activé - Utilisez ESC pour annuler")
end

function CancelPreview()
    if currentOutfitPreview then
        if originalAppearance and GetResourceState and GetResourceState('illenium-appearance') == 'started' then
            pcall(function()
                exports['illenium-appearance']:setPedAppearance(PlayerPedId(), originalAppearance)
            end)
        end
        originalAppearance = nil
        currentOutfitPreview = nil
        isMenuOpen = false
        ESX.ShowNotification("~o~Aperçu annulé")
    end
end

function OpenJobOutfitMenu(jobName)
    print("DEBUG: OpenJobOutfitMenu called for " .. tostring(jobName))
    if isMenuOpen then 
        print("DEBUG: Menu is already open")
        return 
    end
    
    local jobConfig = ConfigTenue.JobOutfits[jobName]
    if not jobConfig then
        print("DEBUG: No config found for job " .. tostring(jobName))
        ESX.ShowNotification("~r~Aucune tenue disponible pour ce job")
        return
    end

    print("DEBUG: Opening menu via fb_ui export")
    isMenuOpen = true
    local outfitElements = {}
    
    for _, outfit in pairs(jobConfig.outfits) do
        table.insert(outfitElements, {
            label = outfit.label .. " - ",
            value = outfit.id,
            outfitData = outfit
        })
    end
    
    local status, err = pcall(function()
        exports['fb_ui']:displayPrompt(
            ConfigTenue.MenuSettings.title .. " - " .. jobConfig.label,
            "Sélectionnez une tenue :",
            false,
            CreateOutfitButtons(outfitElements)
        )
    end)

    if not status then
        print("ERROR: Failed to open menu with fb_ui: " .. tostring(err))
        isMenuOpen = false
        ESX.ShowNotification("~r~Erreur lors de l'ouverture du menu (voir console F8)")
    end
end

function CreateOutfitButtons(outfitElements)
    local buttons = {}
    
    for _, element in pairs(outfitElements) do
        table.insert(buttons, {
            text = element.label,
            style = { color = "blue", active = true, icon = "confirm" },
            cb = function()
                CreateThread(function()
                    Wait(0)
                    ShowOutfitActions(element.outfitData)
                end)
            end
        })
    end
    
    -- Bouton pour fermer
    table.insert(buttons, {
        text = "Fermer",
        style = { color = "red", active = true, icon = "cancel" },
        cb = function()
            isMenuOpen = false
            CancelPreview()
        end
    })
    
    return buttons
end

function ShowOutfitActions(outfitData)
    local price = ConfigTenue.MenuSettings.outfitPrice
    
    exports['fb_ui']:displayPrompt(
        'Tenue - ' .. outfitData.label,
        'Voulez-vous acheter cette tenue ? (' .. price .. '$)',
        false,
        {
            {
                text = "Acheter la tenue",
                style = { color = "green", active = true, icon = "confirm" },
                cb = function()
                    local money = exports.ox_inventory:Search('count', ConfigTenue.MenuSettings.currency)
                    if money >= price then
                        -- Sauvegarder l'apparence actuelle pour la restaurer après
                        local appearanceToRestore = nil
                        if GetResourceState and GetResourceState('illenium-appearance') == 'started' then
                             if currentOutfitPreview and originalAppearance then
                                 appearanceToRestore = originalAppearance
                             else
                                 pcall(function()
                                    appearanceToRestore = exports['illenium-appearance']:getPedAppearance(PlayerPedId())
                                 end)
                             end
                        end

                        -- Appliquer la tenue pour que ItemTenue puisse la capturer
                        ApplyJobOutfit(outfitData)
                        
                        -- Capturer l'apparence de la tenue pour la BDD
                        local purchasedOutfitAppearance = nil
                        if GetResourceState and GetResourceState('illenium-appearance') == 'started' then
                            pcall(function()
                                purchasedOutfitAppearance = exports['illenium-appearance']:getPedAppearance(PlayerPedId())
                            end)
                        end

                        -- Si ItemTenue est présent, capturer via Kazuya
                        if GetResourceState and GetResourceState('ItemTenue') == 'started' then
                            Wait(100)
                            TriggerEvent('Kazuya:client:BuyClothes')
                        end
                        
                        -- Restaurer l'apparence originale (ne pas porter la tenue achetée)
                        if appearanceToRestore and GetResourceState and GetResourceState('illenium-appearance') == 'started' then
                             pcall(function()
                                exports['illenium-appearance']:setPedAppearance(PlayerPedId(), appearanceToRestore)
                             end)
                        end
                        
                        SaveOutfitToDatabase(outfitData, purchasedOutfitAppearance)
                        currentOutfitPreview = nil
                        originalAppearance = nil
                        isMenuOpen = false
                    else
                        ESX.ShowNotification("~r~Vous n'avez pas les fonds ! ~w~(" .. price .. "$")
                    end
                end
            },
            {
                text = "Équiper directement",
                style = { color = "orange", active = true, icon = "confirm" },
                cb = function()
                    ApplyJobOutfit(outfitData)
                    currentOutfitPreview = nil
                    isMenuOpen = false
                end
            },
            {
                text = "Aperçu",
                style = { color = "blue", active = true, icon = "preview" },
                cb = function()
                    PreviewJobOutfit(outfitData)
                    ESX.ShowNotification("~y~Mode aperçu - Appuyez sur ESC pour annuler")
                end
            },
            {
                text = "Ne pas prendre",
                style = { color = "red", active = true, icon = "cancel" },
                cb = function()
                    ESX.ShowNotification("Sélection ~r~annulée ~w~!")
                    CancelPreview()
                    isMenuOpen = false
                end
            }
        }
    )
end

function SaveOutfitToDatabase(outfitData, preCalculatedAppearance)
    CreateThread(function()
        Wait(800)
        if (GetGameTimer() - lastOutfitSaveTick) <= 500 then return end
        lastOutfitSaveTick = GetGameTimer()

        local ped = PlayerPedId()
        local saved = false
        local markerIdForSave = (currentMarker and currentMarker.id) or 0

        if GetResourceState and GetResourceState('illenium-appearance') == 'started' then
            local appearance = preCalculatedAppearance
            if not appearance then
                local ok, app = pcall(function()
                    return exports['illenium-appearance']:getPedAppearance(ped)
                end)
                if ok then appearance = app end
            end

            if appearance then
                TriggerServerEvent('fb_f5menu:savePurchasedOutfit', markerIdForSave, outfitData.label, appearance, 'illenium', ConfigTenue.MenuSettings.outfitPrice)
                -- On ne sauvegarde pas le skin dans esx_multicharacter car on ne veut pas l'appliquer au joueur
                -- TriggerServerEvent('esx_multicharacter:SaveAppearance', appearance)
                saved = true
            end
        end

        if saved then
            ESX.ShowNotification('~g~Tenue enregistrée en base')
        else
            ESX.ShowNotification("~r~Échec de l'enregistrement de la tenue")
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if PlayerData.job and ConfigTenue and ConfigTenue.Interactions and ConfigTenue.Interactions.markers then
            local playerCoords = GetEntityCoords(PlayerPedId())
            local isNearMarker = false
            
            for _, markerData in pairs(ConfigTenue.Interactions.markers) do
                if markerData and markerData.job == PlayerData.job.name then
                    if not markerData.marker then
                        -- print("Warning: Marker data missing for " .. (markerData.id or "unknown"))
                    else
                        local pos = markerData.pos
                        if pos and pos.x and pos.y and pos.z then
                            local distance = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, pos.x, pos.y, pos.z)
                            local drawDistance = markerData.marker.drawDistance or 10.0
                        
                            if distance <= drawDistance then
                                isNearMarker = true
                                currentMarker = markerData
                        
                                DrawMarker(
                                    markerData.marker.type,
                                    pos.x, pos.y, pos.z,
                                    0.0, 0.0, 0.0,
                                    0.0, 0.0, 0.0,
                                    markerData.marker.scale.x, markerData.marker.scale.y, markerData.marker.scale.z,
                                    markerData.marker.color.r, markerData.marker.color.g, markerData.marker.color.b, markerData.marker.color.a,
                                    markerData.marker.bobUpDown,
                                    markerData.marker.faceCamera,
                                    2,
                                    markerData.marker.rotate,
                                    nil, nil, false
                                )
                        
                                if distance <= 2.0 then
                                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le vestiaire")
                                    if IsControlJustReleased(0, 51) or IsControlJustReleased(0, 38) then
                                        print("DEBUG: Interaction key pressed near marker")
                                        OpenJobOutfitMenu(PlayerData.job.name)
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if not isNearMarker then
                currentMarker = nil
                if isMenuOpen and not currentOutfitPreview then
                    isMenuOpen = false
                    print("DEBUG: Reset isMenuOpen because player moved away")
                end
            end
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if IsControlJustReleased(0, 322) then -- ESC
            if currentOutfitPreview then
                CancelPreview()
            elseif isMenuOpen then
                -- Sécurité : si le menu est considéré comme ouvert mais qu'on appuie sur ESC
                isMenuOpen = false
            end
        end
    end
end)

exports('applyJobOutfit', function(jobName, outfitId)
    local jobConfig = ConfigTenue.JobOutfits[jobName]
    if not jobConfig then return end
    
    for _, outfit in pairs(jobConfig.outfits) do
        if outfit.id == outfitId then
            ApplyJobOutfit(outfit)
            return true
        end
    end
    
    return false
end)

RegisterNetEvent('ItemTenue:client:ApplyJobOutfit')
AddEventHandler('ItemTenue:client:ApplyJobOutfit', function(jobName, outfitId)
    exports[GetCurrentResourceName()]:applyJobOutfit(jobName, outfitId)
end)

RegisterNetEvent('ItemTenue:client:UseJobOutfitItem')
AddEventHandler('ItemTenue:client:UseJobOutfitItem', function(outfitData)
    CancelPreview()
    local resolved = nil
    local jobName = outfitData and outfitData.job
    local oid = outfitData and (outfitData.outfitId or outfitData.id)
    local label = outfitData and outfitData.label

    if jobName and oid and ConfigTenue.JobOutfits[jobName] then
        for _, o in pairs(ConfigTenue.JobOutfits[jobName].outfits) do
            if o.id == oid then resolved = o break end
        end
    end
    if not resolved and jobName and label and ConfigTenue.JobOutfits[jobName] then
        for _, o in pairs(ConfigTenue.JobOutfits[jobName].outfits) do
            if o.label == label then resolved = o break end
        end
    end
    if not resolved and (outfitData and (outfitData.male or outfitData.female)) then
        resolved = outfitData
    end

    if not resolved then
        ESX.ShowNotification("~r~Tenue introuvable dans la configuration")
        return
    end

    ApplyJobOutfit(resolved)
end)
