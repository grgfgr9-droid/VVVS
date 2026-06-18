--[[

  This file is part of gunware.

  Copyright (c) gunware - All Rights Reserved

  Unauthorized using, copying, modifying and/or distributing of this file,
  via any medium is strictly prohibited. This code is confidential.

]]

function DrawMarkerCustom(coords)
    DrawMarker(Config.Markers.Type,
      coords.x,
      coords.y,
      coords.z+0.20,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.0,
      Config.Markers.Size.x,
      Config.Markers.Size.y,
      Config.Markers.Size.z,
      Config.Markers.Color.r,
      Config.Markers.Color.g,
      Config.Markers.Color.b,
      100,
      false,
      true,
      2,
      false,
      false,
      false,
      false
    )
end

function loadPtfxAsset(dict)
    while not HasNamedPtfxAssetLoaded(dict) do
      RequestNamedPtfxAsset(dict)
      Wait(50)
    end
end

function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(50)
    end
end

function loadModel(model)
    if type(model) == 'number' then
        model = model
    else
        model = GetHashKey(model)
    end
    while not HasModelLoaded(model) do
        RequestModel(model)
        Wait(0)
    end
end

function ShowHelpNotification(text)
    SetTextComponentFormat("STRING")
    AddTextComponentString(text)
    DisplayHelpTextFromStringLabel(0, 0, 1, 50)
end

function ShowNotification(msg)
    SetNotificationTextEntry('STRING')
    AddTextComponentString(msg)
    DrawNotification(0,1)
end



function PlayCutscene(cut, coords)
    while not HasThisCutsceneLoaded(cut) do 
        RequestCutscene(cut, 8)
        Wait(0) 
    end
    CreateCutscene(false, coords)
    Finish(coords)
    RemoveCutscene()
    DoScreenFadeIn(500)
end

function CreateCutscene(change, coords)
    local ped = PlayerPedId()   
    local clone = ClonePedEx(ped, 0.0, false, true, 1)
    local clone2 = ClonePedEx(ped, 0.0, false, true, 1)
    local clone3 = ClonePedEx(ped, 0.0, false, true, 1)
    local clone4 = ClonePedEx(ped, 0.0, false, true, 1)
    local clone5 = ClonePedEx(ped, 0.0, false, true, 1)

    SetBlockingOfNonTemporaryEvents(clone, true)
    SetEntityVisible(clone, false, false)
    SetEntityInvincible(clone, true)
    SetEntityCollision(clone, false, false)
    FreezeEntityPosition(clone, true)
    SetPedHelmet(clone, false)
    RemovePedHelmet(clone, true)
    
    if change then
        SetCutsceneEntityStreamingFlags('MP_2', 0, 1)
        RegisterEntityForCutscene(ped, 'MP_2', 0, GetEntityModel(ped), 64)

        SetCutsceneEntityStreamingFlags('MP_1', 0, 1)
        RegisterEntityForCutscene(clone2, 'MP_1', 0, GetEntityModel(clone2), 64)
    else
        SetCutsceneEntityStreamingFlags('MP_1', 0, 1)
        RegisterEntityForCutscene(ped, 'MP_1', 0, GetEntityModel(ped), 64)

        SetCutsceneEntityStreamingFlags('MP_2', 0, 1)
        RegisterEntityForCutscene(clone2, 'MP_2', 0, GetEntityModel(clone2), 64)
    end

    SetCutsceneEntityStreamingFlags('MP_3', 0, 1)
    RegisterEntityForCutscene(clone3, 'MP_3', 0, GetEntityModel(clone3), 64)

    SetCutsceneEntityStreamingFlags('MP_4', 0, 1)
    RegisterEntityForCutscene(clone4, 'MP_4', 0, GetEntityModel(clone4), 64)

    SetCutsceneEntityStreamingFlags('MP_5', 0, 1)
    RegisterEntityForCutscene(clone5, 'MP_5', 0, GetEntityModel(clone5), 64)

    Wait(10)
    if coords then
        StartCutsceneAtCoords(coords, 0)
    else
        StartCutscene(0)
    end
    Wait(10)
    ClonePedToTarget(clone, ped)
    Wait(10)
    DeleteEntity(clone)
    DeleteEntity(clone2)
    DeleteEntity(clone3)
    DeleteEntity(clone4)
    DeleteEntity(clone5)
    Wait(50)
    DoScreenFadeIn(250)
end

function Finish(coords)
    if coords then
        local tripped = false
        repeat
            Wait(0)
            if (timer and (GetCutsceneTime() > timer))then
                DoScreenFadeOut(250)
                tripped = true
            end
            if (GetCutsceneTotalDuration() - GetCutsceneTime() <= 250) then
            DoScreenFadeOut(250)
            tripped = true
            end
        until not IsCutscenePlaying()
        if (not tripped) then
            DoScreenFadeOut(100)
            Wait(150)
        end
        return
    else
        Wait(18500)
        StopCutsceneImmediately()
    end
end

function CT_GetReward()
    local item = ""
    local type_Reward = ""
    local type_loot = ""
    local re = nil
    
    if not Config or not Config.Items then
        return
    end

    chance = math.random(1, 2)
    type_Reward = (chance == 1) and "cash" or "item"

    if type_Reward == "cash" then 
        type_loot = "black_money"
        local cashConfig = Config.Items["cash"]
        if not cashConfig or not cashConfig[type_loot] or not cashConfig[type_loot][1] then
            return
        end
        min = cashConfig[type_loot][1].min
        max = cashConfig[type_loot][1].max
        return type_Reward, type_loot, math.random(min, max)
    end 

    chance_loot = math.random(1, 100)   
    if chance_loot > 95 then
        item = "epique"
    elseif chance_loot < 10 then
        item = "rare"
    else
        item = "common"
    end

    type_loot = "item"

    if not Config.Items["item"] or not Config.Items["item"][item] or not Config.Items["item"][item][type_loot] then
        return
    end

    local lootTable = Config.Items["item"][item][type_loot]
    if not lootTable or #lootTable == 0 then
        return
    end

    re = lootTable[math.random(1, #lootTable)]
    return type_Reward, type_loot, 1, re
end

function StartTakenConteneur()
    ClearPedTasks(PlayerPedId())
    loadAnimDict('mini@repair')
    TaskPlayAnim(PlayerPedId(), 'mini@repair', 'fixing_a_ped', 8.0, 8.0, -1, 1, 0, false, false, false)
    exports['rprogress']:Custom({
        Duration = 25000,
        Label = "Récupération en cours...",
        Animation = {
            scenario = "",
        },
        DisableControls = {
            Mouse = false,
            Player = true,
            Vehicle = true
        }
    })
    Citizen.Wait(25000)
    ClearPedTasks(PlayerPedId())
    type_item, type_loot, cb_togive, data = CT_GetReward()
    TriggerServerEvent('gunware:giveItem', type_item, type_loot, cb_togive, data)
end

