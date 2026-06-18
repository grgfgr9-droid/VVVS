nzPed = {}
nzPed.PedSet = false
nzPed.pedv = nil
nzPed.cam = nil
nzPed.targetPlayerId = nil 
nzPed.AnimationForPedVirtual = {
    dict = 'airforce@at_ease',
    anim = "base",
}
nzPed.RemovePedInCarSpeed = 40.0 

Citizen.CreateThread(function()
    DisableIdleCamera(true)
end)

local function createPed(model, locationx, locationy, locationz)
    local hash = model
    while not HasModelLoaded(hash) do
        RequestModel(hash)
        Citizen.Wait(1)
    end
    return CreatePed(26, hash, locationx, locationy, locationz, 0, false, false)
end

function nzPed:CreateVirtualPed(playerId)
    if self.pedv then
        self:DestroyVirtualPed()
    end
     
    self.targetPlayerId = playerId or PlayerId()
    local targetPed = GetPlayerPed(self.targetPlayerId)
    
    if not DoesEntityExist(targetPed) then
        warn('^1[nzPed] ^3Player with ID ' .. tostring(self.targetPlayerId) .. ' not found^7')
        return false
    end
    
    nzPed.PedSet = true
    local atm = 0
    local dict, anim = nzPed.AnimationForPedVirtual.dict, nzPed.AnimationForPedVirtual.anim
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) and atm < 1000 do
        Citizen.Wait(0)
        atm = atm+1
    end
    if atm >= 1000 then
        return warn('^1[nzPed] ^3Error loading animation dictionary^7')
    end
     
    clonedPed = createPed(GetEntityModel(targetPed), nil, nil, nil)
    SetEntityCollision(clonedPed, false, true)
    SetEntityInvincible(clonedPed, true)
    NetworkSetEntityInvisibleToNetwork(clonedPed, true)
    ClonePedToTarget(targetPed, clonedPed) -- Cloner le joueur cible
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
        while nzPed.PedSet do 
            nzPed:SetPedCoordsAndScaleWithGetCam()
            Citizen.Wait(0)
        end
    end)
    
    return true
end 

function nzPed:UpdatePed(playerId)
    if self.pedv then
        DeleteEntity(self.pedv)
        nzPed.PedSet = false
        self.pedv = nil
        
        if playerId then
            self.targetPlayerId = playerId
        end
        
        local targetPed = GetPlayerPed(self.targetPlayerId or PlayerId())
         
        if not DoesEntityExist(targetPed) then
            warn('^1[nzPed] ^3Player with ID ' .. tostring(self.targetPlayerId) .. ' not found^7')
            return false
        end
        
        nzPed.PedSet = true
        local dict, anim = nzPed.AnimationForPedVirtual.dict, nzPed.AnimationForPedVirtual.anim
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do
            Citizen.Wait(0)
        end
        
        clonedPed = createPed(GetEntityModel(targetPed), nil, nil, nil)
        SetEntityCollision(clonedPed, false, false)
        SetEntityInvincible(clonedPed, true)
        NetworkSetEntityInvisibleToNetwork(clonedPed, true)
        ClonePedToTarget(targetPed, clonedPed) 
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
        
        return true
    end
    return false
end

function nzPed:SetPedCoordsAndScaleWithGetCam()
    local camType = GetFollowPedCamViewMode()
    local target = 1.0

    local scaleFactor = 0.3
    if camType == 0 then 
        target = 1.5
        scaleFactor = 0.65
    end
    if camType == 1 then 
        target =  4.0
        scaleFactor = 1.7
    elseif camType == 2 then 
        target = 4.0
        scaleFactor = 1.7
    end

    if camType == 4 then  
        target = 1.0
    end
    if GetVehiclePedIsIn(PlayerPedId(), false) ~= 0 then
        if GetEntitySpeed(GetVehiclePedIsIn(PlayerPedId(), false)) * 3.5 >= nzPed.RemovePedInCarSpeed then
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

function nzPed:DestroyVirtualPed()
    if self.pedv then
        nzPed.PedSet = false
        DeleteEntity(self.pedv)
        DestroyCam(self.cam, true)
        self.pedv = nil
        self.targetPlayerId = nil
    end
end 

function nzPed:GetTargetPlayerId()
    return self.targetPlayerId
end

function nzPed:SetTargetPlayer(playerId)
    self.targetPlayerId = playerId
    if self.pedv then
        self:UpdatePed(playerId)
    end
end

exports('CreateVirtualPed', function(playerId)
    return nzPed:CreateVirtualPed(playerId)
end)

exports('DestroyVirtualPed', function()
    nzPed:DestroyVirtualPed()
end)

exports('UpdatePed', function(playerId)
    return nzPed:UpdatePed(playerId)
end)

exports('GetPed', function()
    return nzPed.pedv
end)

exports('SetTargetPlayer', function(playerId)
    nzPed:SetTargetPlayer(playerId)
end)

exports('GetTargetPlayerId', function()
    return nzPed:GetTargetPlayerId()
end)

exports('GetPlayerIdByName', function(playerName)
    for i = 0, 255 do
        if NetworkIsPlayerActive(i) then
            local name = GetPlayerName(i)
            if name and string.lower(name) == string.lower(playerName) then
                return i
            end
        end
    end
    return nil
end)