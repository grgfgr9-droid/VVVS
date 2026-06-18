local mainmenu = MainMenu or RageUI.CreateMenu("", "Options générales")

-- ✅ Parentage Police: tous les sous-menus sont enfants de mainmenu_police pour un retour cohérent
local mainmenu_police = RageUI.CreateSubMenu(mainmenu, "Jobs", "Options police")
local mainmenu_stopZone = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")

local mainmenu_deleteZone = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")
local mainmenu_deleteZone1 = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")
local mainmenu_deleteZone2 = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")

local mainmenu_bracelet = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")
local mainmenu_braceletmain = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")
local mainmenu_bracelet2 = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")
local mainmenu_braceletList = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")
local mainmenu_manageBracelet = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")
local menu_id_details = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")
local mainmenu_vehicleDetails = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")
local mainmenu_vehicleSearch = RageUI.CreateSubMenu(mainmenu_police, "Jobs", "")


local displayDispatch = false
local showPoliceBlips = false
local policeVehicles = {
    "police", "police2", "police3", "police4", "policeb", "policet"
}
local activeBlips = {}
local stopZones = {}
local stopZonesFromDB = {}

local returnKey = 177
local function hasZone(coords, radius)
    for _, zone in ipairs(stopZones) do
        if math.floor(zone.coords.x * 100) == math.floor(coords.x * 100)
        and math.floor(zone.coords.y * 100) == math.floor(coords.y * 100)
        and math.floor(zone.coords.z * 100) == math.floor(coords.z * 100)
        and zone.radius == radius then
            return true
        end
    end
    return false
end
local stoppedVehicles = {}
local trackedPlayers = {}

-- Normalise une plaque (supprime espaces, met en majuscules)
local function sanitizePlate(input)
    if not input or type(input) ~= "string" then return nil end
    local plate = input:gsub("%s+", "")
    plate = plate:upper()
    return plate ~= "" and plate or nil
end

local isPoliceMenuVisible = false
local shouldOpenStopZonesList = false
-- Fermer automatiquement le menu Police quand l’état de service devient hors service
RegisterNetEvent('Exost:client:PublicService:DutyState')
AddEventHandler('Exost:client:PublicService:DutyState', function(state)
    if not state and isPoliceMenuVisible then
        isPoliceMenuVisible = false
        RageUI.Visible(mainmenu_police, false)
        RageUI.CloseAll()
        ESX.ShowNotification("~r~Vous n'êtes plus en service. Menu Police fermé.")
    end
end)

function policeMenu()
    -- Garde-fou d’accès: uniquement Police et en service
    local jobName = (ESX and ESX.GetPlayerData and ESX.GetPlayerData().job and ESX.GetPlayerData().job.name) or 'unemployed'
    if jobName ~= 'police' then
        ESX.ShowNotification('~r~Vous devez être policier pour ouvrir ce menu.')
        return
    end
    local onDuty = (type(IsPublicServiceOnDuty) == 'function') and IsPublicServiceOnDuty() or false
    if not onDuty then
        ESX.ShowNotification('~r~Vous devez être ~g~en service~s~ pour ouvrir ce menu.')
        -- Si le menu était déjà ouvert, on le ferme pour éviter l’accès hors service
        if isPoliceMenuVisible then
            isPoliceMenuVisible = false
            RageUI.Visible(mainmenu_police, false)
        end
        return
    end
    if isPoliceMenuVisible then
        isPoliceMenuVisible = false
        RageUI.Visible(mainmenu_police, false)
        return
    else
        isPoliceMenuVisible = true
        RageUI.Visible(mainmenu_police, true)

        Citizen.CreateThread(function()
            while isPoliceMenuVisible do
                Citizen.Wait(0)

                RageUI.IsVisible(mainmenu_police, function()
                    RageUI.Button("~w~♾ Créer une zone d'arrêt", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            openStopZoneMenu()
                        end
                    })

                    RageUI.Button("🚧 Liste des zones d'arrêt", nil, {}, true, {
                        onSelected = function()
                            shouldOpenStopZonesList = true
                            TriggerServerEvent('stopZone:getAll')
                        end
                    })

                    RageUI.Button("📑Donner le PPA", nil, {}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = getClosestPlayer()
                            if closestPlayer and closestDistance <= 3.0 then
                                exports['fb_ui']:displayPrompt("Police", "Donner le PPA ?", false, {
                                    {
                                        text = 'Confirmer',
                                        style = { color = 'green', active = true, icon = 'confirm' },
                                        cb = function()
                                            local targetServerId = GetPlayerServerId(closestPlayer)
                                            TriggerServerEvent("police:givePPA", targetServerId)
                                        end
                                    },
                                    {
                                        text = 'Annuler',
                                        style = { color = 'red', active = true, icon = 'cancel' },
                                        cb = function() end
                                    }
                                })
                            else
                                TriggerEvent('esx:showNotification', "~r~Aucun joueur à proximité.")
                            end
                        end
                    })

                    RageUI.Button("Test de poudre à feu", nil, {}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = getClosestPlayer()
                            if closestPlayer and closestDistance <= 3.0 then
                                exports['fb_ui']:displayPrompt("Police", "Faire le test ?", false, {
                                    {
                                        text = 'Confirmer',
                                        style = { color = 'green', active = true, icon = 'confirm' },
                                        cb = function()
                                            local targetServerId = GetPlayerServerId(closestPlayer)
                                            TriggerServerEvent('gunpowder:performTest', targetId)
                                        end
                                    },
                                    {
                                        text = 'Annuler',
                                        style = { color = 'red', active = true, icon = 'cancel' },
                                        cb = function() end
                                    }
                                })
                            else
                                TriggerEvent('esx:showNotification', "~r~Aucun joueur à proximité.")
                            end
                        end
                    })

                    RageUI.Button("📋 Vérifier l'identité", nil, {}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = getClosestPlayer()
                            if closestPlayer and closestDistance <= 3.0 then
                                exports['fb_ui']:displayPrompt("Police", "Vérifier l'identité ?", false, {
                                    {
                                        text = 'Vérifier',
                                        style = { color = 'green', active = true, icon = 'search' },
                                        cb = function()
                                            local targetServerId = GetPlayerServerId(closestPlayer)
                                            TriggerServerEvent("police:checkID", targetServerId)
                                        end
                                    },
                                    {
                                        text = 'Annuler',
                                        style = { color = 'red', active = true, icon = 'cancel' },
                                        cb = function() end
                                    }
                                })
                            else
                                TriggerEvent('esx:showNotification', "~r~Aucun joueur à proximité.")
                            end
                        end
                    })

                    RageUI.Button("🔍 Fouiller", nil, {}, true, {
                        onSelected = function()
                            exports['fb_ui']:displayPrompt("Police", "Fouiller la personne ?", false, {
                                {
                                    text = 'Fouiller',
                                    style = { color = 'green', active = true, icon = 'search' },
                                    cb = function()
                                        local playerPed = PlayerPedId()

                                        -- Charger l'animation
                                        RequestAnimDict("amb@prop_human_bum_bin@base")
                                        while not HasAnimDictLoaded("amb@prop_human_bum_bin@base") do
                                            Wait(0)
                                        end

                                        -- Jouer l'animation de "fouille"
                                        TaskPlayAnim(playerPed, "amb@prop_human_bum_bin@base", "base", 3.0, -1, 2000, 49, 0, false, false, false)

                                        -- Lancer les commandes
                                        ExecuteCommand('steal')
                                        ExecuteCommand('me fouille la personne')

                                        -- Optionnel : stopper l’animation après 2s
                                        Wait(2000)
                                        ClearPedTasks(playerPed)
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

                    RageUI.Button("⚠ Faire une Annonce", nil, {}, true, {
                        onSelected = function()
                            exports['fb_ui']:displayPrompt("Police", "Faire une annonce ?", false, {
                                {
                                    text = 'Annoncer',
                                    style = { color = 'green', active = true, icon = 'confirm' },
                                    cb = function()
                                        ExecuteCommand('notifs')
                                        RageUI.CloseAll()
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

                    RageUI.Button("🚗 Rechercher un véhicule", nil, {}, true, {
                        onSelected = openVehicleSearchMenu
                    })

                    RageUI.Button('📡 Gestion des bracelets', nil, {RightLabel = "→"}, true, {
                        onSelected = braceletmenu
                    })

                    RageUI.Button("Fermer le menu", nil, {}, true, {
                        onSelected = function()
                            isPoliceMenuVisible = false
                            RageUI.Visible(mainmenu_police, false)
                        end
                    })
                end)

            end
        end)
    end
end

-- Legacy isStopZoneMenuVisible-based openStopZoneMenu removed; unified currentMenu version is defined later.
RegisterNetEvent("police:showPoliceBlips")
AddEventHandler("police:showPoliceBlips", function()
    clearPoliceBlips()

    for vehicle in EnumerateVehicles() do
        if vehicle and DoesEntityExist(vehicle) and isPoliceVehicle(vehicle) then
            local blip = AddBlipForEntity(vehicle)
            SetBlipSprite(blip, 56)
            SetBlipColour(blip, 3)
            SetBlipAsShortRange(blip, true)
            table.insert(activeBlips, blip)
        end
    end
end)

RegisterNetEvent("police:hidePoliceBlips")
AddEventHandler("police:hidePoliceBlips", clearPoliceBlips)

function clearPoliceBlips()
    for _, blip in ipairs(activeBlips) do
        RemoveBlip(blip)
    end
    activeBlips = {}
end

function isPoliceVehicle(vehicle)
    local model = GetEntityModel(vehicle)
    for _, policeVehicle in ipairs(policeVehicles) do
        if model == GetHashKey(policeVehicle) then
            return true
        end
    end
    return false
end

function braceletmenu()
    currentMenu = "braceletmenu"

    -- Assurer le focus sur le sous-menu bracelets et masquer le parent
    RageUI.Visible(mainmenu_police, false)
    RageUI.Visible(mainmenu_braceletmain, true)

    Citizen.CreateThread(function()
        while currentMenu == "braceletmenu" do
            Citizen.Wait(1)

            RageUI.IsVisible(mainmenu_braceletmain, function()
                RageUI.Button("📡 Gestion des bracelets électroniques", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        startTabletAnimation()
                        listElectronicBracelets()
                    end
                })
                
                RageUI.Button("📎 Mettre un bracelet", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        exports['fb_ui']:displayPrompt("Police", "Mettre un bracelet ?", false, {
                            {
                                text = 'Confirmer',
                                style = { color = 'green', active = true, icon = 'confirm' },
                                cb = function()
                                    addElectronicBracelet()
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

                RageUI.Button("🐞 Debug Props", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        debugProps()
                    end
                })
            end)

            if IsControlJustReleased(0, returnKey) then
                RageUI.Visible(mainmenu_braceletmain, false)
                currentMenu = nil
                policeMenu()
                stopTabletAnimation()
            end
        end
    end)
end

function startTabletAnimation()
    local ped = PlayerPedId()

    local animDict = "amb@world_human_seat_wall_tablet@female@base"
    local animName = "base"
    local propModel = "prop_cs_tablet"
    local boneIndex = 60309

    RequestModel(propModel)
    while not HasModelLoaded(propModel) do
        Wait(50)
    end

    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Wait(50)
    end

    TaskPlayAnim(ped, animDict, animName, 3.0, 3.0, -1, 49, 0, false, false, false)

    local x, y, z = table.unpack(GetEntityCoords(ped))
    local tablet = CreateObject(GetHashKey(propModel), x, y, z + 0.2, true, true, true)
    AttachEntityToEntity(tablet, ped, GetPedBoneIndex(ped, boneIndex), 0.03, 0.002, -0.02, 0.0, 0.0, 0.0, true, true, false, true, 1, true)

    TabletProp = tablet
end

function stopTabletAnimation()
    local ped = PlayerPedId()

    ClearPedTasks(ped)

    if TabletProp then
        if DoesEntityExist(TabletProp) then
            DetachEntity(TabletProp, true, false)
            DeleteEntity(TabletProp)
            ESX.ShowNotification("~g~Tablette supprimée avec succès.")
        else
            ESX.ShowNotification("~r~L'entité de la tablette n'existe pas.")
        end
        TabletProp = nil
    else
        ESX.ShowNotification("~r~Aucune tablette n'est enregistrée.")
    end
end

function debugProps()
    if TabletProp then
        if DoesEntityExist(TabletProp) then
            DetachEntity(TabletProp, true, false)
            DeleteEntity(TabletProp)
            ESX.ShowNotification("~g~Props supprimés avec succès.")
        else
            ESX.ShowNotification("~r~L'entité du props n'existe pas.")
        end
        TabletProp = nil
    else
        ESX.ShowNotification("~r~Aucun props enregistré.")
    end
end

function openStopZoneMenu()
    currentMenu = "stopZone"
    local radiusOptions = { 5, 10, 20, 35, 50, 75, 100 }
    local selectedRadiusIndex = 1

    RageUI.Visible(mainmenu_stopZone, true)

    Citizen.CreateThread(function()
        while currentMenu == "stopZone" do
            Citizen.Wait(1)

            RageUI.IsVisible(mainmenu_stopZone, function()
                RageUI.List("📏 Rayon de la zone d'arrêt", radiusOptions, selectedRadiusIndex, nil, {}, true, {
                    onListChange = function(index)
                        selectedRadiusIndex = index
                    end
                })

                RageUI.Button("🚧 Créer une zone d'arrêt", nil, {}, true, {
                    onSelected = function()
                        local selectedRadius = radiusOptions[selectedRadiusIndex]
                        if selectedRadius then
                            createStopZone(selectedRadius)
                            currentMenu = nil
                            RageUI.Visible(mainmenu_stopZone, false)
                        else
                            ESX.ShowNotification("~r~Veuillez sélectionner un rayon.")
                        end
                    end
                })

                RageUI.Button("Retour", nil, {}, true, {
                    onSelected = function()
                        currentMenu = nil
                        RageUI.Visible(mainmenu_stopZone, false)
                        policeMenu()
                    end
                })
            end)
        end
    end)
end
-- duplicate stopZone:receiveAll handler removed to prevent unintended menu opens

RegisterNetEvent('stopZone:deleted')
AddEventHandler('stopZone:deleted', function(zoneId)
    ESX.ShowNotification("~g~Zone supprimée avec succès.")

    for i, zone in ipairs(stopZonesFromDB) do
        if zone.id == zoneId then
            table.remove(stopZonesFromDB, i)
            break
        end
    end
    openListStopZonesMenu()
end)

RegisterNetEvent('stopZone:deleteFailed')
AddEventHandler('stopZone:deleteFailed', function(zoneId)
    ESX.ShowNotification("~r~Échec de la suppression de la zone d'arrêt.")
end)

function saveStopZoneToDatabase(coords, radius)
    TriggerServerEvent("stopZone:save", coords, radius)
end

function deleteStopZone(zoneIndex)
    local zone = stopZones[zoneIndex]
    if zone then
        TriggerServerEvent("stopZone:delete", zone.coords, zone.radius)
        RemoveBlip(zone.blip)
        table.remove(stopZones, zoneIndex)
        ESX.ShowNotification("~g~Zone d'arrêt supprimée.")
    else
        ESX.ShowNotification("~r~Zone introuvable.")
    end
end

function openDeleteStopZoneMenu()
    currentMenu = "openDeleteStopZoneMenu"

    RageUI.Visible(mainmenu_deleteZone, true)

    Citizen.CreateThread(function()
        while currentMenu == "openDeleteStopZoneMenu" do
            Citizen.Wait(1)

            RageUI.IsVisible(mainmenu_deleteZone, function()
                for i, zone in ipairs(stopZones) do
                    local label = string.format("Zone #%d (Rayon: %dm)", i, zone.radius)
                    RageUI.Button(label, {}, {
                        onSelected = function()
                            deleteStopZone(i)
                        end
                    })
                end
            end)

            if IsControlJustReleased(0, returnKey) then
                RageUI.Visible(mainmenu_deleteZone, false)
                currentMenu = nil
                policeMenu()
            end
        end
    end)
end

function openListStopZonesMenu()
    currentMenu = "openListStopZonesMenu"

    RageUI.Visible(mainmenu_deleteZone1, true)

    Citizen.CreateThread(function()
        while currentMenu == "openListStopZonesMenu" do
            Citizen.Wait(1)

            RageUI.IsVisible(mainmenu_deleteZone1, function()
                for i, zone in ipairs(stopZonesFromDB) do
                    RageUI.Button("Zone " .. zone.id, nil, { RightLabel = "→" }, true, {
                        onSelected = function()
                            RageUI.Visible(mainmenu_deleteZone1, false)
                            openDeleteZoneConfirmation(zone.id)
                        end
                    })
                end
            end)

            if IsControlJustReleased(0, returnKey) then
                RageUI.Visible(mainmenu_deleteZone1, false)
                currentMenu = nil
                policeMenu()
            end
        end
    end)
end

RegisterNetEvent('stopZone:receiveAll')
AddEventHandler('stopZone:receiveAll', function(zones)
    stopZonesFromDB = zones
    if shouldOpenStopZonesList then
        shouldOpenStopZonesList = false
        openListStopZonesMenu()
    end
end)


function openDeleteZoneConfirmation(zoneId)
    currentMenu = "openDeleteZoneConfirmation"

    -- Masquer la liste pour assurer le focus sur le sous-menu de confirmation
    RageUI.Visible(mainmenu_deleteZone1, false)
    RageUI.Visible(mainmenu_deleteZone2, true)

    Citizen.CreateThread(function()
        while currentMenu == "openDeleteZoneConfirmation" do
            Citizen.Wait(1)

            RageUI.IsVisible(mainmenu_deleteZone2, function()
                RageUI.Button("Confirmer la suppression ?", nil, { RightLabel = "❌ Supprimer" }, true, {
                    onSelected = function()
                        TriggerServerEvent('stopZone:delete', zoneId)
                    end
                })
            end)

            if IsControlJustReleased(0, returnKey) then
                RageUI.Visible(mainmenu_deleteZone2, false)
                currentMenu = nil
                policeMenu()
            end
        end
    end)
end

function createStopZone(radius)
    local pedCoords = GetEntityCoords(PlayerPedId())
    local zoneBlip = AddBlipForRadius(pedCoords.x, pedCoords.y, pedCoords.z, radius)
    SetBlipColour(zoneBlip, 1)
    SetBlipAlpha(zoneBlip, 128)

    local zone = {
        coords = pedCoords,
        radius = radius,
        blip = zoneBlip
    }

    -- insertion locale pour gestion immédiate
    if not hasZone(pedCoords, radius) then
        table.insert(stopZones, zone)
    end

    saveStopZoneToDatabase(pedCoords, radius)

    ESX.ShowNotification("~g~Zone d'arrêt créée et sauvegardée avec succès. Rayon : " .. radius .. "m")
end

RegisterNetEvent("stopZone:load")
AddEventHandler("stopZone:load", function(zones)

    for _, zone in ipairs(stopZones) do
        if zone.blip then
            RemoveBlip(zone.blip)
        end
    end

    stopZones = {}

    for _, zone in ipairs(zones) do
        local zoneBlip = AddBlipForRadius(zone.coords.x, zone.coords.y, zone.coords.z, zone.radius)
        SetBlipColour(zoneBlip, 1)
        SetBlipAlpha(zoneBlip, 128)

        table.insert(stopZones, {
            coords = vector3(zone.coords.x, zone.coords.y, zone.coords.z),
            radius = zone.radius,
            blip = zoneBlip
        })
    end

    -- openListStopZonesMenu() -- supprimé: le chargement initial ne doit pas ouvrir la liste automatiquement
end)


RegisterNetEvent("stopZone:new")
AddEventHandler("stopZone:new", function(zone)
    -- table.insert(stopZonesFromDB, zone) -- supprimé: l’événement new n’a pas d’ID, on n’insère pas dans la liste DB

    local zoneBlip = AddBlipForRadius(zone.coords.x, zone.coords.y, zone.coords.z, zone.radius)
    SetBlipColour(zoneBlip, 1)
    SetBlipAlpha(zoneBlip, 128)

    -- aussi gérer immédiatement côté client
    table.insert(stopZones, {
        coords = vector3(zone.coords.x, zone.coords.y, zone.coords.z),
        radius = zone.radius,
        blip = zoneBlip
    })

    ESX.ShowNotification("~g~Nouvelle zone d'arrêt ajoutée avec succès.")
end)


CreateThread(function()
    local iterations = 0
    local maxIterations = 10000
    while true do
        iterations = iterations + 1
        if iterations > maxIterations then
            print("[POLICE] manageStopZones thread protection: Breaking infinite loop after " .. maxIterations .. " iterations")
            break
        end
        Citizen.Wait(1500)
        manageStopZones()
    end
end)

function manageStopZones()
    for _, zone in ipairs(stopZones) do
        for vehicle in EnumerateVehicles() do
            if DoesEntityExist(vehicle) and not IsPedAPlayer(GetPedInVehicleSeat(vehicle, -1)) then
                local dist = #(GetEntityCoords(vehicle) - zone.coords)
                if dist <= zone.radius then
                    stopVehicle(vehicle)
                else
                    releaseVehicle(vehicle)
                end
            end
        end
    end
    cleanUpStoppedVehicles()
end

function stopVehicle(vehicle)
    if not stoppedVehicles[vehicle] then
        FreezeEntityPosition(vehicle, true)
        stoppedVehicles[vehicle] = { startTime = GetGameTimer() }
    end
end

function releaseVehicle(vehicle)
    if stoppedVehicles[vehicle] then
        FreezeEntityPosition(vehicle, false)
        stoppedVehicles[vehicle] = nil
    end
end

function cleanUpStoppedVehicles()
    for vehicle, data in pairs(stoppedVehicles) do
        if GetGameTimer() - data.startTime > 20000 then
            if DoesEntityExist(vehicle) then
                DeleteEntity(vehicle)
            end
            stoppedVehicles[vehicle] = nil
        end
    end
end

function openVehicleSearchMenu()
    currentMenu = "openVehicleSearchMenu"

    -- Assurer le focus sur le sous-menu de recherche véhicule
    RageUI.Visible(mainmenu_police, false)
    RageUI.Visible(mainmenu_vehicleSearch, true)

    Citizen.CreateThread(function()
        while currentMenu == "openVehicleSearchMenu" do
            Citizen.Wait(1)

            RageUI.IsVisible(mainmenu_vehicleSearch, function()
                -- Utilise l’export s’il existe, sinon fallback clavier natif
                RageUI.Button("🔍 Rechercher une plaque", { description = "Entrez une plaque pour trouver un véhicule" }, { RightLabel = "→" }, true, {
                    onSelected = function()
                        ESX.ShowNotification("~b~Ouverture de la saisie de plaque")
                        local plate
                        local ok, res = pcall(function()
                            return (exports and exports['input'] and exports['input'].ShowSync) and exports['input']:ShowSync("Entrez la plaque du véhicule :", "") or nil
                        end)
                        if ok and res and res ~= "" then
                            plate = res
                        end

                        if not plate or plate == "" then
                            plate = KeyboardInput("Entrez la plaque du véhicule :", 12)
                        end

                        if plate and plate ~= "" then
                            searchVehicleByPlate(plate)
                        else
                            ESX.ShowNotification("~r~Vous devez entrer une plaque valide.")
                        end
                    end
                })
            end)

            if IsControlJustReleased(0, returnKey) then
                RageUI.Visible(mainmenu_vehicleSearch, false)
                currentMenu = nil
                policeMenu()
            end
        end
    end)
end

function searchVehicleByPlate(plate)
    local normalized = sanitizePlate(plate)
    if not normalized then
        ESX.ShowNotification("~r~Vous devez entrer une plaque valide.")
        return
    end
    ESX.ShowNotification("~b~Recherche en cours pour la plaque ~y~" .. normalized .. "~s~...")
    ESX.TriggerServerCallback("police:getVehicleByPlate", function(data)
        if data.found then
            local vehicleInfo = json.decode(data.vehicle)
            local vehicleModelName = GetLabelText(GetDisplayNameFromVehicleModel(vehicleInfo.model)) or "Inconnu"
            local formattedDate = formatDate(data.creation_date)
            RageUI.Visible(mainmenu_vehicleSearch, false)
            currentMenu = nil
            ESX.ShowNotification("~g~Véhicule trouvé pour la plaque ~y~" .. normalized .. "~s~.")
            openVehicleDetailsMenu(data.owner_name, normalized, vehicleModelName, formattedDate)
        else
            ESX.ShowNotification("~r~Aucun véhicule trouvé avec cette plaque.")
        end
    end, normalized)
end

function formatDate(dateString)
    if type(dateString) ~= "string" then
        print("^1Erreur: dateString n'est pas une chaîne valide.^7")
        return "Date invalide"
    end

    local year, month, day, hour, min = dateString:match("(%d+)%-(%d+)%-(%d+) (%d+):(%d+)")
    if year and month and day and hour and min then

        year = tonumber(year)
        month = tonumber(month)
        day = tonumber(day)
        hour = tonumber(hour)
        min = tonumber(min)

        hour = hour + 1
        if hour >= 24 then
            hour = hour - 24
            day = day + 1

            local daysInMonth = {
                [1] = 31, [2] = (year % 4 == 0 and (year % 100 ~= 0 or year % 400 == 0)) and 29 or 28,
                [3] = 31, [4] = 30, [5] = 31, [6] = 30, [7] = 31, [8] = 31,
                [9] = 30, [10] = 31, [11] = 30, [12] = 31
            }

            if day > daysInMonth[month] then
                day = 1
                month = month + 1
                if month > 12 then
                    month = 1
                    year = year + 1
                end
            end
        end

        return string.format("%02d/%02d/%04d %02d:%02d", day, month, year, hour, min)
    else
        print("^1Erreur: Impossible d'analyser la date: " .. tostring(dateString) .. "^7")
        return "Date inconnue"
    end
end


function openVehicleDetailsMenu(owner, plate, model, creationDate)
    currentMenu = "vehicleDetails"
    RageUI.Visible(mainmenu_vehicleDetails, true)

    Citizen.CreateThread(function()
        while currentMenu == "vehicleDetails" do
            Citizen.Wait(1)

            RageUI.IsVisible(mainmenu_vehicleDetails, function()
                RageUI.Separator("🚗 Informations sur le véhicule")

                RageUI.Button("👤 Propriétaire : " .. (owner or "Inconnu"), {}, {})
                RageUI.Button("🚘 Modèle : " .. (model or "Inconnu"), {}, {})
                RageUI.Button("🔖 Plaque : " .. (plate or "Inconnu"), {}, {})
                RageUI.Button("📅 Date : " .. (creationDate or "Inconnue"), {}, {})

                RageUI.Button("⬅️ Retour", nil, {}, true, {
                    onSelected = function()
                        openVehicleSearchMenu()
                    end
                })
            end)

            if IsControlJustReleased(0, returnKey) then
                RageUI.Visible(mainmenu_vehicleDetails, false)
                currentMenu = nil
                policeMenu()
            end
        end
    end)
end

function addElectronicBracelet()
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
    if closestPlayer ~= -1 and closestDistance <= 3.0 then
        local playerServerId = GetPlayerServerId(closestPlayer)

        ExecuteCommand('me met un bracelet électronique')

        local playerPed = PlayerPedId()
        local animDict = "anim@gangops@morgue@table@"
        local animName = "player_search"
        local animDuration = 5000

        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do
            Wait(500)
        end

        ClearPedTasksImmediately(playerPed)
        TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, animDuration, 49, 0, false, false, false)

        TriggerServerEvent("police:addElectronicBracelet", playerServerId)

        Wait(animDuration)
        ClearPedTasksImmediately(playerPed)
    else
        ESX.ShowNotification("~r~Aucun joueur à proximité.")
    end
end



function listElectronicBracelets()
    ESX.TriggerServerCallback("police:getElectronicBracelets", function(bracelets)
        if #bracelets == 0 then
            ESX.ShowNotification("~r~Aucun joueur avec un bracelet électronique.")
            return
        end

        currentMenu = "braceletList"
        RageUI.Visible(mainmenu_braceletList, true)

        Citizen.CreateThread(function()
            while currentMenu == "braceletList" do
                Citizen.Wait(1)

                RageUI.IsVisible(mainmenu_braceletList, function()
                    for _, bracelet in ipairs(bracelets) do
                        local playerInfo = bracelet.firstName .. " " .. bracelet.lastName
                        local label = bracelet.serverId and ("📍 " .. playerInfo) or ("📍 " .. playerInfo .. " ~r~(hors ligne)")
                        RageUI.Button(label, nil, { RightLabel = "→" }, true, {
                            onSelected = function()
                                if bracelet.serverId then
                                    RageUI.Visible(mainmenu_braceletList, false)
                                    manageBraceletMenu(bracelet.serverId)
                                else
                                    ESX.ShowNotification("~r~Ce joueur est hors ligne. Impossible de gérer son bracelet.")
                                end
                            end
                        })
                    end

                    RageUI.Button("🔙 Retour", nil, {}, true, {
                        onSelected = function()
                            policeMenu()
                            stopTabletAnimation()
                        end
                    })
                end)

                if IsControlJustReleased(0, returnKey) then
                    policeMenu()
                    stopTabletAnimation()
                end
            end
        end)
    end)
end

function manageBraceletMenu(serverId)
    currentMenu = "managebracelet"
    -- Masque la liste pour assurer le focus sur le menu de gestion
    RageUI.Visible(mainmenu_braceletList, false)
    RageUI.Visible(mainmenu_manageBracelet, true)

    Citizen.CreateThread(function()
        while currentMenu == "managebracelet" do
            Citizen.Wait(1)

            RageUI.IsVisible(mainmenu_manageBracelet, function()
                RageUI.Button("🔔 Faire sonner le bracelet", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent("police:pingBracelet", serverId)
                    end
                })

                RageUI.Button("📳 Faire vibrer le bracelet", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent("police:shockBracelet", serverId)
                    end
                })

                RageUI.Button("✂️ Retirer le bracelet", nil, {}, true, {
                    onSelected = function()
                        RageUI.Visible(mainmenu_manageBracelet, false)
                        currentMenu = nil
                        policeMenu()
                        stopTabletAnimation()
                        TriggerServerEvent("police:removeElectronicBracelet", serverId)
                    end
                })
            end)

            if IsControlJustReleased(0, returnKey) then
                policeMenu()
                stopTabletAnimation()
            end
        end
    end)
end

RegisterNetEvent("police:playBraceletSound")
AddEventHandler("police:playBraceletSound", function(targetCoords)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local distance = #(playerCoords - targetCoords)

    if distance <= 10.0 then
        PlaySoundFromCoord(-1, "ATM_WINDOW", targetCoords.x, targetCoords.y, targetCoords.z, "HUD_FRONTEND_DEFAULT_SOUNDSET", false, 0, true)

        ESX.ShowNotification("~r~Un bracelet électronique sonne à proximité !")
    end
end)


RegisterNetEvent("police:vibrateBracelet")
AddEventHandler("police:vibrateBracelet", function()
    local ped = PlayerPedId()
    SetPedToRagdoll(ped, 1000, 1000, 0, false, false, false)
    ESX.ShowNotification("~r~Votre bracelet vibre violemment !")
end)

RegisterNetEvent("police:applyShock")
AddEventHandler("police:applyShock", function()
    local ped = PlayerPedId()

    for i = 1, 5 do
        ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", 2.0)
        Wait(500)
    end
    
end)


RegisterNetEvent("police:createPoliceBlip")
AddEventHandler("police:createPoliceBlip", function(targetServerId, targetCoords)
    local blip = AddBlipForCoord(targetCoords.x, targetCoords.y, targetCoords.z)
    SetBlipSprite(blip, 480)
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 1.2)
    SetBlipAsShortRange(blip, false)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Signal Bracelet")
    EndTextCommandSetBlipName(blip)

    Citizen.SetTimeout(60000, function()
        RemoveBlip(blip)
    end)
end)

function EnumerateVehicles()
    return coroutine.wrap(function()
        local handle, veh = FindFirstVehicle()
        if not veh or veh == 0 then return end
        local finished
        repeat
            coroutine.yield(veh)
            finished, veh = FindNextVehicle(handle)
        until not finished
        EndFindVehicle(handle)
    end)
end

RegisterNetEvent('police:showIDMenu', function(data)
    currentMenu = "showid"
    RageUI.Visible(menu_id_details, true)

    Citizen.CreateThread(function()
        while currentMenu == "showid" do
            Citizen.Wait(1)

            RageUI.IsVisible(menu_id_details, function()
                RageUI.Button("Nom : " .. data.firstname, {}, {})
                RageUI.Button("Prénom : " .. data.lastname, {}, {})
                RageUI.Button("Date de Naissance : " .. data.dateofbirth, {}, {})
                RageUI.Button("Fermer", {}, {
                    onSelected = function()
                        policeMenu()
                    end
                })
            end)

            if IsControlJustReleased(0, returnKey) then
                policeMenu()
            end
        end
    end)
end)

local isBeingSearched = false
local searchControlThread = nil

RegisterNetEvent("police:toggleInventoryAccess", function(state)
    isBeingSearched = state and true or false

    -- Démarre une boucle de contrôle uniquement quand nécessaire
    if isBeingSearched and not searchControlThread then
        searchControlThread = Citizen.CreateThread(function()
            while isBeingSearched do
                Wait(0)
                DisableControlAction(0, 289, true)
            end
            -- Nettoyage à la fin
            searchControlThread = nil
        end)
    end
end)

function searchClosestPlayer()
    local closestPlayer, closestDistance = getClosestPlayer()

    if closestPlayer and closestDistance <= 3.0 then
        local targetServerId = GetPlayerServerId(closestPlayer)

        ExecuteCommand("me fouille la personne")

        local ped = PlayerPedId()
        RequestAnimDict("anim@gangops@morgue@table@")
        while not HasAnimDictLoaded("anim@gangops@morgue@table@") do
            Wait(100)
        end

        TaskPlayAnim(ped, "anim@gangops@morgue@table@", "player_search", 8.0, -8.0, -1, 1, 0, false, false, false)

        TriggerServerEvent("police:searchPlayer", targetServerId)

        Wait(3000)

        ClearPedTasks(ped)

        ExecuteCommand("openplayerinv " .. targetServerId)

        TriggerServerEvent("police:endSearch", targetServerId)
    else
        TriggerEvent('esx:showNotification', "~r~Aucun joueur à proximité.")
    end
end

function getClosestPlayer()
    local players, closestDistance, closestPlayer = GetActivePlayers(), -1, nil
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    for _, playerId in ipairs(players) do
        local targetPed = GetPlayerPed(playerId)
        if targetPed ~= playerPed then
            local targetCoords = GetEntityCoords(targetPed)
            local distance = #(playerCoords - targetCoords)
            if closestDistance == -1 or distance < closestDistance then
                closestDistance = distance
                closestPlayer = playerId
            end
        end
    end

    return closestPlayer, closestDistance
end

-- Helper: saisie au clavier si l'export 'input' n'est pas disponible
local function KeyboardInput(prompt, maxLength)
    AddTextEntry('FMMC_KEY_TIP1', prompt)
    DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', '', '', '', '', '', maxLength or 30)
    while UpdateOnscreenKeyboard() == 0 do
        Citizen.Wait(0)
    end
    local result = GetOnscreenKeyboardResult()
    if result and result ~= '' then
        return result
    end
    return nil
end

-- PPA: Prise de photo côté cible
local function StartPpaPhoto()
    local playerPed = PlayerPedId()

    -- Sauvegarder la position/heading actuelle pour retour
    local startPosition = GetEntityCoords(playerPed)
    local startHeading = GetEntityHeading(playerPed)

    local cam = nil
    local draw = false

    -- Coords de la photo et orientation
    local photoCoords = vector3(4.54, -664.56, 32.48)
    local heading = 181.84

    -- Téléporter et figer le joueur
    SetEntityCoords(playerPed, photoCoords.x, photoCoords.y, photoCoords.z, false, false, false, true)
    SetEntityHeading(playerPed, heading)
    FreezeEntityPosition(playerPed, true)

    -- Créer la caméra
    if not cam then
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    end

    local camOffset = 2.1
    local camHeight = 0.3
    local camCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, camOffset, 0.0)
    SetCamCoord(cam, camCoords.x - 0.1, camCoords.y, camCoords.z + camHeight)
    SetCamFov(cam, 35.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 1500, true, true)

    -- Afficher un cadre lumineux + lumière douce
    draw = true
    CreateThread(function()
        while draw do
            -- Cadre (boîte) autour du sujet
            DrawBox(2.9374, -664.4868, 31.58, 6.157, -664.1793, 38.1418, 20, 20, 20, 255)
            -- Lumière blanche douce au-dessus du joueur
            local coords = GetEntityCoords(playerPed)
            DrawLightWithRange(coords.x, coords.y, coords.z + 1.0, 255, 255, 255, 10.0, 1.0)
            Wait(0)
        end
    end)

    -- Pose pour la photo, capture serveur, message
    ExecuteCommand("e crossarms5")
    Wait(1500)
    local playerPedID = GetPlayerServerId(PlayerId())
    TriggerServerEvent('_CH:_CH_ID_CARD_SCREENSHOT', playerPedID, "ppa")
    if ESX and ESX.ShowNotification then
        ESX.ShowNotification("~g~Le permis vous a été délivré. Félicitations et bonne route !")
    end

    -- Nettoyage et retour à la position d'origine
    Wait(1500)
    draw = false
    RenderScriptCams(false, false, 0, true, true)
    if cam then
        DestroyCam(cam, false)
        cam = nil
    end
    FreezeEntityPosition(playerPed, false)
    SetEntityCoords(playerPed, startPosition.x, startPosition.y, startPosition.z, false, false, false, true)
    SetEntityHeading(playerPed, startHeading)
end

RegisterNetEvent('police:ppaStartPhoto')
AddEventHandler('police:ppaStartPhoto', function()
    StartPpaPhoto()
end)
-- Notification lorsque votre bracelet électronique sonne (événement serveur)
RegisterNetEvent("police:notifyBraceletPing")
AddEventHandler("police:notifyBraceletPing", function(message)
    ESX.ShowNotification(message or "~r~Votre bracelet électronique vient de sonner!")
end)