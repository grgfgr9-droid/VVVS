Character = {}
function ApplySkin(skin, ped)
    local playerPed = ped

    for k, v in pairs(skin) do
        Character[k] = v
    end
    

    local face_weight = (Character['face_md_weight'] / 100) + 0.0
    local skin_weight = (Character['skin_md_weight'] / 100) + 0.0
    SetPedHeadBlendData(playerPed, Character['mom'], Character['dad'], 0, Character['mom'], Character['dad'], 0,
        face_weight, skin_weight, 0.0, false)

    SetPedFaceFeature(playerPed, 0, (Character['nose_1'] / 10) + 0.0) -- Nose Width
    SetPedFaceFeature(playerPed, 1, (Character['nose_2'] / 10) + 0.0) -- Nose Peak Height
    SetPedFaceFeature(playerPed, 2, (Character['nose_3'] / 10) + 0.0) -- Nose Peak Length
    SetPedFaceFeature(playerPed, 3, (Character['nose_4'] / 10) + 0.0) -- Nose Bone Height
    SetPedFaceFeature(playerPed, 4, (Character['nose_5'] / 10) + 0.0) -- Nose Peak Lowering
    SetPedFaceFeature(playerPed, 5, (Character['nose_6'] / 10) + 0.0) -- Nose Bone Twist
    SetPedFaceFeature(playerPed, 6, (Character['eyebrows_5'] / 10) + 0.0) -- Eyebrow height
    SetPedFaceFeature(playerPed, 7, (Character['eyebrows_6'] / 10) + 0.0) -- Eyebrow depth
    SetPedFaceFeature(playerPed, 8, (Character['cheeks_1'] / 10) + 0.0) -- Cheekbones Height
    SetPedFaceFeature(playerPed, 9, (Character['cheeks_2'] / 10) + 0.0) -- Cheekbones Width
    SetPedFaceFeature(playerPed, 10, (Character['cheeks_3'] / 10) + 0.0) -- Cheeks Width
    SetPedFaceFeature(playerPed, 11, (Character['eye_squint'] / 10) + 0.0) -- Eyes squint
    SetPedFaceFeature(playerPed, 12, (Character['lip_thickness'] / 10) + 0.0) -- Lip Fullness
    SetPedFaceFeature(playerPed, 13, (Character['jaw_1'] / 10) + 0.0) -- Jaw Bone Width
    SetPedFaceFeature(playerPed, 14, (Character['jaw_2'] / 10) + 0.0) -- Jaw Bone Length
    SetPedFaceFeature(playerPed, 15, (Character['chin_1'] / 10) + 0.0) -- Chin Height
    SetPedFaceFeature(playerPed, 16, (Character['chin_2'] / 10) + 0.0) -- Chin Length
    SetPedFaceFeature(playerPed, 17, (Character['chin_3'] / 10) + 0.0) -- Chin Width
    SetPedFaceFeature(playerPed, 18, (Character['chin_4'] / 10) + 0.0) -- Chin Hole Size
    SetPedFaceFeature(playerPed, 19, (Character['neck_thickness'] / 10) + 0.0) -- Neck Thickness

    SetPedHairColor(playerPed, Character['hair_color_1'], Character['hair_color_2']) -- Hair Color
    SetPedHeadOverlay(playerPed, 3, Character['age_1'], (Character['age_2'] / 10) + 0.0) -- Age + opacity
    SetPedHeadOverlay(playerPed, 0, Character['blemishes_1'], (Character['blemishes_2'] / 10) + 0.0) -- Blemishes + opacity
    SetPedHeadOverlay(playerPed, 1, Character['beard_1'], (Character['beard_2'] / 10) + 0.0) -- Beard + opacity
    SetPedEyeColor(playerPed, Character['eye_color']) -- Eyes color
    SetPedHeadOverlay(playerPed, 2, Character['eyebrows_1'], (Character['eyebrows_2'] / 10) + 0.0) -- Eyebrows + opacity
    SetPedHeadOverlay(playerPed, 4, Character['makeup_1'], (Character['makeup_2'] / 10) + 0.0) -- Makeup + opacity
    SetPedHeadOverlay(playerPed, 8, Character['lipstick_1'], (Character['lipstick_2'] / 10) + 0.0) -- Lipstick + opacity
    SetPedComponentVariation(playerPed, 2, Character['hair_1'], Character['hair_2'], 2) -- Hair
    SetPedHeadOverlayColor(playerPed, 1, 1, Character['beard_3'], Character['beard_4']) -- Beard Color
    SetPedHeadOverlayColor(playerPed, 2, 1, Character['eyebrows_3'], Character['eyebrows_4']) -- Eyebrows Color
    SetPedHeadOverlayColor(playerPed, 4, 2, Character['makeup_3'], Character['makeup_4']) -- Makeup Color
    SetPedHeadOverlayColor(playerPed, 8, 1, Character['lipstick_3'], Character['lipstick_4']) -- Lipstick Color
    SetPedHeadOverlay(playerPed, 5, Character['blush_1'], (Character['blush_2'] / 10) + 0.0) -- Blush + opacity
    SetPedHeadOverlayColor(playerPed, 5, 2, Character['blush_3']) -- Blush Color
    SetPedHeadOverlay(playerPed, 6, Character['complexion_1'], (Character['complexion_2'] / 10) + 0.0) -- Complexion + opacity
    SetPedHeadOverlay(playerPed, 7, Character['sun_1'], (Character['sun_2'] / 10) + 0.0) -- Sun Damage + opacity
    SetPedHeadOverlay(playerPed, 9, Character['moles_1'], (Character['moles_2'] / 10) + 0.0) -- Moles/Freckles + opacity
    SetPedHeadOverlay(playerPed, 10, Character['chest_1'], (Character['chest_2'] / 10) + 0.0) -- Chest Hair + opacity
    SetPedHeadOverlayColor(playerPed, 10, 1, Character['chest_3']) -- Torso Color

    if Character['bodyb_1'] == -1 then
        SetPedHeadOverlay(playerPed, 11, 255, (Character['bodyb_2'] / 10) + 0.0) -- Body Blemishes + opacity
    else
        SetPedHeadOverlay(playerPed, 11, Character['bodyb_1'], (Character['bodyb_2'] / 10) + 0.0)
    end

    if Character['bodyb_3'] == -1 then
        SetPedHeadOverlay(playerPed, 12, 255, (Character['bodyb_4'] / 10) + 0.0)
    else
        SetPedHeadOverlay(playerPed, 12, Character['bodyb_3'], (Character['bodyb_4'] / 10) + 0.0) -- Blemishes 'added body effect' + opacity
    end

    if Character['ears_1'] == -1 then
        ClearPedProp(playerPed, 2)
    else
        SetPedPropIndex(playerPed, 2, Character['ears_1'], Character['ears_2'], 2) -- Ears Accessories
    end

    SetPedComponentVariation(playerPed, 8, Character['tshirt_1'], Character['tshirt_2'], 2) -- Tshirt
    SetPedComponentVariation(playerPed, 11, Character['torso_1'], Character['torso_2'], 2) -- torso parts
    SetPedComponentVariation(playerPed, 3, Character['arms'], Character['arms_2'], 2) -- Arms
    SetPedComponentVariation(playerPed, 10, Character['decals_1'], Character['decals_2'], 2) -- decals
    SetPedComponentVariation(playerPed, 4, Character['pants_1'], Character['pants_2'], 2) -- pants
    SetPedComponentVariation(playerPed, 6, Character['shoes_1'], Character['shoes_2'], 2) -- shoes
    SetPedComponentVariation(playerPed, 1, Character['mask_1'], Character['mask_2'], 2) -- mask
    SetPedComponentVariation(playerPed, 9, Character['bproof_1'], Character['bproof_2'], 2) -- bulletproof
    SetPedComponentVariation(playerPed, 7, Character['chain_1'], Character['chain_2'], 2) -- chain
    SetPedComponentVariation(playerPed, 5, Character['bags_1'], Character['bags_2'], 2) -- Bag

    if Character['helmet_1'] == -1 then
        ClearPedProp(playerPed, 0)
    else
        SetPedPropIndex(playerPed, 0, Character['helmet_1'], Character['helmet_2'], 2) -- Helmet
    end

    if Character['glasses_1'] == -1 then
        ClearPedProp(playerPed, 1)
    else
        SetPedPropIndex(playerPed, 1, Character['glasses_1'], Character['glasses_2'], 2) -- Glasses
    end

    if Character['watches_1'] == -1 then
        ClearPedProp(playerPed, 6)
    else
        SetPedPropIndex(playerPed, 6, Character['watches_1'], Character['watches_2'], 2) -- Watches
    end

    if Character['bracelets_1'] == -1 then
        ClearPedProp(playerPed, 7)
    else
        SetPedPropIndex(playerPed, 7, Character['bracelets_1'], Character['bracelets_2'], 2) -- Bracelets
    end
end



function ApplyPlayerSkinToPed(ped, skin)    
    
        if GetResourceState('illenium-appearance') == 'started' then
                -- Implémentation pour 'illenium-appearance'

                -- Appliquer le mélange de tête
            SetPedHeadBlendData(ped,
                skin.headBlend.shapeFirst, skin.headBlend.shapeSecond, skin.headBlend.shapeThird,   -- shapeFirst, shapeSecond, shapeThird
                skin.headBlend.skinFirst, skin.headBlend.skinSecond, skin.headBlend.skinThird,      -- skinFirst, skinSecond, skinThird
                skin.shapeMix, skin.headBlend.skinMix, skin.headBlend.thirdMix, false)    -- shapeMix, skinMix, thirdMix
            -- Appliquer les traits du visage
            SetPedFaceFeature(ped, 0, skin.faceFeatures.noseWidth / 10.0)        -- Nose Width   -- Nose Peak Height
            SetPedFaceFeature(ped, 3, skin.faceFeatures.noseBoneHigh / 10.0)     -- Nose Bone Height
            SetPedFaceFeature(ped, 4, skin.faceFeatures.nosePeakLowering / 10.0) -- Nose Peak Lowering
            SetPedFaceFeature(ped, 5, skin.faceFeatures.noseBoneTwist / 10.0)    -- Nose Bone Twist
            SetPedFaceFeature(ped, 12, skin.faceFeatures.lipsThickness / 10.0)   -- Lips Thickness
            SetPedFaceFeature(ped, 19, skin.faceFeatures.neckThickness / 10.0)   -- Neck Thickness
            -- Appliquer les overlays (barbe, maquillage, etc.)
            SetPedHeadOverlay(ped, 1, skin.headOverlays.beard.style, skin.headOverlays.beard.opacity / 10.0)   -- Beard
            SetPedHeadOverlayColor(ped, 1, 1, skin.headOverlays.beard.color, skin.headOverlays.beard.secondColor)
            SetPedHeadOverlay(ped, 2, skin.headOverlays.eyebrows.style, skin.headOverlays.eyebrows.opacity / 10.0) -- Eyebrows
            SetPedHeadOverlayColor(ped, 2, 1, skin.headOverlays.eyebrows.color, skin.headOverlays.eyebrows.secondColor)
            SetPedHeadOverlay(ped, 4, skin.headOverlays.makeUp.style, skin.headOverlays.makeUp.opacity / 10.0) -- Makeup
            SetPedHeadOverlayColor(ped, 4, 2, skin.headOverlays.makeUp.color, skin.headOverlays.makeUp.secondColor)
            SetPedHeadOverlay(ped, 8, skin.headOverlays.lipstick.style, skin.headOver or 1 / 10.0)   -- Lips Thickness
            SetPedFaceFeature(ped, 13, skin.faceFeatures.jawBoneWidth / 10.0)    -- Jaw Bone Width
            SetPedFaceFeature(ped, 14, skin.faceFeatures.jawBoneBackSize / 10.0) -- Jaw Bone Back Size
            SetPedFaceFeature(ped, 15, skin.faceFeatures.chinBoneLowering / 10.0) -- Chin Bone Lowering
            --              SetPedFaceFeature(ped, 16, skin.faceFeatures.chinBoneLength / 10.0)  -- Chin Bone Length
            SetPedFaceFeature(ped, 17, skin.faceFeatures.chinBoneSize / 10.0)    -- Chin Bone Size
            SetPedFaceFeature(ped, 18, skin.faceFeatures.chinHole / 10.0)        -- Chin Holelays.lipstick.opacity / 10.0) -- Lipstick
            SetPedHeadOverlayColor(ped, 8, 2, skin.headOverlays.lipstick.color, skin.headOverlays.lipstick.secondColor)

         -- Appliquer les vêtements
        for _, component in ipairs(skin.components) do
            SetPedComponentVariation(ped, component.component_id, component.drawable, component.texture, 2)
        end

        -- Appliquer les accessoires
        for _, prop in ipairs(skin.props) do
            SetPedPropIndex(ped, prop.prop_id, prop.drawable, prop.texture, true)
        end

        SetPedComponentVariation(ped, 2, skin.hair.style, skin.hair.texture, 2) -- Hair
        SetPedHairColor(ped, skin.hair.color, skin.hair.highlight)

        SetPedEyeColor(ped, skin.eyeColor)
        elseif GetResourceState('tgiann-clothing') == 'started' then
                -- Implémentation pour 'tgiann-clothing'

                -- Appliquer le mélange de tête
            SetPedHeadBlendData(ped,
                skin.headBlend.shapeFirst, skin.headBlend.shapeSecond, skin.headBlend.shapeThird,   -- shapeFirst, shapeSecond, shapeThird
                skin.headBlend.skinFirst, skin.headBlend.skinSecond, skin.headBlend.skinThird,      -- skinFirst, skinSecond, skinThird
                skin.shapeMix, skin.headBlend.skinMix, skin.headBlend.thirdMix, false)    -- shapeMix, skinMix, thirdMix
            -- Appliquer les traits du visage
            SetPedFaceFeature(ped, 0, skin.faceFeatures.noseWidth / 10.0)        -- Nose Width   -- Nose Peak Height
            SetPedFaceFeature(ped, 3, skin.faceFeatures.noseBoneHigh / 10.0)     -- Nose Bone Height
            SetPedFaceFeature(ped, 4, skin.faceFeatures.nosePeakLowering / 10.0) -- Nose Peak Lowering
            SetPedFaceFeature(ped, 5, skin.faceFeatures.noseBoneTwist / 10.0)    -- Nose Bone Twist
            SetPedFaceFeature(ped, 12, skin.faceFeatures.lipsThickness / 10.0)   -- Lips Thickness
            SetPedFaceFeature(ped, 19, skin.faceFeatures.neckThickness / 10.0)   -- Neck Thickness
            -- Appliquer les overlays (barbe, maquillage, etc.)
            SetPedHeadOverlay(ped, 1, skin.headOverlays.beard.style, skin.headOverlays.beard.opacity / 10.0)   -- Beard
            SetPedHeadOverlayColor(ped, 1, 1, skin.headOverlays.beard.color, skin.headOverlays.beard.secondColor)
            SetPedHeadOverlay(ped, 2, skin.headOverlays.eyebrows.style, skin.headOverlays.eyebrows.opacity / 10.0) -- Eyebrows
            SetPedHeadOverlayColor(ped, 2, 1, skin.headOverlays.eyebrows.color, skin.headOverlays.eyebrows.secondColor)
            SetPedHeadOverlay(ped, 4, skin.headOverlays.makeUp.style, skin.headOverlays.makeUp.opacity / 10.0) -- Makeup
            SetPedHeadOverlayColor(ped, 4, 2, skin.headOverlays.makeUp.color, skin.headOverlays.makeUp.secondColor)
            SetPedHeadOverlay(ped, 8, skin.headOverlays.lipstick.style, skin.headOver or 1 / 10.0)   -- Lips Thickness
            SetPedFaceFeature(ped, 13, skin.faceFeatures.jawBoneWidth / 10.0)    -- Jaw Bone Width
            SetPedFaceFeature(ped, 14, skin.faceFeatures.jawBoneBackSize / 10.0) -- Jaw Bone Back Size
            SetPedFaceFeature(ped, 15, skin.faceFeatures.chinBoneLowering / 10.0) -- Chin Bone Lowering
            --              SetPedFaceFeature(ped, 16, skin.faceFeatures.chinBoneLength / 10.0)  -- Chin Bone Length
            SetPedFaceFeature(ped, 17, skin.faceFeatures.chinBoneSize / 10.0)    -- Chin Bone Size
            SetPedFaceFeature(ped, 18, skin.faceFeatures.chinHole / 10.0)        -- Chin Holelays.lipstick.opacity / 10.0) -- Lipstick
            SetPedHeadOverlayColor(ped, 8, 2, skin.headOverlays.lipstick.color, skin.headOverlays.lipstick.secondColor)

         -- Appliquer les vêtements
        for _, component in ipairs(skin.components) do
            SetPedComponentVariation(ped, component.component_id, component.drawable, component.texture, 2)
        end

        -- Appliquer les accessoires
        for _, prop in ipairs(skin.props) do
            SetPedPropIndex(ped, prop.prop_id, prop.drawable, prop.texture, true)
        end

        SetPedComponentVariation(ped, 2, skin.hair.style, skin.hair.texture, 2) -- Hair
        SetPedHairColor(ped, skin.hair.color, skin.hair.highlight)

        SetPedEyeColor(ped, skin.eyeColor)
    else
        print("Applying skin")
        ApplySkin(skin, ped)


    end
end

function getSex(skin)
    if GetResourceState('illenium-appearance') == 'started' then
        return skin.model == "mp_f_freemode_01" and 1 or 2
    else 
        return skin.sex == 1 and 1 or 2
    end
end

function PlayEmote(ped,dict,anim)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
    end
    TaskPlayAnim(ped, dict, anim, 8.0, 1.0, -1, 1, 0, 0, 0, 0)
end

clientpeds = {}

count_table = function(t)
    local count = 0
    for _ in pairs(t) do count = count + 1 end
    return count
end


clientpeds_data = {}


RegisterCommand("rm_peds", function()
    for identifier, player in pairs(clientpeds_data) do
        local player = clientpeds[identifier]
        if player then
            if DoesEntityExist(player) then
                DeleteEntityoffline(identifier)
            end
        end
        clientpeds_data[identifier] = nil
    end
end, false)





function addPed(player,identifier)
    clientpeds[identifier] = nil
    clientpeds_data[identifier] = player
    --newTarget(ped)
end

function createped(player,identifier)
    RequestModel(GetHashKey(player.model))
    while not HasModelLoaded(GetHashKey(player.model)) do
        Wait(0)
    end
    local ped = CreatePed(4, GetHashKey(player.model), player.coords.x, player.coords.y, player.coords.z - 0.85, 0.0, false, false)
    SetEntityAsMissionEntity(ped, true, true)
    SetEntityInvincible(ped, true)
    SetEntityCanBeDamaged(ped, false)
    StopPedSpeaking(ped,true)
    DisablePedPainAudio(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    ApplyPlayerSkinToPed(ped, player.skin)
    FreezeEntityPosition(ped, true)
    SetEntityCollision(ped, false, false)
    PlayEmote(ped,config.client.defaultAnimation.dict,config.client.defaultAnimation.anim)
    clientpeds[identifier] = ped
    newTarget(ped)
end

function DeleteEntityoffline(identifier)
    local player = clientpeds[identifier]
    if player then
        SetEntityAsMissionEntity(player, false, false)
        DeleteEntity(player)
        clientpeds[identifier] = nil
    end
end

if config.framework == "qbus" then
    local QBCore = exports['qb-core']:GetCoreObject() -- Adapter en fonction de votre framework
elseif config.framework == "esx" then
    ESX = exports['es_extended']:getSharedObject() -- Adapter en fonction de votre framework
end




Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        for identifier, player in pairs(clientpeds_data) do
            local playerCoords = vector3(player.coords.x, player.coords.y, player.coords.z)
            local distance = #(coords - playerCoords)
            if distance < config.client.RenderDistance then
                local ped = clientpeds[identifier]
                if not ped and not carry then
                    createped(player,identifier)
                end
            else
                local player = clientpeds[identifier]
                if DoesEntityExist(player) then
                    if not carry then
                        DeleteEntityoffline(identifier)
                    end
                end
            end
        end
    end
end)


RegisterCommand("test", function()
    ESX.TriggerServerCallback('getPlayerOfline', function(data)
        for identifier, player in pairs(data) do
            local peds_model = {"mp_f_freemode_01", "mp_m_freemode_01"}
            if player.coords == nil then
                player.coords = {x = 0, y = 0, z = 0}
            end
            if player.skin ~= nil then
                local sex = getSex(player.skin)
                player.model = peds_model[sex]
                addPed(player,identifier)
            end
        end
    end)
end, false)



if config.framework == "esx" then
    RegisterNetEvent('esx:playerLoaded')
    AddEventHandler('esx:playerLoaded', function()
        ESX.TriggerServerCallback('getPlayerOfline', function(data)
            for identifier, player in pairs(data) do
                local peds_model = {"mp_f_freemode_01", "mp_m_freemode_01"}
                if player.coords == nil then
                    player.coords = {x = 0, y = 0, z = 0}
                end
                if player.skin ~= nil then
                    local sex = getSex(player.skin)
                    player.model = peds_model[sex]
                    addPed(player,identifier)
                end
            end
        end)
    end)
elseif config.framework == "qbus" then
    RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
        Citizen.Wait(3000)
        QBCore.Functions.TriggerCallback('getPlayerOfline', function(data)
            for identifier, player in pairs(data) do
                peds_model = {"mp_f_freemode_01", "mp_m_freemode_01"}
                sex = getSex(player.skin)
                player.model = peds_model[sex]
                addPed(player,identifier)
            end
        end)
    end)
end
    



RegisterNetEvent("addPlayerOfline")
AddEventHandler("addPlayerOfline", function(player, identifier)
    local peds_model = {"mp_f_freemode_01", "mp_m_freemode_01"}
    local sex = getSex(player.skin)
    player.model = peds_model[sex]
    addPed(player,identifier)
end)


AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        for identifier, player in pairs(clientpeds) do
            SetEntityAsMissionEntity(player, false, false)
            DeleteEntity(player)
            clientpeds[identifier] = nil
            ClearPedSecondaryTask(GetPlayerPed(-1))
            DetachEntity(GetPlayerPed(-1), true, false)
        end
    end
end)



function IsPedAsOfflinePlayer(ped)
    for identifier, player in pairs(clientpeds) do
        if ped == player then
            return true
        end
    end
    return false
end

function GetOfflinePlayerIdentifier(ped)
    for identifier, player in pairs(clientpeds) do
        if ped == player then
            return identifier
        end
    end
    return nil
end




RegisterNetEvent("off:sync.stopCarryPed")
AddEventHandler("off:sync.stopCarryPed", function(identifier, position)
    local player = clientpeds[identifier]
    if player then
        SetEntityCoords(player, position.x, position.y, position.z - 0.85)
        SetEntityHeading(player, position.heading)
        FreezeEntityPosition(player, true)
        PlayEmote(player,config.client.defaultAnimation.dict,config.client.defaultAnimation.anim)
        SetEntityAlpha(player, 255, false)
    end
    if clientpeds_data[identifier] then
        clientpeds_data[identifier].coords = position
    end
end)




function GetGroundDist()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local ground, z = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z, 0)
    local dist = #(coords - vector3(coords.x, coords.y, z))
    return dist
end



RegisterNetEvent("DeleteEntityoffline-alpha-reset")
AddEventHandler("DeleteEntityoffline-alpha-reset", function(identifier)
    local player = clientpeds[identifier]
    if player then
        SetEntityAlpha(player, 0, false)
    end

end)



RegisterNetEvent("off:sync.carryPed:client")
AddEventHandler("off:sync.carryPed:client", function(identifier)
    local player_lib = 'missfinale_c2mcs_1'
    local player_anim = 'fin_c2_mcs_1_camman'
    local playerPed = PlayerPedId()

    local ped_lib = 'nm'
    local ped_anim = 'firemans_carry'
    local distans2 = 0.27
    local height = 0.63
    local spin = 0.0		
    local length = 100000
    local controlFlag = 49
    local controlFlagTarget = 33
    local targetPed = clientpeds[identifier]

    RequestAnimDict(player_lib)
    while not HasAnimDictLoaded(player_lib) do
        Citizen.Wait(10)
    end

    RequestAnimDict(ped_lib)
    while not HasAnimDictLoaded(ped_lib) do
        Citizen.Wait(10)
    end

    ClearPedTasks(playerPed)
    ClearPedTasks(targetPed)

    carry = true
    TriggerServerEvent("off:sync.carryPed:client.stopDraw", identifier)
    TaskPlayAnim(playerPed, player_lib, player_anim, 8.0, -8.0, length, controlFlag, 0, false, false, false)
    AttachEntityToEntity(targetPed, playerPed, 0, distans2, distans, height, 0.5, 0.5, spin, false, false, false, false, 2, false)
    TaskPlayAnim(targetPed, ped_lib, ped_anim, 8.0, -8.0, length, controlFlagTarget, 0, false, false, false)

    max_dist = config.client.maxDistance

    base_coords = GetEntityCoords(playerPed)


    while carry do
        SetEntityAlpha(targetPed, 255,false)
        if #(base_coords - GetEntityCoords(playerPed)) < max_dist and GetGroundDist() < 2.0 then
            config.helpNotification("Appuyez sur ~INPUT_PICKUP~ pour lâcher la personne")
            if IsControlJustPressed(0, 38) then
                carry = false
                FreezeEntityPosition(targetPed, false)
                ClearPedTasksImmediately(playerPed)
                ClearPedTasksImmediately(targetPed)
                DetachEntity(targetPed, true, true)
                Citizen.Wait(500)
                position = {
                    x = GetEntityCoords(targetPed).x,
                    y = GetEntityCoords(targetPed).y,
                    z = GetEntityCoords(targetPed).z,
                    heading = GetEntityHeading(targetPed)
                }
                TriggerServerEvent('off:sync.stopCarryPed', identifier, position)
                FreezeEntityPosition(targetPed, true)
                PlayEmote(targetPed,config.client.defaultAnimation.dict,config.client.defaultAnimation.anim)
                return
            end
    
            if not IsEntityPlayingAnim(playerPed, player_lib, player_anim, 3) then
                TaskPlayAnim(playerPed, player_lib, player_anim, 8.0, -8.0, length, controlFlag, 0, false, false, false)
            end
            if not IsEntityPlayingAnim(targetPed, ped_lib, ped_anim, 3) then
                TaskPlayAnim(targetPed, ped_lib, ped_anim, 8.0, -8.0, length, controlFlagTarget, 0, false, false, false)
            end
        elseif GetGroundDist() > 2.0 then
            config.helpNotification("Vous ne pouvez pas vous éloigner plus du sol")
        else
            config.helpNotification("Vous ne pouvez pas vous éloigner plus")
        end
        Citizen.Wait(0)
    
    end
end)

local function Spawn()
    Citizen.Wait(config.client.waitTimeForAnimation)
    local dict = "anim@scripted@heist@ig25_beach@male@"
    RequestAnimDict(dict)
    repeat Wait(0) until HasAnimDictLoaded(dict)
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(PlayerPedId())
    local playerHead = GetEntityHeading(PlayerPedId())
    
    local scene = NetworkCreateSynchronisedScene(playerPos.x, playerPos.y, playerPos.z-0.98, 0.0, 0.0, playerHead, 2, false, false, 8.0, 1000.0, 1.0)
    NetworkAddPedToSynchronisedScene(PlayerPedId(), scene, dict, "action", 1000.0, 8.0, 0, 0, 1000.0, 8192)
    NetworkAddSynchronisedSceneCamera(scene, dict, "action_camera")
    NetworkStartSynchronisedScene(scene)
    Citizen.Wait(13000)
    NetworkStopSynchronisedScene(scene)
end



if config.framework == "esx" then
    AddEventHandler("esx:playerLoaded", function()
        if config.client.animationSpawn then 
            Spawn()
        end
    end)
    AddEventHandler("esx:playerLogout", function()
        for identifier, player in pairs(clientpeds) do
            SetEntityAsMissionEntity(player, false, false)
            DeleteEntity(player)
            clientpeds[identifier] = nil
        end
    end)
elseif config.framework == "qbus" then
    RegisterNetEvent("QBCore:Client:OnPlayerLoaded")
    AddEventHandler("QBCore:Client:OnPlayerLoaded", function()
        if config.client.animationSpawn then 
            Spawn()
        end
    end)

    RegisterNetEvent("QBCore:Client:OnPlayerUnload")
    AddEventHandler("QBCore:Client:OnPlayerUnload", function()
        for identifier, player in pairs(clientpeds) do
            SetEntityAsMissionEntity(player, false, false)
            DeleteEntity(player)
            clientpeds[identifier] = nil
        end
    end)
end







RegisterNetEvent("removePlayerOfline")
AddEventHandler("removePlayerOfline", function(identifier)
    local player = clientpeds[identifier]
    if player then
        SetEntityAsMissionEntity(player, false, false)
        DeleteEntity(player)
        while DoesEntityExist(player) do
            Citizen.Wait(1000)
            SetEntityAsMissionEntity(player, false, false)
            DeleteEntity(player)
        end
    end
    if clientpeds[identifier] then
        clientpeds[identifier] = nil
    end
    if clientpeds_data[identifier] then
        clientpeds_data[identifier] = nil
    end
end)


RegisterNetEvent("DeleteEntityoffline")
AddEventHandler("DeleteEntityoffline", function(identifier)
    local player = clientpeds[identifier]
    if player then
        SetEntityAsMissionEntity(player, false, false)
        DeleteEntity(player)
        while DoesEntityExist(player) do
            Citizen.Wait(1000)
            SetEntityAsMissionEntity(player, false, false)
            DeleteEntity(player)
        end
        clientpeds[identifier] = nil
    end
    clientpeds_data[identifier] = nil
end)
