    ESX = exports[Config.Framework]:getSharedObject()

    local PlayerData = {}
    local tattooShops = Config.Shops
    local currentSkin = { tattoos = {} }
    local selectedTattoos = {}
    local appliedTattoos = {}
    local currentTattoos = {}
    local isTattooMenuOpen = false
    local originalClothes = {}
    local cameraActive = false
    local cameraId = nil
    local scaleform = nil
    local targetPlayerId = nil

    function GetCurrentTargetPed()
        if targetPlayerId then
            local targetPlayer = GetPlayerFromServerId(targetPlayerId)
            if targetPlayer ~= -1 then
                return GetPlayerPed(targetPlayer)
            end
        end
        return PlayerPedId()
    end

    function LoadPlayerTattoos()
        ESX.TriggerServerCallback('xl_tattoo:getPlayerTattoos', function(tattoos)
            if tattoos then
                currentTattoos = tattoos
                selectedTattoos = {}

                local playerPed = PlayerPedId()
                ClearPedDecorations(playerPed)
                
                for _, tattoo in ipairs(tattoos) do
                    local collectionHash = GetHashKey(tattoo.collection)
                    local overlayHash = GetHashKey(tattoo.overlay)
                    AddPedDecorationFromHashes(playerPed, collectionHash, overlayHash)
                end
            else
                currentTattoos = {}
                selectedTattoos = {}
            end
        end)
    end

    Citizen.CreateThread(function()
        local dlcs = {
            "mpbeach_overlays",
            "multiplayer_overlays",
            "mpbiker_overlays",
            "mpbusiness_overlays",
            "mpchristmas2_overlays",
            "mpgunrunning_overlays",
            "mpheist3_overlays",
            "mpheist4_overlays",
            "mphipster_overlays",
            "mpimportexport_overlays",
            "mpsmuggler_overlays",
            "mpstunt_overlays",
            "mpvinewood_overlays",
            "mplowrider_overlays",
            "mplowrider2_overlays",
            "mplowrider3_overlays",
            "mpluxe_overlays",
            "mpluxe2_overlays",
            "mpairraces_overlays",
            "mpapartment_overlays",
            "mpxmas_604490_overlays",
            "mptuner_overlays",
            "mpsecurity_overlays",
            "mpsum2_overlays",
            "mpbattle_overlays",
            "mpchristmas2019_overlays",
            "mpvalentines_overlays",
            "mp2020_overlays",
            "mp2021_overlays",
            "mp2022_overlays",
            "mp2023_overlays"
        }

        LoadPlayerTattoos()
    end)

    AddEventHandler('playerSpawned', function()
        Citizen.Wait(2000)
        LoadPlayerTattoos()
    end)

    local isAdmin = false

    RegisterNetEvent('esx:playerLoaded')
    AddEventHandler('esx:playerLoaded', function(xPlayer)
        PlayerData = xPlayer
        ESX.TriggerServerCallback('xl_tattoo:isAdmin', function(result)
            isAdmin = result
        end)
        Citizen.Wait(2000) 
        LoadPlayerTattoos()
    end)

    RegisterNetEvent('esx:setJob')
    AddEventHandler('esx:setJob', function(job)
        PlayerData.job = job
    end)

    RegisterNetEvent('esx:onPlayerDeath')
    AddEventHandler('esx:onPlayerDeath', function()
    end)

    RegisterNetEvent('esx:onPlayerSpawn')
    AddEventHandler('esx:onPlayerSpawn', function()
        Citizen.Wait(1000) 
        LoadPlayerTattoos()
    end)

    RegisterNetEvent('xl_tattoo:receiveTattoos')
    AddEventHandler('xl_tattoo:receiveTattoos', function(tattoos)
        if tattoos then
            currentTattoos = tattoos
            selectedTattoos = {}

            local playerPed = PlayerPedId()
            ClearPedDecorations(playerPed)
            
            for _, tattoo in ipairs(tattoos) do
                local collectionHash = GetHashKey(tattoo.collection)
                local overlayHash = GetHashKey(tattoo.overlay)
                AddPedDecorationFromHashes(playerPed, collectionHash, overlayHash)
            end
        else
            currentTattoos = {}
            selectedTattoos = {}
        end
    end)

    RegisterNetEvent('xl_tattoo:forceReloadTattoos')
    AddEventHandler('xl_tattoo:forceReloadTattoos', function(tattoos)
        if tattoos then
            currentTattoos = tattoos
            selectedTattoos = {}

            local playerPed = PlayerPedId()
            ClearPedDecorations(playerPed)
            
            for _, tattoo in ipairs(tattoos) do
                local collectionHash = GetHashKey(tattoo.collection)
                local overlayHash = GetHashKey(tattoo.overlay)
                AddPedDecorationFromHashes(playerPed, collectionHash, overlayHash)
            end
        else
            currentTattoos = {}
            selectedTattoos = {}
        end
    end)

    local savedClothes = nil
    function SavePlayerClothes()
        local ped = GetCurrentTargetPed()
        savedClothes = {}
        for i,slot in ipairs({3,4,6,8,11}) do
            savedClothes[slot] = {
                drawable = GetPedDrawableVariation(ped, slot),
                texture = GetPedTextureVariation(ped, slot)
            }
        end
    end
    function RestorePlayerClothes()
        if not savedClothes then return end
        local ped = GetCurrentTargetPed()
        for slot, data in pairs(savedClothes) do
            SetPedComponentVariation(ped, slot, data.drawable, data.texture, 0)
        end
    end
    function SetPlayerUndressed()
        local ped = GetCurrentTargetPed()
        SetPedComponentVariation(ped, 3, 15, 0, 0)
        SetPedComponentVariation(ped, 4, 21, 0, 0)
        SetPedComponentVariation(ped, 6, 34, 0, 0)
        SetPedComponentVariation(ped, 8, 15, 0, 0)
        SetPedComponentVariation(ped, 11, 15, 0, 0)
    end

    local tattooCam = nil
    local camZoom = 1.0
    local camFov = 30.0
    local camRotation = 0.0
    local baseZoom = 1.0
    local camOffsets = {
        ZONE_HEAD = {x = 0.0, y = 0.3, z = 0.7},
        ZONE_TORSO = {x = 0.0, y = 0.6, z = 0.5},
        ZONE_RIGHT_ARM = {x = 0.4, y = 0.4, z = 0.0},
        ZONE_LEFT_ARM = {x = -0.4, y = 0.4, z = 0.0},
        ZONE_RIGHT_LEG = {x = 0.2, y = 0.5, z = 0.0},
        ZONE_LEFT_LEG = {x = -0.2, y = 0.5, z = 0.0},
    }
    local currentZone = "ZONE_TORSO"

    function CreateTattooCamera()
        if tattooCam then DestroyTattooCamera() end
        local ped = GetCurrentTargetPed()
        tattooCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        SetCamFov(tattooCam, camFov)
        
        local coords = GetEntityCoords(ped)
        local heading = GetEntityHeading(ped)
        
        local distance = 3.0
        local height = 0.8
        
        local camX = coords.x + (0.0 * math.cos(math.rad(heading)) - distance * math.sin(math.rad(heading)))
        local camY = coords.y + (0.0 * math.sin(math.rad(heading)) + distance * math.cos(math.rad(heading)))
        local camZ = coords.z + height
        
        SetCamCoord(tattooCam, camX, camY, camZ)
        PointCamAtEntity(tattooCam, ped, 0.0, 0.0, 0.0, true)
        
        SetCamActive(tattooCam, true)
        RenderScriptCams(true, false, 0, true, true)
        camZoom = 1.0
        currentZone = "ZONE_TORSO"
    end

    function DestroyTattooCamera()
        if tattooCam then
            RenderScriptCams(false, false, 0, true, true)
            DestroyCam(tattooCam, false)
            tattooCam = nil
        end
    end

    function SetTattooCameraToZone(zone)
        if not tattooCam then return end
        local ped = GetCurrentTargetPed()
        local coords = GetEntityCoords(ped)
        local heading = GetEntityHeading(ped)
        local rotatedHeading = heading + camRotation

        if zone == "FULL_BODY" then
            SetCamFov(tattooCam, 30.0)
            local distance = 3.0 * camZoom
            local height = 0.8
            local camX = coords.x + (-distance * math.sin(math.rad(rotatedHeading)))
            local camY = coords.y + (distance * math.cos(math.rad(rotatedHeading)))
            local camZ = coords.z + height
            SetCamCoord(tattooCam, camX, camY, camZ)
            PointCamAtEntity(tattooCam, ped, 0.0, 0.0, 0.0, true)
            currentZone = "FULL_BODY"
        else
            SetCamFov(tattooCam, 90.0)
            local offset = camOffsets[zone] or camOffsets["ZONE_TORSO"]
            currentZone = zone
            local zoomedOffset = {
                x = offset.x,
                y = offset.y * camZoom,
                z = offset.z
            }
            local camX = coords.x + (zoomedOffset.x * math.cos(math.rad(rotatedHeading)) - zoomedOffset.y * math.sin(math.rad(rotatedHeading)))
            local camY = coords.y + (zoomedOffset.x * math.sin(math.rad(rotatedHeading)) + zoomedOffset.y * math.cos(math.rad(rotatedHeading)))
            local camZ = coords.z + zoomedOffset.z
            SetCamCoord(tattooCam, camX, camY, camZ)
            if zone == "ZONE_HEAD" then
                PointCamAtEntity(tattooCam, ped, 0.0, 0.0, 0.6, true)
            elseif zone == "ZONE_TORSO" then
                PointCamAtEntity(tattooCam, ped, 0.0, 0.0, 0.0, true)
            elseif zone == "ZONE_RIGHT_ARM" then
                PointCamAtEntity(tattooCam, ped, 0.3, 0.0, 0.0, true)
            elseif zone == "ZONE_LEFT_ARM" then
                PointCamAtEntity(tattooCam, ped, -0.3, 0.0, 0.0, true)
            elseif zone == "ZONE_RIGHT_LEG" then
                PointCamAtEntity(tattooCam, ped, 0.2, 0.0, -0.5, true)
            elseif zone == "ZONE_LEFT_LEG" then
                PointCamAtEntity(tattooCam, ped, -0.2, 0.0, -0.5, true)
            else
                PointCamAtEntity(tattooCam, ped, 0.0, 0.0, 0.0, true)
            end
        end
    end

    function ZoomCamera(direction)
        if not tattooCam then return end
        
        local zoomSpeed = 0.1
        if direction > 0 then
            camZoom = math.max(0.5, camZoom - zoomSpeed)
        else
            camZoom = math.min(2.0, camZoom + zoomSpeed)
        end
        
        SetTattooCameraToZone(currentZone)
    end

    function SetTattooCameraZoom(zoom)
        camZoom = zoom
        SetTattooCameraToZone(currentZone)
    end

    function RotateCamera(direction)
        if not tattooCam then return end
        
        local rotationSpeed = 2.0
        if direction > 0 then
            camRotation = camRotation + rotationSpeed
        else
            camRotation = camRotation - rotationSpeed
        end
        
        SetTattooCameraToZone(currentZone)
    end

    RegisterNUICallback('focusZone', function(data, cb)
        isZoneSelected = true
        SetTattooCameraToZone(data.zone or "ZONE_TORSO")
        cb('ok')
    end)

    RegisterNUICallback('resetCamera', function(data, cb)
        isZoneSelected = false
        SetTattooCameraToZone("FULL_BODY")
        cb('ok')
    end)

    RegisterNUICallback('selectTattoo', function(data, cb)
        local tattooData = data.tattooData
        local isSelected = data.isSelected
        
        ApplyTattoo(tattooData, isSelected)
        
        cb('ok')
    end)

    function SaveAppliedTattoos()
        appliedTattoos = {}
        ESX.TriggerServerCallback('xl_tattoo:getPlayerTattoos', function(playerTattoos)
            appliedTattoos = playerTattoos or {}
        end)
    end

    function RestoreAppliedTattoos()
        local playerPed = GetCurrentTargetPed()
        ClearPedDecorations(playerPed)
        selectedTattoos = {}

        if not appliedTattoos or #appliedTattoos == 0 then
            ESX.TriggerServerCallback('xl_tattoo:getPlayerTattoos', function(playerTattoos)
                if playerTattoos then
                    for _, tattoo in ipairs(playerTattoos) do
                        AddPedDecorationFromHashes(playerPed, GetHashKey(tattoo.collection), GetHashKey(tattoo.overlay))
                    end
                end
            end, targetPlayerId)
        else
            for _, tattoo in ipairs(appliedTattoos) do
                AddPedDecorationFromHashes(playerPed, GetHashKey(tattoo.collection), GetHashKey(tattoo.overlay))
            end
        end
        currentTattoos = appliedTattoos or {}
    end

    function OpenPaymentPrompt()
        local newTattoos = GetNewTattoosOnly()
        
        if #newTattoos > 0 then
            local totalPrice = 0
            for _, tattoo in ipairs(newTattoos) do
                totalPrice = totalPrice + (tattoo.price or 500)
            end
            
            if exports[Config.Resource] and exports[Config.Resource].displayPrompt then
                CloseTattooMenu()
                Wait(100)
                local success = pcall(function()
                    exports[Config.Resource]:displayPrompt('Paiement Tatouages', 'Confirmer l\'achat de ' .. #newTattoos .. 'tatouage(s) pour ' .. totalPrice .. ' $ ?', false, {
                        {
                            text = "Confirmer",
                            style = { color = "green", active = true, icon = "money" },
                            cb = function()
                                TriggerServerEvent('xl_tattoo:requestPayment', newTattoos, targetPlayerId)
                            end
                        },
                        {
                            text = "Annuler",
                            style = { color = "red", active = true, icon = "cancel" },
                            cb = function()
                                RestoreAppliedTattoos()
                            end
                        }
                    })
                end)
                if not success then
                    RestoreAppliedTattoos()
                    CloseTattooMenu()
                end
            else
                TriggerServerEvent('xl_tattoo:requestPayment', newTattoos, targetPlayerId)
            end
        else
            ESX.ShowNotification('~r~Aucun tatouage sélectionné')
            CloseTattooMenu()
        end
    end

    Citizen.CreateThread(function()
        while true do
            Wait(0)
            if isTattooMenuOpen then
                if IsControlJustPressed(0, 322) then
                    OpenPaymentPrompt()
                    Wait(500)
                end
            end
        end
    end)

    RegisterNUICallback('selectTattoo', function(data, cb)
        local tattooData = data.tattooData
        local isSelected = data.isSelected
        
        ApplyTattoo(tattooData, isSelected)
        
        cb('ok')
    end)

    RegisterNUICallback('cancelTattoos', function(data, cb)
        RestoreAppliedTattoos()
        CloseTattooMenu()
        cb('ok')
    end)

    RegisterNUICallback('confirmTattoos', function(data, cb)
        local newTattoos = GetNewTattoosOnly()
        
        if #newTattoos > 0 then
            local totalPrice = 0
            for _, tattoo in ipairs(newTattoos) do
                totalPrice = totalPrice + (tattoo.price or 500)
            end
            
            if exports[Config.Resource] and exports[Config.Resource].displayPrompt then
                CloseTattooMenu()
                Wait(100)
                local success = pcall(function()
                    exports[Config.Resource]:displayPrompt('Paiement Tatouages', 'Confirmer l\'achat de ' .. #newTattoos .. ' tatouage(s) pour ' .. totalPrice .. ' $ ?', false, {
                        {
                            text = "Confirmer",
                            style = { color = "green", active = true, icon = "money" },
                            cb = function()
                                TriggerServerEvent('xl_tattoo:requestPayment', newTattoos, targetPlayerId)
                            end
                        },
                        {
                            text = "Annuler",
                            style = { color = "red", active = true, icon = "cancel" },
                            cb = function()
                                RestoreAppliedTattoos()
                            end
                        }
                    })
                end)
                if not success then
                    RestoreAppliedTattoos()
                    CloseTattooMenu()
                end
            else
                TriggerServerEvent('xl_tattoo:requestPayment', newTattoos, targetPlayerId)
            end
        else
            ESX.ShowNotification('~r~Aucun tatouage sélectionné')
            CloseTattooMenu()
        end
        cb('ok')
    end)

    RegisterNUICallback('getTattoosForZone', function(data, cb)
        cb('ok')
    end)



    RegisterNUICallback('updateTattoos', function(data, cb)
        local tattooData = data.tattooData
        
        if not tattooData then
            cb('error')
            return
        end
        
        if not tattooData.collection or not tattooData.overlay then
            cb('error')
            return
        end
        
        if tattooData.add then
            local alreadySelected = false
            for _, tattoo in ipairs(selectedTattoos) do
                if tattoo.collection == tattooData.collection and tattoo.overlay == tattooData.overlay then
                    alreadySelected = true
                    break
                end
            end
            
            if not alreadySelected then
                TriggerServerEvent('xl_tattoo:addTattoo', tattooData)
            end
        elseif tattooData.remove then
            TriggerServerEvent('xl_tattoo:removeTattoo', tattooData)
        end
        
        cb('ok')
    end)

    RegisterNetEvent('xl_tattoo:updateTattooCount')
    AddEventHandler('xl_tattoo:updateTattooCount', function(currentTattoos)
        SendNUIMessage({
            type = 'updateTattooCount',
            currentTattoos = currentTattoos
        })
    end)

    RegisterNetEvent('xl_tattoo:applyTattoos')
    AddEventHandler('xl_tattoo:applyTattoos', function(tattoos)
        local playerPed = PlayerPedId()

        for _, tattoo in ipairs(tattoos) do
            local collectionHash = GetHashKey(tattoo.collection)
            local overlayHash = GetHashKey(tattoo.overlay)
            AddPedDecorationFromHashes(playerPed, collectionHash, overlayHash)
        end

        for _, tattoo in ipairs(tattoos) do
            table.insert(currentTattoos, tattoo)
        end
        
        ESX.ShowNotification('Tatouages appliqués avec succès!')
    end)

    RegisterNetEvent('xl_tattoo:paymentSuccess')
    AddEventHandler('xl_tattoo:paymentSuccess', function()
        ESX.ShowNotification('Paiement effectué avec succès!')
        CloseTattooMenu()
    end)

    RegisterNetEvent('xl_tattoo:paymentFailed')
    AddEventHandler('xl_tattoo:paymentFailed', function(reason)
        if reason == 'Fonds insuffisants' then
            ESX.ShowNotification('~r~Vous n\'avez pas assez d\'argent pour acheter ces tatouages!')
        else
            ESX.ShowNotification('Paiement échoué: ' .. reason)
        end
        RestoreAppliedTattoos()
        CloseTattooMenu()
    end)

    RegisterNetEvent('xl_tattoo:restoreTattoos')
    AddEventHandler('xl_tattoo:restoreTattoos', function()
        RestoreAppliedTattoos()
        ESX.ShowNotification('~r~Vous n\'avez pas assez d\'argent!')
    end)

    RegisterNetEvent('xl_tattoo:paymentCancelled')
    AddEventHandler('xl_tattoo:paymentCancelled', function()
        ESX.ShowNotification('Paiement annulé')
        RestoreAppliedTattoos()
        CloseTattooMenu()
    end)

    function GetTattoosForZone(zoneName, isFemale)
        local tattoos = {}
        local gender = isFemale and "F" or "M"
        return tattoos
    end

    function GetAvailableZones()
        local zones = {
            "ZONE_HEAD",
            "ZONE_TORSO", 
            "ZONE_RIGHT_ARM",
            "ZONE_LEFT_ARM",
            "ZONE_RIGHT_LEG",
            "ZONE_LEFT_LEG"
        }
        return zones
    end

    function ApplyTattoo(tattooData, isSelected)
        if not tattooData or not tattooData.collection or not tattooData.overlay then
            return
        end

        local isForTarget = targetPlayerId ~= nil and targetPlayerId ~= GetPlayerServerId(PlayerId())
        local collectionHash = GetHashKey(tattooData.collection)
        local overlayHash = GetHashKey(tattooData.overlay)

        if isSelected then
            local alreadySelected = false
            for _, tattoo in ipairs(selectedTattoos) do
                if tattoo.collection == tattooData.collection and tattoo.overlay == tattooData.overlay then
                    alreadySelected = true
                    break
                end
            end
            if not alreadySelected then
                table.insert(selectedTattoos, {
                    collection = tattooData.collection,
                    overlay = tattooData.overlay,
                    zone = tattooData.zone,
                    price = tattooData.price or Config.DefaultTattooPrice
                })
            end
        else
            for i, tattoo in ipairs(selectedTattoos) do
                if tattoo.collection == tattooData.collection and tattoo.overlay == tattooData.overlay then
                    table.remove(selectedTattoos, i)
                    break
                end
            end
        end

        local newTattoos = GetNewTattoosOnly()

        if isForTarget then
            TriggerServerEvent('xl_tattoo:previewTattoos', targetPlayerId, newTattoos)
        else
            local playerPed = PlayerPedId()
            ClearPedDecorations(playerPed)
            for _, tattoo in ipairs(currentTattoos or {}) do
                AddPedDecorationFromHashes(playerPed, GetHashKey(tattoo.collection), GetHashKey(tattoo.overlay))
            end
            for _, tattoo in ipairs(newTattoos) do
                AddPedDecorationFromHashes(playerPed, GetHashKey(tattoo.collection), GetHashKey(tattoo.overlay))
            end
        end

        SendNUIMessage({
            type = 'updateTattooCount',
            currentTattoos = selectedTattoos,
            newTattoosCount = #newTattoos
        })
    end

    RegisterNetEvent('xl_tattoo:previewTattoos')
    AddEventHandler('xl_tattoo:previewTattoos', function(newTattoos)
        local playerPed = PlayerPedId()
        ClearPedDecorations(playerPed)

        for _, tattoo in ipairs(currentTattoos or {}) do
            AddPedDecorationFromHashes(playerPed, GetHashKey(tattoo.collection), GetHashKey(tattoo.overlay))
        end

        for _, tattoo in ipairs(newTattoos or {}) do
            AddPedDecorationFromHashes(playerPed, GetHashKey(tattoo.collection), GetHashKey(tattoo.overlay))
        end
    end)

    local builder_status = false
    local menu_builder = RageUI.CreateMenu("Tattoo Builder", "Gestion des shops")
    local submenu_add = RageUI.CreateSubMenu(menu_builder, "Ajouter", "Ajouter un shop ici")
    local submenu_edit = RageUI.CreateSubMenu(menu_builder, "Modifier", "Modifier ce shop")

    local tattoo_job_menu = RageUI.CreateMenu("Tatoueur", "Actions")
    local tattoo_job_menu_open = false

    menu_builder.Closed = function()
        builder_status = false
        RageUI.Visible(submenu_add, false)
        RageUI.Visible(submenu_edit, false)
    end

    local shops = {}

    local builder = {
        x = nil,
        y = nil,
        z = nil,
        marker_type = 23,
        marker_color_r = 255,
        marker_color_g = 255,
        marker_color_b = 255,
        blip_name = "Salon de Tatouage",
        blip_color = 1,
        blip_scale = 0.8
    }

    local selectedShop = nil

    function OpenTattooBuilder()
        ESX.TriggerServerCallback('xl_tattoo:canUseBuilder', function(canUse)
            if not canUse then
                ESX.ShowNotification('~r~Vous n\'avez pas les permissions')
                return
            end

            if builder_status then
                builder_status = false
                RageUI.Visible(menu_builder, false)
                RageUI.Visible(submenu_add, false)
                RageUI.Visible(submenu_edit, false)
                return
            else
                builder_status = true
                RageUI.Visible(submenu_add, false)
                RageUI.Visible(submenu_edit, false)
                RageUI.Visible(menu_builder, true)
                TriggerServerEvent('xl_tattoo:getShops')
                CreateThread(function()
                    while builder_status do
                        Wait(1)
                        RageUI.IsVisible(menu_builder, function()
                            RageUI.Line()
                            RageUI.Button("Créer un Tattoo", nil, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local pos = GetEntityCoords(PlayerPedId())
                                    builder.x = pos.x
                                    builder.y = pos.y
                                    builder.z = pos.z
                                    ESX.ShowNotification('Position : ' .. math.floor(pos.x) .. ', ' .. math.floor(pos.y) .. ', ' .. math.floor(pos.z))
                                end
                            }, submenu_add)
                            RageUI.Line()
                            for i, shop in ipairs(shops) do
                                RageUI.Button("#"..shop.id.." - "..(shop.blip_name or "Tattoo Shop"), "~b~Blip: ~s~"..(shop.blip_name or "Tattoo Shop").." | ~b~Couleur: ~s~"..(shop.blip_color or 1), {RightLabel = "Supprimer"}, true, {
                                    onSelected = function()
                                        selectedShop = shop
                                    end
                                }, submenu_edit)
                            end
                        end)
                        RageUI.IsVisible(submenu_add, function()
                            RageUI.Line()
                            RageUI.Button("Position actuelle", "X: " .. math.floor(builder.x or 0) .. " | Y: " .. math.floor(builder.y or 0) .. " | Z: " .. math.floor(builder.z or 0), {}, false, {})
                            RageUI.Separator("Configuration Marker")
                            RageUI.Button("Type Marker", "Type: " .. builder.marker_type, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Type de marker (1-43):", tostring(builder.marker_type), 2)
                                    if input and tonumber(input) then
                                        builder.marker_type = tonumber(input)
                                        ESX.ShowNotification('Type marker : ' .. builder.marker_type)
                                    end
                                end
                            })
                            RageUI.Button("Couleur Marker R", "Rouge: " .. builder.marker_color_r, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Couleur Rouge (0-255):", tostring(builder.marker_color_r), 3)
                                    if input and tonumber(input) then
                                        builder.marker_color_r = tonumber(input)
                                        ESX.ShowNotification('Couleur R : ' .. builder.marker_color_r)
                                    end
                                end
                            })
                            RageUI.Button("Couleur Marker G", "Vert: " .. builder.marker_color_g, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Couleur Vert (0-255):", tostring(builder.marker_color_g), 3)
                                    if input and tonumber(input) then
                                        builder.marker_color_g = tonumber(input)
                                        ESX.ShowNotification('Couleur G : ' .. builder.marker_color_g)
                                    end
                                end
                            })
                            RageUI.Button("Couleur Marker B", "Bleu: " .. builder.marker_color_b, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Couleur Bleu (0-255):", tostring(builder.marker_color_b), 3)
                                    if input and tonumber(input) then
                                        builder.marker_color_b = tonumber(input)
                                        ESX.ShowNotification('Couleur B : ' .. builder.marker_color_b)
                                    end
                                end
                            })
                            RageUI.Separator("Configuration Blip")
                            RageUI.Button("Nom du Blip", "Nom: " .. builder.blip_name, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Nom du blip:", builder.blip_name, 50)
                                    if input and input ~= "" then
                                        builder.blip_name = input
                                        ESX.ShowNotification('Nom blip : ' .. builder.blip_name)
                                    end
                                end
                            })
                            RageUI.Button("Couleur Blip", "Couleur: " .. builder.blip_color, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Couleur blip (0-85):", tostring(builder.blip_color), 2)
                                    if input and tonumber(input) then
                                        builder.blip_color = tonumber(input)
                                        ESX.ShowNotification('Couleur blip : ' .. builder.blip_color)
                                    end
                                end
                            })
                            RageUI.Button("Échelle Blip", "Échelle: " .. builder.blip_scale, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Échelle blip (0.1-2.0):", tostring(builder.blip_scale), 4)
                                    if input and tonumber(input) then
                                        builder.blip_scale = tonumber(input)
                                        ESX.ShowNotification('Échelle blip : ' .. builder.blip_scale)
                                    end
                                end
                            })
                            RageUI.Separator("Actions")
                            RageUI.Button("Créer le shop", "Utilise les paramètres personnalisés", {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    if builder.x and builder.y and builder.z then
                                        TriggerServerEvent('xl_tattoo:addShop', {
                                            x = builder.x, 
                                            y = builder.y, 
                                            z = builder.z,
                                            marker_type = builder.marker_type,
                                            marker_color_r = builder.marker_color_r,
                                            marker_color_g = builder.marker_color_g,
                                            marker_color_b = builder.marker_color_b,
                                            blip_name = builder.blip_name,
                                            blip_color = builder.blip_color,
                                            blip_scale = builder.blip_scale
                                        })
                                        ESX.ShowNotification('Nouveau Tattoo créer')
                                        builder_status = false
                                        RageUI.Visible(menu_builder, false)
                                    else
                                        ESX.ShowNotification('~r~Position non définie !')
                                    end
                                end
                            })
                        end)
                        RageUI.IsVisible(submenu_edit, function()
                            RageUI.Separator("Actions")
                            RageUI.Button("~g~Se téléporter", "Se téléporter à la position", {}, true, {
                                onSelected = function()
                                    if selectedShop then
                                        SetEntityCoords(PlayerPedId(), selectedShop.x, selectedShop.y, selectedShop.z)
                                    end
                                end
                            })
                            RageUI.Button("~r~Supprimer", "ID: " .. (selectedShop and selectedShop.id or "N/A"), {}, true, {
                                onSelected = function()
                                    if selectedShop then
                                        TriggerServerEvent('xl_tattoo:removeShop', selectedShop.id)
                                        ESX.ShowNotification('Tattoo supprimé')
                                        RageUI.GoBack()
                                    end
                                end
                            })
                        end)
                    end
                end)
            end
        end)
    end

    RegisterCommand(Config.Commandbuild, function()
        OpenTattooBuilder()
    end)

    function OpenTattooJobMenu()
        if tattoo_job_menu_open then
            tattoo_job_menu_open = false
            RageUI.Visible(tattoo_job_menu, false)
            return
        end
        tattoo_job_menu_open = true
        RageUI.Visible(tattoo_job_menu, true)
        CreateThread(function()
            while tattoo_job_menu_open do
                Wait(1)
                RageUI.IsVisible(tattoo_job_menu, function()
                    RageUI.Line()
                    RageUI.Button("Tatouer le joueur le plus proche", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer ~= -1 and closestDistance < 3.0 then
                                OpenTattooMenu(GetPlayerServerId(closestPlayer))
                                RageUI.CloseAll()
                            else
                                ESX.ShowNotification("Aucun joueur à proximité")
                            end
                        end
                    })
                    RageUI.Button("Se tatouer soi-même", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            OpenTattooMenu()
                            RageUI.CloseAll()
                        end
                    })
                end)
            end
        end)
    end
    RegisterNetEvent('fb_tattoo:openMenu')
    AddEventHandler('fb_tattoo:openMenu', function()
        OpenTattooJobMenu()
    end)

    RegisterNetEvent('xl_tattoo:receiveShops')
    AddEventHandler('xl_tattoo:receiveShops', function(data)
        shops = data or {}
        CreateTattooShopBlips()
    end)

    CreateThread(function()
        while true do
            Wait(0)
            for _, shop in ipairs(shops) do

                local marker_r = shop.marker_color_r or 255
                local marker_g = shop.marker_color_g or 255
                local marker_b = shop.marker_color_b or 255
                DrawMarker(shop.marker_type or 23, shop.x, shop.y, shop.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.3, marker_r, marker_g, marker_b, 170, false, true, 2, false, nil, nil, false)

                local playerPed = PlayerPedId()
                local playerCoords = GetEntityCoords(playerPed)
                local distance = #(playerCoords - vector3(shop.x, shop.y, shop.z))
                if distance < 1.5 then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder au salon de tatouage")
                    if IsControlJustPressed(0, 38) then
                        if ESX.GetPlayerData().job and ESX.GetPlayerData().job.name == 'tattoo' then
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer ~= -1 and closestDistance < 3.0 then
                                OpenTattooMenu(GetPlayerServerId(closestPlayer))
                            else
                                OpenTattooMenu()
                            end
                        else
                            ESX.ShowNotification("Vous n'êtes pas tatoueur !")
                        end
                    end
                end
            end
        end
    end)

    function HasBuilderPermission()
        local xPlayer = ESX.GetPlayerData()
        if not xPlayer or not xPlayer.job then
            return false
        end
        for _, rank in ipairs(Config.AuthorizedRanks) do
            if xPlayer.job.grade_name == rank then
                return true
            end
        end
        
        return false
    end

    function KeyboardInput(textEntry, inputText, maxLength)
        local result = exports["input"]:ShowSync(textEntry, false, maxLength, "small_text")
        return result
    end

    RegisterNUICallback('cancelTattoos', function(data, cb)
        CloseTattooMenu()
        cb('ok')
    end)

    RegisterNUICallback('rotateCharacter', function(data, cb)
        local rotation = data.rotation or 0
        RotatePlayer(rotation)
        cb('ok')
    end)

    RegisterNUICallback('handleZoom', function(data, cb)
        local zoom = data.zoom or 0
        SetTattooCameraZoom(zoom)
        cb('ok')
    end)

    local isZoneSelected = false

    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(0)
            if isTattooMenuOpen then
                if IsControlJustPressed(0, 241) then
                    ZoomCamera(1)
                end
                if IsControlJustPressed(0, 242) then
                    ZoomCamera(-1)
                end
                
                if IsControlPressed(0, 24) then
                    local mouseX = GetDisabledControlNormal(0, 1)
                    if mouseX ~= 0 then
                        local rotationSpeed = 2.0
                        if mouseX > 0 then
                            RotateCamera(rotationSpeed)
                        else
                            RotateCamera(-rotationSpeed)
                        end
                    end
                end

                if IsControlPressed(0, 34) then
                    RotateCamera(-1)
                end
                if IsControlPressed(0, 46) then
                    RotateCamera(1)
                end
                if IsControlPressed(0, 174) then
                    RotateCamera(-1)
                end
                if IsControlPressed(0, 175) then
                    RotateCamera(1)
                end

                if IsControlJustPressed(0, 322) then
                    OpenPaymentPrompt()
                    Wait(500)
                end
            else
                if freeCamActive then
                    EnableFreeCam(false)
                end
                Citizen.Wait(200)
            end
        end
    end)

    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(0)
            if isTattooMenuOpen then
                RenderTattooInstructional()
            end
        end
    end)

    function SendThemeColors()
        SendNUIMessage({
            type = 'setThemeColors',
            colors = {
                mainColor = Config.Theme.MainColor,
                textColor = Config.Theme.TextColor,
                backgroundColor = Config.Theme.BackgroundColor
            }
        })
    end

    function FreezePlayer()
        local ped = PlayerPedId()
        FreezeEntityPosition(ped, true)
        SetEntityCollision(ped, false, false)
        SetPlayerControl(PlayerId(), false, 0)
    end

    function UnfreezePlayer()
        local ped = PlayerPedId()
        FreezeEntityPosition(ped, false)
        SetEntityCollision(ped, true, true)
        SetPlayerControl(PlayerId(), true, 0)
    end

    function OpenTattooMenu(targetId)
        if targetId then
            local targetPlayer = GetPlayerFromServerId(targetId)
            if targetPlayer == -1 then
                ESX.ShowNotification("Joueur introuvable ou trop loin (ID: " .. targetId .. ")")
                return
            end
            targetPlayerId = targetId
        else
            targetPlayerId = nil
        end

        SavePlayerClothes()
        SetPlayerUndressed()
        CreateTattooCamera()
        SetTattooCameraToZone("FULL_BODY")
        selectedTattoos = {}
        SaveAppliedTattoos()
        isTattooMenuOpen = true
        isZoneSelected = false
        FreezePlayer()
        local playerPed = GetCurrentTargetPed()
        local playerGender = IsPedMale(playerPed) and "M" or "F"
        local isFemale = playerGender == "F"

        ShowTattooInstructional()

        ESX.TriggerServerCallback('xl_tattoo:getPlayerTattoos', function(playerTattoos)
            currentTattoos = playerTattoos or {}
            
            selectedTattoos = {}
            for _, tattoo in ipairs(currentTattoos) do
                table.insert(selectedTattoos, {
                    collection = tattoo.collection,
                    overlay = tattoo.overlay,
                    zone = tattoo.zone,
                    price = tattoo.price or Config.DefaultTattooPrice
                })
            end

            local targetPed = GetCurrentTargetPed()
            ClearPedDecorations(targetPed)
            for _, tattoo in ipairs(currentTattoos) do
                AddPedDecorationFromHashes(targetPed, GetHashKey(tattoo.collection), GetHashKey(tattoo.overlay))
            end

            SetNuiFocus(true, true)
            SetNuiFocusKeepInput(true)
            SendNUIMessage({
                type = 'setVisible',
                visible = true,
                maxTattoos = Config.MaxTattoos,
                currentTattoos = currentTattoos,
                selectedTattoos = selectedTattoos,
                existingTattoos = currentTattoos, 
                isFemale = isFemale,
                availableZones = GetAvailableZones()
            })

            SendNUIMessage({
                type = 'updateTattooCount',
                currentTattoos = selectedTattoos,
                newTattoosCount = 0
            })
        end, targetPlayerId)
        SendThemeColors()
    end

    Citizen.CreateThread(function()
        if Config.CommandTattoo and Config.CommandTattoo.active then
            RegisterCommand(Config.CommandTattoo.name, function(source, args)
                if (ESX.GetPlayerData().job and ESX.GetPlayerData().job.name == 'tattoo') or isAdmin then
                    local targetId = nil
                    
                    if args[1] and tonumber(args[1]) then
                        if isAdmin or (ESX.GetPlayerData().job and ESX.GetPlayerData().job.name == 'tattoo') then
                            targetId = tonumber(args[1])
                        end
                    end

                    if targetId then
                        OpenTattooMenu(targetId)
                    else
                        local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                        if closestPlayer ~= -1 and closestDistance < 3.0 then
                            OpenTattooMenu(GetPlayerServerId(closestPlayer))
                        else
                            OpenTattooMenu()
                        end
                    end
                else
                    ESX.ShowNotification("Vous n'êtes pas autorisé !")
                end
            end)
        end
    end)

    function CloseTattooMenu()
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
        isTattooMenuOpen = false
        RestorePlayerClothes()
        DestroyTattooCamera()
        UnfreezePlayer()
        HideTattooInstructional()
        SendNUIMessage({
            type = 'setVisible',
            visible = false
        })
        targetPlayerId = nil
    end

    function GetNewTattoosOnly()
        local newTattoos = {}
        for _, tattoo in ipairs(selectedTattoos) do
            local isNew = true
            for _, existing in ipairs(appliedTattoos or {}) do
                if tattoo.collection == existing.collection and tattoo.overlay == existing.overlay then
                    isNew = false
                    break
                end
            end
            if isNew then
                table.insert(newTattoos, tattoo)
            end
        end
        return newTattoos
    end

    function ApplyAllTattoos()
        local playerPed = PlayerPedId()
        ClearPedDecorations(playerPed)

        local allTattoos = {}
        
        for _, tattoo in ipairs(currentTattoos or {}) do
            local collectionHash = GetHashKey(tattoo.collection)
            local overlayHash = GetHashKey(tattoo.overlay)
            AddPedDecorationFromHashes(playerPed, collectionHash, overlayHash)
            table.insert(allTattoos, tattoo)
        end

        for _, tattoo in ipairs(selectedTattoos) do
            local collectionHash = GetHashKey(tattoo.collection)
            local overlayHash = GetHashKey(tattoo.overlay)
            AddPedDecorationFromHashes(playerPed, collectionHash, overlayHash)
            table.insert(allTattoos, tattoo)
        end

        local newTattoos = GetNewTattoosOnly()
        if #newTattoos > 0 then
            TriggerServerEvent('xl_tattoo:saveAllTattoos', newTattoos)
        end

        currentTattoos = allTattoos
    end

    function ShowTattooInstructional()
        if scaleform then
            SetScaleformMovieAsNoLongerNeeded(scaleform)
            scaleform = nil
        end

        scaleform = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
        while not HasScaleformMovieLoaded(scaleform) do
            Citizen.Wait(0)
        end

        PushScaleformMovieFunction(scaleform, "CLEAR_ALL")
        PopScaleformMovieFunctionVoid()
        PushScaleformMovieFunction(scaleform, "TOGGLE_MOUSE_BUTTONS")
        PushScaleformMovieFunctionParameterBool(false)
        PopScaleformMovieFunctionVoid()

        PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
        PushScaleformMovieFunctionParameterInt(0)
        PushScaleformMovieMethodParameterString("~INPUT_WEAPON_WHEEL_PREV~")
        PushScaleformMovieFunctionParameterString("Zoom avant")
        PopScaleformMovieFunctionVoid()

        PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
        PushScaleformMovieFunctionParameterInt(1)
        PushScaleformMovieMethodParameterString("~INPUT_WEAPON_WHEEL_NEXT~")
        PushScaleformMovieFunctionParameterString("Zoom arrière")
        PopScaleformMovieFunctionVoid()

        PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
        PushScaleformMovieFunctionParameterInt(2)
        PushScaleformMovieMethodParameterString("~INPUT_PICKUP~")
        PushScaleformMovieFunctionParameterString("Tourner à droite")
        PopScaleformMovieFunctionVoid()

        PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
        PushScaleformMovieFunctionParameterInt(3)
        PushScaleformMovieMethodParameterString("~INPUT_CONTEXT_SECONDARY~")
        PushScaleformMovieFunctionParameterString("Tourner à gauche")
        PopScaleformMovieFunctionVoid()

        PushScaleformMovieFunction(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
        PushScaleformMovieFunctionParameterInt(-1)
        PopScaleformMovieFunctionVoid()
    end

    function HideTattooInstructional()
        if scaleform then
            SetScaleformMovieAsNoLongerNeeded(scaleform)
            scaleform = nil
        end
    end

    function RenderTattooInstructional()
        if scaleform then
            DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255, 0)
        end
    end

    function CreateTattooShopBlips()
        for _, shop in ipairs(shops) do
            if shop.blip then
                RemoveBlip(shop.blip)
                shop.blip = nil
            end
        end

        for _, shop in ipairs(shops) do
            if shop.x and shop.y and shop.z then
                shop.blip = AddBlipForCoord(shop.x, shop.y, shop.z)
                SetBlipSprite(shop.blip, 75)
                SetBlipDisplay(shop.blip, 4)
                SetBlipScale(shop.blip, shop.blip_scale or 0.8)
                SetBlipColour(shop.blip, shop.blip_color or 1)
                SetBlipAsShortRange(shop.blip, true)
                BeginTextCommandSetBlipName("STRING")
                AddTextComponentString(shop.blip_name or "Tattoo Shop")
                EndTextCommandSetBlipName(shop.blip)
            end
        end
    end

    Citizen.CreateThread(function()
        Wait(1)
        TriggerServerEvent('xl_tattoo:getShops')
    end)

    RegisterNetEvent('zoomCamera')
    AddEventHandler('zoomCamera', function(direction)
        ZoomCamera(direction)
    end)

    RegisterNUICallback('zoomCamera', function(data, cb)
        ZoomCamera(data.direction)
        cb('ok')
    end)

    RegisterNUICallback('rotateCamera', function(data, cb)
        RotateCamera(data.direction)
        cb('ok')
    end)

    RegisterNUICallback('ready', function(data, cb)
        cb('ok')
    end)

    RegisterNUICallback('close', function(data, cb)
        CloseTattooMenu()
        cb('ok')
    end)
