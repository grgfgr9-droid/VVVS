--[[
    Ryzen Craft - Client Principal
    Système d'assemblage d'armes avec détection souris précise et snap magnétique
]]

-- Les modules Detection et Camera sont chargés avant ce fichier (voir fxmanifest)
-- Ils sont disponibles en tant que variables globales

-- État global
local isCrafting = false
local currentRecipe = nil
local currentRecipeKey = nil
local currentTableEntity = nil
local craftObjects = {}
local placementSlots = {}

-- ═══════════════════════════════════════════════════════════════════════════
-- NETTOYAGE
-- ═══════════════════════════════════════════════════════════════════════════

local function CleanupProps()
    for _, entity in ipairs(craftObjects) do
        if entity and DoesEntityExist(entity) then
            SetEntityDrawOutline(entity, false)
            DeleteEntity(entity)
        end
    end
    craftObjects = {}
end

local function CleanupCrafting()
    isCrafting = false
    currentRecipe = nil
    currentRecipeKey = nil
    currentTableEntity = nil
    placementSlots = {}
    
    Camera.Destroy()
    CleanupProps()
    lib.hideTextUI()
    FreezeEntityPosition(cache.ped, false)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- SPAWN DES PROPS DE CRAFT
-- ═══════════════════════════════════════════════════════════════════════════

local function SpawnCraftProps(tableEntity, recipe)
    CleanupProps()
    
    if not recipe or not recipe.items then
        return
    end
    
    local tableHeading = GetEntityHeading(tableEntity)
    local targetHeading = recipe.TargetHeading or tableHeading
    
    -- Layout prédéfini pour les pièces
    local layout = {
        { -0.25, -0.04 },
        { -0.10,  0.10 },
        {  0.05,  0.10 },
        {  0.20, -0.04 },
        {  0.35, -0.04 },
    }
    
    for index, item in ipairs(recipe.items) do
        local modelHash = GetHashKey(item.model)
        
        -- Charger le modèle
        lib.requestModel(item.model, 5000)
        
        if not HasModelLoaded(modelHash) then
            print('[Ryzen_Craft] Impossible de charger le modèle: ' .. item.model)
            goto continue
        end
        
        -- Calculer la position
        local offX = layout[index] and layout[index][1] or (0.20 + (0.07 * (index - 1)))
        local offY = layout[index] and layout[index][2] or (((index % 2) == 0) and 0.08 or -0.08)
        local offZ = (item.zOffset or Config.PropHeight) + 0.12
        
        local worldPos = GetOffsetFromEntityInWorldCoords(tableEntity, offX, offY, offZ)
        
        -- Créer le prop
        local prop = CreateObject(modelHash, worldPos.x, worldPos.y, worldPos.z, false, false, false)
        
        if prop and prop ~= 0 then
            RequestCollisionAtCoord(worldPos.x, worldPos.y, worldPos.z)
            SetEntityHeading(prop, targetHeading)
            SetEntityRotation(prop, -89.0, 0.0, targetHeading, 2)
            SetEntityNoCollisionEntity(prop, tableEntity, false)
            FreezeEntityPosition(prop, true)
            SetEntityInvincible(prop, true)
            SetEntityCanBeDamaged(prop, false)
            SetEntityVisible(prop, true, false)
            SetEntityAlpha(prop, 255, false)
            SetEntityLodDist(prop, 1000)
            SetEntityAsMissionEntity(prop, true, true)
            
            table.insert(craftObjects, prop)
        end
        
        SetModelAsNoLongerNeeded(modelHash)
        
        ::continue::
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- VALIDATION DU CRAFT
-- ═══════════════════════════════════════════════════════════════════════════

local function IsCraftingComplete()
    if not currentRecipe then
        return false
    end
    
    -- Utiliser la validation géométrique quand la recette définit Distances/Heading,
    -- sinon fallback sur la validation par groupe (gérée dans le module Detection).
    local ok = Detection.CheckAllPlacements(craftObjects, currentRecipe)

    if Config.Debug then
        print(('[Ryzen_Craft] Validation géométrique "%s" = %s'):format(
            tostring(currentRecipe.label), ok and 'OK' or 'FAIL'
        ))
    end

    return ok
end

-- ═══════════════════════════════════════════════════════════════════════════
-- BOUCLE DE CRAFT
-- ═══════════════════════════════════════════════════════════════════════════

local function StartCraftingLoop()
    local isDragging = false
    local draggedProp = nil
    local craftAttempts = 0
    local maxAttempts = 3
    local lastPerfectCount = 0
    
    CreateThread(function()
        while isCrafting do
            Wait(0)
            
            -- Désactiver les contrôles
            DisableControlAction(0, 24, true)  -- Attack
            DisableControlAction(0, 25, true)  -- Aim
            DisableControlAction(0, 1, true)   -- LookLeftRight
            DisableControlAction(0, 2, true)   -- LookUpDown
            
            -- Activer le curseur
            SetMouseCursorActiveThisFrame()
            
            -- Gérer le zoom
            Camera.HandleZoom()
            
            -- Dessiner les indicateurs de placement
            Detection.DrawPlacementIndicators(craftObjects, currentRecipe, draggedProp, currentTableEntity)
            
            -- Vérifier et notifier quand une pièce devient bien placée
            local perfectCount, totalCount = Detection.CountPerfectPlacements(craftObjects, currentRecipe)
            if perfectCount > lastPerfectCount then
                PlaySoundFrontend(-1, "PICK_UP_WEAPON", "HUD_FRONTEND_CUSTOM_SOUNDSET", true)
                lastPerfectCount = perfectCount
            elseif perfectCount < lastPerfectCount then
                lastPerfectCount = perfectCount
            end
            
            -- Mettre à jour le texte d'aide avec le compteur
            local statusColor = perfectCount == totalCount and '~g~' or '~o~'
            lib.showTextUI(
                ('[CLIC] Glisser | [ENTRÉE] Valider | [ECHAP] Annuler | [MOLETTE] Zoom\n%sPièces: %d/%d'):format(
                    statusColor, perfectCount, totalCount
                ),
                { position = 'top-center' }
            )
            
            -- Position de la souris
            local mouseX = GetControlNormal(0, 239)
            local mouseY = GetControlNormal(0, 240)
            
            -- Détecter le prop sous la souris
            local hoveredProp = Detection.GetPropUnderMouse(craftObjects, mouseX, mouseY)
            
            -- Fallback : chercher le prop le plus proche de la position monde
            if not hoveredProp and not isDragging then
                local worldPos = Detection.GetMouseWorldPosition(currentTableEntity, Camera.GetYaw(), Config.PropHeight)
                if worldPos then
                    hoveredProp = Detection.GetClosestProp(craftObjects, worldPos, 0.25)
                end
            end
            
            -- Mettre à jour les highlights
            Detection.UpdateHighlights(craftObjects, isDragging and draggedProp or hoveredProp)
            
            -- Gestion du drag & drop
            if IsDisabledControlPressed(0, 24) then -- Clic gauche maintenu
                if not isDragging and hoveredProp then
                    -- Commencer le drag
                    isDragging = true
                    draggedProp = hoveredProp
                    FreezeEntityPosition(draggedProp, false)
                    SetEntityCollision(draggedProp, false, false)
                    if currentTableEntity then
                        SetEntityNoCollisionEntity(draggedProp, currentTableEntity, false)
                    end
                end
            else
                if isDragging and draggedProp then
                    -- Relâcher le prop
                    isDragging = false
                    
                    -- Récupérer la position finale
                    local tableZ = GetEntityCoords(currentTableEntity).z + Config.PropHeight
                    local propCoords = GetEntityCoords(draggedProp)
                    
                    -- S'assurer que le prop reste sur la table
                    if propCoords.z < tableZ + 0.02 then
                        SetEntityCoords(draggedProp, propCoords.x, propCoords.y, tableZ + 0.02, false, false, false, false)
                    end
                    
                    FreezeEntityPosition(draggedProp, true)
                    SetEntityCollision(draggedProp, true, true)
                    SetEntityVisible(draggedProp, true, false)
                    SetEntityAlpha(draggedProp, 255, false)
                    
                    draggedProp = nil
                end
            end
            
            -- Déplacer le prop si en train de drag
            if isDragging and draggedProp and DoesEntityExist(draggedProp) then
                local targetPos = Detection.GetMouseWorldPosition(currentTableEntity, Camera.GetYaw(), Config.PropHeight)
                
                if targetPos then
                    -- Snap magnétique aux slots
                    local snappedPos = Detection.SnapToSlot(targetPos, placementSlots)
                    
                    -- S'assurer que le prop reste au-dessus de la table
                    local tableZ = GetEntityCoords(currentTableEntity).z + Config.PropHeight
                    if snappedPos.z < tableZ + 0.02 then
                        snappedPos = vector3(snappedPos.x, snappedPos.y, tableZ + 0.02)
                    end
                    
                    SetEntityCoords(draggedProp, snappedPos.x, snappedPos.y, snappedPos.z, false, false, false, false)
                    
                    -- Maintenir l'orientation
                    local targetHeading = currentRecipe.TargetHeading or GetEntityHeading(currentTableEntity)
                    SetEntityRotation(draggedProp, -89.0, 0.0, targetHeading, 2)
                    SetEntityVisible(draggedProp, true, false)
                    SetEntityAlpha(draggedProp, 255, false)
                    SetEntityLodDist(draggedProp, 1000)
                end
            end
            
            -- Valider le craft (Entrée)
            if IsControlJustPressed(0, 201) then
                -- Vérifier d'abord pour mettre à jour les pièces déconnectées
                local isComplete = IsCraftingComplete()
                local failReason = Detection.GetLastFailReason()
                
                if isComplete then
                    TriggerServerEvent('ryzen_craft:completeCraft', currentRecipeKey)
                    lib.notify({
                        title = 'Craft réussi',
                        description = currentRecipe.label .. ' assemblé avec succès !',
                        type = 'success',
                        icon = 'check',
                    })
                    CleanupCrafting()
                else
                    craftAttempts = craftAttempts + 1
                    
                    -- Message d'erreur détaillé
                    local errorMsg = 'Vérifiez le placement des pièces'
                    if failReason and failReason ~= "" then
                        errorMsg = failReason
                    end
                    
                    if craftAttempts >= maxAttempts then
                        lib.notify({
                            title = 'Craft échoué',
                            description = 'Trop de tentatives ratées !',
                            type = 'error',
                        })
                        CleanupCrafting()
                    else
                        lib.notify({
                            title = 'Assemblage incorrect',
                            description = ('Tentative %d/%d - %s'):format(craftAttempts, maxAttempts, errorMsg),
                            type = 'warning',
                        })
                        PlaySoundFrontend(-1, "ERROR", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
                    end
                end
            end
            
            -- Annuler (Echap)
            if IsControlJustReleased(0, 200) or IsControlJustReleased(0, 194) then
                lib.notify({
                    title = 'Craft annulé',
                    type = 'warning',
                })
                CleanupCrafting()
                return
            end
        end
    end)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- DÉMARRER LE CRAFT
-- ═══════════════════════════════════════════════════════════════════════════

local function StartCrafting(recipeKey)
    local recipe = Config.Recipes[recipeKey]
    if not recipe then
        lib.notify({ type = 'error', description = 'Recette introuvable' })
        return
    end
    
    -- Trouver la table la plus proche
    local ped = cache.ped
    local pedCoords = GetEntityCoords(ped)
    local nearestDist = 5.0
    local selectedTable = nil
    local tableEntity = nil
    
    for _, loc in ipairs(Config.Locations) do
        local dist = #(pedCoords - loc.coords)
        if dist < nearestDist then
            nearestDist = dist
            selectedTable = loc
        end
    end
    
    if not selectedTable then
        lib.notify({ type = 'error', description = 'Aucune table de craft à proximité' })
        return
    end
    
    -- Trouver l'entité de la table
    tableEntity = GetClosestObjectOfType(
        selectedTable.coords.x, selectedTable.coords.y, selectedTable.coords.z,
        2.0, GetHashKey(selectedTable.prop), false, false, false
    )
    
    if tableEntity == 0 then
        lib.notify({ type = 'error', description = 'Table de craft introuvable' })
        return
    end
    
    -- Initialiser l'état
    isCrafting = true
    currentRecipe = recipe
    currentRecipeKey = recipeKey
    currentTableEntity = tableEntity
    
    -- Freeze le joueur
    FreezeEntityPosition(ped, true)
    
    -- Calculer les slots de placement
    placementSlots = Detection.CalculateSlots(tableEntity, recipe)
    
    -- Enregistrer les slots dans le module Detection pour la validation
    Detection.SetCurrentSlots(placementSlots)
    
    -- Créer la caméra
    Camera.Create(tableEntity, placementSlots)
    
    -- Spawn les props
    SpawnCraftProps(tableEntity, recipe)
    
    -- Démarrer la boucle de craft (l'aide s'affiche dans la boucle)
    StartCraftingLoop()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- MENU DE CRAFT
-- ═══════════════════════════════════════════════════════════════════════════

local function OpenCraftMenu()
    local options = {}
    
    for key, recipe in pairs(Config.Recipes) do
        table.insert(options, {
            title = recipe.label,
            description = 'Assembler ' .. recipe.label,
            icon = 'hammer',
            onSelect = function()
                local hasIngredients, missing = lib.callback.await('ryzen_craft:checkIngredients', false, key)
                if hasIngredients then
                    StartCrafting(key)
                else
                    lib.notify({
                        type = 'error',
                        title = 'Items manquants',
                        description = missing or 'Vérifiez votre inventaire',
                    })
                end
            end
        })
    end
    
    lib.registerContext({
        id = 'ryzen_craft_menu',
        title = 'Établi d\'Armes',
        options = options
    })
    
    lib.showContext('ryzen_craft_menu')
end

-- ═══════════════════════════════════════════════════════════════════════════
-- POINTS D'INTERACTION
-- ═══════════════════════════════════════════════════════════════════════════

CreateThread(function()
    for _, loc in ipairs(Config.Locations) do
        lib.points.new({
            coords = loc.coords,
            distance = 3.0,
            onEnter = function()
                lib.showTextUI(Config.Text.helpTable)
            end,
            onExit = function()
                lib.hideTextUI()
            end,
            nearby = function()
                if IsControlJustPressed(0, 38) and not isCrafting then
                    OpenCraftMenu()
                end
            end
        })
    end
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- SPAWN DES TABLES
-- ═══════════════════════════════════════════════════════════════════════════

CreateThread(function()
    for _, loc in ipairs(Config.Locations) do
        if loc.prop then
            lib.requestModel(loc.prop)
            
            local existing = GetClosestObjectOfType(
                loc.coords.x, loc.coords.y, loc.coords.z,
                2.0, GetHashKey(loc.prop), false, false, false
            )
            
            if existing == 0 then
                local tableObj = CreateObject(GetHashKey(loc.prop), loc.coords.x, loc.coords.y, loc.coords.z, false, false, false)
                SetEntityHeading(tableObj, loc.heading)
                PlaceObjectOnGroundProperly(tableObj)
                FreezeEntityPosition(tableObj, true)
                loc.coords = GetEntityCoords(tableObj)
            end
        end
    end
end)

-- ═══════════════════════════════════════════════════════════════════════════
-- CLEANUP
-- ═══════════════════════════════════════════════════════════════════════════

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end
    CleanupCrafting()
end)
