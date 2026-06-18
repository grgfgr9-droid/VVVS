local ECM = exports["fb_context"]
local ESX = exports["es_extended"]:getSharedObject()
local playerGroupType = nil

local drugSellingActive = false
local spawnedDrugPeds = {}
local spawnThreadActive = false
drugToggle = nil
local savedPositions = savedPositions or {}

-- Vérifie si le joueur appartient à un groupe illégal
local function HasIllegalGroup()
    -- Préférence: utiliser le type de groupe renvoyé par ZoneIllegales (via callback serveur)
    if playerGroupType ~= nil then
        return playerGroupType == 'Illégal'
    end

    -- Tentative de déléguer au script ZoneIllegales s'il expose des exports (peu probable ici)
    local ok, res = pcall(function()
        if GetResourceState and GetResourceState('ZoneIllegales') and GetResourceState('ZoneIllegales'):find('start') then
            if exports.ZoneIllegales and exports.ZoneIllegales.HasIllegalGroup then
                return exports.ZoneIllegales:HasIllegalGroup()
            end
            if exports.ZoneIllegales and exports.ZoneIllegales.HasIllegalAccess then
                return exports.ZoneIllegales:HasIllegalAccess()
            end
        end
        return nil
    end)

    if ok and res ~= nil then
        return res == true
    end

    -- Fallback: contrôle via ESX.PlayerData.group avec liste configurable
    local grp = ESX and ESX.PlayerData and ESX.PlayerData.group
    if type(grp) == 'string' then
        local g = string.lower(grp)
        local ILLEGAL_GROUPS = { illegal = true, gang = true, mafia = true, cartel = true, biker = true }
        return ILLEGAL_GROUPS[g] or false
    end

    return false
end



local itemPrices = {
    weed = {label = "Pochon de Cannabis", min = 40, max = 95, qtyMin = 1, qtyMax = 5},
    coke_pooch = {label = "Pochon de Coke", min = 45, max = 155, qtyMin = 1, qtyMax = 5},
    meth = {label = "Méthamphétamine", min = 85, max = 200, qtyMin = 1, qtyMax = 5}
}



local weathers = {
    "Clear", "Extrasunny", "Clouds", "Overcast", "Rain", "Clearing", "Thunder",
    "Smog", "Foggy", "Xmas", "Halloween", "Snowlight", "Blizzard"
}

local times = {
    { "Matin", 8 }, { "Midi", 12 }, { "Milieu d'après midi", 15 },
    { "Début de soirée", 18 }, { "Nuit", 22 }
}

-- Fallback de positions X/Y/Z des coffres pour afficher "Rentrer le code" même si l'export est indisponible
local FALLBACK_LOCKERS = {
    paleto = {
        A1 = vector3(-106.8, 6475.8, 31.7),
        B1 = vector3(-106.6, 6475.8, 31.7),
        C1 = vector3(-106.4, 6475.8, 31.7),
        D1 = vector3(-106.2, 6475.8, 31.7),
        E1 = vector3(-106.0, 6475.8, 31.7),
    },
    fleeca_gohwy = {
        A1 = vector3(-2959.3, 482.0, 15.7),
        B1 = vector3(-2958.9, 482.0, 15.7),
        C1 = vector3(-2958.5, 482.0, 15.7),
        D1 = vector3(-2958.1, 482.0, 15.7),
        E1 = vector3(-2957.7, 482.0, 15.7),
        A2 = vector3(-2959.3, 481.6, 15.7),
        B2 = vector3(-2958.9, 481.6, 15.7),
        C2 = vector3(-2958.5, 481.6, 15.7),
        D2 = vector3(-2958.1, 481.6, 15.7),
        E2 = vector3(-2957.7, 481.6, 15.7),
        A3 = vector3(-2959.3, 481.2, 15.7),
        B3 = vector3(-2958.9, 481.2, 15.7),
        C3 = vector3(-2958.5, 481.2, 15.7),
        D3 = vector3(-2958.1, 481.2, 15.7),
        E3 = vector3(-2957.7, 481.2, 15.7),
    },
    fleeca_delperro = {
        A1 = vector3(-1211.687, -342.457, 38.727),
        B1 = vector3(-1211.943, -342.587, 38.803),
        C1 = vector3(-1212.437, -342.837, 38.751),
        D1 = vector3(-1212.799, -343.020, 38.735),
        E1 = vector3(-1213.045, -343.145, 38.698),
        A2 = vector3(-1211.713, -342.471, 38.512),
        B2 = vector3(-1212.022, -342.627, 38.443),
        C2 = vector3(-1212.413, -342.825, 38.444),
        D2 = vector3(-1212.564, -342.902, 38.457),
        E2 = vector3(-1213.138, -343.192, 38.480),
        A3 = vector3(-1211.722, -342.475, 38.296),
        B3 = vector3(-1211.989, -342.610, 38.280),
        C3 = vector3(-1212.432, -342.835, 38.191),
        D3 = vector3(-1212.730, -342.986, 38.247),
        E3 = vector3(-1213.062, -343.154, 38.269),
    }
}

local function findNearestFallbackLockerAtPos(pos, radius)
    if not pos or pos.x == nil then return nil, nil, 99999.0 end
    local bestBank, bestLocker, bestDist = nil, nil, 99999.0
    for bankId, lockers in pairs(FALLBACK_LOCKERS) do
        for lockerId, lpos in pairs(lockers) do
            local d = #(pos - lpos)
            if d < bestDist then
                bestDist = d; bestBank = bankId; bestLocker = lockerId
            end
        end
    end
    local r = (radius ~= nil) and radius or ((Config and Config.LockerRadius or 1.2) + 0.8)
    if bestLocker and bestDist <= r then
        return bestBank, bestLocker, bestDist
    end
    return nil, nil, bestDist
end

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
    -- Récupère le type de groupe via ZoneIllegales
    ESX.TriggerServerCallback('Manny:server:GetPlayerGroupType', function(gtype)
        playerGroupType = gtype
    end)
end)

RegisterNetEvent('esx:setGroup', function(group)
    if ESX.PlayerData then
        ESX.PlayerData.group = group
    end
    -- Met à jour le type de groupe côté client
    ESX.TriggerServerCallback('Manny:server:GetPlayerGroupType', function(gtype)
        playerGroupType = gtype
    end)
end)

-- Gestion des props persistants (spawn et mises à jour)
local PlacedPropsById = {}

RegisterNetEvent("admin:spawnPlacedProp", function(prop)
    if not prop or not prop.model or not prop.x or not prop.y or not prop.z then return end

    local model = prop.model
    if type(model) ~= "number" then
        model = tonumber(model) or GetHashKey(tostring(model))
    end

    if not IsModelInCdimage(model) then return end

    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end

    local coords = vector3(prop.x, prop.y, prop.z)
    local heading = prop.heading or 0.0
    local frozen = prop.frozen == true or prop.frozen == 1 or prop.frozen == "1"

    local object = CreateObject(model, coords, true, true, false)
    PlaceObjectOnGroundProperly(object)
    SetEntityHeading(object, heading)
    SetEntityAsMissionEntity(object, true, true)
    if frozen then FreezeEntityPosition(object, true) end
    SetModelAsNoLongerNeeded(model)

    -- Statebag pour ownership et identification côté client
    if prop.id then
        PlacedPropsById[prop.id] = object
        Entity(object).state:set('placedPropId', prop.id, true)
    end
    if prop.owner_identifier then
        Entity(object).state:set('placedPropOwnerIdentifier', prop.owner_identifier, true)
    end
    Entity(object).state:set('isPlacedProp', true, true)
end)

RegisterNetEvent("admin:updatePlacedProp", function(id, x, y, z, heading)
    local object = PlacedPropsById[id]
    if not object or not DoesEntityExist(object) then return end
    SetEntityCoords(object, x, y, z, false, false, false, false)
    SetEntityHeading(object, heading or GetEntityHeading(object))
end)

CreateThread(function()
    while not ESX.PlayerData do
        Wait(100)
    end

    ESX.PlayerData.group = ESX.PlayerData.group or 'user'
    print("✔️ Groupe chargé :", ESX.PlayerData.group)

    -- Assurer que playerGroupType est récupéré au démarrage si non présent
    if playerGroupType == nil then
        ESX.TriggerServerCallback('Manny:server:GetPlayerGroupType', function(gtype)
            playerGroupType = gtype
        end)
    end

    ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
        if hitEntity and (IsEntityAPed(hitEntity) or IsEntityAVehicle(hitEntity)) then return end

        -- Afficher/autoriser le mode vente de drogue uniquement pour les groupes illégaux
        if HasIllegalGroup() then
            drugToggle = ECM:AddCheckboxItem(0, "Mode vente de drogue", drugSellingActive)

            ECM:OnActivate(drugToggle, function()
                if not HasIllegalGroup() then
                    ESX.ShowNotification("~r~Accès réservé aux groupes illégaux.")
                    drugSellingActive = false
                    return false
                end
            local hasDrugs = false
            for itemName in pairs(itemPrices) do
                local count = exports.ox_inventory:Search("count", itemName) or 0
                if count > 0 then
                    hasDrugs = true
                    break
                end
            end
        
            if not hasDrugs then
                ESX.ShowNotification("~w~Tu n'as aucun produit à vendre.")
                drugSellingActive = false 
                return false
            end

            drugSellingActive = not drugSellingActive
        
            if drugSellingActive then
                Notification(nil, "Vente de drogue ~g~activée", 3500)
                StartSpawningCivils()
            else
                Notification(nil, "Vente de drogue ~r~désactivée", 3500)
                StopSpawningCivils()
            end
            end)
        end
        
        if ESX.PlayerData.group == 'superadmin' or ESX.PlayerData.group == 'admin' or ESX.PlayerData.group == 'moderateur' then
            local admin1 = ECM:AddSubmenu(0, "~p~(Admin)~w~ Action")

            local itemTeleport = ECM:AddItem(admin1, "Se TP")
            local itemVehicle = ECM:AddItem(admin1, "Créer un véhicule")
            local itemPed     = ECM:AddItem(admin1, "Créer un PNJ")
            local itemtxAdmin = ECM:AddItem(admin1, "txAdmin")
            local itemCreateExplosion = ECM:AddItem(admin1, "Créer une explosion")
            local itemCopyCoords = ECM:AddItem(admin1, "Copier les coordonnées (F8)")

            -- Nouveau: créer un bouton à partir de la position visée
            local posMenu = ECM:AddSubmenu(admin1, "Positions sauvegardées")

            for idx, entry in ipairs(savedPositions) do
                local p = entry.pos
                local label = string.format("TP vers #%d (%.2f, %.2f, %.2f)", idx, p.x, p.y, p.z)
                local it = ECM:AddItem(posMenu, label)
                ECM:OnActivate(it, function()
                    SetEntityCoords(PlayerPedId(), p.x, p.y, p.z)
                end)
            end

            ECM:OnActivate(itemTeleport, function()
                SetEntityCoords(PlayerPedId(), worldPosition)
            end)

            ECM:OnActivate(itemCreateExplosion, function()
                exports['fb_ui']:displayPrompt("Admin", "Créer une explosion ?", false, {
                    {
                        text = 'Exploser',
                        style = { color = 'green', active = true, icon = 'bomb' },
                        cb = function()
                            AddExplosion(worldPosition, 0, 10.0, true, false, 2.0)
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
            end)

            ECM:OnActivate(itemtxAdmin, function()
                ExecuteCommand("tx")
            end)

            ECM:OnActivate(itemCopyCoords, function()
                local pos = worldPosition
                local str = string.format("vector3(%.3f, %.3f, %.3f)", pos.x, pos.y, pos.z)
                print('[fb_context] '..str)
                if GetResourceState('ox_lib') == 'started' and lib and lib.setClipboard then
                    lib.setClipboard(str)
                end
                Notification(nil, "Coordonnées copiées dans F8"..((GetResourceState('ox_lib') == 'started' and lib and lib.setClipboard) and " et presse-papier" or ""), 3500)
            end)
            local itemTPVeh = ECM:AddItem(admin1, "TP sur un véhicule")
    
            ECM:OnActivate(itemTPVeh, function()
                local vehIdInput = exports["fb_ui"]:ShowInput('ID du véhicule (Net ID)', false, 320., "small_text")
                local netId = tonumber(vehIdInput)
    
                if netId and NetworkDoesNetworkIdExist(netId) then
                    local veh = NetworkGetEntityFromNetworkId(netId)
                    if DoesEntityExist(veh) and IsEntityAVehicle(veh) then
                        local coords = GetEntityCoords(veh)
                        SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z + 1.0) -- +1 pour éviter de clip
                    else
                        Notification(nil, "❌ Ce n'est pas un véhicule valide.", 4000)
                    end
                else
                    Notification(nil, "❌ ID invalide ou inconnu.", 4000)
                end
            end)
    
            local itemTPVehToMe = ECM:AddItem(admin1, "TP un véhicule ici")
    
            ECM:OnActivate(itemTPVehToMe, function()
                local vehIdInput = exports["fb_ui"]:ShowInput("ID du véhicule (Net ID)", false, 320., "small_text")
                local netId = tonumber(vehIdInput)
    
                if netId and NetworkDoesNetworkIdExist(netId) then
                    ExecuteCommand("tpveh " .. netId)
                else
                    Notification(nil, "❌ ID invalide ou inconnu.", 4000)
                end
            end)
    
            local itemBringPlayer = ECM:AddItem(admin1, "TP un joueur ici")

            ECM:OnActivate(itemBringPlayer, function()
                local playerIdInput = exports["fb_ui"]:ShowInput("ID du joueur à bring", false, 3, "number")
                local targetId = tonumber(playerIdInput)

                if targetId then
                    ExecuteCommand("bring " .. targetId)
                else
                    Notification(nil, "❌ ID invalide.", 4000)
                end
            end)

    
            local itemSpawnProp = ECM:AddItem(admin1, "Poser un prop")

            ECM:OnActivate(itemSpawnProp, function()
                local propName = exports["fb_ui"]:ShowInput("Nom du prop à poser (ex: prop_barrier_work05)", false, 320., "small_text")
                if not propName or propName == "" then
                    Notification(nil, "❌ Aucun nom de prop entré.", 4000)
                    return
                end

                local model = GetHashKey(propName)
                if not IsModelInCdimage(model) then
                    Notification(nil, "❌ Modèle invalide ou non existant.", 4000)
                    return
                end

                local heading = GetEntityHeading(PlayerPedId())
                -- Demande au serveur de persister et d'émettre le spawn à tous
                TriggerServerEvent("admin:savePlacedProp", model, worldPosition.x, worldPosition.y, worldPosition.z, heading, false)

                Notification(nil, "✅ Prop posé : " .. propName, 3500)
            end)
            
            
    
            ECM:OnActivate(itemVehicle, function()
                local VehHash = exports["fb_ui"]:ShowInput('Par exemple : sultan, primo2, sanchez, buffalo', false, 320., "small_text")
                if not IsModelInCdimage(VehHash) then return end
                RequestModel(VehHash)
                while not HasModelLoaded(VehHash) do Wait(0) end
                local MyPed = PlayerPedId()
                CreateVehicle(VehHash, worldPosition, GetEntityHeading(MyPed), true, false)
                SetModelAsNoLongerNeeded(VehHash)
            end)
    
            ECM:OnActivate(itemPed, function()
                local modelHash = exports["fb_ui"]:ShowInput('https://docs.fivem.net/docs/game-references/ped-models/', false, 320., "small_text")
                local heading = exports["fb_ui"]:ShowInput('Votre heading : '..GetEntityHeading(PlayerPedId()), false, 320., "small_text")
                TriggerServerEvent("ContextMenu:Misc:CreatePed", modelHash, worldPosition, heading)
            end)
        end
    
        if ESX.PlayerData and ESX.PlayerData.group and (
        ESX.PlayerData.group == 'admin' or
        ESX.PlayerData.group == 'superadmin' or
        ESX.PlayerData.group == 'moderateur'
        ) then

        if not hitSomething then
            local submenuWeather = ECM:AddSubmenu(0, "Changer la météo")

            local itemFreezeWeather = ECM:AddItem(submenuWeather, "Figer/Défiger la météo")
            ECM:OnActivate(itemFreezeWeather, function()
                TriggerServerEvent("fb_context:toggleWeatherFreeze")
            end)

            for i = 1, #weathers do
                local itemWeather = ECM:AddItem(submenuWeather, weathers[i])
                ECM:OnActivate(itemWeather, function()
                    TriggerServerEvent("fb_context:setWeatherGlobally", weathers[i])
            end)
        end
    
            local submenuTime = ECM:AddSubmenu(0, "Changer l'heure")

            local itemFreezeTime = ECM:AddItem(submenuTime, "Figer/Défiger le temps")
            ECM:OnActivate(itemFreezeTime, function()
                TriggerServerEvent("fb_context:toggleTimeFreeze")
            end)

            for i = 1, #times do
                local itemTime = ECM:AddItem(submenuTime, times[i][1])
                ECM:OnActivate(itemTime, function()
                TriggerServerEvent("fb_context:setTimeGlobally", times[i][2])
                    end)
                end
            end
        end
    end)
end)


function StartSpawningCivils()
    if spawnThreadActive then return end
    spawnThreadActive = true

    CreateThread(function()
        local modelList = {
            `a_m_m_bevhills_01`, `a_m_y_hipster_01`, `a_f_y_tourist_01`,
            `a_m_m_business_01`, `a_f_y_hipster_01`
        }

        while drugSellingActive do
            for i = #spawnedDrugPeds, 1, -1 do
                local ped = spawnedDrugPeds[i]
                if not DoesEntityExist(ped) or IsPedDeadOrDying(ped) or #(GetEntityCoords(ped) - GetEntityCoords(PlayerPedId())) > 80.0 then
                    DeleteEntity(ped)
                    table.remove(spawnedDrugPeds, i)
                end
            end
            if #spawnedDrugPeds < 10 then
                local model = modelList[math.random(#modelList)]
                RequestModel(model)
                while not HasModelLoaded(model) do Wait(0) end

                local offsetX = math.random(-25, 25)
                local offsetY = math.random(-25, 25)
                local playerCoords = GetEntityCoords(PlayerPedId())
                local spawnPos = vector3(playerCoords.x + offsetX, playerCoords.y + offsetY, playerCoords.z)

                local found, safeZ = GetSafeCoordForPed(spawnPos.x, spawnPos.y, spawnPos.z, false, 16)
                if found then
                    local ped = CreatePed(4, model, spawnPos.x, spawnPos.y, safeZ, math.random(0, 360), false, true)
                    SetEntityAsMissionEntity(ped, true, true)
                    SetBlockingOfNonTemporaryEvents(ped, true)
                    TaskWanderStandard(ped, 1.0, 10) 
                    table.insert(spawnedDrugPeds, ped)
                end
            end

            Wait(1500)
        end

        spawnThreadActive = false
    end)
end



function StopSpawningCivils()
    drugSellingActive = false

    for _, ped in ipairs(spawnedDrugPeds) do
        if DoesEntityExist(ped) and not IsPedDeadOrDying(ped) then
            ClearPedTasks(ped)
            TaskWanderStandard(ped, 1.0, 10) 
            SetPedKeepTask(ped, true)
        end
    end

    spawnedDrugPeds = {} 
end


RegisterNetEvent("fb_context:checkStopDrugSelling")
AddEventHandler("fb_context:checkStopDrugSelling", function()
    local hasDrugs = false
    for itemName in pairs(itemPrices) do
        local count = exports.ox_inventory:Search("count", itemName) or 0
        if count > 0 then
            hasDrugs = true
            break
        end
    end

    if not hasDrugs and drugSellingActive then
        StopDrugSelling()
    end
end)

function StopDrugSelling()
    drugSellingActive = false

    if type(drugToggle) == "table" and drugToggle.SetChecked then
        drugToggle:SetChecked(false)
    end

    Notification(nil, "Plus aucune drogue vente de drogue ~r~désactivée", 4000)
    StopSpawningCivils()
end

RegisterNetEvent("fb_context:applyTime")
AddEventHandler("fb_context:applyTime", function(hour)
    ClearOverrideWeather()
    ClearWeatherTypePersist()
    NetworkClearClockTimeOverride()

    NetworkOverrideClockTime(hour, 0, 0)
end)

RegisterNetEvent("fb_context:applyWeather")
AddEventHandler("fb_context:applyWeather", function(weatherType)
    ClearOverrideWeather()
    ClearWeatherTypePersist()
    SetWeatherTypeOvertimePersist(weatherType, 5.0)
    SetWeatherTypeNowPersist(weatherType)
    SetWeatherTypeNow(weatherType)
end)

-- Option "Rentrer le code" quand on vise un coffre configuré
ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    -- Ignorer les clics sur un joueur ou un véhicule
    if hitEntity and (IsEntityAPed(hitEntity) or IsEntityAVehicle(hitEntity)) then return end

    local pos = worldPosition or GetEntityCoords(PlayerPedId())
    local radius = 0.8 -- rayon strict: n'apparaît QUE aux positions FALLBACK_LOCKERS

    -- STRICT FALLBACK: on ne s'appuie QUE sur les positions définies ci-dessus
    local bankId, lockerId, dist = findNearestFallbackLockerAtPos(pos, radius)
    if not bankId or not lockerId then
        return
    end
    local enterItem = ECM:AddItem(0, "Rentrer le code")
    ECM:OnActivate(enterItem, function()
        local code
        if GetResourceState('ox_lib') == 'started' and lib and lib.inputDialog then
            local input = lib.inputDialog(("Coffre %s"):format(lockerId), {
                { type = 'input', label = 'Entrer le code', placeholder = '0000', password = true }
            })
            if input and input[1] then code = tostring(input[1]) end
        else
            local res = exports["fb_ui"] and exports["fb_ui"]:ShowInput('Entrer le code', false, 100, "small_text")
            if res and res ~= '' then code = tostring(res) end
        end
        if code and code ~= '' then
            TriggerServerEvent('fb_bankrobbery:tryLockerCode', bankId, lockerId, code)
        else
            if ESX and ESX.ShowNotification then ESX.ShowNotification("❌ Code invalide.") end
        end
    end)
    ECM:CloseOnActivate(enterItem, true)
end)
