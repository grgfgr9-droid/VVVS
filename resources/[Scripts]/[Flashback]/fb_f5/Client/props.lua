ESX = exports["es_extended"]:getSharedObject()

local myIdentifier = nil
local propsDB = {} -- Map: dbId -> { entity = handle, data = serverData }
local userProps = {} -- Liste des props appartenant au joueur (références vers propsDB)
local playerJob = nil
local deleteMode = false

-- Initialisation ESX
Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(10)
    end

    playerJob = ESX.GetPlayerData().job.name
    
    -- Demander mon identifier au serveur
    TriggerServerEvent('props:getMyIdentifier')
    -- Demander le chargement des props (sécurité pour les restarts)
    TriggerServerEvent('props:loadAll')
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    playerJob = job.name
end)

RegisterNetEvent('props:setMyIdentifier')
AddEventHandler('props:setMyIdentifier', function(identifier)
    myIdentifier = identifier
    RefreshMyPropsList()
end)

-- Initialisation des décorateurs (toujours utile pour identification locale rapide si besoin)
Citizen.CreateThread(function()
    DecorRegister("FB_F5_Owner", 3)
end)

-- --- Catalogue ---
local PropsCatalog = {
    { 
        label = '🚧 Construction & Chantier', 
        items = {
            { label = 'Cône de signalisation', propName = 'prop_roadcone02a' },
            { label = 'Barrière de chantier', propName = 'prop_barrier_work06a' },
            { label = 'Barrière béton', propName = 'prop_barrier_work05' },
            { label = 'Lumière de chantier', propName = 'prop_worklight_03a' },
            { label = 'Générateur', propName = 'prop_generator_01a' },
            { label = 'Boîte à outils', propName = 'prop_tool_box_02' },
            { label = 'Balais', propName = 'prop_tool_broom' },
            { label = 'Pelle', propName = 'prop_tool_shovel' },
            { label = 'Panneau Chantier', propName = 'prop_construction_sign_02' },
            { label = 'Bétonnière', propName = 'prop_concrete_mixer_02' },
            { label = 'Echafaudage', propName = 'prop_scaffold_02' },
            { label = 'Sac de ciment', propName = 'prop_bg_cementbag_01' }
        } 
    },
    { 
        label = '👮 Police & Sécurité', 
        requiredJob = 'police',
        items = {
            { label = 'Herse', propName = 'p_ld_stinger_s' },
            { label = 'Barrière Police', propName = 'prop_barrier_work05' },
            { label = 'Cône Police', propName = 'prop_roadcone02b' },
            { label = 'Panneau Stop', propName = 'prop_sign_road_01a' },
            { label = 'Tableau d\'investigation', propName = 'prop_police_id_board' },
            { label = 'Ordinateur Police', propName = 'prop_laptop_01a' }
        } 
    },
    { 
        label = '🚑 EMS', 
        requiredJob = 'ambulance',
        items = {
            { label = 'Fauteuil roulant', propName = 'prop_wheelchair_01' },
            { label = 'Sac médical', propName = 'prop_ld_health_pack' },
            { label = 'Trousse de secours', propName = 'prop_stat_pack_01' },
            { label = 'Lit d\'hôpital', propName = 'v_med_bed1' },
            { label = 'Civière', propName = 'v_med_bed2' },
            { label = 'Défibrillateur', propName = 'prop_defib_01' },
            { label = 'Table d\'opération', propName = 'v_med_op_table' }
        } 
    },
    { 
        label = '☠️ Gang', 
        items = {
            { label = 'Sac d\'argent', propName = 'prop_money_bag_01' },
            { label = 'Pile de billets', propName = 'prop_cash_pile_01' },
            { label = 'Paquet de Meth', propName = 'prop_meth_bag_01' },
            { label = 'Bloc de Coke', propName = 'prop_coke_block_01' },
            { label = 'Weed', propName = 'prop_weed_01' },
            { label = 'Balance', propName = 'bkr_prop_coke_scale_01' },
            { label = 'Caisse d\'armes', propName = 'prop_box_ammo03a' },
            { label = 'Canapé sale', propName = 'prop_ld_farm_couch01' },
            { label = 'Chaise pliante', propName = 'prop_chair_02' }
        } 
    },
    { 
        label = '🪑 Tables', 
        items = {
            { label = 'Table en bois', propName = 'prop_table_03b' },
            { label = 'Table basse', propName = 'prop_table_04' },
            { label = 'Grande table', propName = 'prop_table_01' },
            { label = 'Table de jardin', propName = 'prop_ven_market_table1' },
            { label = 'Table ronde', propName = 'prop_yacht_table_01' },
            { label = 'Bureau', propName = 'prop_table_office_01' }
        } 
    },
    { 
        label = '🛋️ Mobilier & Intérieur', 
        items = {
            { label = 'Chaise de bureau', propName = 'prop_chair_01a' },
            { label = 'Chaise pliante', propName = 'prop_chair_02' },
            { label = 'Canapé', propName = 'prop_ld_farm_couch01' },
            { label = 'Lampe de bureau', propName = 'prop_lamp_01' },
            { label = 'Tapis', propName = 'p_yoga_mat_01_s' },
            { label = 'Plante d\'intérieur', propName = 'prop_plant_int_04a' }
        } 
    },
    { 
        label = '🌳 Extérieur & Jardin', 
        items = {
            { label = 'Banc public', propName = 'prop_bench_01a' },
            { label = 'Chaise longue', propName = 'prop_chair_06' },
            { label = 'Barbecue', propName = 'prop_bbq_01' },
            { label = 'Parasol', propName = 'prop_parasol_01' },
            { label = 'Pot de fleur', propName = 'prop_plant_01a' }
        } 
    },
    { 
        label = '🍔 Nourriture & Boissons', 
        items = {
            { label = 'Burger', propName = 'prop_cs_burger_01' },
            { label = 'Hot Dog', propName = 'prop_cs_hotdog_01' },
            { label = 'Verre de vin', propName = 'prop_wine_white' },
            { label = 'Bouteille de bière', propName = 'prop_beer_bottle' },
            { label = 'Tasse à café', propName = 'prop_fib_coffee' },
            { label = 'Carton de pizza', propName = 'prop_pizza_box_01' }
        } 
    },
    { 
        label = '📦 Divers', 
        items = {
            { label = 'Carton', propName = 'prop_box_01a' },
            { label = 'Sac poubelle', propName = 'prop_rub_binbag_sd_01' },
            { label = 'Valise', propName = 'prop_suit_case_01' },
            { label = 'Sac de sport', propName = 'prop_ld_duffel_01' },
            { label = 'Ordinateur portable', propName = 'prop_laptop_lester' },
            { label = 'Caméra', propName = 'prop_pap_camera_01' }
        } 
    }
}

-- Fonction utilitaire pour trouver le label
local function GetLabelFromModel(modelHashOrName)
    local hash = (type(modelHashOrName) == 'number') and modelHashOrName or GetHashKey(modelHashOrName)
    for _, category in ipairs(PropsCatalog) do
        for _, item in ipairs(category.items) do
            if GetHashKey(item.propName) == hash then
                return item.label
            end
        end
    end
    return (type(modelHashOrName) == 'string') and modelHashOrName or "Objet inconnu"
end

-- Fonction pour charger un modèle
local function LoadModel(model)
    local modelHash = (type(model) == 'number') and model or GetHashKey(model)
    if not IsModelInCdimage(modelHash) then return false end
    
    RequestModel(modelHash)
    local timeout = 0
    while not HasModelLoaded(modelHash) and timeout < 500 do
        Citizen.Wait(10)
        timeout = timeout + 1
    end
    return HasModelLoaded(modelHash)
end

-- Fonction pour ouvrir le navigateur d'objets (Tablette)
local function OpenObjectsBrowser()
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "openObjectsBrowser",
        url = "https://gtahash.ru/"
    })
end

-- Callback pour fermer le NUI
RegisterNUICallback('closeObjectsBrowser', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

-- --- Gestion des Events Serveur ---

-- Fonction interne pour spawner un prop reçu du serveur
local function SpawnServerProp(data)
    if not data or not data.id then return end
    
    -- Si déjà existant, ne rien faire (ou mettre à jour ?)
    if propsDB[data.id] and DoesEntityExist(propsDB[data.id].entity) then
        return
    end

    if LoadModel(data.model) then
        local obj = CreateObject(GetHashKey(data.model), data.x, data.y, data.z, false, false, false) -- false, false, false car géré par le script, pas besoin de network sync auto si on le gère nous même ou si c'est static
        -- NOTE: Si on veut que ce soit networked pour que les autres le voient sans script, il faut true, true.
        -- Mais ici le serveur envoie spawnAll à tout le monde. Donc on peut créer en local pour chacun.
        -- Cependant, si on veut utiliser Gizmo qui requiert souvent une entité networked ou locale...
        -- Le script serveur propsserver semble conçu pour synchroniser via events. Donc créons en local pour chaque client.
        -- MAIS: si c'est local, Gizmo va fonctionner ? Oui, Gizmo marche sur local.
        
        -- Correction: Pour éviter des soucis de synchro complexes, on va créer en LOCAL sur chaque client.
        -- Le serveur est la source de vérité.
        
        FreezeEntityPosition(obj, true)
        SetEntityRotation(obj, data.rx, data.ry, data.rz, 2, true)
        
        propsDB[data.id] = {
            entity = obj,
            data = data
        }
    end
end

RegisterNetEvent('props:spawnAll')
AddEventHandler('props:spawnAll', function(allProps)
    for _, data in ipairs(allProps) do
        SpawnServerProp(data)
    end
    RefreshMyPropsList()
end)

RegisterNetEvent('props:spawnOne')
AddEventHandler('props:spawnOne', function(data)
    SpawnServerProp(data)
    RefreshMyPropsList()
end)

RegisterNetEvent('props:deleted')
AddEventHandler('props:deleted', function(dbId)
    if propsDB[dbId] then
        if DoesEntityExist(propsDB[dbId].entity) then
            DeleteEntity(propsDB[dbId].entity)
        end
        propsDB[dbId] = nil
        RefreshMyPropsList()
    end
end)

RegisterNetEvent('props:updated')
AddEventHandler('props:updated', function(data)
    local dbId = data.id
    if propsDB[dbId] and DoesEntityExist(propsDB[dbId].entity) then
        local entity = propsDB[dbId].entity
        SetEntityCoords(entity, data.x, data.y, data.z, false, false, false, false)
        SetEntityRotation(entity, data.rx, data.ry, data.rz, 2, true)
        -- Update stored data
        propsDB[dbId].data = data
    else
        -- Si on ne l'a pas (ex: distance ?), on le spawn
        SpawnServerProp(data)
    end
end)


-- --- Fonctions Client ---

function RefreshMyPropsList()
    userProps = {}
    if not myIdentifier then return end
    
    for dbId, info in pairs(propsDB) do
        if info.data.owner == myIdentifier then
            table.insert(userProps, {
                id = dbId, -- ID Base de données
                entity = info.entity,
                label = GetLabelFromModel(info.data.model),
                model = info.data.model,
                data = info.data
            })
        end
    end
end

local function SpawnProp(propName, label)
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local forward = GetEntityForwardVector(playerPed)
    local spawnCoords = coords + forward * 1.5
    local heading = GetEntityHeading(playerPed)

    -- On envoie direct au serveur pour sauvegarde.
    -- Le serveur nous renverra props:spawnOne (et aux autres).
    -- Pour feedback immédiat, on pourrait créer un fantôme, mais attendons le serveur (rapide).
    
    local data = {
        model = propName,
        coords = spawnCoords,
        rot = { x = 0.0, y = 0.0, z = heading } -- Rotation par défaut
    }
    
    TriggerServerEvent('props:save', data)
    ESX.ShowNotification("~g~Demande de création envoyée...")
end

-- --- Menu RageUI ---

local RMenu = {}
RMenu.Main = RageUI.CreateMenu("Props", "Menu des objets")
RMenu.List = RageUI.CreateSubMenu(RMenu.Main, "Catégories", "Liste des catégories")
RMenu.Items = RageUI.CreateSubMenu(RMenu.List, "Objets", "Sélectionnez un objet")
RMenu.MyProps = RageUI.CreateSubMenu(RMenu.Main, "Mes Props", "Liste de vos objets posés")
RMenu.MyPropsAction = RageUI.CreateSubMenu(RMenu.MyProps, "Actions", "Options de l'objet")

local currentCategory = nil
local selectedProp = nil

local function OpenPropsMenu()
    RageUI.Visible(RMenu.Main, not RageUI.Visible(RMenu.Main))
end

RegisterNetEvent('props:openMenu')
AddEventHandler('props:openMenu', function()
    OpenPropsMenu()
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        RageUI.IsVisible(RMenu.Main, function()
            RageUI.Button('📦 Mes Props', 'Gérer les objets que vous avez posés', { RightLabel = "→" }, true, {
                onSelected = function()
                    RefreshMyPropsList() -- Rafraîchir à l'ouverture
                end
            }, RMenu.MyProps)
            
            RageUI.Button('📁 Catalogue d\'objets', 'Parcourir la liste des objets disponibles', { RightLabel = "→" }, true, {
                onSelected = function() end
            }, RMenu.List)

            RageUI.Button('🌐 Navigateur d\'objets', 'Rechercher des objets sur internet', { RightLabel = "→" }, true, {
                onSelected = function()
                    OpenObjectsBrowser()
                end
            })

            RageUI.Button('⌨️ Saisir un modèle', 'Entrez le nom d\'un modèle pour le faire apparaître', { RightLabel = "→" }, true, {
                onSelected = function()
                    local modelName = exports["input"]:ShowSync("Entrez le nom du modèle :", true, 50, "small_text")
                    if modelName and modelName ~= "" then
                        SpawnProp(modelName, modelName)
                    end
                end
            })
            
            RageUI.Button('🗑️ Tout supprimer (Mes props)', 'Supprimer tous vos objets', { RightLabel = "⚠️" }, true, {
                 onSelected = function()
                    TriggerServerEvent('props:deleteAllMine')
                 end
            })
        end)

        RageUI.IsVisible(RMenu.List, function()
            for _, category in ipairs(PropsCatalog) do
                if not category.requiredJob or category.requiredJob == playerJob then
                    RageUI.Button(category.label, nil, { RightLabel = "→" }, true, {
                        onSelected = function()
                            currentCategory = category
                        end
                    }, RMenu.Items)
                end
            end
        end)

        RageUI.IsVisible(RMenu.Items, function()
            if currentCategory then
                for _, item in ipairs(currentCategory.items) do
                    local label = item.label or item.propName or item
                    local propName = item.propName or item
                    
                    RageUI.Button(label, nil, { RightLabel = "Poser" }, true, {
                        onSelected = function()
                            SpawnProp(propName, label)
                        end
                    })
                end
            end
        end)

        RageUI.IsVisible(RMenu.MyProps, function()
            if #userProps == 0 then
                RageUI.Separator("Aucun objet posé.")
            else
                RageUI.Separator("↓ Vos objets (" .. #userProps .. ") ↓")
                for i, prop in ipairs(userProps) do
                    local coordsDesc = string.format("Pos: %.1f, %.1f, %.1f", prop.data.x, prop.data.y, prop.data.z)
                    RageUI.Button("ID: " .. prop.id .. " - " .. prop.label, coordsDesc, { RightLabel = "→" }, true, {
                        onActive = function()
                            if DoesEntityExist(prop.entity) then
                                local coords = GetEntityCoords(prop.entity)
                                DrawMarker(0, coords.x, coords.y, coords.z + 1.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 255, 0, 0, 150, false, true, 2, nil, nil, false)
                            end
                        end,
                        onSelected = function()
                            selectedProp = prop
                        end
                    }, RMenu.MyPropsAction)
                end
            end
        end)

        RageUI.IsVisible(RMenu.MyPropsAction, function()
            if selectedProp then
                RageUI.Separator("Objet ID: " .. selectedProp.id)
                
                RageUI.Button("Déplacer (Gizmo)", "Déplacer l'objet avec le Gizmo", { RightLabel = "→" }, true, {
                    onSelected = function()
                        if DoesEntityExist(selectedProp.entity) then
                            local playerPed = PlayerPedId()
                            local playerCoords = GetEntityCoords(playerPed)
                            local propCoords = GetEntityCoords(selectedProp.entity)
                            local dist = #(playerCoords - propCoords)

                            if dist > 3.0 then
                                ESX.ShowNotification("~r~Vous êtes trop loin du props.")
                            else
                                if exports["object_gizmo"] then
                                    local result = exports["object_gizmo"]:useGizmo(selectedProp.entity)
                                    if result then -- Gizmo peut retourner true si succès ou une table
                                        -- Récupérer nouvelle position
                                        local newCoords = GetEntityCoords(selectedProp.entity)
                                        local newRot = GetEntityRotation(selectedProp.entity, 2)
                                        
                                        -- Envoyer update au serveur
                                        TriggerServerEvent('props:update', {
                                            id = selectedProp.id,
                                            coords = newCoords,
                                            rot = newRot
                                        })
                                    end
                                else
                                    ESX.ShowNotification("~r~Erreur: object_gizmo manquant.")
                                end
                            end
                        else
                            ESX.ShowNotification("~r~L'entité n'existe plus.")
                        end
                    end
                })
        
                RageUI.Button("Supprimer", "Supprimer définitivement l'objet", { RightLabel = "🗑️" }, true, {
                     onSelected = function()
                        exports['fb_ui']:displayPrompt("Prop", "Supprimer cet objet ?", false, {
                            {
                                text = 'Confirmer',
                                style = { color = 'green', active = true, icon = 'confirm' },
                                cb = function()
                                    TriggerServerEvent('props:delete', selectedProp.id)
                                    RageUI.GoBack()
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
    end
end)

-- Au chargement (si reload script)
Citizen.CreateThread(function()
    if ESX and ESX.IsPlayerLoaded() then
        TriggerServerEvent('props:getMyIdentifier')
        TriggerServerEvent('props:loadAll')
    end
end)
