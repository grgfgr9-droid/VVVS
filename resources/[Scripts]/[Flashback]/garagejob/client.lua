ESX = exports["es_extended"]:getSharedObject()

-- Valeurs par défaut si config.lua n'est pas chargé ou incomplet
Config = Config or {}
Config.DrawDistance = Config.DrawDistance or 25.0
Config.MarkerType = Config.MarkerType or 1
Config.MarkerScale = Config.MarkerScale or { x = 1.5, y = 1.5, z = 0.5 }
Config.MarkerColor = Config.MarkerColor or { r = 0, g = 150, b = 255 }
Config.KeyOpen = Config.KeyOpen or 38 -- E
Config.Garages = Config.Garages or {}
Config.MarkerZOffset = Config.MarkerZOffset or -0.3

-- Compatibilité alias (selon environnement)
vec3 = vec3 or vector3
vec4 = vec4 or vector4

local currentGarage = nil
local currentJob = nil
local points = {}

local function notify(msg)
    ESX.ShowHelpNotification(msg)
end

local function clearPoints()
    for _, p in ipairs(points) do
        if p and p.remove then p:remove() end
    end
    points = {}
end

local function rebuildPointsForJob(job)
    clearPoints()
    if not job then
      -- print('[garagejob] rebuildPointsForJob: job nil, aucun marker créé')
        return
    end
    if not Config or not Config.Garages then
     --   print('[garagejob] rebuildPointsForJob: Config ou Config.Garages manquant')
        return
    end
    if not Config.Garages[job] then
--print(('[garagejob] rebuildPointsForJob: aucun garage pour le job "%s"'):format(tostring(job)))
        return
    end

    local created = 0
    for _, g in ipairs(Config.Garages[job]) do
        -- Menu point
        local menuPoint = lib.points.new({
            coords = vec3(g.menu.x, g.menu.y, g.menu.z),
            distance = Config.DrawDistance
        })
        function menuPoint:nearby()
            if self.currentDistance <= Config.DrawDistance then
                DrawMarker(Config.MarkerType, self.coords.x, self.coords.y, self.coords.z + (Config.MarkerZOffset or 0.0), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, Config.MarkerScale.x, Config.MarkerScale.y, Config.MarkerScale.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 150, false, false, 2, nil, nil, false)
                if self.currentDistance < 1.5 then
                    notify("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le garage")
                    if IsControlJustPressed(0, Config.KeyOpen) then
                        currentGarage = g
                        OpenGarage(currentJob)
                    end
                end
            end
        end
        points[#points+1] = menuPoint
        created = created + 1

    
        local despawnPoint = lib.points.new({
            coords = vec3(g.despawn.x, g.despawn.y, g.despawn.z),
            distance = Config.DrawDistance
        })
        function despawnPoint:nearby()
            if self.currentDistance <= Config.DrawDistance then
                DrawMarker(25, self.coords.x, self.coords.y, self.coords.z + (Config.MarkerZOffset or 0.0), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.2, 2.2, 0.8, 0, 120, 255, 150, false, false, 2, nil, nil, false)
                if self.currentDistance < 2.5 and IsPedInAnyVehicle(PlayerPedId(), false) then
                    notify("Appuyez sur ~INPUT_CONTEXT~ pour ranger le véhicule")
                    if IsControlJustPressed(0, Config.KeyOpen) then
                        local ped = PlayerPedId()
                        local veh = GetVehiclePedIsIn(ped, false)
                        if veh and veh ~= 0 then
                            local plate = GetVehicleNumberPlateText(veh) or ''
                            plate = plate:match('^%s*(.-)%s*$')
                            plate = string.upper(plate)
                            TriggerServerEvent('sy_carkeys:RemoveKey', plate)
                            ESX.Game.DeleteVehicle(veh)
                            ESX.ShowNotification("Véhicule rangé")
                        end
                    end
                end
            end
        end
        points[#points+1] = despawnPoint
        created = created + 1
    end

   -- print(('[garagejob] rebuildPointsForJob: job=%s, markers créés=%d'):format(tostring(job), created))
end


local function findFreeSpawn(spawnList)
    for _, s in ipairs(spawnList) do
        if ESX.Game.IsSpawnPointClear(vector3(s.x, s.y, s.z), 2.0) then
            return s
        end
    end
    return nil
end



-- ========================
--    GARAGE BUILDER
-- ========================

local builder = {
    job = nil,
    label = nil,
    menu = nil, -- vector3
    spawns = {}, -- { vector4, ... }
    despawn = nil, -- vector3
    vehicles = {}, -- optional list; if empty and useJobDefaults=true, we won't send it
    useJobDefaults = true
}

local function vecToString(v)
    if v and v.w ~= nil then
        return ("x: %.2f, y: %.2f, z: %.2f, h: %.1f"):format(v.x, v.y, v.z, v.w)
    elseif v then
        return ("x: %.2f, y: %.2f, z: %.2f"):format(v.x, v.y, v.z)
    end
    return "-"
end

local function resetBuilder()
    builder.job = nil
    builder.label = nil
    builder.menu = nil
    builder.spawns = {}
    builder.despawn = nil
    builder.vehicles = {}
    builder.useJobDefaults = true
end

-- ========================
--   BUILDER EN RAGEUI
-- ========================
local isBuilderOpen = false
local jobKeys = {}
local selectedJobIndex = 1

local function refreshJobKeys()
    local set = {}
    jobKeys = {}
    if type(Config.Garages) == 'table' then
        for k,_ in pairs(Config.Garages) do
            if type(k) == 'string' and not set[k] then set[k]=true; jobKeys[#jobKeys+1]=k end
        end
    end
    if type(Config.Jobs) == 'table' then
        for k,_ in pairs(Config.Jobs) do
            if type(k) == 'string' and not set[k] then set[k]=true; jobKeys[#jobKeys+1]=k end
        end
    end
    if currentJob and not set[currentJob] then set[currentJob]=true; jobKeys[#jobKeys+1]=currentJob end
    table.sort(jobKeys)
    if builder.job then
        local found=false
        for i,k in ipairs(jobKeys) do if k == builder.job then selectedJobIndex = i; found=true; break end end
        if not found then
            jobKeys[#jobKeys+1]=builder.job
            table.sort(jobKeys)
            for i,k in ipairs(jobKeys) do if k == builder.job then selectedJobIndex=i; break end end
        end
    else
        if #jobKeys > 0 then
            selectedJobIndex = 1
            builder.job = jobKeys[1]
        else
            jobKeys = { 'police' }
            selectedJobIndex = 1
            builder.job = 'police'
        end
    end
end

local function KeyboardInput(title, defaultText, maxLength)
    AddTextEntry('FMMC_KEY_TIP1', title)
    DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', '', defaultText or '', '', '', '', maxLength or 64)
    while UpdateOnscreenKeyboard() == 0 do
        DisableAllControlActions(0)
        Wait(0)
    end
    if GetOnscreenKeyboardResult() then
        return GetOnscreenKeyboardResult()
    end
    return nil
end

function openBuilderRageUI()
    if isBuilderOpen then return end
    if not RageUI then
        ESX.ShowNotification("RageUI n'est pas détecté. Merci d'installer/charger le resource RageUI.")
        TriggerEvent('chat:addMessage', {
            color = {255, 100, 100},
            multiline = false,
            args = {'garagejob', "RageUI non détecté. Assure-toi que la ressource RageUI est démarrée AVANT 'garagejob' (server.cfg) ou ajoute-la en dependencies."}
        })
        print("[garagejob] RageUI introuvable. Le menu builder ne peut pas s'ouvrir.")
        return
    end

    -- Initialiser les jobs et créer les menus RageUI puis les rendre visibles
    refreshJobKeys()
    isBuilderOpen = true

    -- Créer les menus locaux (compatibles avec la plupart des forks RageUI)
    local mainMenu = RageUI.CreateMenu('Garage Builder', 'Configuration')
    local vehiclesMenu = RageUI.CreateSubMenu(mainMenu, 'Véhicules', 'Liste')
    local manageMenu = RageUI.CreateSubMenu(mainMenu, 'Garages', 'Suppression')

    -- Afficher le menu principal
    RageUI.Visible(mainMenu, true)
 --   print('[garagejob] Ouverture du menu Garage Builder (RageUI)')

    while isBuilderOpen do
        -- Main menu
        RageUI.IsVisible(mainMenu, function()

            -- Sélection du job
            RageUI.List('Job', jobKeys, selectedJobIndex, builder.job or 'Sélectionner le job', {}, true, {
                onListChange = function(idx, _)
                    selectedJobIndex = idx
                    builder.job = jobKeys[selectedJobIndex]
                end,
                onSelected = function()
                    builder.job = jobKeys[selectedJobIndex]
                end
            })

            RageUI.Button('Saisir un job manuellement', 'Entrer un nom de job personnalisé', {}, true, {
                onSelected = function()
                    local txt = KeyboardInput('Nom du job', builder.job or '', 40)
                    if txt and txt ~= '' then
                        builder.job = txt
                        refreshJobKeys()
                    end
                end
            })

            -- Label
            RageUI.Button('Label du garage', builder.label or 'Nom affiché du garage', {}, true, {
                onSelected = function()
                    local txt = KeyboardInput('Entrer le label du garage', builder.label or '', 50)
                    if txt and txt ~= '' then
                        builder.label = txt
                    end
                end
            })

            -- Position menu
            RageUI.Button('Définir la position du menu (ici)', builder.menu and vecToString(builder.menu) or 'Prend ta position actuelle', {}, true, {
                onSelected = function()
                    local p = PlayerPedId()
                    local c = GetEntityCoords(p)
                    builder.menu = vector3(c.x, c.y, c.z)
                end
            })

            -- Ajouter spawn
            RageUI.Button('Ajouter un point de spawn (ici)', 'Actuels: ' .. tostring(#builder.spawns), {}, true, {
                onSelected = function()
                    local p = PlayerPedId()
                    local c = GetEntityCoords(p)
                    local h = GetEntityHeading(p)
                    builder.spawns[#builder.spawns+1] = vector4(c.x, c.y, c.z, h)
                end
            })

            -- Vider spawns
            RageUI.Button('Vider les points de spawn', (#builder.spawns == 0) and 'Aucun spawn' or ('Actuels: ' .. tostring(#builder.spawns)), { RightBadge = RageUI.BadgeStyle.Alert }, (#builder.spawns > 0), {
                onSelected = function()
                    exports['fb_ui']:displayPrompt("Garage", "Vider les points de spawn ?", false, {
                        {
                            text = 'Vider',
                            style = { color = 'green', active = true, icon = 'trash' },
                            cb = function()
                                builder.spawns = {}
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

            -- Position despawn
            RageUI.Button('Définir la position de déspawn (ici)', builder.despawn and vecToString(builder.despawn) or 'Prend ta position actuelle', {}, true, {
                onSelected = function()
                    local p = PlayerPedId()
                    local c = GetEntityCoords(p)
                    builder.despawn = vector3(c.x, c.y, c.z)
                end
            })

            -- Sous-menu véhicules
            RageUI.Button('Véhicules', builder.useJobDefaults and 'Utilise la liste par défaut du job' or ('Custom: ' .. tostring(#builder.vehicles) .. ' véhicule(s)'), { RightLabel = '→→→' }, true, {}, vehiclesMenu)

            -- Sous-menu gestion des garages (suppression)
            RageUI.Button('Gérer les garages (supprimer)', 'Liste des garages existants pour ce job', { RightLabel = '→→→' }, true, {}, manageMenu)

            -- Enregistrer
            RageUI.Button('Enregistrer', 'Écrit directement dans le config.lua', { RightBadge = RageUI.BadgeStyle.Tick }, true, {
                onSelected = function()
                    if not builder.job or not builder.label or not builder.menu or not builder.despawn or #builder.spawns == 0 then
                        ESX.ShowNotification('Champs manquants: job/label/menu/spawns/despawn')
                        return
                    end

                    local payload = {
                        job = builder.job,
                        label = builder.label,
                        menu = { x = builder.menu.x, y = builder.menu.y, z = builder.menu.z },
                        spawns = {},
                        despawn = { x = builder.despawn.x, y = builder.despawn.y, z = builder.despawn.z },
                        vehicles = (builder.useJobDefaults and nil or builder.vehicles)
                    }

                    for i,s in ipairs(builder.spawns) do
                        payload.spawns[i] = { x = s.x, y = s.y, z = s.z, h = s.w }
                    end

                    TriggerServerEvent('garagebuilder:save', payload)
                end
            })
        end)

        -- Vehicles menu
        RageUI.IsVisible(vehiclesMenu, function()
            RageUI.Checkbox('Utiliser véhicules par défaut du job', nil, builder.useJobDefaults, {}, {
                onChecked = function()
                    builder.useJobDefaults = true
                    builder.vehicles = {}
                end,
                onUnChecked = function()
                    builder.useJobDefaults = false
                end
            })

            RageUI.Button('Ajouter un véhicule (custom)', 'Ajoute un véhicule personnalisé (label, modèle, image)', { RightLabel = '→→→' }, not builder.useJobDefaults, {
                onSelected = function()
                    local lab = KeyboardInput('Label du véhicule', '', 40)
                    if not lab or lab == '' then return end
                    local mod = KeyboardInput('Modèle', '', 40)
                    if not mod or mod == '' then return end
                    local img = KeyboardInput('Image (chemin relatif)', 'images/xxx.png', 80)
                    builder.vehicles[#builder.vehicles+1] = { label = lab, model = mod, image = img }
                end
            })

            if not builder.useJobDefaults then
                for i,v in ipairs(builder.vehicles) do
                    RageUI.Button(string.format('%s (%s)', v.label or '??', v.model or '??'), v.image or '', { RightLabel = 'Supprimer' }, true, {
                        onSelected = function()
                            exports['fb_ui']:displayPrompt("Garage", "Supprimer ce véhicule ?", false, {
                                {
                                    text = 'Supprimer',
                                    style = { color = 'green', active = true, icon = 'trash' },
                                    cb = function()
                                        table.remove(builder.vehicles, i)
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

                if #builder.vehicles > 0 then
                    RageUI.Button('Vider la liste', 'Supprime tous les véhicules custom', { RightBadge = RageUI.BadgeStyle.Alert }, true, {
                        onSelected = function()
                            exports['fb_ui']:displayPrompt("Garage", "Vider la liste des véhicules ?", false, {
                                {
                                    text = 'Vider',
                                    style = { color = 'green', active = true, icon = 'trash' },
                                    cb = function()
                                        builder.vehicles = {}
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
            end
        end)

        -- Manage (delete) menu
        RageUI.IsVisible(manageMenu, function()
            local list = (builder.job and Config.Garages[builder.job]) or {}
            -- Construire une liste "rows" à partir de toutes les entrées, même si l'array a des trous
            local rows = {}
            if type(list) == 'table' then
                for idx, g in pairs(list) do
                    if type(idx) == 'number' and type(g) == 'table' then
                        rows[#rows+1] = { idx = idx, g = g }
                    end
                end
            end
            table.sort(rows, function(a,b) return a.idx < b.idx end)

            if #rows == 0 then
                RageUI.Separator('Aucun garage pour ce job')
            else
                for j, row in ipairs(rows) do
                    local i = row.idx
                    local g = row.g
                    local title = string.format('%d) %s', j, g.label or 'Sans nom')
                    local desc = g.menu and vecToString(g.menu) or '-'
                    RageUI.Button(title, desc, { RightBadge = RageUI.BadgeStyle.Alert, RightLabel = 'Supprimer' }, true, {
                        onSelected = function()
                            exports['fb_ui']:displayPrompt("Garage", "Supprimer ce garage ?", false, {
                                {
                                    text = 'Supprimer',
                                    style = { color = 'green', active = true, icon = 'trash' },
                                    cb = function()
                                        -- Envoyer la position visuelle (ordinale) au serveur
                                        TriggerServerEvent('garagebuilder:delete', { job = builder.job, index = j })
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
            end
        end)

        -- Fermer menu si aucun menu visible
        if not RageUI.Visible(mainMenu) and not RageUI.Visible(vehiclesMenu) and not RageUI.Visible(manageMenu) then
            isBuilderOpen = false
        end

        Wait(0)
    end

    -- Nettoyage
    if RageUI and RageUI.CloseAll then
        RageUI.CloseAll()
    end
end


CreateThread(function()
    while true do
        local data = ESX.GetPlayerData()
        if data and data.job and data.job.name then
            currentJob = data.job.name
            print('[garagejob] Job détecté au chargement: ' .. tostring(currentJob))
            break
        end
        Wait(200)
    end
    rebuildPointsForJob(currentJob)
end)


RegisterNetEvent('esx:playerLoaded', function(xPlayer)
    currentJob = xPlayer and xPlayer.job and xPlayer.job.name or currentJob
    rebuildPointsForJob(currentJob)
end)

RegisterNetEvent('esx:setJob', function(job)
    currentJob = job and job.name or currentJob
    rebuildPointsForJob(currentJob)
end)

function OpenGarage(job)
    local vehicles = {}
    if currentGarage and currentGarage.vehicles then
        vehicles = currentGarage.vehicles
    elseif type(Config.Jobs) == 'table' and type(Config.Jobs[job]) == 'table' then
        vehicles = Config.Jobs[job]
    end
    garageOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "open", vehicles = vehicles })
end

RegisterNUICallback("close", function(_, cb)
    garageOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = "SET_VISIBILITY", visible = false })
    cb("ok")
end)

RegisterNUICallback("spawnVehicle", function(data, cb)
    if not currentGarage then cb("ok"); return end

    local spawn = findFreeSpawn(currentGarage.spawns)
    if not spawn then
        ESX.ShowNotification("Aucune place libre pour sortir le véhicule")
        cb("ok")
        return
    end

    local model = GetHashKey(data.model)

    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(50)
    end

    local ped = PlayerPedId()

    -- CORRECTION ICI : utiliser spawn.w
    local vehicle = CreateVehicle(model, spawn.x, spawn.y, spawn.z, spawn.w, true)

    SetPedIntoVehicle(ped, vehicle, -1)
    SetModelAsNoLongerNeeded(model)

    local plate = GetVehicleNumberPlateText(vehicle)
    local modelName = GetDisplayNameFromVehicleModel(GetEntityModel(vehicle))
    TriggerServerEvent('sy_carkeys:BuyKeys2', plate, modelName)

    ESX.ShowNotification("Véhicule sorti !")
    cb("ok")
end)

RegisterNetEvent('garagebuilder:saved', function(result)
    if not result or not result.success then
        ESX.ShowNotification(result and (result.message or 'Erreur inconnue') or 'Erreur inconnue')
        return
    end

    local job = result.job
    local gdata = result.garage
    local newGarage = {
        label = gdata.label,
        menu = vector3(gdata.menu.x, gdata.menu.y, gdata.menu.z),
        spawns = {},
        despawn = vector3(gdata.despawn.x, gdata.despawn.y, gdata.despawn.z)
    }
    for _,s in ipairs(gdata.spawns or {}) do
        newGarage.spawns[#newGarage.spawns+1] = vector4(s.x, s.y, s.z, s.h)
    end
    if gdata.vehicles and #gdata.vehicles > 0 then
        newGarage.vehicles = gdata.vehicles
    end

    Config.Garages[job] = Config.Garages[job] or {}
    table.insert(Config.Garages[job], newGarage)
    rebuildPointsForJob(currentJob)

    ESX.ShowNotification('Garage ajouté et écrit dans config.lua !')
    resetBuilder()
    -- Fermer RageUI si ouvert
    if isBuilderOpen and RageUI then
        if RageUI.CloseAll then RageUI.CloseAll() end
        isBuilderOpen = false
    end
end)

RegisterNetEvent('garagebuilder:deleted', function(result)
    if not result or not result.success then
        ESX.ShowNotification(result and (result.message or 'Suppression échouée') or 'Suppression échouée')
        return
    end
    local job = result.job
    local ordinal = result.index
    local list = Config.Garages[job]
    if type(list) == 'table' and type(ordinal) == 'number' then
        -- Faire correspondre l'index ordinal (affiché) à la vraie clé numérique
        local rows = {}
        for k, v in pairs(list) do
            if type(k) == 'number' and type(v) == 'table' then
                rows[#rows+1] = k
            end
        end
        table.sort(rows, function(a,b) return a < b end)
        local key = rows[ordinal]
        if key and list[key] then
            -- Supprimer en compressant (reindexer) pour rester cohérent avec config.lua
            table.remove(list, key)
            rebuildPointsForJob(currentJob)
        end
    end
    ESX.ShowNotification('Garage supprimé et écrit dans config.lua !')
end)

RegisterCommand('garagebuilder', function()
    print('[garagejob] Commande /garagebuilder appelée')
    resetBuilder()
    openBuilderRageUI()
end, false)

