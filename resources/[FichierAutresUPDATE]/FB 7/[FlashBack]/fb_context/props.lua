local ESX = ESX or exports['es_extended']:getSharedObject()

local Props = {}
local placedProps = {}       -- [id] = { entity = entity, data = row }
local preview = nil
local placing = false
local currentModelName = nil
local currentModelHash = nil

-- Variables globales pour la prévisualisation visuelle
local currentPropHologram = nil
local propPreviewActive = false
local lastSelectedPropHash = nil
local propPreviewRotation = 0.0

local function LoadModel(model)
    local hash = (type(model) == 'string') and GetHashKey(model) or model
    if not IsModelValid(hash) then return false end
    if not HasModelLoaded(hash) then
        RequestModel(hash)
        local timeout = GetGameTimer() + 5000
        while not HasModelLoaded(hash) and GetGameTimer() < timeout do
            Wait(10)
        end
    end
    return HasModelLoaded(hash) and hash or false
end

local function FreeModel(hash)
    if hash and type(hash) == 'number' and HasModelLoaded(hash) then
        SetModelAsNoLongerNeeded(hash)
    end
end

-- Fonction pour créer une prévisualisation visuelle du prop
function spawnPropPreview(propName)
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local forwardOffset = 3.0
    local forwardVec = GetEntityForwardVector(playerPed)
    local spawnCoords = vector3(coords.x + forwardVec.x * forwardOffset, coords.y + forwardVec.y * forwardOffset, coords.z)

    local hash = LoadModel(propName)
    if not hash then
        ESX.ShowNotification('~r~Modèle introuvable: ' .. tostring(propName))
        return
    end

    -- Supprimer l'ancien hologramme s'il existe
    if currentPropHologram and DoesEntityExist(currentPropHologram) then
        DeleteEntity(currentPropHologram)
        currentPropHologram = nil
    end

    -- Créer le nouvel hologramme
    currentPropHologram = CreateObjectNoOffset(hash, spawnCoords.x, spawnCoords.y, spawnCoords.z, false, false, false)
    if DoesEntityExist(currentPropHologram) then
        -- Configuration de l'hologramme
        SetEntityAlpha(currentPropHologram, 150, false)
        FreezeEntityPosition(currentPropHologram, true)
        SetEntityCollision(currentPropHologram, false, false)
        SetEntityAsMissionEntity(currentPropHologram, true, true)
        
        -- Positionner correctement l'hologramme
        SetEntityCoords(currentPropHologram, spawnCoords.x, spawnCoords.y, spawnCoords.z, false, false, false, true)
        SetEntityRotation(currentPropHologram, 0.0, 0.0, propPreviewRotation, 2, true)
        
        propPreviewActive = true
        lastSelectedPropHash = hash
    else
        ESX.ShowNotification("~r~Impossible de créer l'aperçu du prop.")
        FreeModel(hash)
        return
    end
end

-- Fonction pour supprimer l'hologramme de prévisualisation
function deletePropHologram()
    if currentPropHologram then
        if DoesEntityExist(currentPropHologram) then
            SetEntityCollision(currentPropHologram, false, false)
            SetEntityAlpha(currentPropHologram, 0, false)
            SetEntityAsMissionEntity(currentPropHologram, true, true)
            DeleteObject(currentPropHologram)
            if DoesEntityExist(currentPropHologram) then
                DeleteEntity(currentPropHologram)
            end
        end
        currentPropHologram = nil
        propPreviewActive = false
        lastSelectedPropHash = nil
        propPreviewRotation = 0.0
    end
end

-- Thread pour gérer la rotation de l'hologramme avec Q/E
CreateThread(function()
    while true do
        Wait(0)
        if propPreviewActive and currentPropHologram and DoesEntityExist(currentPropHologram) then
            -- Rotation avec Q et E
            if IsControlPressed(0, 44) then -- Q
                propPreviewRotation = propPreviewRotation - 2.0
                if propPreviewRotation < 0.0 then
                    propPreviewRotation = propPreviewRotation + 360.0
                end
                SetEntityRotation(currentPropHologram, 0.0, 0.0, propPreviewRotation, 2, true)
            elseif IsControlPressed(0, 38) then -- E
                propPreviewRotation = propPreviewRotation + 2.0
                if propPreviewRotation >= 360.0 then
                    propPreviewRotation = propPreviewRotation - 360.0
                end
                SetEntityRotation(currentPropHologram, 0.0, 0.0, propPreviewRotation, 2, true)
            end
            
            -- Afficher les instructions
            BeginTextCommandDisplayHelp('STRING')
            AddTextComponentSubstringPlayerName('Q/E pour faire tourner la prévisualisation')
            EndTextCommandDisplayHelp(0, false, false, -1)
        else
            Wait(500)
        end
    end
end)

local function SpawnPersistentProp(row)
    -- row: { id, owner, model, x, y, z, rx, ry, rz }
    local hash = LoadModel(row.model)
    if not hash then return end
    local obj = CreateObjectNoOffset(hash, row.x + 0.0, row.y + 0.0, row.z + 0.0, false, false, false)
    if DoesEntityExist(obj) then
        SetEntityRotation(obj, row.rx + 0.0, row.ry + 0.0, row.rz + 0.0, 2, true)
        FreezeEntityPosition(obj, true)
        SetEntityAsMissionEntity(obj, true, true)
        placedProps[row.id] = { entity = obj, data = row }
    else
        FreeModel(hash)
    end
end

local function DespawnPropById(id)
    local entry = placedProps[id]
    if entry and DoesEntityExist(entry.entity) then
        DeleteObject(entry.entity)
    end
    placedProps[id] = nil
end

local function RaycastFromCamera(distance)
    local camRot = GetGameplayCamRot(2)
    local camPos = GetGameplayCamCoord()
    local direction = RotationToDirection(camRot)
    local dest = vector3(camPos.x + direction.x * distance, camPos.y + direction.y * distance, camPos.z + direction.z * distance)
    local handle = StartShapeTestRay(camPos.x, camPos.y, camPos.z, dest.x, dest.y, dest.z, -1, -1, 0)
    local retval, hit, endCoords, surfaceNormal, entityHit = GetShapeTestResult(handle)
    return hit == 1, endCoords, surfaceNormal, entityHit
end

function RotationToDirection(rot)
    local z = math.rad(rot.z)
    local x = math.rad(rot.x)
    local num = math.abs(math.cos(x))
    return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

local function FindAimedPersistentProp(maxDistance)
    local hit, hitCoords, _, entityHit = RaycastFromCamera(maxDistance or 15.0)
    local targetEntity = nil
    local foundId = nil
    if hit and entityHit and DoesEntityExist(entityHit) then
        if GetEntityType(entityHit) == 3 then
            targetEntity = entityHit
            for id, entry in pairs(placedProps) do
                if entry.entity == targetEntity then
                    foundId = id
                    return foundId, entry
                end
            end
        end
    end
    if hit and hitCoords then
        local bestId, bestDist
        for id, entry in pairs(placedProps) do
            if entry.entity and DoesEntityExist(entry.entity) then
                local dist = #(GetEntityCoords(entry.entity) - hitCoords)
                if not bestDist or dist < bestDist then
                    bestId, bestDist = id, dist
                end
            end
        end
        if bestId and bestDist and bestDist <= 2.5 then
            return bestId, placedProps[bestId]
        end
    end
    return nil, nil
end

local function CloneAimedProp(direction)
    local id, entry = FindAimedPersistentProp(15.0)
    if not id or not entry or not DoesEntityExist(entry.entity) then
        ESX.ShowNotification('~r~Visez un prop persistant.')
        return
    end
    local modelName = (entry.data and entry.data.model) or nil
    if not modelName then
        ESX.ShowNotification('~r~Modèle introuvable pour clonage.')
        return
    end
    local hash = GetEntityModel(entry.entity)
    local minDim, maxDim = GetModelDimensions(hash)
    local sizeX = (maxDim.x - minDim.x)
    local sizeY = (maxDim.y - minDim.y)
    local sizeZ = (maxDim.z - minDim.z)
    local pad = 0.05
    local heading = GetEntityHeading(entry.entity) or 0.0
    local h = math.rad(heading)
    local forward = vector3(-math.sin(h), math.cos(h), 0.0)
    local right = vector3(math.cos(h), math.sin(h), 0.0)
    local up = vector3(0.0, 0.0, 1.0)
    local pos = GetEntityCoords(entry.entity)
    if direction == 'right' then
        pos = pos + (right * (sizeX + pad))
    elseif direction == 'left' then
        pos = pos - (right * (sizeX + pad))
    elseif direction == 'front' then
        pos = pos + (forward * (sizeY + pad))
    elseif direction == 'back' then
        pos = pos - (forward * (sizeY + pad))
    elseif direction == 'up' then
        pos = pos + (up * (sizeZ + pad))
    elseif direction == 'down' then
        pos = pos - (up * (sizeZ + pad))
    end
    local rx, ry, rz = table.unpack(GetEntityRotation(entry.entity, 2))
    TriggerServerEvent('props:save', { model = modelName, coords = { x = pos.x, y = pos.y, z = pos.z }, rot = { x = rx, y = ry, z = rz } })
    ESX.ShowNotification('~g~Prop cloné.')
end

local function StartPlacement()
    placing = true
    deletePropHologram()
    CreateThread(function()
        local heading = 0.0
        local offset = 5.0
        local iterations = 0
        local maxIterations = 10000
        while placing and preview and DoesEntityExist(preview) do
            iterations = iterations + 1
            if iterations > maxIterations then
                print("[PROPS] Thread protection: Breaking infinite loop after " .. maxIterations .. " iterations")
                if preview and DoesEntityExist(preview) then
                    DeleteObject(preview)
                    preview = nil
                end
                placing = false
                break
            end
            Wait(0)
            local hit, coords = RaycastFromCamera(10.0)
            local pos = coords
            if not hit then
                local ped = PlayerPedId()
                local pcoords = GetEntityCoords(ped)
                local forward = GetEntityForwardVector(ped)
                pos = pcoords + (forward * offset)
            end
            SetEntityCoordsNoOffset(preview, pos.x, pos.y, pos.z, true, true, true)
            SetEntityHeading(preview, heading)
            PlaceObjectOnGroundProperly(preview)
            SetEntityAlpha(preview, 160, false)
            SetEntityCollision(preview, false, false)

            if IsControlPressed(0, 44) then
                heading = heading - 1.5
            elseif IsControlPressed(0, 38) then 
                heading = heading + 1.5
            end
            if IsControlJustPressed(0, 191) then 
                local x, y, z = table.unpack(GetEntityCoords(preview))
                local rx, ry, rz = table.unpack(GetEntityRotation(preview, 2))
                local payload = {
                    model = currentModelName,
                    coords = { x = x, y = y, z = z },
                    rot = { x = rx, y = ry, z = rz }
                }
                DeleteObject(preview)
                preview = nil
                placing = false
                deletePropHologram()
                TriggerServerEvent('props:save', payload)
                ESX.ShowNotification('~g~Prop enregistré. Synchronisation...')
            elseif IsControlJustPressed(0, 194) then
                DeleteObject(preview)
                preview = nil
                placing = false
                deletePropHologram()
                ESX.ShowNotification('~r~Placement annulé')
            end

            BeginTextCommandDisplayHelp('STRING')
            AddTextComponentSubstringPlayerName('Entrée ~INPUT_FRONTEND_ACCEPT~ pour placer | Retour ~INPUT_FRONTEND_CANCEL~ pour annuler | Q/E pour tourner')
            EndTextCommandDisplayHelp(0, false, false, -1)
        end
        if preview and DoesEntityExist(preview) then
            DeleteObject(preview)
            preview = nil
        end
        deletePropHologram()
        FreeModel(currentModelHash)
        currentModelHash = nil
        currentModelName = nil
    end)
end

-- Fonctions pour le navigateur d'objets
local objectsBrowserOpen = false

local function OpenObjectsBrowser()
    if objectsBrowserOpen then return end
    objectsBrowserOpen = true
    
    -- Ouvrir l'interface NUI avec l'URL directement dans l'iframe
    ESX.ShowNotification('~b~Ouverture du navigateur d\'objets GTA V...')
    
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'openURL',
        url = 'https://forge.plebmasters.de/objects'
    })
end

local function CloseObjectsBrowser()
    if not objectsBrowserOpen then return end
    objectsBrowserOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        type = 'closeObjectsBrowser'
    })
end

-- Callback NUI pour fermer le navigateur
RegisterNUICallback('closeObjectsBrowser', function(data, cb)
    CloseObjectsBrowser()
    cb('ok')
end)

local function OpenPropsSelection()
    if not RMenu or not RageUI or not (RMenu.Get and RageUI.CreateMenu) then
        ESX.ShowNotification('~r~Interface RageUI indisponible pour les props.')
        return
    end
    local PropsCatalog = {
        { label = 'Construction', items = {
            'prop_barrier_work05', 'prop_barrier_work06a', 'prop_worklight_03a', 'prop_roadcone02a', 'prop_roadcone02b', 'prop_generator_01a', 'prop_tool_box_02', 'prop_tool_broom', 'prop_tool_crowbar', 'prop_tool_shovel'
        } },
        { label = 'Signalisation', items = {
            'prop_sign_road_01a', 'prop_sign_road_03a', 'prop_sign_road_04a', 'prop_barrier_work01a', 'prop_roadpole_01a', 'prop_traffic_01a'
        } },
        { label = 'Mobilier', items = {
            'prop_chair_01a', 'prop_table_03b', 'prop_bin_01a', 'prop_bench_01a', 'prop_tv_03', 'prop_sofa_02', 'prop_ld_loveseat', 'prop_cabinet_01', 'prop_laptop_01a'
        } },
        { label = 'Décor', items = {
            'prop_pallet_pile_01', 'prop_crate_11e', 'prop_barrel_02a', 'prop_plant_int_01b', 'prop_fncsec_01', 'prop_bollard_02a', 'prop_streetlight_01'
        } },
        { label = 'Extérieur', items = {
            'prop_bench_01a', 'prop_fountain1', 'prop_bin_05a', 'prop_picnictable_01', 'prop_table_03b'
        } },
        { label = '🪑 Chaises', items = {
            'sf_prop_sf_chair_stool_08a', 'apa_mpa6_din_chair_04', 'v_res_m_armchair', 'prop_off_chair_05', 'ex_office_03c_recepchair_1',
            'v_res_trev_framechair', 'xm3_prop_xm3_folding_chair_01a', 'apa_mp_h_din_chair_08', 'prop_rock_chair_01', 'v_ret_fh_chair01',
            'apa_mp_h_stn_chairarm_12', 'v_58_soloff_gchair', 'v_ind_ss_chair2', 'sum_mp_h_yacht_strip_chair_01', 'v_res_m_dinechair',
            'xm_prop_x17_avengerchair', 'v_res_m_dinechair', 'prop_armchair_01', 'ch_prop_casino_chair_01c', 'hei_prop_heist_off_chair'
        } },
        { label = '🎨 Décorations', items = {
            'prop_globe_02', 'prop_bust_02', 'prop_plant_int_01a', 'prop_candle_02', 'prop_rug_02'
        } },
        { label = '📏 Tables', items = {
            'prop_table_01', 'tr_int1_plan_table03', 'prop_table_01a', 'prop_table_02', 'prop_antique_table_01'
        } },
        { label = '📺 Électronique', items = {
            'prop_monitor_02b', 'prop_tv_01', 'prop_amp_02', 'prop_speaker_02', 'prop_cctv_cam_02'
        } },
        { label = '🛏️ Lits', items = {
            'prop_bed_military_01', 'prop_bunk_bed_01', 'prop_bed_iron_01', 'prop_airbed_01'
        } },
        { label = '🛋️ Canapés', items = {
            'v_res_tre_sofa_mess_b', 'sf_prop_sf_sofa_chefield_02a', 'h4_prop_h4_couch_01a', 'prop_couch_lg_08'
        } },
        { label = '🌱 Plantes', items = {
            'prop_bonsai_02', 'prop_fern_02', 'prop_cactus_02', 'prop_bush_02', 'prop_hanging_plant_02'
        } },
        { label = '💎 Précieux', items = {
            'prop_crown_02', 'prop_emerald_01', 'prop_necklace_02', 'prop_gold_sack_02', 'prop_jewel_box_02'
        } },
        { label = '💊 Drogues', items = {
            'p_amb_joint_01', 'prop_cs_meth_pipe', 'xm3_prop_xm3_bag_weed_01a', 'sf_prop_sf_weed_bigbag_01a', 'xm3_prop_xm3_lsd_hplate_01a'
        } },
        { label = '🍴 Nourritures et boissons', items = {
            'prop_food_burger_02', 'prop_tea_cup_02', 'prop_fruit_crate_02', 'prop_pizza_box_02', 'prop_soda_can_02'
        } },
        { label = '💡 Lumières', items = {
            'prop_xmas_light_02', 'prop_spotlight_02', 'prop_lamp_03', 'prop_wall_lamp_02', 'prop_chandelier_03'
        } },
        { label = '🍳 Cuisine', items = {
            'prop_knife_02', 'prop_kettle_02', 'prop_fryingpan_02', 'prop_blender_02', 'prop_cutting_board_02'
        } },
        { label = '🚿 Salle de bain', items = {
            'prop_towel_02', 'prop_hairdryer_02', 'prop_sink_03', 'prop_soap_02'
        } },
        { label = '🚗 Véhicules', items = {
            { label = 'Avion jouet', propName = 'prop_airplane_toy_02' },
            { label = 'Trotinette', propName = 'prop_scooter_02' },
            { label = 'Quad', propName = 'prop_atv_02' },
            { label = 'Pneu', propName = 'prop_wheel_tyre_02' }
        } },
        { label = '🛠️ Outils', items = {
            { label = 'Boîte de clous', propName = 'prop_nail_box_02' },
            { label = 'Clé plate', propName = 'prop_spanner_02' },
            { label = 'Rouleau de peinture', propName = 'prop_paint_roller_02' },
            { label = 'Caisse de matériaux', propName = 'prop_material_box_02' }
        } },
        { label = '🎲 Jeux et Loisirs', items = {
            { label = 'Skateboard', propName = 'prop_skateboard_02' },
            { label = 'Ballon de football', propName = 'prop_soccer_ball_02' },
            { label = 'Arcade rétro', propName = 'prop_arcade_machine_02' },
            { label = 'Caisse à jouets', propName = 'prop_toy_box_02' }
        } },
        { label = '🔧 Accessoires', items = {
            { label = 'Valise', propName = 'prop_briefcase_02' },
            { label = 'Chaise pliante', propName = 'prop_fold_chair_02' },
            { label = 'Étagère métallique', propName = 'prop_metal_shelf_02' },
            { label = 'Poubelle', propName = 'prop_bin_02' }
        } },
        { label = '🔨 Construction', items = {
            { label = 'Panneau de chantier', propName = 'prop_construction_sign_02' },
            { label = 'Bétonnière', propName = 'prop_concrete_mixer_02' },
            { label = 'Scaffolding', propName = 'prop_scaffold_02' },
            { label = 'Barrière de sécurité', propName = 'prop_construction_barrier_02' }
        } },
        { label = 'LSPD', requiredJob = (Config and Config.PoliceJob) or 'police', items = {
            'p_ld_stinger_s',
            'prop_police_id_board',
            'prop_roadcone02a',
            'prop_barrier_work06a'
        } },
        { label = 'EMS', requiredJob = (Config and Config.AmbulanceJob) or 'ambulance', items = {
            'prop_wheelchair_01',
            'prop_ld_health_pack',
            'v_med_bed1',
            'v_med_bed2'
        } },
    }

    local requiredByModel = {}
    for _, cat in ipairs(PropsCatalog) do
        if cat.requiredJob then
            for _, mdl in ipairs(cat.items) do
                local name = (type(mdl) == 'table') and mdl.propName or mdl
                requiredByModel[name] = cat.requiredJob
            end
        end
    end

    local function playerJobName()
        local pd = ESX.GetPlayerData() or {}
        return (pd.job and pd.job.name) or 'unemployed'
    end

    local function isModelAllowed(mdl)
        local r = requiredByModel[mdl]
        return (not r) or (playerJobName() == r)
    end

    local function flattenAndSort(catalog, includeCatFn)
        local all, seen = {}, {}
        for _, cat in ipairs(catalog) do
            if (not includeCatFn) or includeCatFn(cat) then
                for _, mdl in ipairs(cat.items) do
                    local name = (type(mdl) == 'table') and mdl.propName or mdl
                    if type(name) == 'string' and not seen[name] then
                        table.insert(all, name)
                        seen[name] = true
                    end
                end
            end
        end
        table.sort(all)
        return all
    end

    local function loadRecents()
        local s = GetResourceKvpString('ex_props_recents')
        local t = {}
        if s and s ~= '' then
            for mdl in string.gmatch(s, '([^,]+)') do
                table.insert(t, mdl)
            end
        end
        return t
    end

    local function saveRecents(t)
        SetResourceKvp('ex_props_recents', table.concat(t, ','))
    end

    local recents = loadRecents()
    local function addRecent(mdl)
        if not mdl or mdl == '' then return end
        for i = #recents, 1, -1 do
            if recents[i] == mdl then table.remove(recents, i) end
        end
        table.insert(recents, 1, mdl)
        local MAX = 12
        while #recents > MAX do table.remove(recents) end
        saveRecents(recents)
    end

    local AllModelsAZ = flattenAndSort(PropsCatalog, function(cat)
        return (not cat.requiredJob) or (playerJobName() == cat.requiredJob)
    end)
    
    if not RMenu:Get('props_place', 'main') then
        local mainMenu = RageUI.CreateMenu('Props', 'Sélection du prop')
        local catMenu = RageUI.CreateSubMenu(mainMenu, 'Catégorie', 'Choisir un prop')
        mainMenu.Closed = function() 
            deletePropHologram() -- Nettoyer l'hologramme quand le menu se ferme
        end
        catMenu.Closed = function() 
            deletePropHologram() -- Nettoyer l'hologramme quand le menu se ferme
        end
        RMenu.Add('props_place', 'main', mainMenu)
        RMenu.Add('props_place', 'category', catMenu)
    end

    local main = RMenu:Get('props_place', 'main')
    local category = RMenu:Get('props_place', 'category')
    local currentCat = nil

    -- Fermer proprement tout menu RageUI actuellement ouvert pour éviter
    -- l'accès concurrent à RageUI.CurrentMenu lors de l'ouverture du menu props
    RageUI.CloseAll()

    -- Afficher le menu principal des props
    RageUI.Visible(main, true)

    CreateThread(function()
        while RageUI.Visible(main) or RageUI.Visible(category) do
            Wait(0)

            RageUI.IsVisible(main, function()
                RageUI.Button('🔍 Navigateur d\'objets GTA V', 'Ouvrir le navigateur web pour rechercher des objets.', {RightLabel = '→'}, true, {
                    onSelected = function()
                        OpenObjectsBrowser()
                    end
                })
                
                RageUI.Separator('~b~Placement manuel')
                
                RageUI.Button('Rechercher par nom (custom)', 'Entrer manuellement le nom du modèle GTA (prop).', {}, true, {
                    onSelected = function()
                        local mdl = exports["input"]:ShowSync("Nom du prop (model)", true, 60, "small_text")
                        if mdl and mdl ~= '' then
                            if not isModelAllowed(mdl) then
                                ESX.ShowNotification(('~r~Accès réservé au job ~y~%s'):format(requiredByModel[mdl] or '?'))
                                return
                            end
                            local hash = LoadModel(mdl)
                            if not hash then
                                ESX.ShowNotification('~r~Modèle introuvable ou invalide')
                                return
                            end
                            currentModelName = mdl
                            currentModelHash = hash
                            local ped = PlayerPedId()
                            local pcoords = GetEntityCoords(ped)
                            preview = CreateObjectNoOffset(hash, pcoords.x, pcoords.y, pcoords.z, false, false, false)
                            if DoesEntityExist(preview) then
                                SetEntityAlpha(preview, 160, false)
                                SetEntityCollision(preview, false, false)
                                SetEntityAsMissionEntity(preview, true, true)
                                StartPlacement()
                                RageUI.Visible(main, false)
                                addRecent(mdl)
                            else
                                ESX.ShowNotification('~r~Échec de la création du prop')
                                FreeModel(hash)
                            end
                        end
                    end
                })

                -- Récents
                if #recents > 0 then
                    RageUI.Separator('Récents')
                    for _, mdl in ipairs(recents) do
                        local allowed = isModelAllowed(mdl)
                        local desc = allowed and 'Modèle récemment utilisé.' or ('~r~Accès réservé au job ~y~%s'):format(requiredByModel[mdl])
                        RageUI.Button(mdl, desc, {}, allowed, {
                            onActive = function()
                                -- Créer la prévisualisation quand on survole l'élément
                                if allowed and lastSelectedPropHash ~= GetHashKey(mdl) then
                                    spawnPropPreview(mdl)
                                end
                            end,
                            onSelected = function()
                                if not isModelAllowed(mdl) then
                                    ESX.ShowNotification('~r~Accès refusé')
                                    return
                                end
                                local hash = LoadModel(mdl)
                                if not hash then
                                    ESX.ShowNotification('~r~Modèle introuvable ou invalide')
                                    return
                                end
                                currentModelName = mdl
                                currentModelHash = hash
                                local ped = PlayerPedId()
                                local pcoords = GetEntityCoords(ped)
                                preview = CreateObjectNoOffset(hash, pcoords.x, pcoords.y, pcoords.z, false, false, false)
                                if DoesEntityExist(preview) then
                                    SetEntityAlpha(preview, 160, false)
                                    SetEntityCollision(preview, false, false)
                                    SetEntityAsMissionEntity(preview, true, true)
                                    StartPlacement()
                                    RageUI.Visible(main, false)
                                    addRecent(mdl)
                                else
                                    ESX.ShowNotification('~r~Échec de la création du prop')
                                    FreeModel(hash)
                                end
                            end
                        })
                    end
                end
                RageUI.Separator('~b~Clonage du prop visé')
                RageUI.Button('Cloner à droite', 'Visez un prop persistant et cliquez.', {}, true, { onSelected = function() CloneAimedProp('right') end })
                RageUI.Button('Cloner à gauche', 'Visez un prop persistant et cliquez.', {}, true, { onSelected = function() CloneAimedProp('left') end })
                RageUI.Button('Cloner devant', 'Visez un prop persistant et cliquez.', {}, true, { onSelected = function() CloneAimedProp('front') end })
                RageUI.Button('Cloner derrière', 'Visez un prop persistant et cliquez.', {}, true, { onSelected = function() CloneAimedProp('back') end })
                RageUI.Button('Cloner en haut', 'Visez un prop persistant et cliquez.', {}, true, { onSelected = function() CloneAimedProp('up') end })
                RageUI.Button('Cloner en bas', 'Visez un prop persistant et cliquez.', {}, true, { onSelected = function() CloneAimedProp('down') end })
                RageUI.Separator('Catégories')
                
                for _, cat in ipairs(PropsCatalog) do
                    local allowedCat = (not cat.requiredJob) or (playerJobName() == cat.requiredJob)
                    local right = allowedCat and ('(%d) →'):format(#cat.items) or ('(%d) 🔒'):format(#cat.items)
                    local desc = (cat.requiredJob and (not allowedCat)) and ('~r~Accès réservé au job ~y~%s'):format(cat.requiredJob) or nil
                    RageUI.Button(cat.label, desc, {RightLabel = right}, allowedCat, {
                        onSelected = function()
                            currentCat = cat
                        end
                    }, category)
                end
            end)

            RageUI.IsVisible(category, function()
                if not currentCat then return end
                for _, mdl in ipairs(currentCat.items) do
                    local name = (type(mdl) == 'table') and mdl.propName or mdl
                    local label = (type(mdl) == 'table') and mdl.label or name
                    local allowed = isModelAllowed(name)
                    RageUI.Button(label, nil, {}, allowed, {
                        onActive = function()
                            -- Créer la prévisualisation quand on survole l'élément
                            if allowed and lastSelectedPropHash ~= GetHashKey(name) then
                                spawnPropPreview(name)
                            end
                        end,
                        onSelected = function()
                            if not isModelAllowed(name) then
                                ESX.ShowNotification(('~r~Accès réservé au job ~y~%s'):format(requiredByModel[name] or '?'))
                                return
                            end
                            local hash = LoadModel(name)
                            if not hash then
                                ESX.ShowNotification('~r~Modèle introuvable ou invalide')
                                return
                            end
                            currentModelName = name
                            currentModelHash = hash
                            local ped = PlayerPedId()
                            local pcoords = GetEntityCoords(ped)
                            preview = CreateObjectNoOffset(hash, pcoords.x, pcoords.y, pcoords.z, false, false, false)
                            if DoesEntityExist(preview) then
                                SetEntityAlpha(preview, 160, false)
                                SetEntityCollision(preview, false, false)
                                SetEntityAsMissionEntity(preview, true, true)
                                StartPlacement()
                                RageUI.Visible(main, false)
                                RageUI.Visible(category, false)
                                addRecent(name)
                            else
                                ESX.ShowNotification('~r~Échec de la création du prop')
                                FreeModel(hash)
                            end
                        end
                    })
                end
            end)
        end
    end)
end

RegisterNetEvent('props:spawnAll')
AddEventHandler('props:spawnAll', function(rows)
    for id, entry in pairs(placedProps) do
        if DoesEntityExist(entry.entity) then DeleteObject(entry.entity) end
        placedProps[id] = nil
    end
    for _, row in ipairs(rows or {}) do
        SpawnPersistentProp(row)
    end
    ESX.ShowNotification(('~g~%d props chargés'):format(#(rows or {})))
end)

RegisterNetEvent('props:spawnOne')
AddEventHandler('props:spawnOne', function(row)
    if row and row.id then
        if placedProps[row.id] and DoesEntityExist(placedProps[row.id].entity) then
            return
        end
        SpawnPersistentProp(row)
    end
end)

RegisterNetEvent('props:saved')
AddEventHandler('props:saved', function(row)
    if row and row.id then
        if not (placedProps[row.id] and DoesEntityExist(placedProps[row.id].entity)) then
            SpawnPersistentProp(row)
        end
    end
end)

RegisterNetEvent('props:deleted')
AddEventHandler('props:deleted', function(id)
    DespawnPropById(id)
end)

RegisterNetEvent('props:updated')
AddEventHandler('props:updated', function(row)
    if not row or not row.id then return end
    local entry = placedProps[row.id]
    if entry and DoesEntityExist(entry.entity) then
        SetEntityCoordsNoOffset(entry.entity, (row.x or 0.0)+0.0, (row.y or 0.0)+0.0, (row.z or 0.0)+0.0, true, true, true)
        SetEntityRotation(entry.entity, (row.rx or 0.0)+0.0, (row.ry or 0.0)+0.0, (row.rz or 0.0)+0.0, 2, true)
        FreezeEntityPosition(entry.entity, true)
        entry.data = row
    else
        SpawnPersistentProp(row)
    end
end)

RegisterNetEvent('props:useGizmoById')
AddEventHandler('props:useGizmoById', function(id)
    local entry = placedProps[id]
    if not entry or not DoesEntityExist(entry.entity) then
        ESX.ShowNotification('~r~Prop introuvable ou non chargé.')
        return
    end
    if not exports or not exports.object_gizmo or not exports.object_gizmo.useGizmo then
        ESX.ShowNotification('~r~object_gizmo non disponible.')
        return
    end
    FreezeEntityPosition(entry.entity, false)
    exports.object_gizmo:useGizmo(entry.entity)
    local x, y, z = table.unpack(GetEntityCoords(entry.entity))
    local rx, ry, rz = table.unpack(GetEntityRotation(entry.entity, 2))
    FreezeEntityPosition(entry.entity, true)
    TriggerServerEvent('props:update', { id = id, coords = { x = x, y = y, z = z }, rot = { x = rx, y = ry, z = rz } })
end)

-- Prévisualisation de déplacement pour props existants (clone fantôme, validation/annulation)
local function StartPreviewMoveExisting(id, entry)
    if not entry or not entry.entity or (not DoesEntityExist(entry.entity)) then
        ESX.ShowNotification('~r~Prop introuvable ou non chargé.')
        return
    end
    local modelName = (entry.data and entry.data.model) or nil
    local hash = LoadModel(modelName or GetEntityModel(entry.entity))
    if not hash then
        ESX.ShowNotification('~r~Modèle introuvable pour prévisualisation.')
        return
    end
    local sx, sy, sz = table.unpack(GetEntityCoords(entry.entity))
    local srx, sry, srz = table.unpack(GetEntityRotation(entry.entity, 2))
    preview = CreateObjectNoOffset(hash, sx, sy, sz, false, false, false)
    if not DoesEntityExist(preview) then
        FreeModel(hash)
        ESX.ShowNotification('~r~Échec de la création du preview.')
        return
    end
    SetEntityAlpha(preview, 160, false)
    SetEntityCollision(preview, false, false)
    SetEntityAsMissionEntity(preview, true, true)
    SetEntityRotation(preview, srx, sry, srz, 2, true)
    currentModelName = modelName
    currentModelHash = hash

    placing = true
    CreateThread(function()
        local heading = GetEntityHeading(entry.entity) or 0.0
        local offset = 5.0
        while placing and preview and DoesEntityExist(preview) do
            Wait(0)
            local hit, coords = RaycastFromCamera(10.0)
            local pos = coords
            if not hit then
                local ped = PlayerPedId()
                local pcoords = GetEntityCoords(ped)
                local forward = GetEntityForwardVector(ped)
                pos = pcoords + (forward * offset)
            end
            SetEntityCoordsNoOffset(preview, pos.x, pos.y, pos.z, true, true, true)
            SetEntityHeading(preview, heading)
            PlaceObjectOnGroundProperly(preview)
            SetEntityAlpha(preview, 160, false)
            SetEntityCollision(preview, false, false)

            if IsControlPressed(0, 44) then
                heading = heading - 1.5
            elseif IsControlPressed(0, 38) then
                heading = heading + 1.5
            end

            if IsControlJustPressed(0, 191) then -- valider
                local nx, ny, nz = table.unpack(GetEntityCoords(preview))
                local nrx, nry, nrz = table.unpack(GetEntityRotation(preview, 2))
                DeleteObject(preview)
                preview = nil
                placing = false
                FreeModel(currentModelHash)
                currentModelHash = nil
                currentModelName = nil
                FreezeEntityPosition(entry.entity, false)
                SetEntityCoordsNoOffset(entry.entity, nx, ny, nz, true, true, true)
                SetEntityRotation(entry.entity, nrx, nry, nrz, 2, true)
                FreezeEntityPosition(entry.entity, true)
                TriggerServerEvent('props:update', { id = id, coords = { x = nx, y = ny, z = nz }, rot = { x = nrx, y = nry, z = nrz } })
                ESX.ShowNotification('~g~Nouvelle position enregistrée.')
                break
            elseif IsControlJustPressed(0, 194) then -- annuler
                DeleteObject(preview)
                preview = nil
                placing = false
                FreeModel(currentModelHash)
                currentModelHash = nil
                currentModelName = nil
                ESX.ShowNotification('~r~Prévisualisation annulée.')
                break
            end

            BeginTextCommandDisplayHelp('STRING')
            AddTextComponentSubstringPlayerName('Entrée ~INPUT_FRONTEND_ACCEPT~ pour valider | Retour ~INPUT_FRONTEND_CANCEL~ pour annuler | Q/E pour tourner')
            EndTextCommandDisplayHelp(0, false, false, -1)
        end
        if preview and DoesEntityExist(preview) then
            DeleteObject(preview)
            preview = nil
        end
    end)
end

RegisterNetEvent('props:previewMoveById')
AddEventHandler('props:previewMoveById', function(id)
    local entry = placedProps[id]
    if not entry or not DoesEntityExist(entry.entity) then
        ESX.ShowNotification('~r~Prop introuvable ou non chargé.')
        return
    end
    StartPreviewMoveExisting(id, entry)
end)

RegisterNetEvent('props:previewMoveOnAimed')
AddEventHandler('props:previewMoveOnAimed', function()
    local hit, hitCoords, _, entityHit = RaycastFromCamera(15.0)
    local targetEntity = nil
    local foundId = nil

    if hit and entityHit and DoesEntityExist(entityHit) then
        if GetEntityType(entityHit) == 3 then
            targetEntity = entityHit
            for id, entry in pairs(placedProps) do
                if entry.entity == targetEntity then
                    foundId = id
                    break
                end
            end
        end
    end
    if not foundId and hit and hitCoords then
        local bestId, bestDist
        for id, entry in pairs(placedProps) do
            if entry.entity and DoesEntityExist(entry.entity) then
                local dist = #(GetEntityCoords(entry.entity) - hitCoords)
                if not bestDist or dist < bestDist then
                    bestId, bestDist = id, dist
                end
            end
        end
        if bestId and bestDist and bestDist <= 2.5 then
            foundId = bestId
        end
    end

    if not foundId then
        ESX.ShowNotification('~r~Visez un objet persistant (pas un péd ou véhicule).')
        return
    end
    TriggerEvent('props:previewMoveById', foundId)
end)

RegisterNetEvent('props:cloneAimed')
AddEventHandler('props:cloneAimed', function(direction)
    CloneAimedProp(direction)
end)

RegisterNetEvent('props:useGizmoOnAimed')
AddEventHandler('props:useGizmoOnAimed', function()
    local hit, hitCoords, _, entityHit = RaycastFromCamera(15.0)
    local targetEntity = nil
    local foundId = nil

    if hit and entityHit and DoesEntityExist(entityHit) then
        if GetEntityType(entityHit) == 3 then
            targetEntity = entityHit
            for id, entry in pairs(placedProps) do
                if entry.entity == targetEntity then
                    foundId = id
                    break
                end
            end
        end
    end
    if not foundId and hit and hitCoords then
        local bestId, bestDist
        for id, entry in pairs(placedProps) do
            if entry.entity and DoesEntityExist(entry.entity) then
                local dist = #(GetEntityCoords(entry.entity) - hitCoords)
                if not bestDist or dist < bestDist then
                    bestId, bestDist = id, dist
                end
            end
        end
        if bestId and bestDist and bestDist <= 2.5 then
            foundId = bestId
        end
    end

    if not foundId then
        ESX.ShowNotification('~r~Visez un objet persistant (pas un péd ou véhicule).')
        return
    end

    TriggerEvent('props:useGizmoById', foundId)
end)

RegisterNetEvent('props:openMenu')
AddEventHandler('props:openMenu', function()
    CreateThread(function()
        Wait(1500)
        TriggerServerEvent('props:loadAll')
    end)
    -- Décaler l'ouverture à la prochaine frame pour ne pas interrompre
    -- l'exécution du callback onSelected du bouton courant
    CreateThread(function()
        Wait(0)
        OpenPropsSelection()
    end)
end)

-- Afficher les IDs de tous les props persistants
RegisterNetEvent('props:showAllIds')
AddEventHandler('props:showAllIds', function()
    local count = 0
    for id, entry in pairs(placedProps) do
        count = count + 1
        local modelName = (entry and entry.data and entry.data.model) or tostring(GetEntityModel(entry.entity))
        print(string.format('[Props] ID=%s model=%s', tostring(id), tostring(modelName)))
        if count <= 20 then
            ESX.ShowNotification(('Prop ID: ~y~%s~s~ | modèle: ~c~%s'):format(tostring(id), tostring(modelName)))
        end
    end
    if count == 0 then
        ESX.ShowNotification('~r~Aucun prop persistant trouvé.')
    else
        if count > 20 then
            ESX.ShowNotification(('~y~%d props listés. Détails dans la console F8.'):format(count))
        else
            ESX.ShowNotification(('~g~%d props affichés.'):format(count))
        end
    end
end)
