--[[

  This file is part of gunware.

  Copyright (c) gunware - All Rights Reserved

  Unauthorized using, copying, modifying and/or distributing of this file,
  via any medium is strictly prohibited. This code is confidential.

]]

local requiredPoliceCount = 0

AnimationListtt = {
    ['objects'] = {
        'tr_prop_tr_grinder_01a'
    },
    ['animations'] = {
        {'action', 'action_container', 'action_lock', 'action_angle_grinder', 'action_bag'}
    },
    ['sceneObjects'] = {}
}

Citizen.CreateThread(function()
    for k,v in pairs(Config.Conteneur.Spawn_zones) do 
        props = "tr_prop_tr_container_01a"
        RequestModel(props)
        while not HasModelLoaded(props) do
            Wait(1)
        end
        local object = CreateObject(GetHashKey(props), v.pos.x, v.pos.y, v.pos.z-0.98, true, true, true)
        local box = CreateObject(GetHashKey("prop_boxpile_01a"), v.pos.x, v.pos.y, v.pos.z-0.98, true, true, true)
        SetEntityHeading(object, v.pos.w)
        FreezeEntityPosition(object, true)
        FreezeEntityPosition(box, true)
    end
end)


Citizen.CreateThread(function()
    while true do 
        xt = 1000
        for k,v in pairs(Config.Conteneur.Spawn_zones) do 
            dist = #(GetEntityCoords(PlayerPedId()) - vector3(v.pos.x, v.pos.y, v.pos.z))
            if dist < 4 then
              xt = 1
              DrawMarkerCustom(v.pos)
                if dist < 1.2 then
                    xt = 1
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour fouiller le conteneur")
                    if IsControlJustPressed(0, 51) then
                        TriggerServerEvent("gunware:conteneur:client:OpenC", v.id)
                    end
                end
            end
        end
        Citizen.Wait(xt)
    end
end)

RegisterNetEvent("gunware:conteneur:client:OpenC")
AddEventHandler("gunware:conteneur:client:OpenC", function(id, time)
    for k,v in pairs(Config.Conteneur.Spawn_zones) do 
        if v.id == id then
            if time - v.last > Config.Interval then
                TriggerServerEvent("gunware:conteneur:server:take", v.id)
                StartTakenConteneur()
            else 
                ESX.ShowNotification("Ce conteneur a déjà été fouillé")
            end
        end
    end
end)

RegisterNetEvent("gunware:conteneur:client:take")
AddEventHandler("gunware:conteneur:client:take", function(ID, time)
    for k,v in pairs(Config.Conteneur.Spawn_zones) do 
        if v.id == ID then
            v.last = time
        end
    end
end)

RegisterNetEvent("gunware:conteneur:client:dril")
AddEventHandler("gunware:conteneur:client:dril", function()
    ESX.TriggerServerCallback("gunware:getPoliceCount", function(policeCount)
        if policeCount >= requiredPoliceCount then
            local ped = PlayerPedId()
            local pedCo = GetEntityCoords(ped)
            local pedRotation = GetEntityRotation(ped)
            local animDict = 'anim@scripted@player@mission@tunf_train_ig1_container_p1@male@'
            loadAnimDict(animDict)
            loadPtfxAsset('scr_tn_tr')
            TriggerServerEvent('cfx-container:server:lockSync', index)
            for i = 1, #AnimationListtt['objects'] do
              loadModel(AnimationListtt['objects'][i])
              AnimationListtt['sceneObjects'][i] = CreateObject(GetHashKey(AnimationListtt['objects'][i]), pedCo, 1, 1, 0)
            end
            sceneObject = GetClosestObjectOfType(pedCo, 2.5, GetHashKey('tr_prop_tr_container_01a'), 0, 0, 0)
            lockObject = GetClosestObjectOfType(pedCo, 2.5, GetHashKey('tr_prop_tr_lock_01a'), 0, 0, 0)

            dist = #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(sceneObject))
            if dist > 5.5 then
                ESX.ShowNotification("Vous devez être plus près du conteneur")
                return
            end
            exports['u_dispatch']:SendNotification('police', 'Braquage', 'Braquage de Containers', 'fas fa-bell', 'FF0D9401', coords)
            local playerPos = GetEntityCoords(PlayerPedId())
            local streetName = GetStreetNameFromHashKey(GetStreetNameAtCoord(playerPos.x, playerPos.y, playerPos.z))
            local gender = IsPedMale(PlayerPedId()) and "Genre : Homme" or "Genre : Femme"

            NetworkRegisterEntityAsNetworked(sceneObject)
            NetworkRegisterEntityAsNetworked(lockObject)
            scene = NetworkCreateSynchronisedScene(GetEntityCoords(sceneObject), GetEntityRotation(sceneObject), 2, true, false, 1065353216, 0, 1065353216)
            NetworkAddPedToSynchronisedScene(ped, scene, animDict, AnimationListtt['animations'][1][1], 4.0, -4.0, 1033, 0, 1000.0, 0)
            NetworkAddEntityToSynchronisedScene(sceneObject, scene, animDict, AnimationListtt['animations'][1][2], 1.0, -1.0, 1148846080)
            NetworkAddEntityToSynchronisedScene(lockObject, scene, animDict, AnimationListtt['animations'][1][3], 1.0, -1.0, 1148846080)
            NetworkAddEntityToSynchronisedScene(AnimationListtt['sceneObjects'][1], scene, animDict, AnimationListtt['animations'][1][4], 1.0, -1.0, 1148846080)
            NetworkAddEntityToSynchronisedScene(AnimationListtt['sceneObjects'][2], scene, animDict, AnimationListtt['animations'][1][5], 1.0, -1.0, 1148846080)
            SetEntityCoords(ped, GetEntityCoords(sceneObject))
            NetworkStartSynchronisedScene(scene)
            Wait(4000)
            UseParticleFxAssetNextCall('scr_tn_tr')
            sparks = StartParticleFxLoopedOnEntity("scr_tn_tr_angle_grinder_sparks", AnimationListtt['sceneObjects'][1], 0.0, 0.25, 0.0, 0.0, 0.0, 0.0, 1.0, false, false, false, 1065353216, 1065353216, 1065353216, 1)
            Wait(1000)
            StopParticleFxLooped(sparks, 1)
            Wait(GetAnimDuration(animDict, 'action') * 1000 - 5000)
            DeleteObject(AnimationListtt['sceneObjects'][1])
            DeleteObject(AnimationListtt['sceneObjects'][2])
            TriggerServerEvent('cfx-container:server:containerSync', GetEntityCoords(sceneObject), GetEntityRotation(sceneObject))
            TriggerServerEvent('cfx-container:server:objectSync', NetworkGetNetworkIdFromEntity(sceneObject))
            TriggerServerEvent('cfx-container:server:objectSync', NetworkGetNetworkIdFromEntity(lockObject))
            ClearPedTasks(ped)
        else
            ESX.ShowNotification("Il n'y a pas assez de policiers en service pour percer le conteneur")
        end
    end)
end)

RegisterNetEvent('cfx-container:client:containerSync')
AddEventHandler('cfx-container:client:containerSync', function(coords, rotation)
    animDict = 'anim@scripted@player@mission@tunf_train_ig1_container_p1@male@'
    loadAnimDict(animDict)
    clientContainer = CreateObject(GetHashKey('tr_prop_tr_container_01a'), coords, 0, 0, 0)
    clientScene = CreateSynchronizedScene(coords, rotation, 2, true, false, 1065353216, 0, 1065353216)
    PlaySynchronizedEntityAnim(clientContainer, clientScene, AnimationListtt['animations'][1][2], animDict, 1.0, -1.0, 0, 1148846080)
    ForceEntityAiAndAnimationUpdate(clientContainer)
    PlaySynchronizedEntityAnim(clientLock, clientScene, AnimationListtt['animations'][1][3], animDict, 1.0, -1.0, 0, 1148846080)
    SetSynchronizedScenePhase(clientScene, 0.99)
    SetEntityCollision(clientContainer, false, true)
    FreezeEntityPosition(clientContainer, true)
end)

RegisterNetEvent('cfx-container:client:objectSync')
AddEventHandler('cfx-container:client:objectSync', function(e)
  local entity = NetworkGetEntityFromNetworkId(e)
  DeleteEntity(entity)
  DeleteObject(entity)
end)