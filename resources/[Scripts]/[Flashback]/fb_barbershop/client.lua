ESX = exports[Config.Framework]:getSharedObject()
local CHARACTERS = 'Characters:'
local currentSkin = nil
local previewCategory = nil
local hairCam = nil
local camZoom = 1.0
local camRotation = 0.0

local isEditingTarget = false
local editingTargetId = nil

RegisterNetEvent('xl_hair:openBarberInterface')
AddEventHandler('xl_hair:openBarberInterface', function(targetId, skin)
    isEditingTarget = true
    editingTargetId = targetId
    currentSkin = skin or {}
    OpenHairMenu()
end)

RegisterNetEvent('xl_hair:applyChange')
AddEventHandler('xl_hair:applyChange', function(type, data)
    local ped = PlayerPedId()
    if type == 'hair' then
        SetPedComponentVariation(ped, 2, data.hairId, data.textureId, 2)
    elseif type == 'hairColor' then
        SetPedHairColor(ped, data.color1, data.color2)
    elseif type == 'beard' then
        SetPedHeadOverlay(ped, 1, data.beardId, data.opacity)
    elseif type == 'beardColor' then
        SetPedHeadOverlayColor(ped, 1, 1, data.color, data.color)
    elseif type == 'eyebrows' then
        SetPedHeadOverlay(ped, 2, data.id, data.opacity)
    elseif type == 'eyebrowColor' then
        SetPedHeadOverlayColor(ped, 2, 1, data.color1, data.color2)
    elseif type == 'makeup' then
        SetPedHeadOverlay(ped, 4, data.id, data.opacity)
    elseif type == 'makeupColor' then
        SetPedHeadOverlayColor(ped, 4, 1, data.color1, data.color2)
    elseif type == 'lipstick' then
        SetPedHeadOverlay(ped, 8, data.id, data.opacity)
    elseif type == 'lipstickColor' then
        SetPedHeadOverlayColor(ped, 8, 1, data.color1, data.color2)
    elseif type == 'chestHair' then
        SetPedHeadOverlay(ped, 10, data.id, data.opacity)
    elseif type == 'chestHairColor' then
        SetPedHeadOverlayColor(ped, 10, 1, data.color, data.color)
    elseif type == 'bodyBlemish' then
        SetPedHeadOverlay(ped, 11, data.id, data.opacity)
    elseif type == 'blush' then
        SetPedHeadOverlay(ped, 5, data.id, data.opacity)
    elseif type == 'blushColor' then
        SetPedHeadOverlayColor(ped, 5, 1, data.color, data.color)
    elseif type == 'appearance' then
        if data.hairStyle then SetPedComponentVariation(ped, 2, data.hairStyle, 0, 2) end
        if data.beardStyle then SetPedHeadOverlay(ped, 1, data.beardStyle, 1.0) end
        if data.eyebrowsStyle then SetPedHeadOverlay(ped, 2, data.eyebrowsStyle, 1.0) end
        if data.makeupStyle then SetPedHeadOverlay(ped, 4, data.makeupStyle, 1.0) end
        if data.lipstickStyle then SetPedHeadOverlay(ped, 8, data.lipstickStyle, 1.0) end
        if data.chestHair then SetPedHeadOverlay(ped, 10, data.chestHair, 1.0) end
        if data.bodyBlemish then SetPedHeadOverlay(ped, 11, data.bodyBlemish, 1.0) end
        if data.blush then SetPedHeadOverlay(ped, 5, data.blush, 1.0) end
    end
end)

RegisterNetEvent('xl_hair:freezeTarget')
AddEventHandler('xl_hair:freezeTarget', function(freeze)
    if freeze then
        FreezePlayer()
    else
        UnfreezePlayer()
    end
end)

local function GetTargetPed()
    if isEditingTarget and editingTargetId then
        local targetPlayer = GetPlayerFromServerId(editingTargetId)
        if targetPlayer ~= -1 then
            return GetPlayerPed(targetPlayer)
        end
    end
    return PlayerPedId()
end

local function getPlayerGender()
    local ped = GetTargetPed()
    local model = GetEntityModel(ped)
    if model == GetHashKey("mp_m_freemode_01") then
        return "male"
    elseif model == GetHashKey("mp_f_freemode_01") then
        return "female"
    else
        return "male"
    end
end
local function applyHair()
    local ped = PlayerPedId()
    local hairId = currentSkin and currentSkin.drawables and currentSkin.drawables.hair and currentSkin.drawables.hair.did or 0
    local hairTex = currentSkin and currentSkin.drawables and currentSkin.drawables.hair and currentSkin.drawables.hair.tex or 0
    SetPedComponentVariation(ped, 2, hairId, hairTex, 2)
end
local function applyHairColor()
    local ped = PlayerPedId()
    local color1 = currentSkin and currentSkin.hairColor and currentSkin.hairColor.hair or 0
    local color2 = currentSkin and currentSkin.hairColor and currentSkin.hairColor.highlight or 0
    SetPedHairColor(ped, color1, color2)
end
local function applyBeard()
    local ped = PlayerPedId()
    local beardId = currentSkin and currentSkin.drawables and currentSkin.drawables.beard and currentSkin.drawables.beard.did or 0
    local beardOpacity = currentSkin and currentSkin.drawables and currentSkin.drawables.beard and currentSkin.drawables.beard.tex or 1.0
    SetPedHeadOverlay(ped, 1, beardId, beardOpacity)
end
local function applyBeardColor()
    local ped = PlayerPedId()
    local color = currentSkin and currentSkin.beardColor and currentSkin.beardColor.primary or 0
    SetPedHeadOverlayColor(ped, 1, 1, color, color)
end
local function applyEyebrows()
    local ped = PlayerPedId()
    local id = currentSkin and currentSkin.drawables and currentSkin.drawables.eyebrows and currentSkin.drawables.eyebrows.did or 0
    local opacity = currentSkin and currentSkin.drawables and currentSkin.drawables.eyebrows and currentSkin.drawables.eyebrows.tex or 1.0
    SetPedHeadOverlay(ped, 2, id, opacity)
end
local function applyEyebrowColor()
    local ped = PlayerPedId()
    local color1 = currentSkin and currentSkin.eyebrowColor and currentSkin.eyebrowColor.primary or 0
    local color2 = currentSkin and currentSkin.eyebrowColor and currentSkin.eyebrowColor.secondary or 0
    SetPedHeadOverlayColor(ped, 2, 1, color1, color2)
end
local function applyMakeup()
    local ped = PlayerPedId()
    local id = currentSkin and currentSkin.drawables and currentSkin.drawables.makeup and currentSkin.drawables.makeup.did or 0
    local opacity = currentSkin and currentSkin.drawables and currentSkin.drawables.makeup and currentSkin.drawables.makeup.tex or 1.0
    SetPedHeadOverlay(ped, 4, id, opacity)
end
local function applyMakeupColor()
    local ped = PlayerPedId()
    local color1 = currentSkin and currentSkin.makeupColor and currentSkin.makeupColor.primary or 0
    local color2 = currentSkin and currentSkin.makeupColor and currentSkin.makeupColor.secondary or 0
    SetPedHeadOverlayColor(ped, 4, 1, color1, color2)
end
local function applyLipstick()
    local ped = PlayerPedId()
    local id = currentSkin and currentSkin.drawables and currentSkin.drawables.lipstick and currentSkin.drawables.lipstick.did or 0
    local opacity = currentSkin and currentSkin.drawables and currentSkin.drawables.lipstick and currentSkin.drawables.lipstick.tex or 1.0
    SetPedHeadOverlay(ped, 8, id, opacity)
end
local function applyLipstickColor()
    local ped = PlayerPedId()
    local color1 = currentSkin and currentSkin.lipstickColor and currentSkin.lipstickColor.primary or 0
    local color2 = currentSkin and currentSkin.lipstickColor and currentSkin.lipstickColor.secondary or 0
    SetPedHeadOverlayColor(ped, 8, 1, color1, color2)
end
local function applyChestHair()
    local ped = PlayerPedId()
    local id = currentSkin and currentSkin.drawables and currentSkin.drawables.chestHair and currentSkin.drawables.chestHair.did or 0
    local opacity = currentSkin and currentSkin.drawables and currentSkin.drawables.chestHair and currentSkin.drawables.chestHair.tex or 1.0
    SetPedHeadOverlay(ped, 10, id, opacity)
end
local function applyChestHairColor()
    local ped = PlayerPedId()
    local color = currentSkin and currentSkin.chestHairColor and currentSkin.chestHairColor.primary or 0
    SetPedHeadOverlayColor(ped, 10, 1, color, color)
end
local function applyBodyBlemish()
    local ped = PlayerPedId()
    local id = currentSkin and currentSkin.drawables and currentSkin.drawables.bodyBlemish and currentSkin.drawables.bodyBlemish.did or 0
    local opacity = currentSkin and currentSkin.drawables and currentSkin.drawables.bodyBlemish and currentSkin.drawables.bodyBlemish.tex or 1.0
    SetPedHeadOverlay(ped, 11, id, opacity)
end
local function applyBlush()
    local ped = PlayerPedId()
    local id = currentSkin and currentSkin.drawables and currentSkin.drawables.blush and currentSkin.drawables.blush.did or 0
    local opacity = currentSkin and currentSkin.drawables and currentSkin.drawables.blush and currentSkin.drawables.blush.tex or 1.0
    SetPedHeadOverlay(ped, 5, id, opacity)
end
local function applyBlushColor()
    local ped = PlayerPedId()
    local color = currentSkin and currentSkin.blushColor and currentSkin.blushColor.primary or 0
    SetPedHeadOverlayColor(ped, 5, 1, color, color)
end
local function CanUseHairInterface()
    if not Config.Jobs then
        return true
    end
    local playerData = ESX.GetPlayerData()
    if not playerData or not playerData.job or not playerData.job.name then
        return false
    end
    if playerData.job.name == 'barber' then
        return true
    end
    return false
end
RegisterNUICallback('xl_hair:updateHair', function(data, cb)
    local hairId = data.hairId or 0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.hair then currentSkin.drawables.hair = {} end
    currentSkin.drawables.hair.did = hairId
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'hair', {
            hairId = hairId,
            textureId = currentSkin.drawables.hair.tex or 0
        })
    else
        local ped = PlayerPedId()
        SetPedComponentVariation(ped, 2, hairId, currentSkin.drawables.hair.tex or 0, 2)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateHairColor', function(data, cb)
    local color1 = data.primaryColor or 0
    local color2 = data.secondaryColor or 0
    if not currentSkin.hairColor then currentSkin.hairColor = {} end
    currentSkin.hairColor.hair = color1
    currentSkin.hairColor.highlight = color2
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'hairColor', {
            color1 = color1,
            color2 = color2
        })
    else
        local ped = PlayerPedId()
        SetPedHairColor(ped, color1, color2)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateHairTexture', function(data, cb)
    local tex = data.textureId or 0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.hair then currentSkin.drawables.hair = {} end
    currentSkin.drawables.hair.tex = tex
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'hair', {
            hairId = currentSkin.drawables.hair.did or 0,
            textureId = tex
        })
    else
        local ped = PlayerPedId()
        local hairId = GetPedDrawableVariation(ped, 2)
        SetPedComponentVariation(ped, 2, hairId, tex, 2)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateBeard', function(data, cb)
    local beardId = data.beardId or 0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.beard then currentSkin.drawables.beard = {} end
    currentSkin.drawables.beard.did = beardId
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'beard', {
            beardId = beardId,
            opacity = currentSkin.drawables.beard.tex or 1.0
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 1, beardId, currentSkin.drawables.beard.tex or 1.0)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateBeardColor', function(data, cb)
    local color = data.colorId or 0
    if not currentSkin.beardColor then currentSkin.beardColor = {} end
    currentSkin.beardColor.primary = color
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'beardColor', {
            color = color
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlayColor(ped, 1, 1, color, color)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateEyebrows', function(data, cb)
    local id = data.eyebrowId or 0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.eyebrows then currentSkin.drawables.eyebrows = {} end
    currentSkin.drawables.eyebrows.did = id
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'eyebrows', {
            id = id,
            opacity = currentSkin.drawables.eyebrows.tex or 1.0
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 2, id, currentSkin.drawables.eyebrows.tex or 1.0)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateEyebrowColor', function(data, cb)
    local color1 = data.primaryColor or 0
    local color2 = data.secondaryColor or 0
    if not currentSkin.eyebrowColor then currentSkin.eyebrowColor = {} end
    currentSkin.eyebrowColor.primary = color1
    currentSkin.eyebrowColor.secondary = color2
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'eyebrowColor', {
            color1 = color1,
            color2 = color2
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlayColor(ped, 2, 1, color1, color2)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateMakeup', function(data, cb)
    local id = data.makeupId or 0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.makeup then currentSkin.drawables.makeup = {} end
    currentSkin.drawables.makeup.did = id
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'makeup', {
            id = id,
            opacity = currentSkin.drawables.makeup.tex or 1.0
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 4, id, currentSkin.drawables.makeup.tex or 1.0)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateMakeupColor', function(data, cb)
    local color1 = data.primaryColor or 0
    local color2 = data.secondaryColor or 0
    if not currentSkin.makeupColor then currentSkin.makeupColor = {} end
    currentSkin.makeupColor.primary = color1
    currentSkin.makeupColor.secondary = color2
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'makeupColor', {
            color1 = color1,
            color2 = color2
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlayColor(ped, 4, 1, color1, color2)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateLipstick', function(data, cb)
    local id = data.lipstickId or 0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.lipstick then currentSkin.drawables.lipstick = {} end
    currentSkin.drawables.lipstick.did = id
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'lipstick', {
            id = id,
            opacity = currentSkin.drawables.lipstick.tex or 1.0
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 8, id, currentSkin.drawables.lipstick.tex or 1.0)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateLipstickColor', function(data, cb)
    local color1 = data.primaryColor or 0
    local color2 = data.secondaryColor or 0
    if not currentSkin.lipstickColor then currentSkin.lipstickColor = {} end
    currentSkin.lipstickColor.primary = color1
    currentSkin.lipstickColor.secondary = color2
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'lipstickColor', {
            color1 = color1,
            color2 = color2
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlayColor(ped, 8, 1, color1, color2)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateChestHair', function(data, cb)
    local id = data.chestHairId or 0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.chestHair then currentSkin.drawables.chestHair = {} end
    currentSkin.drawables.chestHair.did = id
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'chestHair', {
            id = id,
            opacity = currentSkin.drawables.chestHair.tex or 1.0
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 10, id, currentSkin.drawables.chestHair.tex or 1.0)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateChestHairColor', function(data, cb)
    local color = data.colorId or 0
    if not currentSkin.chestHairColor then currentSkin.chestHairColor = {} end
    currentSkin.chestHairColor.primary = color
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'chestHairColor', {
            color = color
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlayColor(ped, 10, 1, color, color)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateBodyBlemish', function(data, cb)
    local id = data.blemishId or 0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.bodyBlemish then currentSkin.drawables.bodyBlemish = {} end
    currentSkin.drawables.bodyBlemish.did = id
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'bodyBlemish', {
            id = id,
            opacity = currentSkin.drawables.bodyBlemish.tex or 1.0
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 11, id, currentSkin.drawables.bodyBlemish.tex or 1.0)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateBlush', function(data, cb)
    local id = data.blushId or 0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.blush then currentSkin.drawables.blush = {} end
    currentSkin.drawables.blush.did = id
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'blush', {
            id = id,
            opacity = currentSkin.drawables.blush.tex or 1.0
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 5, id, currentSkin.drawables.blush.tex or 1.0)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateBlushColor', function(data, cb)
    local color = data.colorId or 0
    if not currentSkin.blushColor then currentSkin.blushColor = {} end
    currentSkin.blushColor.primary = color
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'blushColor', {
            color = color
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlayColor(ped, 5, 1, color, color)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateHairTattoo', function(data, cb)
    cb(true)
end)
RegisterNUICallback('xl_hair:updateBeardOpacity', function(data, cb)
    local opacity = data.opacity or 1.0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.beard then currentSkin.drawables.beard = {} end
    currentSkin.drawables.beard.tex = opacity
    local beardId = currentSkin.drawables.beard.did or 0
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'beard', {
            beardId = beardId,
            opacity = opacity
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 1, beardId, opacity)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateChestHairOpacity', function(data, cb)
    local opacity = data.opacity or 1.0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.chestHair then currentSkin.drawables.chestHair = {} end
    currentSkin.drawables.chestHair.tex = opacity
    local chestHairId = currentSkin.drawables.chestHair.did or 0
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'chestHair', {
            id = chestHairId,
            opacity = opacity
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 10, chestHairId, opacity)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateBodyBlemishOpacity', function(data, cb)
    local opacity = data.opacity or 1.0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.bodyBlemish then currentSkin.drawables.bodyBlemish = {} end
    currentSkin.drawables.bodyBlemish.tex = opacity
    local blemishId = currentSkin.drawables.bodyBlemish.did or 0
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'bodyBlemish', {
            id = blemishId,
            opacity = opacity
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 11, blemishId, opacity)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateEyebrowOpacity', function(data, cb)
    local opacity = data.opacity or 1.0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.eyebrows then currentSkin.drawables.eyebrows = {} end
    currentSkin.drawables.eyebrows.tex = opacity
    local eyebrowId = currentSkin.drawables.eyebrows.did or 0
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'eyebrows', {
            id = eyebrowId,
            opacity = opacity
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 2, eyebrowId, opacity)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateLipstickOpacity', function(data, cb)
    local opacity = data.opacity or 1.0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.lipstick then currentSkin.drawables.lipstick = {} end
    currentSkin.drawables.lipstick.tex = opacity
    local lipstickId = currentSkin.drawables.lipstick.did or 0
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'lipstick', {
            id = lipstickId,
            opacity = opacity
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 8, lipstickId, opacity)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateMakeupOpacity', function(data, cb)
    local opacity = data.opacity or 1.0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.makeup then currentSkin.drawables.makeup = {} end
    currentSkin.drawables.makeup.tex = opacity
    local makeupId = currentSkin.drawables.makeup.did or 0
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'makeup', {
            id = makeupId,
            opacity = opacity
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 4, makeupId, opacity)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateBlushOpacity', function(data, cb)
    local opacity = data.opacity or 1.0
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.drawables.blush then currentSkin.drawables.blush = {} end
    currentSkin.drawables.blush.tex = opacity
    local blushId = currentSkin.drawables.blush.did or 0
    
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'blush', {
            id = blushId,
            opacity = opacity
        })
    else
        local ped = PlayerPedId()
        SetPedHeadOverlay(ped, 5, blushId, opacity)
    end
    cb(true)
end)
RegisterNUICallback('xl_hair:updateAppearance', function(data, cb)
    local ped = PlayerPedId()
    if isEditingTarget and editingTargetId then
        local syncData = {}
        if data.hairStyle ~= nil then syncData.hairStyle = data.hairStyle end
        if data.beardStyle ~= nil then syncData.beardStyle = data.beardStyle end
        if data.eyebrowsStyle ~= nil then syncData.eyebrowsStyle = data.eyebrowsStyle end
        if data.makeupStyle ~= nil then syncData.makeupStyle = data.makeupStyle end
        if data.lipstickStyle ~= nil then syncData.lipstickStyle = data.lipstickStyle end
        if data.chestHair ~= nil then syncData.chestHair = data.chestHair end
        if data.bodyBlemish ~= nil then syncData.bodyBlemish = data.bodyBlemish end
        if data.blush ~= nil then syncData.blush = data.blush end
        
        TriggerServerEvent('xl_hair:syncChange', editingTargetId, 'appearance', syncData)
        
        -- Update local currentSkin for UI consistency
        if not currentSkin.drawables then currentSkin.drawables = {} end
        if data.hairStyle ~= nil then 
            if not currentSkin.drawables.hair then currentSkin.drawables.hair = {} end
            currentSkin.drawables.hair.did = data.hairStyle 
        end
        if data.beardStyle ~= nil then
            if not currentSkin.drawables.beard then currentSkin.drawables.beard = {} end
            currentSkin.drawables.beard.did = data.beardStyle
        end
        if data.eyebrowsStyle ~= nil then
            if not currentSkin.drawables.eyebrows then currentSkin.drawables.eyebrows = {} end
            currentSkin.drawables.eyebrows.did = data.eyebrowsStyle
        end
        if data.makeupStyle ~= nil then
            if not currentSkin.drawables.makeup then currentSkin.drawables.makeup = {} end
            currentSkin.drawables.makeup.did = data.makeupStyle
        end
        if data.lipstickStyle ~= nil then
            if not currentSkin.drawables.lipstick then currentSkin.drawables.lipstick = {} end
            currentSkin.drawables.lipstick.did = data.lipstickStyle
        end
        if data.chestHair ~= nil then
            if not currentSkin.drawables.chestHair then currentSkin.drawables.chestHair = {} end
            currentSkin.drawables.chestHair.did = data.chestHair
        end
        if data.bodyBlemish ~= nil then
            if not currentSkin.drawables.bodyBlemish then currentSkin.drawables.bodyBlemish = {} end
            currentSkin.drawables.bodyBlemish.did = data.bodyBlemish
        end
        if data.blush ~= nil then
            if not currentSkin.drawables.blush then currentSkin.drawables.blush = {} end
            currentSkin.drawables.blush.did = data.blush
        end
    else
        if not currentSkin.drawables then currentSkin.drawables = {} end
        if data.hairStyle ~= nil then
            if not currentSkin.drawables.hair then currentSkin.drawables.hair = {} end
            currentSkin.drawables.hair.did = data.hairStyle
            SetPedComponentVariation(ped, 2, data.hairStyle, currentSkin.drawables.hair.tex or 0, 2)
        end
        if data.beardStyle ~= nil then
            if not currentSkin.drawables.beard then currentSkin.drawables.beard = {} end
            currentSkin.drawables.beard.did = data.beardStyle
            SetPedHeadOverlay(ped, 1, data.beardStyle, currentSkin.drawables.beard.tex or 1.0)
        end
        if data.eyebrowsStyle ~= nil then
            if not currentSkin.drawables.eyebrows then currentSkin.drawables.eyebrows = {} end
            currentSkin.drawables.eyebrows.did = data.eyebrowsStyle
            SetPedHeadOverlay(ped, 2, data.eyebrowsStyle, currentSkin.drawables.eyebrows.tex or 1.0)
        end
        if data.makeupStyle ~= nil then
            if not currentSkin.drawables.makeup then currentSkin.drawables.makeup = {} end
            currentSkin.drawables.makeup.did = data.makeupStyle
            SetPedHeadOverlay(ped, 4, data.makeupStyle, currentSkin.drawables.makeup.tex or 1.0)
        end
        if data.lipstickStyle ~= nil then
            if not currentSkin.drawables.lipstick then currentSkin.drawables.lipstick = {} end
            currentSkin.drawables.lipstick.did = data.lipstickStyle
            SetPedHeadOverlay(ped, 8, data.lipstickStyle, currentSkin.drawables.lipstick.tex or 1.0)
        end
        if data.chestHair ~= nil then
            if not currentSkin.drawables.chestHair then currentSkin.drawables.chestHair = {} end
            currentSkin.drawables.chestHair.did = data.chestHair
            SetPedHeadOverlay(ped, 10, data.chestHair, currentSkin.drawables.chestHair.tex or 1.0)
        end
        if data.bodyBlemish ~= nil then
            if not currentSkin.drawables.bodyBlemish then currentSkin.drawables.bodyBlemish = {} end
            currentSkin.drawables.bodyBlemish.did = data.bodyBlemish
            SetPedHeadOverlay(ped, 11, data.bodyBlemish, currentSkin.drawables.bodyBlemish.tex or 1.0)
        end
        if data.blush ~= nil then
            if not currentSkin.drawables.blush then currentSkin.drawables.blush = {} end
            currentSkin.drawables.blush.did = data.blush
            SetPedHeadOverlay(ped, 5, data.blush, currentSkin.drawables.blush.tex or 1.0)
        end
    end
    cb(true)
end)
RegisterNetEvent('xl_hair:setSkin', function(skin)
    currentSkin = skin
end)
RegisterNUICallback('xl_hair:changeCategory', function(data, cb)
    previewCategory = data.category
    if previewCategory == 'corps' or previewCategory == 'body' then
        selectedZone = "ZONE_TORSO"
        SetHairCameraToZone(selectedZone)
        RemovePlayerClothes()
    else
        selectedZone = "ZONE_HEAD"
        SetHairCameraToZone(selectedZone)
        RestorePlayerClothes()
    end
    if UpdatePreview then UpdatePreview() end
    cb(true)
end)
local originalSkin = nil
RegisterNUICallback('xl_hair:saveChanges', function(data, cb)
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:saveTargetSkin', editingTargetId)
        SetNuiFocus(false, false)
        SendNUIMessage({ type = "ui", display = false })
        DestroyHairCamera()
        RenderScriptCams(false, true, 0, true, true)
        HideTattooInstructional()
        isEditingTarget = false
        editingTargetId = nil
        cb('ok')
        return
    end

    local changes = data.changes or {}
    local newChoices = {}
    local totalPrice = 0
    for k, v in pairs(changes) do
        local price = Config.Prices[k] or 500
        totalPrice = totalPrice + price
        table.insert(newChoices, {category = k, price = price})
    end
    if #newChoices > 0 then
        SetNuiFocus(false, false)
        SendNUIMessage({ type = "ui", display = false })
        exports['fb_ui']:displayPrompt('Achat', 'Choisissez votre moyen de paiement', false, {
            {
                text = 'Payer en espèces',
                style = { color = 'green', active = true, icon = 'money' },
                cb = function()
                    local appearance = exports['illenium-appearance']:getPedAppearance(PlayerPedId())
                    TriggerServerEvent('xl_hair:saveCharacterData', appearance)
                    TriggerServerEvent('xl_hair:requestPayment', totalPrice, appearance)
                    DestroyHairCamera()
                    RenderScriptCams(false, true, 0, true, true)
                    HideTattooInstructional()
                    UnfreezePlayer()
                end
            },
            {
                text = 'Payer par carte bancaire',
                style = { color = 'blue', active = true, icon = 'credit_card' },
                cb = function()
                    ESX.TriggerServerCallback('bank:getBankAccounts', function(list)
                        if not list or #list == 0 then
                            ESX.ShowNotification('~r~Aucun compte bancaire détecté')
                            return
                        end
                        local options = {}
                        for _, acc in ipairs(list) do
                            local label = (acc.name or 'Compte') .. ' (' .. tostring(acc.iban) .. ')'
                            table.insert(options, {
                                text = label,
                                style = { color = 'blue', active = true, icon = 'credit_card' },
                                cb = function()
                                    local appearance = exports['illenium-appearance']:getPedAppearance(PlayerPedId())
                                    TriggerServerEvent('xl_hair:requestCardPayment', totalPrice, appearance, acc.iban)
                                    DestroyHairCamera()
                                    RenderScriptCams(false, true, 0, true, true)
                                    HideTattooInstructional()
                                    UnfreezePlayer()
                                end
                            })
                        end
                        table.insert(options, {
                            text = 'Annuler',
                            style = { color = 'red', active = true, icon = 'cancel' },
                            cb = function() end
                        })
                        exports['fb_ui']:displayPrompt('Choisir un compte', 'Sélectionnez le compte à débiter', false, options)
                    end)
                    SetNuiFocus(true, true)
                    TriggerEvent('fb:disableControlActions', 'shop', true)
                end
            },
            {
                text = 'Annuler',
                style = { color = 'red', active = true, icon = 'cancel' },
                cb = function()
                    if originalSkin then
                        currentSkin = json.decode(originalSkin)
                        applyHair()
                        applyHairColor()
                        applyBeard()
                        applyBeardColor()
                        applyEyebrows()
                        applyEyebrowColor()
                        applyMakeup()
                        applyMakeupColor()
                        applyLipstick()
                        applyLipstickColor()
                        applyChestHair()
                        applyChestHairColor()
                        applyBodyBlemish()
                        applyBlush()
                        applyBlushColor()
                    end
                    ESX.ShowNotification('~r~Changements annulés')
                    DestroyHairCamera()
                    RenderScriptCams(false, true, 0, true, true)
                    HideTattooInstructional()
                    UnfreezePlayer()
                end
            }
        })
    else
        ESX.ShowNotification('~r~Aucune modification à valider')
        SetNuiFocus(false, false)
        SendNUIMessage({ type = "ui", display = false })
    end
    cb('ok')
end)
RegisterNUICallback('xl_hair:closeMenu', function(data, cb)
    if isEditingTarget and editingTargetId then
        TriggerServerEvent('xl_hair:cancelTargetEdit', editingTargetId)
    end
    isEditingTarget = false
    editingTargetId = nil
    UnfreezePlayer()
    DestroyHairCamera()
    RenderScriptCams(false, false, 0, true, true) 
    RestorePlayerClothes()
    camZoom = 1.0
    camRotation = 0.0
    currentZone = "ZONE_HEAD"
    if originalSkin then
        currentSkin = json.decode(originalSkin)
        applyHair()
        applyHairColor()
        applyBeard()
        applyBeardColor()
        applyEyebrows()
        applyEyebrowColor()
        applyMakeup()
        applyMakeupColor()
        applyLipstick()
        applyLipstickColor()
        applyChestHair()
        applyChestHairColor()
        applyBodyBlemish()
        applyBlush()
        applyBlushColor()
    end
    HideTattooInstructional()
    display = false
    SetNuiFocus(false, false)
    Citizen.Wait(100)
    SetNuiFocus(false, false)
    cb(true)
end)
RegisterNetEvent('xl_hair:openHairMenuForTarget')
AddEventHandler('xl_hair:openHairMenuForTarget', function()
    OpenHairMenu()
end)
local function GetClosestPlayer()
    local players = GetActivePlayers()
    local closestDistance = -1
    local closestPlayer = -1
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    for _, playerId in ipairs(players) do
        if playerId ~= PlayerId() then
            local targetPed = GetPlayerPed(playerId)
            local targetCoords = GetEntityCoords(targetPed)
            local distance = #(playerCoords - targetCoords)
            if closestDistance == -1 or distance < closestDistance then
                closestPlayer = playerId
                closestDistance = distance
            end
        end
    end
    return closestPlayer, closestDistance
end
function IsPlayerInHairSalon()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    for _, salon in ipairs(hairSalons) do
        local dist = #(playerCoords - vector3(salon.x, salon.y, salon.z))
        if dist < 2.0 then
            return true, salon
        end
    end
    return false, nil
end
local camOffsets = {
    ZONE_HEAD = {x = 0.0, y = 1.0, z = 0.68},
    ZONE_TORSO = {x = 0.0, y = 1.5, z = 0.5},
}
local camZoom = 1.0
local camRotation = 0.0
local selectedZone = "ZONE_HEAD"
local function GetTargetPed()
    if isEditingTarget and editingTargetId then
        local targetPlayer = GetPlayerFromServerId(editingTargetId)
        if targetPlayer ~= -1 then
            return GetPlayerPed(targetPlayer)
        end
    end
    return PlayerPedId()
end

function CreateHairCamera(zone)
    if hairCam then DestroyHairCamera() end
    local ped = GetTargetPed()
    hairCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    camZoom = 1.0
    camRotation = 0.0
    selectedZone = zone or "ZONE_HEAD"
    SetHairCameraToZone(selectedZone)
    SetCamActive(hairCam, true)
    RenderScriptCams(true, false, 0, true, true)
end
function DestroyHairCamera()
    if hairCam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(hairCam, false)
        hairCam = nil
    end
end
function SetHairCameraToZone(zone)
    if not hairCam then return end
    local ped = GetTargetPed()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local offset = camOffsets[zone or "ZONE_TORSO"]
    local rotatedHeading = heading + camRotation
    local zoomedOffset = {
        x = offset.x,
        y = offset.y * camZoom,
        z = offset.z
    }
    local camX = coords.x + (zoomedOffset.x * math.cos(math.rad(rotatedHeading)) - zoomedOffset.y * math.sin(math.rad(rotatedHeading)))
    local camY = coords.y + (zoomedOffset.x * math.sin(math.rad(rotatedHeading)) + zoomedOffset.y * math.cos(math.rad(rotatedHeading)))
    local camZ = coords.z + zoomedOffset.z
    SetCamCoord(hairCam, camX, camY, camZ)
    if zone == "ZONE_HEAD" then
        PointCamAtEntity(hairCam, ped, 0.0, 0.0, 0.6, true)
        SetCamFov(hairCam, 36.0)
    else 
        PointCamAtEntity(hairCam, ped, 0.0, 0.0, 0.0, true)
        SetCamFov(hairCam, 52.0)
    end
    SetCamRot(hairCam, 0.0, 0.0, rotatedHeading - 180.0, 2)
end
function SetHairCameraToHead(zoom)
    if not hairCam then return end
    local ped = GetTargetPed()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local headingRad = math.rad(heading)
    local camDistance = 0.6 * (zoom or 1.0)
    local camHeight = 0.75
    local camX = coords.x + math.sin(-headingRad + math.rad(camRotation)) * camDistance
    local camY = coords.y + math.cos(-headingRad + math.rad(camRotation)) * camDistance
    local camZ = coords.z + camHeight
    SetCamCoord(hairCam, camX, camY, camZ)
    PointCamAtEntity(hairCam, ped, 0.0, 0.0, camHeight, true)
    SetCamRot(hairCam, 0.0, 0.0, heading - 180.0 + camRotation, 2)
    SetCamFov(hairCam, 40.0)
end
function ZoomHeadCamera(direction)
    camZoom = math.max(0.1, math.min(2.0, camZoom + (direction > 0 and -0.1 or 0.1)))
    SetHairCameraToHead(camZoom)
end
function ZoomTorsoCamera(direction)
    camZoom = math.max(0.7, math.min(1.1, camZoom + (direction > 0 and -0.05 or 0.05)))
    SetHairCameraToZone("ZONE_TORSO")
end
function RotateHeadCamera(direction)
    local rotationSpeed = 2.0
    if direction > 0 then
        camRotation = camRotation + rotationSpeed
    else
        camRotation = camRotation - rotationSpeed
    end
    SetHairCameraToHead(camZoom)
end
function RotateTorsoCamera(direction)
    local rotationSpeed = 2.0
    if direction > 0 then
        camRotation = camRotation + rotationSpeed
    else
        camRotation = camRotation - rotationSpeed
    end
    SetHairCameraToZone("ZONE_TORSO")
end
function ZoomCamera(direction)
    if not hairCam then return end
    local zoomSpeed = 0.1
    if direction > 0 then
        camZoom = math.max(0.5, camZoom - zoomSpeed)
    else
        camZoom = math.min(2.0, camZoom + zoomSpeed)
    end
    SetHairCameraToZone(selectedZone)
end
function RotateCamera(direction)
    if not hairCam then return end
    local rotationSpeed = 2.0
    if direction > 0 then
        camRotation = camRotation + rotationSpeed
    else
        camRotation = camRotation - rotationSpeed
    end
    SetHairCameraToZone(selectedZone)
end
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if display then
            if IsControlJustPressed(0, 241) then
                ZoomCamera(1)
            end
            if IsControlJustPressed(0, 242) then
                ZoomCamera(-1)
            end
            if IsControlPressed(0, 24) then
                local mouseX = GetDisabledControlNormal(0, 1)
                if mouseX ~= 0 then
                    local rotationSpeed = 2.0
                    if mouseX > 0 then
                        RotateCamera(rotationSpeed)
                    else
                        RotateCamera(-rotationSpeed)
                    end
                end
            end
            if IsControlPressed(0, 34) then
                RotateCamera(-1)
            end
            if IsControlPressed(0, 46) then
                RotateCamera(1)
            end
            if IsControlPressed(0, 174) then
                RotateCamera(-1)
            end
            if IsControlPressed(0, 175) then
                RotateCamera(1)
            end
        else
            Citizen.Wait(200)
        end
    end
end)
function FreezePlayer()
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, true)
    SetEntityCollision(ped, false, false)
    SetPlayerControl(PlayerId(), false, 0)
    isPlayerFrozen = true
end
function UnfreezePlayer()
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    SetEntityCollision(ped, true, true)
    SetPlayerControl(PlayerId(), true, 0)
    isPlayerFrozen = false
end
function OpenHairMenu()
    FreezePlayer()
    camZoom = 1.0
    camRotation = 0.0
    DestroyHairCamera()
    CreateHairCamera()
    SetHairCameraToZone(selectedZone or "ZONE_HEAD")
    SetNuiFocus(true, true)
    display = true
    SendNUIMessage({
        type = 'ui',
        display = true,
        character = currentSkin or {},
        maxValues = { max = 600, maxTex = 3 },
        maxBeardValues = { max = 29 },
        maxLipstickValues = { max = 9 },
        maxMakeupValues = { max = 95 },
        gender = getPlayerGender(),
    })
    if not currentSkin then
        currentSkin = {}
    end
    if not currentSkin.drawables then currentSkin.drawables = {} end
    if not currentSkin.hairColor then currentSkin.hairColor = {} end
    if not currentSkin.beardColor then currentSkin.beardColor = {} end
    if not currentSkin.eyebrowColor then currentSkin.eyebrowColor = {} end
    if not currentSkin.makeupColor then currentSkin.makeupColor = {} end
    if not currentSkin.lipstickColor then currentSkin.lipstickColor = {} end
    if not currentSkin.chestHairColor then currentSkin.chestHairColor = {} end
    if not currentSkin.blushColor then currentSkin.blushColor = {} end

    local ped = GetTargetPed()
    ShowTattooInstructional()
    SavePlayerClothes()
    
    currentSkin.drawables.hair = {
        did = GetPedDrawableVariation(ped, 2),
        tex = GetPedTextureVariation(ped, 2)
    }
    currentSkin.hairColor = {
        hair = GetPedHairColor(ped),
        highlight = GetPedHairHighlightColor(ped)
    }
    currentSkin.drawables.beard = {
        did = GetPedHeadOverlayValue(ped, 1),
        tex = GetPedHeadOverlayValue(ped, 1) > -1 and 1.0 or 0.0
    }
    currentSkin.drawables.eyebrows = {
        did = GetPedHeadOverlayValue(ped, 2),
        tex = GetPedHeadOverlayValue(ped, 2) > -1 and 1.0 or 0.0
    }
    currentSkin.drawables.makeup = {
        did = GetPedHeadOverlayValue(ped, 4),
        tex = GetPedHeadOverlayValue(ped, 4) > -1 and 1.0 or 0.0
    }
    currentSkin.drawables.lipstick = {
        did = GetPedHeadOverlayValue(ped, 8),
        tex = GetPedHeadOverlayValue(ped, 8) > -1 and 1.0 or 0.0
    }
    currentSkin.drawables.chestHair = {
        did = GetPedHeadOverlayValue(ped, 10),
        tex = GetPedHeadOverlayValue(ped, 10) > -1 and 1.0 or 0.0
    }
    currentSkin.drawables.bodyBlemish = {
        did = GetPedHeadOverlayValue(ped, 11),
        tex = GetPedHeadOverlayValue(ped, 11) > -1 and 1.0 or 0.0
    }
    currentSkin.drawables.blush = {
        did = GetPedHeadOverlayValue(ped, 5),
        tex = GetPedHeadOverlayValue(ped, 5) > -1 and 1.0 or 0.0
    }

    UnfreezePlayer()
    originalSkin = json.encode(currentSkin)
    Citizen.SetTimeout(100, function()
    end)
end
local cameraControlMode = false
local savedClothes = {}
function CleanupOnStart()
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    SetEntityCollision(ped, true, true)
    SetPlayerControl(PlayerId(), true, 0)
    isPlayerFrozen = false
    if hairCam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(hairCam, false)
        hairCam = nil
    end
    if savedClothes then
        RestorePlayerClothes()
    end
    SetNuiFocus(false, false)
end
Citizen.CreateThread(function()
    Citizen.Wait(1000)
    CleanupOnStart()
end)
function SavePlayerClothes()
    local ped = GetTargetPed()
    savedClothes = {
        torso = GetPedDrawableVariation(ped, 3),
        torsoTexture = GetPedTextureVariation(ped, 3),
        legs = GetPedDrawableVariation(ped, 4),
        legsTexture = GetPedTextureVariation(ped, 4),
        shoes = GetPedDrawableVariation(ped, 6),
        shoesTexture = GetPedTextureVariation(ped, 6),
        accessories = GetPedDrawableVariation(ped, 7),
        accessoriesTexture = GetPedTextureVariation(ped, 7),
        undershirt = GetPedDrawableVariation(ped, 8),
        undershirtTexture = GetPedTextureVariation(ped, 8),
        bodyArmor = GetPedDrawableVariation(ped, 9),
        bodyArmorTexture = GetPedTextureVariation(ped, 9),
        decals = GetPedDrawableVariation(ped, 10),
        decalsTexture = GetPedTextureVariation(ped, 10),
        tops = GetPedDrawableVariation(ped, 11),
        topsTexture = GetPedTextureVariation(ped, 11)
    }
end
function RemovePlayerClothes()
    local ped = GetTargetPed()
    SetPedComponentVariation(ped, 3, 15, 0, 2)
    SetPedComponentVariation(ped, 4, 15, 0, 2)
    SetPedComponentVariation(ped, 6, 34, 0, 2)
    SetPedComponentVariation(ped, 7, 0, 0, 2)
    SetPedComponentVariation(ped, 8, 15, 0, 2)
    SetPedComponentVariation(ped, 9, 0, 0, 2)
    SetPedComponentVariation(ped, 10, 0, 0, 2)
    SetPedComponentVariation(ped, 11, 15, 0, 2)
end
function RestorePlayerClothes()
    local ped = GetTargetPed()
    if savedClothes then
        SetPedComponentVariation(ped, 3, savedClothes.torso, savedClothes.torsoTexture, 2)
        SetPedComponentVariation(ped, 4, savedClothes.legs, savedClothes.legsTexture, 2)
        SetPedComponentVariation(ped, 6, savedClothes.shoes, savedClothes.shoesTexture, 2)
        SetPedComponentVariation(ped, 7, savedClothes.accessories, savedClothes.accessoriesTexture, 2)
        SetPedComponentVariation(ped, 8, savedClothes.undershirt, savedClothes.undershirtTexture, 2)
        SetPedComponentVariation(ped, 9, savedClothes.bodyArmor, savedClothes.bodyArmorTexture, 2)
        SetPedComponentVariation(ped, 10, savedClothes.decals, savedClothes.decalsTexture, 2)
        SetPedComponentVariation(ped, 11, savedClothes.tops, savedClothes.topsTexture, 2)
    end
end

function ShowTattooInstructional()
    if scaleform then
        SetScaleformMovieAsNoLongerNeeded(scaleform)
        scaleform = nil
    end
    scaleform = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
    while not HasScaleformMovieLoaded(scaleform) do
        Citizen.Wait(0)
    end
    PushScaleformMovieFunction(scaleform, "CLEAR_ALL")
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "TOGGLE_MOUSE_BUTTONS")
    PushScaleformMovieFunctionParameterBool(false)
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(0)
    PushScaleformMovieMethodParameterString("~INPUT_WEAPON_WHEEL_PREV~")
    PushScaleformMovieFunctionParameterString("Zoom avant")
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(1)
    PushScaleformMovieMethodParameterString("~INPUT_WEAPON_WHEEL_NEXT~")
    PushScaleformMovieFunctionParameterString("Zoom arrière")
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(2)
    PushScaleformMovieMethodParameterString("~INPUT_MOVE_LEFT_ONLY~")
    PushScaleformMovieFunctionParameterString("Tourner à gauche")
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(3)
    PushScaleformMovieMethodParameterString("~INPUT_PICKUP~")
    PushScaleformMovieFunctionParameterString("Tourner à droite")
    PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
    PushScaleformMovieFunctionParameterInt(-1)
    PopScaleformMovieFunctionVoid()
end
function HideTattooInstructional()
    if scaleform then
        SetScaleformMovieAsNoLongerNeeded(scaleform)
        scaleform = nil
    end
end
function RenderTattooInstructional()
    if scaleform then
        DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255, 0)
    end
end
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if hairCam then
            RenderTattooInstructional()
        end
    end
end)
RegisterNUICallback('xl_hair:confirmPayment', function(data, cb)
    local appearance = exports['illenium-appearance']:getPedAppearance(PlayerPedId())
    TriggerServerEvent('xl_hair:saveCharacterData', appearance)
    SetNuiFocus(false, false)
    SendNUIMessage({ type = "ui", display = false })
    cb(true)
end)
RegisterNUICallback('xl_hair:cancelPayment', function(data, cb)
    if originalSkin then
        currentSkin = json.decode(originalSkin)
        applyHair()
        applyHairColor()
        applyBeard()
        applyBeardColor()
        applyEyebrows()
        applyEyebrowColor()
        applyMakeup()
        applyMakeupColor()
        applyLipstick()
        applyLipstickColor()
        applyChestHair()
        applyChestHairColor()
        applyBodyBlemish()
        applyBlush()
        applyBlushColor()
    end
    ESX.ShowNotification('~r~Changements annulés')
    SetNuiFocus(false, false)
    SendNUIMessage({ type = "ui", display = false })
    cb(true)
end)
function CloseHairMenu()
    UnfreezePlayer()
    DestroyHairCamera()
    SetNuiFocus(false, false)
    display = false
    SendNUIMessage({ type = "ui", display = false })
end
RegisterNUICallback('rotateCamera', function(data, cb)
    RotateCamera(data.direction)
    cb('ok')
end)
RegisterNUICallback('zoomCamera', function(data, cb)
    ZoomCamera(data.direction)
    cb('ok')
end)
AddEventHandler('esx:playerLoaded', function()
    TriggerServerEvent('xl_hair:requestCharacterSkin')
end)
AddEventHandler('playerSpawned', function()
    Citizen.Wait(2000)
    LoadPlayerAppearance()
end)
RegisterNetEvent('esx:onPlayerSpawn')
AddEventHandler('esx:onPlayerSpawn', function()
    Citizen.Wait(1000)
    LoadPlayerAppearance()
end)
RegisterNetEvent('esx:onPlayerDeath')
AddEventHandler('esx:onPlayerDeath', function()
    Citizen.Wait(1000)
    LoadPlayerAppearance()
end)
RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    Citizen.Wait(1000)
    LoadPlayerAppearance()
end)
Citizen.CreateThread(function()
    Citizen.Wait(3000)
    TriggerServerEvent('xl_hair:requestCharacterSkin')
end)
RegisterNetEvent('xl_hair:loadCharacterSkin')
AddEventHandler('xl_hair:loadCharacterSkin', function(skin)
    if skin and type(skin) == 'table' then
        local ped = PlayerPedId()
        exports['illenium-appearance']:setPedAppearance(ped, skin)
    end
end)
RegisterCommand(Config.Commandopen, function()
    OpenHairMenu()
end)
RegisterNetEvent('xl_hair:paymentResult')
AddEventHandler('xl_hair:paymentResult', function(success)
    if not success then
        if originalSkin then
            currentSkin = json.decode(originalSkin)
            applyHair()
            applyHairColor()
            applyBeard()
            applyBeardColor()
            applyEyebrows()
            applyEyebrowColor()
            applyMakeup()
            applyMakeupColor()
            applyLipstick()
            applyLipstickColor()
            applyChestHair()
            applyChestHairColor()
            applyBodyBlemish()
            applyBlush()
            applyBlushColor()
        end
        if currentZone == "ZONE_TORSO" then
            RestorePlayerClothes()
        end
        SetNuiFocus(false, false)
        SendNUIMessage({ type = "ui", display = false })
    end
end)

local builder_status = false
local menu_builder = nil
local submenu_add = nil
local submenu_edit = nil
local menus_initialized = false
local job_menu = nil
local job_menu_ready = false


Citizen.CreateThread(function()
    Wait(3000)
    if not RageUI then
        return
    end
    local success, err = pcall(function()
        menu_builder = RageUI.CreateMenu("Hair Builder", "Gestion des points de coiffure")
        submenu_add = RageUI.CreateSubMenu(menu_builder, "Ajouter", "Ajouter un point ici")
        submenu_edit = RageUI.CreateSubMenu(menu_builder, "Modifier", "Modifier ce point")
        menu_builder.Closed = function()
            builder_status = false
        end
        job_menu = RageUI.CreateMenu("Salon de coiffure", "Actions")
        job_menu_ready = true
        menus_initialized = true
    end)
    if not success then
    end
end)
local points = {}
local shops = {}
local builder = {
    x = nil,
    y = nil,
    z = nil,
    marker_type = 23,
    marker_color_r = 255,
    marker_color_g = 255,
    marker_color_b = 255,
    blip_name = "Poste",
    blip_color = 1,
    blip_scale = 0.8
}
local selectedPoint = nil
function CloseAllMenus()
    RageUI.Visible(menu_builder, false)
    RageUI.Visible(submenu_add, false)
    RageUI.Visible(submenu_edit, false)
end
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if job_menu_ready and job_menu then
            if IsControlJustPressed(0, 167) then
                if Config.Jobs and not CanUseHairInterface() then
                    ESX.ShowNotification("~r~Accès réservé au métier")
                else
                    RageUI.Visible(job_menu, not RageUI.Visible(job_menu))
                end
            end
            if RageUI.Visible(job_menu) then
                if not RageUI.CurrentMenu then
                    RageUI.CurrentMenu = job_menu
                end
                RageUI.IsVisible(job_menu, function()
                    RageUI.Button("Ouvrir pour moi", nil, {}, true, {
                        onSelected = function()
                            if Config.Jobs and not CanUseHairInterface() then
                                ESX.ShowNotification("~r~Accès réservé au métier")
                                return
                            end
                            OpenHairMenu()
                            RageUI.CloseAll()
                        end
                    })
                    RageUI.Button("Ouvrir pour le joueur le plus proche", nil, {}, true, {
                        onSelected = function()
                            if Config.Jobs and not CanUseHairInterface() then
                                ESX.ShowNotification("~r~Accès réservé au métier")
                                return
                            end
                            local closestPlayer, closestDistance = GetClosestPlayer()
                            if closestPlayer ~= -1 and closestDistance and closestDistance <= 3.0 then
                                local targetServerId = GetPlayerServerId(closestPlayer)
                                TriggerServerEvent("xl_hair:openForTarget", targetServerId)
                                RageUI.CloseAll()
                            else
                                ESX.ShowNotification("~r~Aucun joueur proche")
                            end
                        end
                    })
                end)
            end
        else
            Citizen.Wait(500)
        end
    end
end)
function OpenHairBuilder()
    if builder_status then
        return
    end
    if not menus_initialized or not menu_builder or not submenu_add or not submenu_edit then
        return
    end
    ESX.TriggerServerCallback('xl_hairpos:canUseBuilder', function(canUse)
        if not canUse then
            ESX.ShowNotification('~r~Vous n\'avez pas les permissions')
            return
        end
        if builder_status then
            builder_status = false
            CloseAllMenus()
            return
        else
            builder_status = true
            TriggerServerEvent('xl_hairpos:getPoints')
            CloseAllMenus()
            Wait(100)
            RageUI.Visible(menu_builder, true)
            if builderThread then
                builder_status = false
                Wait(100)
                builderThread = nil
            end
            builderThread = CreateThread(function()
                while builder_status do
                    Wait(1)
                    if not menu_builder then
                        builder_status = false
                        break
                    end
                    if not RageUI.Visible(menu_builder) and not RageUI.Visible(submenu_add) and not RageUI.Visible(submenu_edit) then
                        builder_status = false
                        break
                    end
                    if RageUI.Visible(menu_builder) then
                        RageUI.IsVisible(menu_builder, function()
                            RageUI.Line()
                            RageUI.Button("Créer un Point", nil, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local pos = GetEntityCoords(PlayerPedId())
                                    builder.x = pos.x
                                    builder.y = pos.y
                                    builder.z = pos.z
                                    ESX.ShowNotification('Position : ' .. math.floor(pos.x) .. ', ' .. math.floor(pos.y) .. ', ' .. math.floor(pos.z))
                                end
                            }, submenu_add)
                            RageUI.Line()
                            for i, point in ipairs(points) do
                                RageUI.Button("#"..point.id.." - "..(point.blip_name or "Point"), "~b~Blip: ~s~"..(point.blip_name or "Point").." | ~b~Couleur: ~s~"..(point.blip_color or 1), {RightLabel = "Supprimer"}, true, {
                                    onSelected = function()
                                        selectedPoint = point
                                    end
                                }, submenu_edit)
                            end
                        end)
                    end
                    if not submenu_add then
                        builder_status = false
                        break
                    end
                    if RageUI.Visible(submenu_add) then
                        RageUI.IsVisible(submenu_add, function()
                            RageUI.Line()
                            RageUI.Button("Position actuelle", "X: " .. math.floor(builder.x or 0) .. " | Y: " .. math.floor(builder.y or 0) .. " | Z: " .. math.floor(builder.z or 0), {}, false, {})
                            RageUI.Separator("Configuration Marker")
                            RageUI.Button("Type Marker", "Type: " .. builder.marker_type, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Type de marker (1-43):", tostring(builder.marker_type), 2)
                                    if input and tonumber(input) then
                                        builder.marker_type = tonumber(input)
                                        ESX.ShowNotification('Type marker : ' .. builder.marker_type)
                                    end
                                end
                            })
                            RageUI.Button("Couleur Marker R", "Rouge: " .. builder.marker_color_r, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Couleur Rouge (0-255):", tostring(builder.marker_color_r), 3)
                                    if input and tonumber(input) then
                                        builder.marker_color_r = tonumber(input)
                                        ESX.ShowNotification('Couleur R : ' .. builder.marker_color_r)
                                    end
                                end
                            })
                            RageUI.Button("Couleur Marker G", "Vert: " .. builder.marker_color_g, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Couleur Vert (0-255):", tostring(builder.marker_color_g), 3)
                                    if input and tonumber(input) then
                                        builder.marker_color_g = tonumber(input)
                                        ESX.ShowNotification('Couleur G : ' .. builder.marker_color_g)
                                    end
                                end
                            })
                            RageUI.Button("Couleur Marker B", "Bleu: " .. builder.marker_color_b, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Couleur Bleu (0-255):", tostring(builder.marker_color_b), 3)
                                    if input and tonumber(input) then
                                        builder.marker_color_b = tonumber(input)
                                        ESX.ShowNotification('Couleur B : ' .. builder.marker_color_b)
                                    end
                                end
                            })
                            RageUI.Separator("Configuration Blip")
                            RageUI.Button("Nom du Blip", "Nom: " .. builder.blip_name, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Nom du blip:", builder.blip_name, 50)
                                    if input and input ~= "" then
                                        builder.blip_name = input
                                        ESX.ShowNotification('Nom blip : ' .. builder.blip_name)
                                    end
                                end
                            })
                            RageUI.Button("Couleur Blip", "Couleur: " .. builder.blip_color, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Couleur blip (0-85):", tostring(builder.blip_color), 2)
                                    if input and tonumber(input) then
                                        builder.blip_color = tonumber(input)
                                        ESX.ShowNotification('Couleur blip : ' .. builder.blip_color)
                                    end
                                end
                            })
                            RageUI.Button("Échelle Blip", "Échelle: " .. builder.blip_scale, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    local input = KeyboardInput("Échelle blip (0.1-2.0):", tostring(builder.blip_scale), 4)
                                    if input and tonumber(input) then
                                        builder.blip_scale = tonumber(input)
                                        ESX.ShowNotification('Échelle blip : ' .. builder.blip_scale)
                                    end
                                end
                            })
                            RageUI.Separator("Actions")
                            RageUI.Button("Créer le point", "Utilise les paramètres personnalisés", {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    if builder.x and builder.y and builder.z then
                                        TriggerServerEvent('xl_hairpos:addPoint', {
                                            x = builder.x, 
                                            y = builder.y, 
                                            z = builder.z,
                                            marker_type = builder.marker_type,
                                            marker_color_r = builder.marker_color_r,
                                            marker_color_g = builder.marker_color_g,
                                            marker_color_b = builder.marker_color_b,
                                            blip_name = builder.blip_name,
                                            blip_color = builder.blip_color,
                                            blip_scale = builder.blip_scale,
                                            isBuilder = true
                                        })
                                        ESX.ShowNotification('Nouveau point créé')
                                        builder_status = false
                                        RageUI.Visible(menu_builder, false)
                                        Wait(200)
                                    else
                                        ESX.ShowNotification('~r~Position non définie !')
                                    end
                                end
                            })
                        end)
                    end
                    if not submenu_edit then
                        builder_status = false
                        break
                    end
                    if RageUI.Visible(submenu_edit) then
                        RageUI.IsVisible(submenu_edit, function()
                            RageUI.Separator("Actions")
                            RageUI.Button("~g~Se téléporter", "Se téléporter à la position", {}, true, {
                                onSelected = function()
                                    if selectedPoint then
                                        SetEntityCoords(PlayerPedId(), selectedPoint.x, selectedPoint.y, selectedPoint.z)
                                    end
                                end
                            })
                            RageUI.Button("~r~Supprimer", "ID: " .. (selectedPoint and selectedPoint.id or "N/A"), {}, true, {
                                onSelected = function()
                                    if selectedPoint then
                                        exports['fb_ui']:displayPrompt("Coiffeur", "Supprimer ce point ?", false, {
                                            {
                                                text = 'Supprimer',
                                                style = { color = 'green', active = true, icon = 'trash' },
                                                cb = function()
                                                    TriggerServerEvent('xl_hairpos:removePoint', selectedPoint.id)
                                                    ESX.ShowNotification('Point supprimé')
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
                                end
                            })
                        end)
                    end
                end
            end)
            builderThread = nil
        end
    end)
end
RegisterCommand(Config.Commandbuild, function()
    OpenHairBuilder()
end)
RegisterNetEvent('xl_hairpos:receivePoints')
AddEventHandler('xl_hairpos:receivePoints', function(data)
    points = data or {}
    CreateHairPointBlips()
end)

Citizen.CreateThread(function()
    Wait(1)
    TriggerServerEvent('xl_hairpos:getPoints')
end)
function HasBuilderPermission()
    local xPlayer = ESX.GetPlayerData()
    if not xPlayer or not xPlayer.job then
        return false
    end
    for _, rank in ipairs(Config.AuthorizedRanks) do
        if xPlayer.job.grade_name == rank then
            return true
        end
    end
    return false
end
function KeyboardInput(textEntry, inputText, maxLength)
    local result = exports["input"]:ShowSync(textEntry, false, maxLength, "small_text")
    return result
end
function CreateHairPointBlips()
    for _, point in ipairs(points) do
        if point.blip then
            RemoveBlip(point.blip)
            point.blip = nil
        end
    end
    for _, point in ipairs(points) do
        if point.x and point.y and point.z then
            point.blip = AddBlipForCoord(point.x, point.y, point.z)
            SetBlipSprite(point.blip, 71)
            SetBlipDisplay(point.blip, 4)
            SetBlipScale(point.blip, point.blip_scale or 0.8)
            SetBlipColour(point.blip, point.blip_color or 1)
            SetBlipAsShortRange(point.blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(point.blip_name or "nil")
            EndTextCommandSetBlipName(point.blip)
        end
    end
end
CreateThread(function()
    while true do
        Wait(0)
        for _, point in ipairs(points) do
            local marker_r = point.marker_color_r or 255
            local marker_g = point.marker_color_g or 255
            local marker_b = point.marker_color_b or 255
            DrawMarker(point.marker_type or 23, point.x, point.y, point.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.3, marker_r, marker_g, marker_b, 170, false, true, 2, false, nil, nil, false)
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local distance = #(playerCoords - vector3(point.x, point.y, point.z))
            if distance < 1.5 then
                ESX.ShowHelpNotification(Config.Helpnotif)
                if IsControlJustPressed(0, 38) then
                    if point.isBuilder then
                        OpenHairBuilder()
                    else
                        if Config.Jobs and not CanUseHairInterface() then
                            ESX.ShowNotification("~r~Accès réservé au métier")
                        else
                            OpenHairMenu()
                        end
                    end
                end
            end
        end
    end
end)
function LoadPlayerAppearance()
    local ped = PlayerPedId()
    local appearance = exports['illenium-appearance']:getPedAppearance(ped)
    if appearance then
        exports['illenium-appearance']:setPedAppearance(ped, appearance)
    end
end
