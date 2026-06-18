NoGWPED = {}
NoGWPED.PedSet = false
NoGWPED.pedv = nil
NoGWPED.cam = nil

--------------------------------------------------------------------------------
-- MODULES / PEDSCREEN LOGIC (Ported for Nearby Players)
--------------------------------------------------------------------------------
local PedScreen = {}
local activePeds = {}
local nearbyPeds = {}

-- Fallbacks if ox_lib is not loaded
if not lib then
    lib = {}
    function lib.requestModel(model, timeout)
        RequestModel(model)
        local start = GetGameTimer()
        while not HasModelLoaded(model) do
            Wait(0)
            if timeout and (GetGameTimer() - start) > timeout then break end
        end
    end
    function lib.requestAnimDict(dict, timeout)
        RequestAnimDict(dict)
        local start = GetGameTimer()
        while not HasAnimDictLoaded(dict) do
            Wait(0)
            if timeout and (GetGameTimer() - start) > timeout then break end
        end
    end
end

-- Safe world coord fallback when screen->world fails or returns nil
local function safeWorldCoordFromScreenCoord(sx, sy, dist)
    local cam = GetGameplayCamCoord()
    local rot = GetGameplayCamRot(2)
    local yaw = math.rad(rot.z)
    local pitch = math.rad(rot.x)
    local cosPitch = math.cos(pitch)
    local forwardX = -math.sin(yaw) * cosPitch
    local forwardY =  math.cos(yaw) * cosPitch
    local forwardZ =  math.sin(pitch)
    local rightX = math.cos(yaw)
    local rightY = math.sin(yaw)
    local rightZ = 0.0
    local baseDist = dist or 3.0
    
    -- Ajuster l'échelle du décalage en fonction de la distance pour conserver la position visuelle à l'écran
    -- Si on éloigne le ped, on doit augmenter le décalage latéral pour qu'il reste au même endroit sur l'écran
    local scale = baseDist / 2.5 
    
    local dx = (sx - 0.5) * 2.0 * scale
    local dy = (sy - 0.5) * 2.0 * scale
    local tx = cam.x + forwardX * baseDist + rightX * dx
    local ty = cam.y + forwardY * baseDist + rightY * dx
    local tz = cam.z + forwardZ * baseDist - dy
    return tx, ty, tz
end

local GRID = { rows = 3, cols = 4 }
local MAX_DISTANCE = 5.0

local gridPositions = {}
do
    local startX, startY = 0.85, 0.25
    local offsetX, offsetY = 0.08, 0.18

    for row = 1, GRID.rows do
        for col = 1, GRID.cols do
            local index = (row - 1) * GRID.cols + col
            gridPositions[index] = {
                x = startX + (col - 1) * offsetX,
                y = startY + (row - 1) * offsetY,
                z = 0.0
            }
        end
    end
end

function PedScreen.CreateNearbyPlayerPed(playerData, index)
    if not playerData or not playerData.ped then return nil end
    local pos = gridPositions[index]
    if not pos then return nil end

    local model = IsPedMale(playerData.ped) and 1885233650 or -1667301416
    lib.requestModel(model, 1000)

    local x, y, z = safeWorldCoordFromScreenCoord(pos.x, pos.y, 8.0)
    local camRot = GetGameplayCamRot(2)
    local ped = CreatePed(4, model, x, y, z - 1.0, camRot.z + 180.0, false, true)

    if not DoesEntityExist(ped) then return nil end

    SetEntityCollision(ped, false, false)
    SetEntityInvincible(ped, true)
    SetEntityVisible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)

    for i = 0, 11 do
        local drawable = GetPedDrawableVariation(playerData.ped, i)
        local texture = GetPedTextureVariation(playerData.ped, i)
        SetPedComponentVariation(ped, i, drawable, texture, 0)
    end

    lib.requestAnimDict("anim@amb@nightclub@peds@")
    TaskPlayAnim(ped, "anim@amb@nightclub@peds@", "rcmme_amanda1_stand_loop_cop", 8.0, -8.0, -1, 1, 0.0, false, false, false)

    CreateThread(function()
        while DoesEntityExist(ped) do
            local x, y, z = safeWorldCoordFromScreenCoord(pos.x, pos.y, 8.0)
            SetEntityCoords(ped, x, y, z - 1.0, false, false, false, true)
            SetEntityHeading(ped, GetGameplayCamRot(2).z + 180.0)
            Wait(0)
        end
    end)

    return ped
end

function PedScreen.GetNearbyPlayers()
    local result = {}
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    for _, playerId in ipairs(GetActivePlayers()) do
        if playerId ~= PlayerId() then
            local ped = GetPlayerPed(playerId)
            local coords = GetEntityCoords(ped)
            local distance = #(playerCoords - coords)

            if distance <= MAX_DISTANCE then
                table.insert(result, {
                    id = playerId,
                    serverId = GetPlayerServerId(playerId),
                    ped = ped,
                    coords = coords,
                    distance = distance,
                    name = GetPlayerName(playerId)
                })
            end
        end
    end

    table.sort(result, function(a, b) return a.distance < b.distance end)
    return result
end

function PedScreen.DisplayNearbyPlayers(players)
    local playerList = type(players) == "table" and players or PedScreen.GetNearbyPlayers()
    local displayed = {}

    for i, playerData in ipairs(playerList) do
        if i > 12 then break end
        local ped = PedScreen.CreateNearbyPlayerPed(playerData, i)
        if ped then
            nearbyPeds[tostring(playerData.id)] = ped
            table.insert(activePeds, ped)
            displayed[tostring(playerData.id)] = ped
        end
    end

    for id, ped in pairs(nearbyPeds) do
        if not displayed[id] and DoesEntityExist(ped) then
            DeleteEntity(ped)
            nearbyPeds[id] = nil
        end
    end

    nearbyPeds = displayed
    return #activePeds > 0
end

function PedScreen.ClearNearbyPlayers()
    for _, ped in ipairs(activePeds) do
        if DoesEntityExist(ped) then DeleteEntity(ped) end
    end
    for _, ped in pairs(nearbyPeds) do
        if DoesEntityExist(ped) then DeleteEntity(ped) end
    end
    activePeds = {}
    nearbyPeds = {}
end

function PedScreen.GetPlayerServerIdAtPosition(index)
    local data = activePeds[index]
    if data and data.player and data.player.serverId then
        return data.player.serverId
    end
    return nil
end

--------------------------------------------------------------------------------
-- ORIGINAL NOPEDOX LOGIC
--------------------------------------------------------------------------------

Citizen.CreateThread(function()
    DisableIdleCamera(true)
end)


function createPed(model, locationx, locationy, locationz)
    local hash = model
    while not HasModelLoaded(hash) do
        RequestModel(hash)
        Citizen.Wait(1)
    end
    return CreatePed(26, hash, locationx, locationy, locationz, 0, false, false)
end


function NoGWPED:CreateVirtualPed()
    if self.pedv then
        self:DestroyVirtualPed()
    end
    
    -- INTEGRATION: Afficher les joueurs proches
    PedScreen.DisplayNearbyPlayers()
    
    NoGWPED.PedSet = true
    local atm = 0
    -- Utilise la config définie dans ConfigPEDUI.lua ou fallback
    local animData = NoGWPED.AnimationForPedVirtual or { dict = 'anim@amb@nightclub@peds@', anim = "rcmme_amanda1_stand_loop_cop" }
    local dict, anim = animData.dict, animData.anim
    
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) and atm < 1000 do
        Citizen.Wait(0)
        atm = atm + 1
    end
    if atm >= 1000 then
        -- Pas de warn si pas nécessaire, ou utiliser print
        -- return warn('^1[NoGWPED] ^3Error loading animation dictionary^7')
    end
    
    local pCoords = GetEntityCoords(PlayerPedId())
    clonedPed = createPed(GetEntityModel(PlayerPedId()), nil, nil, nil)
    SetEntityCollision(clonedPed, false, true)
    SetEntityInvincible(clonedPed, true)
    NetworkSetEntityInvisibleToNetwork(clonedPed, true)
    ClonePedToTarget(PlayerPedId(), clonedPed)
    SetEntityCanBeDamaged(clonedPed, false)
    SetBlockingOfNonTemporaryEvents(clonedPed, true)
    TaskPlayAnim(clonedPed, dict, anim, 8.0, 8.0, -1, 1, 0, false, false, false)
    FreezeEntityPosition(clonedPed, true)
    SetPedConfigFlag(clonedPed, 89, false)
    SetEntityDynamic(clonedPed, false)
    SetEntityHasGravity(clonedPed, false)
    SetEntityMotionBlur(clonedPed, false)
    SetPedCanBeTargetted(clonedPed, false)
    SetEntityAlpha(clonedPed, 254, false)
    self.cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, GetGameplayCamFov(), false, 0)
    self.pedv = clonedPed
    Citizen.CreateThread(function()
        while NoGWPED.PedSet do 
            NoGWPED:SetPedCoordsAndScaleWithGetCam()
            Citizen.Wait(0)
        end
    end)
end 

function NoGWPED:UpdatePed()
    if self.pedv then
        DeleteEntity(self.pedv)
        NoGWPED.PedSet = false
        self.pedv = nil
        NoGWPED.PedSet = true
        
        local animData = NoGWPED.AnimationForPedVirtual or { dict = 'anim@amb@nightclub@peds@', anim = "rcmme_amanda1_stand_loop_cop" }
        local dict, anim = animData.dict, animData.anim
        
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do
            Citizen.Wait(0)
        end
        clonedPed = createPed(GetEntityModel(PlayerPedId()), nil, nil, nil)
        SetEntityCollision(clonedPed, false, false)
        SetEntityInvincible(clonedPed, true)
        NetworkSetEntityInvisibleToNetwork(clonedPed, true)
        ClonePedToTarget(PlayerPedId(), clonedPed)
        SetEntityCanBeDamaged(clonedPed, false)
        SetEntityAlpha(clonedPed, 254, false)
        SetBlockingOfNonTemporaryEvents(clonedPed, true)
        SetEntityDynamic(clonedPed, false)
        SetEntityHasGravity(clonedPed, false)
        SetEntityMotionBlur(clonedPed, false)
        SetPedCanBeTargetted(clonedPed, false)
        SetPedAoBlobRendering(clonedPed, false)
        TaskPlayAnim(clonedPed, dict, anim, 8.0, 8.0, -1, 1, 0, false, false, false)
        self.pedv = clonedPed
    end
end

function NoGWPED:SetPedCoordsAndScaleWithGetCam()
    local camType = GetFollowPedCamViewMode()
    local target = 1.0

    local scaleFactor = 0.3
    if camType == 0 then -- Caméra à la troisième personne
        target = 1.5
        scaleFactor = 0.44
    end
    if camType == 1 then -- Caméra après la première personne
        target =  4.0
        scaleFactor = 1.15
    elseif camType == 2 then -- Caméra après le double appui sur la première personne
        target = 4.0
        scaleFactor = 1.15
    end

    if camType == 4 then -- Première personne
        target = 1.0
    end
    if GetVehiclePedIsIn(PlayerPedId(), false) ~= 0 then
        local removeSpeed = NoGWPED.RemovePedInCarSpeed or 40.0
        if GetEntitySpeed(GetVehiclePedIsIn(PlayerPedId(), false)) * 3.5 >= removeSpeed then
            SetEntityAlpha(self.pedv, 0, false)
        else
            SetEntityAlpha(self.pedv, 254, false)
        end
    end
    local pos = GetFinalRenderedCamCoord()
    SetCamCoord(self.cam, pos)
    local rot = GetFinalRenderedCamRot(2)
    SetCamRot(self.cam, vector3(-rot.x, rot.y, rot.z) + vector3(0, 0, 180.0), 2)
    SetCamFov(self.cam, GetGameplayCamFov())
    local camRight, camForward, camUp, camCoords = GetCamMatrix(self.cam)
    ClearPedBloodDamage(self.pedv)
    local coordsDesired = camCoords + camForward * -(target) + (camRight * 0.0) + (camUp * 0.0)
    SetEntityCoords(self.pedv, coordsDesired)
    SetEntityMatrix(self.pedv, camForward * scaleFactor, camRight * scaleFactor, camUp * scaleFactor, vector3(coordsDesired.x, coordsDesired.y, coordsDesired.z + 0.05))
    FreezeEntityPosition(self.pedv, true)
end

function NoGWPED:DestroyVirtualPed()
    -- INTEGRATION: Supprimer les joueurs proches
    PedScreen.ClearNearbyPlayers()

    if self.pedv then
        NoGWPED.PedSet = false
        DeleteEntity(self.pedv)
        DestroyCam(self.cam, true)
        self.pedv = nil
    end
end

-- Commandes de debug
RegisterCommand("testpedsscreen", function()
    TriggerEvent("chat:addMessage", {
        color = { 0, 255, 0 },
        multiline = true,
        args = { "DEBUG", "Test d'affichage des peds dans l'écran" }
    })
    PedScreen.DisplayNearbyPlayers()
end, false)

AddEventHandler("onResourceStop", function(resName)
    if GetCurrentResourceName() == resName then
        PedScreen.ClearNearbyPlayers()
        NoGWPED:DestroyVirtualPed()
    end
end)

--------------------------------------------------------------------------------
-- EXPORTS
--------------------------------------------------------------------------------

exports('Get', function()
    return NoGWPED
end)

exports('CreateVirtualPed', function()
    NoGWPED:CreateVirtualPed()
end)

exports('DestroyVirtualPed', function()
    NoGWPED:DestroyVirtualPed()
end)

exports('UpdatePed', function()
    NoGWPED:UpdatePed()
end)

exports('GetPed', function()
    return NoGWPED.pedv
end)

-- Exports PedScreen
exports("NearbyPlayersDisplay", PedScreen.DisplayNearbyPlayers)
exports("NearbyPlayersClear", PedScreen.ClearNearbyPlayers)
exports("NearbyPlayersGetServerId", PedScreen.GetPlayerServerIdAtPosition)

return PedScreen
