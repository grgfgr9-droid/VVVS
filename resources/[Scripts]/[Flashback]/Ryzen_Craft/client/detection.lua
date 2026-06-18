--[[
    Ryzen Craft - Système de détection souris précis
    Utilise la projection bounding box 2D pour une détection millimétrée
]]

Detection = {}

-- ═══════════════════════════════════════════════════════════════════════════
-- DÉTECTION SOURIS SUR PROPS (BOUNDING BOX 2D)
-- ═══════════════════════════════════════════════════════════════════════════

---@param craftObjects table Liste des entités props
---@param mouseX number Position X de la souris (0-1)
---@param mouseY number Position Y de la souris (0-1)
---@return number|nil entity L'entité sous la souris ou nil
function Detection.GetPropUnderMouse(craftObjects, mouseX, mouseY)
    local margin = Config.MouseDetectionMargin or 0.02
    
    for _, entity in ipairs(craftObjects) do
        if entity and DoesEntityExist(entity) then
            local modelHash = GetEntityModel(entity)
            local min, max = GetModelDimensions(modelHash)
            
            -- Calculer les 4 coins du bounding box au sol
            local corners = {
                vector3(min.x, min.y, 0.0),
                vector3(min.x, max.y, 0.0),
                vector3(max.x, min.y, 0.0),
                vector3(max.x, max.y, 0.0),
            }
            
            -- Projeter chaque coin sur l'écran
            local screenMinX, screenMinY, screenMaxX, screenMaxY
            
            for _, offset in ipairs(corners) do
                local worldPos = GetOffsetFromEntityInWorldCoords(entity, offset.x, offset.y, 0.0)
                local onScreen, screenX, screenY = GetScreenCoordFromWorldCoord(worldPos.x, worldPos.y, worldPos.z)
                
                if onScreen then
                    screenMinX = screenMinX and math.min(screenMinX, screenX) or screenX
                    screenMaxX = screenMaxX and math.max(screenMaxX, screenX) or screenX
                    screenMinY = screenMinY and math.min(screenMinY, screenY) or screenY
                    screenMaxY = screenMaxY and math.max(screenMaxY, screenY) or screenY
                end
            end
            
            -- Vérifier si la souris est dans le rectangle 2D (avec marge)
            if screenMinX then
                if mouseX >= (screenMinX - margin) and mouseX <= (screenMaxX + margin) and
                   mouseY >= (screenMinY - margin) and mouseY <= (screenMaxY + margin) then
                    return entity
                end
            end
        end
    end
    
    return nil
end

-- ═══════════════════════════════════════════════════════════════════════════
-- CONVERSION SOURIS → POSITION MONDE
-- ═══════════════════════════════════════════════════════════════════════════

---@param tableEntity number Entité de la table de craft
---@param camYaw number Angle de la caméra
---@param propZOffset number Hauteur du prop
---@return vector3|nil Position monde ou nil
function Detection.GetMouseWorldPosition(tableEntity, camYaw, propZOffset)
    if not tableEntity or not DoesEntityExist(tableEntity) then
        return nil
    end
    
    local mouseX = GetControlNormal(0, 239)
    local mouseY = GetControlNormal(0, 240)
    
    -- Zone de travail sur la table (en unités monde)
    local rangeX = 0.65
    local rangeY = 0.35
    
    -- Convertir position souris (0-1) en offset relatif (-range à +range)
    local dx = (mouseX - 0.5) * (rangeX * 2.0)
    local dy = -(mouseY - 0.5) * (rangeY * 2.0)
    
    -- Rotation basée sur l'angle de la caméra et de la table
    local entityHeading = GetEntityHeading(tableEntity)
    local angle = ((camYaw - entityHeading) % 360) * math.pi / 180.0
    local cosA = math.cos(angle)
    local sinA = math.sin(angle)
    
    -- Appliquer la rotation
    local offsetX = dx * cosA - dy * sinA
    local offsetY = dx * sinA + dy * cosA
    local offsetZ = (propZOffset or Config.PropHeight) + 0.10
    
    -- Convertir en coordonnées monde
    local worldPos = GetOffsetFromEntityInWorldCoords(tableEntity, offsetX, offsetY, offsetZ)
    
    return worldPos
end

-- ═══════════════════════════════════════════════════════════════════════════
-- SNAP MAGNÉTIQUE AUX SLOTS
-- ═══════════════════════════════════════════════════════════════════════════

---@param targetPos vector3 Position cible
---@param slots table Liste des positions de slots
---@return vector3 Position finale (snappée ou originale)
function Detection.SnapToSlot(targetPos, slots)
    local snapDist = Config.SnapDistance or 0.15
    local bestSlot = nil
    local bestDist = snapDist
    
    for _, slotPos in ipairs(slots or {}) do
        local dist = #(slotPos - targetPos)
        if dist < bestDist then
            bestDist = dist
            bestSlot = slotPos
        end
    end
    
    if bestSlot then
        return bestSlot
    end
    
    return targetPos
end

-- ═══════════════════════════════════════════════════════════════════════════
-- CALCUL DES SLOTS DE PLACEMENT
-- ═══════════════════════════════════════════════════════════════════════════

---@param tableEntity number Entité de la table
---@param recipe table Recette de craft
---@return table slots Liste des positions de slots
function Detection.CalculateSlots(tableEntity, recipe)
    if not tableEntity or not DoesEntityExist(tableEntity) then
        return {}
    end
    
    local slots = {}
    local items = recipe and recipe.items
    
    if not items or #items == 0 then
        return slots
    end
    
    -- Layout prédéfini pour les pièces (positions relatives à la table)
    local layout = {
        { -0.25, -0.04 },
        { -0.10,  0.10 },
        {  0.05,  0.10 },
        {  0.20, -0.04 },
        {  0.35, -0.04 },
    }
    
    for index, item in ipairs(items) do
        local offX = layout[index] and layout[index][1] or (0.20 + (0.07 * (index - 1)))
        local offY = layout[index] and layout[index][2] or (((index % 2) == 0) and 0.08 or -0.08)
        local offZ = (item.zOffset or Config.PropHeight) + 0.02
        
        local worldPos = GetOffsetFromEntityInWorldCoords(tableEntity, offX, offY, offZ)
        slots[index] = worldPos
    end
    
    return slots
end

-- ═══════════════════════════════════════════════════════════════════════════
-- HIGHLIGHT DES PROPS
-- ═══════════════════════════════════════════════════════════════════════════

---@param craftObjects table Liste des props
---@param hoveredProp number|nil Prop actuellement survolé
function Detection.UpdateHighlights(craftObjects, hoveredProp)
    for _, entity in ipairs(craftObjects or {}) do
        if entity and DoesEntityExist(entity) then
            if entity == hoveredProp then
                SetEntityDrawOutline(entity, true)
            else
                SetEntityDrawOutline(entity, false)
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- TROUVER LE PROP LE PLUS PROCHE D'UNE POSITION
-- ═══════════════════════════════════════════════════════════════════════════

---@param craftObjects table Liste des props
---@param targetPos vector3 Position cible
---@param maxDist number Distance maximale
---@return number|nil entity Le prop le plus proche ou nil
function Detection.GetClosestProp(craftObjects, targetPos, maxDist)
    local closest = nil
    local closestDist = maxDist or 0.30
    
    for _, entity in ipairs(craftObjects or {}) do
        if entity and DoesEntityExist(entity) then
            local entityPos = GetEntityCoords(entity)
            local dist = #(entityPos - targetPos)
            
            if dist < closestDist then
                closestDist = dist
                closest = entity
            end
        end
    end
    
    return closest
end

-- ═══════════════════════════════════════════════════════════════════════════
-- VÉRIFICATION DU PLACEMENT D'UNE PIÈCE (BASÉ SUR LES SLOTS)
-- ═══════════════════════════════════════════════════════════════════════════

-- Variable pour stocker les slots de la session de craft actuelle
local currentSlots = {}

---@param slots table Liste des positions de slots
function Detection.SetCurrentSlots(slots)
    currentSlots = slots or {}
end

---@param entity number Entité du prop
---@param index number Index du prop dans la liste
---@param craftObjects table Liste de tous les props
---@param recipe table Recette actuelle
---@return string status 'perfect', 'close', 'wrong'
---@return number score Score de placement (0-100)
function Detection.CheckPropPlacement(entity, index, craftObjects, recipe)
    if not entity or not DoesEntityExist(entity) then
        return 'wrong', 0
    end

    local entityCoords = GetEntityCoords(entity)

    -- Si la recette définit une géométrie précise (Distances + Heading), on utilise
    -- cette information pour déterminer la qualité du placement.
    if recipe and recipe.Distances and recipe.DistanceTolerance then
        local distances = recipe.Distances
        local distTol = recipe.DistanceTolerance or 0.02
        local headingTol = recipe.HeadingTolerance or 15.0
        local targetHeading = recipe.TargetHeading or GetEntityHeading(entity)

        -- Axe de l'arme (vecteur 2D) basé sur le heading cible
        local rad = targetHeading * math.pi / 180.0
        local axisX, axisY = math.cos(rad), math.sin(rad)

        local score = 100

        -- Vérifier la distance par rapport à la pièce précédente dans l'ordre
        if index > 1 and craftObjects[index - 1] and distances[index - 1] then
            local prev = craftObjects[index - 1]
            if DoesEntityExist(prev) then
                local prevCoords = GetEntityCoords(prev)

                local dx = entityCoords.x - prevCoords.x
                local dy = entityCoords.y - prevCoords.y

                -- Composante projetée le long de l'axe de l'arme
                local proj = dx * axisX + dy * axisY
                -- Composante latérale (perpendiculaire à l'axe)
                local lateral = math.sqrt(math.max(dx * dx + dy * dy - proj * proj, 0.0))

                local targetDist = distances[index - 1]
                local diffLong = math.abs(proj - targetDist)

                -- Pénalité si la distance le long de l'axe ou le décalage latéral sont trop grands
                if diffLong > distTol or lateral > distTol then
                    score = score - 60
                elseif diffLong > distTol * 0.5 or lateral > distTol * 0.5 then
                    score = score - 25
                end
            end
        end

        -- Vérifier l'orientation
        local heading = GetEntityHeading(entity)
        local diffHeading = math.abs(heading - targetHeading)
        if diffHeading > 180.0 then
            diffHeading = 360.0 - diffHeading
        end

        if diffHeading > headingTol then
            score = score - 40
        elseif diffHeading > headingTol * 0.5 then
            score = score - 15
        end

        if score >= 80 then
            return 'perfect', score
        elseif score >= 50 then
            return 'close', score
        else
            return 'wrong', score
        end
    end

    --------------------------------------------------------------------------
    -- Fallback: validation simple par proximité (pour les recettes sans
    -- géométrie définie)
    --------------------------------------------------------------------------

    -- Utiliser les paramètres de la recette s'ils existent, sinon les globaux
    local perfectDist = (recipe and recipe.SlotPerfectDistance) or Config.SlotPerfectDistance or 0.12
    local closeDist = (recipe and recipe.SlotCloseDistance) or Config.SlotCloseDistance or 0.20

    local validOthers = 0
    for i, other in ipairs(craftObjects) do
        if i ~= index and other and DoesEntityExist(other) then
            validOthers = validOthers + 1
        end
    end

    if validOthers == 0 then
        return 'wrong', 0
    end

    local closestDist = 999.0
    for i, otherEntity in ipairs(craftObjects) do
        if i ~= index and otherEntity and DoesEntityExist(otherEntity) then
            local otherCoords = GetEntityCoords(otherEntity)
            local dist = #(vector3(entityCoords.x, entityCoords.y, 0) - vector3(otherCoords.x, otherCoords.y, 0))
            if dist < closestDist then
                closestDist = dist
            end
        end
    end

    if closestDist <= perfectDist then
        return 'perfect', 100
    elseif closestDist <= closeDist then
        local score = math.floor(100 - ((closestDist - perfectDist) / (closeDist - perfectDist)) * 50)
        return 'close', score
    else
        return 'wrong', 0
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- VÉRIFIER SI TOUTES LES PIÈCES SONT ASSEMBLÉES (GROUPE CONNECTÉ)
-- ═══════════════════════════════════════════════════════════════════════════

-- Variable pour stocker les pièces non connectées (pour l'affichage)
local disconnectedPieces = {}
local lastFailReason = ""

---@return table disconnectedPieces Liste des indices des pièces non connectées
function Detection.GetDisconnectedPieces()
    return disconnectedPieces
end

---@return string reason Raison du dernier échec
function Detection.GetLastFailReason()
    return lastFailReason
end

---@param craftObjects table Liste des props
---@param recipe table Recette actuelle
---@return boolean allPlaced Toutes les pièces sont bien placées
function Detection.CheckAllPlacements(craftObjects, recipe)
    disconnectedPieces = {}
    lastFailReason = ""
    
    local validEntities = {}
    local coords = {}
    
    -- Collecter toutes les entités valides et leurs coordonnées
    for index, entity in ipairs(craftObjects) do
        if entity and DoesEntityExist(entity) then
            table.insert(validEntities, entity)
            local c = GetEntityCoords(entity)
            table.insert(coords, vector2(c.x, c.y))
        end
    end
    
    local totalCount = #validEntities
    
    -- Il faut au moins 2 pièces pour assembler
    if totalCount < 2 then
        lastFailReason = "Pas assez de pièces"
        return false
    end

    ----------------------------------------------------------------------
    -- 1) Si la recette définit Distances, on applique une validation
    --    géométrique stricte (comme le script de référence).
    ----------------------------------------------------------------------
    if recipe and recipe.Distances and recipe.DistanceTolerance then
        local distances = recipe.Distances
        local distTol = recipe.DistanceTolerance or 0.02
        local headingTol = recipe.HeadingTolerance or 15.0
        local targetHeading = recipe.TargetHeading or GetEntityHeading(validEntities[1])

        if #distances ~= (totalCount - 1) then
            if Config.Debug then
                print(('[Ryzen_Craft] Distances mal configurées pour la recette %s'):format(tostring(recipe.label)))
            end
        end

        -- Vérifier chaque pièce dans l'ordre
        for i = 1, totalCount do
            local ent = validEntities[i]
            local pos = coords[i]

            -- Vérifier l'orientation
            local heading = GetEntityHeading(ent)
            local diffHeading = math.abs(heading - targetHeading)
            if diffHeading > 180.0 then
                diffHeading = 360.0 - diffHeading
            end

            if diffHeading > headingTol then
                lastFailReason = ('Orientation incorrecte (pièce %d)'):format(i)
                table.insert(disconnectedPieces, i)
                return false
            end

            -- Vérifier la distance avec la pièce précédente
            if i > 1 and distances[i - 1] then
                local prevPos = coords[i - 1]
                local distance = #(vector2(pos.x, pos.y) - vector2(prevPos.x, prevPos.y))
                local targetDist = distances[i - 1]
                local diff = math.abs(distance - targetDist)

                if diff > distTol then
                    lastFailReason = ('Distance incorrecte entre pièces %d et %d'):format(i - 1, i)
                    table.insert(disconnectedPieces, i)
                    return false
                end
            end
        end

        -- Si on arrive ici, la géométrie est correcte
        return true
    end

    ----------------------------------------------------------------------
    -- 2) Sinon, fallback: validation par groupe connecté + rayon max
    ----------------------------------------------------------------------

    -- Utiliser une distance plus permissive pour la connexité
    -- On utilise SlotCloseDistance au lieu de SlotPerfectDistance
    local connectDist = (recipe and recipe.SlotCloseDistance) or Config.SlotCloseDistance or 0.20
    local maxGroupRadius = (recipe and recipe.MaxGroupRadius) or Config.MaxGroupRadius or 0.40
    
    -- Vérifier que toutes les pièces forment un groupe connecté
    -- Utiliser un algorithme de parcours en largeur (BFS) pour vérifier la connexité
    local visited = {}
    local queue = {1} -- Commencer par la première pièce
    visited[1] = true
    
    while #queue > 0 do
        local current = table.remove(queue, 1)
        local currentCoord = coords[current]
        
        -- Chercher les voisins non visités
        for i = 1, totalCount do
            if not visited[i] then
                local dist = #(currentCoord - coords[i])
                -- Une pièce est connectée si elle est à moins de connectDist d'une pièce visitée
                if dist <= connectDist then
                    visited[i] = true
                    table.insert(queue, i)
                end
            end
        end
    end
    
    -- Compter combien de pièces sont connectées et identifier les déconnectées
    local connectedCount = 0
    for i = 1, totalCount do
        if visited[i] then
            connectedCount = connectedCount + 1
        else
            table.insert(disconnectedPieces, i)
        end
    end
    
    -- Toutes les pièces doivent être connectées
    if connectedCount < totalCount then
        lastFailReason = ("%d pièce(s) non connectée(s)"):format(totalCount - connectedCount)
        return false
    end
    
    -- Vérifier aussi que le groupe n'est pas trop dispersé
    -- Calculer le centre du groupe
    local centerX, centerY = 0, 0
    for _, coord in ipairs(coords) do
        centerX = centerX + coord.x
        centerY = centerY + coord.y
    end
    centerX = centerX / totalCount
    centerY = centerY / totalCount
    local center = vector2(centerX, centerY)
    
    -- Vérifier que toutes les pièces sont dans le rayon maximum
    local maxDist = 0
    for i, coord in ipairs(coords) do
        local distToCenter = #(coord - center)
        if distToCenter > maxDist then
            maxDist = distToCenter
        end
        if distToCenter > maxGroupRadius then
            table.insert(disconnectedPieces, i)
            lastFailReason = ("Pièce trop éloignée du centre (%.2f > %.2f)"):format(distToCenter, maxGroupRadius)
            return false
        end
    end
    
    return true
end

-- ═══════════════════════════════════════════════════════════════════════════
-- DESSINER LES INDICATEURS VISUELS
-- ═══════════════════════════════════════════════════════════════════════════

---@param craftObjects table Liste des props
---@param recipe table Recette actuelle
---@param draggedProp number|nil Prop actuellement en train d'être déplacé
---@param tableEntity number Entité de la table de craft
function Detection.DrawPlacementIndicators(craftObjects, recipe, draggedProp, tableEntity)
    -- Récupérer les pièces non connectées
    local disconnected = Detection.GetDisconnectedPieces()
    local disconnectedSet = {}
    for _, idx in ipairs(disconnected) do
        disconnectedSet[idx] = true
    end
    
    -- Dessiner un indicateur pour CHAQUE pièce
    for index, entity in ipairs(craftObjects) do
        if entity and DoesEntityExist(entity) then
            local status, score = Detection.CheckPropPlacement(entity, index, craftObjects, recipe)
            local coords = GetEntityCoords(entity)
            
            -- Couleurs selon le statut
            local r, g, b, a
            local size = 0.08
            
            -- Si la pièce est dans la liste des déconnectées, la marquer en ROUGE
            if disconnectedSet[index] then
                r, g, b, a = 255, 50, 50, 255 -- Rouge vif
                size = 0.12
            elseif status == 'perfect' then
                r, g, b, a = 0, 255, 100, 220 -- Vert vif
                size = 0.10
            elseif status == 'close' then
                r, g, b, a = 255, 165, 0, 200 -- Orange
                size = 0.09
            else
                r, g, b, a = 139, 92, 246, 180 -- Violet Ryzen
                size = 0.08
            end
            
            -- Hauteur du marker : AU-DESSUS du prop pour être toujours visible
            local markerZ = coords.z + 0.08
            
            -- Dessiner le cercle AU-DESSUS de chaque pièce (pas sur la table)
            DrawMarker(
                25, -- Cercle horizontal
                coords.x, coords.y, markerZ,
                0.0, 0.0, 0.0,
                0.0, 0.0, 0.0,
                size, size, 0.01,
                r, g, b, a,
                false, false, 2, false, nil, nil, false
            )
            
            -- Indicateur supplémentaire selon le statut
            if disconnectedSet[index] then
                -- Flèche rouge pointant vers le bas pour les pièces déconnectées
                DrawMarker(
                    2, -- Flèche
                    coords.x, coords.y, coords.z + 0.20,
                    0.0, 0.0, 0.0,
                    180.0, 0.0, 0.0, -- Pointe vers le bas
                    0.05, 0.05, 0.05,
                    255, 50, 50, 255,
                    false, false, 2, false, nil, nil, false
                )
            elseif status == 'perfect' then
                -- Checkmark vert (flèche vers le bas) pour les pièces parfaites
                DrawMarker(
                    2, -- Flèche
                    coords.x, coords.y, coords.z + 0.18,
                    0.0, 0.0, 0.0,
                    180.0, 0.0, 0.0, -- Pointe vers le bas
                    0.04, 0.04, 0.04,
                    0, 255, 100, 255,
                    false, false, 2, false, nil, nil, false
                )
            elseif status == 'close' then
                -- Petite flèche orange pour les pièces proches
                DrawMarker(
                    2,
                    coords.x, coords.y, coords.z + 0.16,
                    0.0, 0.0, 0.0,
                    180.0, 0.0, 0.0,
                    0.03, 0.03, 0.03,
                    255, 165, 0, 200,
                    false, false, 2, false, nil, nil, false
                )
            end
            
            -- Si c'est le prop en cours de déplacement, ajouter un contour cyan
            if entity == draggedProp then
                DrawMarker(
                    25,
                    coords.x, coords.y, markerZ + 0.02,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    size + 0.04, size + 0.04, 0.01,
                    34, 211, 238, 150, -- Cyan
                    false, false, 2, false, nil, nil, false
                )
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- COMPTER LES PIÈCES BIEN PLACÉES
-- ═══════════════════════════════════════════════════════════════════════════

---@param craftObjects table Liste des props
---@param recipe table Recette actuelle (non utilisé)
---@return number perfectCount Nombre de pièces parfaitement placées
---@return number totalCount Nombre total de pièces
function Detection.CountPerfectPlacements(craftObjects, recipe)
    local perfectCount = 0
    local totalCount = #craftObjects
    
    for index, entity in ipairs(craftObjects) do
        if entity and DoesEntityExist(entity) then
            local status, _ = Detection.CheckPropPlacement(entity, index, craftObjects, recipe)
            if status == 'perfect' then
                perfectCount = perfectCount + 1
            end
        end
    end
    
    return perfectCount, totalCount
end

-- Module global Detection disponible
