--[[
    Ryzen Craft - Système de caméra
    Gestion de la caméra de craft avec zoom molette
]]

Camera = {}

-- État de la caméra
local craftingCamera = nil
local camCenter = nil
local camDirX = 0.0
local camDirY = 1.0
local camHoriz = 0.55
local camHeight = 1.8
local camYaw = 0.0

-- ═══════════════════════════════════════════════════════════════════════════
-- CRÉATION DE LA CAMÉRA
-- ═══════════════════════════════════════════════════════════════════════════

---@param tableEntity number Entité de la table
---@param slots table Liste des positions de slots
---@return number camera Handle de la caméra
function Camera.Create(tableEntity, slots)
    if craftingCamera then
        Camera.Destroy()
    end
    
    local tableCoords = GetEntityCoords(tableEntity)
    local tableHeading = GetEntityHeading(tableEntity)
    
    -- Calculer le centre de la zone de travail
    local centerX, centerY, centerZ = tableCoords.x, tableCoords.y, tableCoords.z + Config.PropHeight
    
    if slots and #slots > 0 then
        local minX, minY, maxX, maxY
        for _, pos in ipairs(slots) do
            minX = minX and math.min(minX, pos.x) or pos.x
            maxX = maxX and math.max(maxX, pos.x) or pos.x
            minY = minY and math.min(minY, pos.y) or pos.y
            maxY = maxY and math.max(maxY, pos.y) or pos.y
        end
        centerX = (minX + maxX) * 0.5
        centerY = (minY + maxY) * 0.5
        centerZ = slots[1].z
    end
    
    camCenter = vector3(centerX, centerY, centerZ)
    
    -- Calculer la direction de la caméra (depuis le joueur vers la table)
    local ped = PlayerPedId()
    local pedCoords = GetEntityCoords(ped)
    local vx = pedCoords.x - centerX
    local vy = pedCoords.y - centerY
    local vlen = math.sqrt(vx * vx + vy * vy)
    
    if vlen > 0.001 then
        camDirX = vx / vlen
        camDirY = vy / vlen
    else
        camDirX = 0.0
        camDirY = 1.0
    end
    
    -- Position initiale de la caméra
    camHoriz = 0.55
    camHeight = Config.CameraHeight or 1.8
    
    local camX = centerX + (camDirX * camHoriz)
    local camY = centerY + (camDirY * camHoriz)
    local camZ = centerZ + camHeight
    
    -- Créer la caméra
    craftingCamera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(craftingCamera, camX, camY, camZ)
    PointCamAtCoord(craftingCamera, centerX, centerY, centerZ)
    
    -- Calculer le yaw
    local baseYaw = GetHeadingFromVector_2d(centerX - camX, centerY - camY)
    camYaw = baseYaw % 360
    
    SetCamRot(craftingCamera, -89.0, 0.0, camYaw, 2)
    SetCamFov(craftingCamera, Config.CameraFOV or 45.0)
    SetCamNearClip(craftingCamera, 0.01)
    
    -- Charger les collisions
    RequestCollisionAtCoord(centerX, centerY, centerZ)
    SetFocusPosAndVel(centerX, centerY, centerZ, 0.0, 0.0, 0.0)
    
    -- Activer la caméra
    SetCamActive(craftingCamera, true)
    RenderScriptCams(true, true, 500, true, true)
    
    return craftingCamera
end

-- ═══════════════════════════════════════════════════════════════════════════
-- ZOOM MOLETTE
-- ═══════════════════════════════════════════════════════════════════════════

function Camera.HandleZoom()
    if not craftingCamera or not camCenter then
        return
    end
    
    local minHeight = Config.CameraMinHeight or 1.2
    local maxHeight = Config.CameraMaxHeight or 2.5
    
    -- Zoom in (molette haut)
    if IsControlJustPressed(0, 241) then
        camHoriz = math.max(0.30, camHoriz - 0.08)
        camHeight = math.max(minHeight, camHeight - 0.12)
        Camera.UpdatePosition()
    end
    
    -- Zoom out (molette bas)
    if IsControlJustPressed(0, 242) then
        camHoriz = math.min(1.40, camHoriz + 0.08)
        camHeight = math.min(maxHeight, camHeight + 0.12)
        Camera.UpdatePosition()
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- MISE À JOUR DE LA POSITION
-- ═══════════════════════════════════════════════════════════════════════════

function Camera.UpdatePosition()
    if not craftingCamera or not camCenter then
        return
    end
    
    local camX = camCenter.x + (camDirX * camHoriz)
    local camY = camCenter.y + (camDirY * camHoriz)
    local camZ = camCenter.z + camHeight
    
    SetCamCoord(craftingCamera, camX, camY, camZ)
    PointCamAtCoord(craftingCamera, camCenter.x, camCenter.y, camCenter.z)
    
    -- Ajuster le FOV selon la hauteur
    local fov = 45.0 + ((camHeight - 1.5) * 10.0)
    fov = math.max(40.0, math.min(65.0, fov))
    SetCamFov(craftingCamera, fov)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- DESTRUCTION DE LA CAMÉRA
-- ═══════════════════════════════════════════════════════════════════════════

function Camera.Destroy()
    if craftingCamera then
        RenderScriptCams(false, true, 500, true, true)
        DestroyCam(craftingCamera, false)
        craftingCamera = nil
    end
    
    camCenter = nil
    ClearFocus()
end

-- ═══════════════════════════════════════════════════════════════════════════
-- GETTERS
-- ═══════════════════════════════════════════════════════════════════════════

function Camera.GetHandle()
    return craftingCamera
end

function Camera.GetYaw()
    return camYaw
end

function Camera.GetCenter()
    return camCenter
end

function Camera.IsActive()
    return craftingCamera ~= nil
end

-- Module global Camera disponible
