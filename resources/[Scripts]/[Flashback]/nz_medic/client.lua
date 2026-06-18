local ESX = exports['es_extended']:getSharedObject()


local function checkStethoscopeAndExamine(playerId)
    ESX.TriggerServerCallback('fb_medic:hasStethoscope', function(hasStethoscope)
        if hasStethoscope then
            examinePlayer(playerId)
        else
            ESX.ShowNotification("Vous n'avez pas de stéthoscope !", "error")
        end
    end)
end

exports('OpenMedicOnClosestPlayer', function()
    local playerPed = PlayerPedId()
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()

    if closestPlayer ~= -1 and closestDistance <= 2.0 then
        checkStethoscopeAndExamine(closestPlayer)
    else
        ESX.ShowNotification("Aucun joueur proche à examiner", "error")
    end
end)

function examinePlayer(playerId)
    if isUIOpen then return end
    
    targetPlayer = playerId
    local targetPed = GetPlayerPed(playerId)
    local playerPed = PlayerPedId()
    
    TaskTurnPedToFaceEntity(playerPed, targetPed, 2000)
    Wait(500)
    
    RequestAnimDict("amb@medic@standing@kneel@base")
    while not HasAnimDictLoaded("amb@medic@standing@kneel@base") do
        Wait(100)
    end
    
    TaskPlayAnim(playerPed, "amb@medic@standing@kneel@base", "base", 8.0, -8.0, -1, 1, 0, false, false, false)
    
    ESX.ShowNotification("Vous examinez le joueur...", "info")
    
    TriggerServerEvent('fb_medic:requestPlayerData', GetPlayerServerId(playerId))
end

RegisterNetEvent('fb_medic:receivePlayerData', function(playerData)
    if not playerData then
        ESX.ShowNotification("Impossible d'examiner ce joueur", "error")
        return
    end
    
    openMedicUI(playerData, false)
end)

function openMedicUI(playerData, isSelfExam)
    if isUIOpen then return end
    
    isUIOpen = true
    SetNuiFocus(true, true)

    SendNUIMessage({
        action = "showUI"
    })
    
    SendNUIMessage({
        action = "updateInjuries",
        injuries = playerData.injuries
    })
    
    SendNUIMessage({
        action = "updateUI",
        needs = playerData.needs
    })
    
    SendNUIMessage({
        action = "updatePlayerInfo",
        playerInfo = {
            name = playerData.name,
            id = playerData.id,
            job = playerData.job,
            playerId = targetPlayer,  
            isSelfExam = isSelfExam or false
        }
    })
end

function closeMedicUI()
    if not isUIOpen then return end
    local playerPed = PlayerPedId()
    ClearPedTasks(playerPed)

    isUIOpen = false
    targetPlayer = nil
    SetNuiFocus(false, false)

    SendNUIMessage({
        action = "hideUI"
    })
     
    nzPed:DestroyVirtualPed()
end

RegisterNUICallback('closeUI', function(data, cb)
    closeMedicUI()
    cb('ok')
end)

RegisterNUICallback('setPedModel', function(data, cb)
    local model = data.model
    local playerId = data.playerId or targetPlayer

    if model == "human" then 
        if playerId then
            nzPed:CreateVirtualPed(playerId)
        else
            ESX.ShowNotification("Aucun joueur sélectionné", "error")
        end
    elseif model == "skeleton" then 
        nzPed:DestroyVirtualPed()
    end

    cb('ok')
end)

RegisterNUICallback('healBodyPart', function(data, cb)
    if targetPlayer and data.bodyPart then
        TriggerServerEvent('fb_medic:healPlayer', GetPlayerServerId(targetPlayer), data.bodyPart)
        ESX.ShowNotification("Vous soignez le " .. data.bodyPart, "success")
    end
    cb('ok')
end) 

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if isUIOpen then
            closeMedicUI()
        end
        nzPed:DestroyVirtualPed()
    end
end)

-- Détection des dégâts par os et mapping en zones
local HEAD_BONES = {
    [31086] = true, -- SKEL_Head
    [39317] = true  -- SKEL_Neck
}

local RIGHT_LEG_BONES = {
    [51826] = true, -- SKEL_R_Thigh
    [36864] = true, -- SKEL_R_Calf
    [52301] = true, -- SKEL_R_Foot
    [20781] = true  -- SKEL_R_Toe0
}

local LEFT_LEG_BONES = {
    [58271] = true, -- SKEL_L_Thigh
    [63931] = true, -- SKEL_L_Calf
    [14201] = true, -- SKEL_L_Foot
    [2108]  = true  -- SKEL_L_Toe0
}

local RIGHT_ARM_BONES = {
    [40269] = true, -- SKEL_R_UpperArm
    [28252] = true, -- SKEL_R_Forearm
    [57005] = true  -- SKEL_R_Hand
}

local LEFT_ARM_BONES = {
    [45509] = true, -- SKEL_L_UpperArm
    [61163] = true, -- SKEL_L_Forearm
    [18905] = true  -- SKEL_L_Hand
}

local TORSO_BONES = {
    [24816] = true, -- SKEL_Spine1
    [24817] = true, -- SKEL_Spine2
    [24818] = true, -- SKEL_Spine3
    [11816] = true  -- SKEL_Pelvis
}

local ABDOMEN_BONES = {
    [11816] = true -- SKEL_Pelvis (utilisé comme abdomen)
}

local function mapBoneToZone(bone)
    if HEAD_BONES[bone] then return 'head' end
    if RIGHT_LEG_BONES[bone] then return 'right_leg' end
    if LEFT_LEG_BONES[bone] then return 'left_leg' end
    if RIGHT_ARM_BONES[bone] then return 'right_arm' end
    if LEFT_ARM_BONES[bone] then return 'left_arm' end
    if TORSO_BONES[bone] then return 'thorax' end
    if ABDOMEN_BONES[bone] then return 'abdomen' end
    return nil
end

AddEventHandler('gameEventTriggered', function(name, args)
    if name == 'CEventNetworkEntityDamage' then
        local victim = args[1]
        if victim == PlayerPedId() then
            local success, bone = GetPedLastDamageBone(victim)
            ClearPedLastDamageBone(victim)
            if success then
                local zone = mapBoneToZone(bone)
                if zone then
                    TriggerServerEvent('fb_medic:recordDamage', zone)
                end
            end
        end
    end
end)

-- Mise à jour des blessures dans l'UI après soin côté serveur
RegisterNetEvent('fb_medic:updateExaminedInjuries', function(injuries)
    SendNUIMessage({
        action = "updateInjuries",
        injuries = injuries
    })
end)

-- Appliquer santé côté client (appel depuis serveur)
RegisterNetEvent('fb_medic:setHealth', function(newHealth)
    local ped = PlayerPedId()
    local nh = tonumber(newHealth) or 200
    nh = math.floor(math.max(1, math.min(200, nh)))
    SetEntityHealth(ped, nh)
end)