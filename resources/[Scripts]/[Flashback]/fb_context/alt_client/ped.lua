local ECM = exports["fb_context"]

local pnjDejaVendu = {}

local ESX = nil

CreateThread(function()
    while ESX == nil do
        ESX = exports["es_extended"]:getSharedObject()
        Wait(50)
    end

    while not ESX.IsPlayerLoaded() do
        Wait(50)
    end

    ESX.PlayerData = ESX.GetPlayerData()
end)

local HuntAnimals = {
    [GetHashKey('a_c_boar')] = 'viande_1',
    [GetHashKey('a_c_deer')] = 'viande_2',
}

local HuntZone = { coords = vector3(-567.24816894531,5211.8745117188,83.624855041504), radius = 600.0 }

-- ANIMAL HELPERS
local animalModels = {
    "a_c_cat_01", "a_c_chop", "a_c_hen", "a_c_husky", "a_c_rabbit_01",
    "a_c_pug", "a_c_poodle", "a_c_pig", "a_c_retriever", "a_c_rottweiler",
    "a_c_shepherd", "a_c_westy"
}

local activePipiFx = {}
local DogFaceMemory = { friend = {}, enemy = {} }
local MAX_FACE_MEMORY = 5

local function sanitizeFaceMemoryValue(value)
    if value == nil then return nil end
    if type(value) == 'table' then value = value.label or value.name or value.value or value[1] end
    if value == nil then return nil end
    local str = tostring(value)
    str = str:gsub('^%s+', ''):gsub('%s+$', '')
    if str == '' then return nil end
    if #str > 60 then str = str:sub(1, 60) end
    return str
end

local function sanitizeFaceMemoryList(value)
    if value == nil then return nil end
    local list = {}
    local lowerIndex = {}
    local function push(entry)
        local sanitized = sanitizeFaceMemoryValue(entry)
        if not sanitized then return end
        local lowered = sanitized:lower()
        if lowerIndex[lowered] then return end
        table.insert(list, sanitized)
        lowerIndex[lowered] = true
    end
    if type(value) == 'table' then
        for _, entry in ipairs(value) do
            push(entry)
            if MAX_FACE_MEMORY and #list >= MAX_FACE_MEMORY then break end
        end
        if value.value or value.label or value.name then
            if not MAX_FACE_MEMORY or #list < MAX_FACE_MEMORY then
                push(value.value or value.label or value.name)
            end
        end
    else
        push(value)
    end
    if MAX_FACE_MEMORY and #list > MAX_FACE_MEMORY then
        while #list > MAX_FACE_MEMORY do table.remove(list) end
    end
    if #list == 0 then return nil end
    return list
end

local function copyFaceMemoryList(list)
    if type(list) ~= 'table' then return {} end
    local copy = {}
    for i = 1, #list do copy[i] = list[i] end
    return copy
end

local function getFaceMemoryList(metadata, key)
    if type(metadata) ~= 'table' then return nil end
    local memory = metadata.faceMemory
    if type(memory) ~= 'table' then return nil end
    if key == 'friend' then
        return sanitizeFaceMemoryList(memory.friend or memory.friends)
    else
        return sanitizeFaceMemoryList(memory.enemy or memory.enemies)
    end
end

local function refreshDogFaceMemoryFromEntity(entity)
    DogFaceMemory = { friend = {}, enemy = {} }
    if not entity or not DoesEntityExist(entity) then return end
    
    local animalData = nil
    if GetResourceState("fb_animals") == "started" then
        local success, result = pcall(function() return exports.fb_animals:GetAnimalData(entity) end)
        if success then animalData = result end
    end
    
    if animalData and animalData.metadata then
        local metadata = animalData.metadata
        if type(metadata.faceMemory) == 'table' then
            DogFaceMemory.friend = copyFaceMemoryList(getFaceMemoryList(metadata, 'friend'))
            DogFaceMemory.enemy = copyFaceMemoryList(getFaceMemoryList(metadata, 'enemy'))
        end
    end
end

local function IsAnimal(model)
    for _, animal in ipairs(animalModels) do
        if model == GetHashKey(animal) then return true end
    end
    return false
end

local function IsOwnedAnimal(entity)
    if GetResourceState("fb_animals") ~= "started" then return false end
    local success, result = pcall(function() return exports.fb_animals:IsAnimalEntity(entity) end)
    if success then return result end
    return false
end

local function stopPipiFx(entity)
    if not entity then return end
    local fxHandle = activePipiFx[entity]
    if fxHandle then
        StopParticleFxLooped(fxHandle, false)
        activePipiFx[entity] = nil
    end
    RemoveParticleFxFromEntity(entity)
end

local function getAnimalRefusalMessage(reason)
    local messages = {
        LOW_ENERGY = "~r~Votre animal est trop fatigué pour obéir.",
        LOW_ENERGY_CRITICAL = "~r~Votre animal est épuisé et refuse de bouger.",
        LOW_HUNGER = "~r~Votre animal a trop faim pour vous écouter.",
        LOW_THIRST = "~r~Votre animal a trop soif pour obéir.",
        LOW_HAPPINESS = "~r~Votre animal n'a pas envie d'obéir.",
        BASE_REFUSAL = "~o~Votre animal refuse la commande.",
        NOT_SPAWNED = "~r~Vous n'avez pas d'animal déployé.",
        INVALID_ENTITY = "~r~Commande impossible sur cette cible.",
        INVALID_COORDS = "~r~Destination invalide pour l'animal.",
        NO_OWNER = "~r~Impossible de déterminer le propriétaire de l'animal.",
    }
    return messages[reason] or "~r~Votre animal refuse d'obéir."
end

local function attemptAnimalAction(entity, action, params)
    local ok = false
    local reason = "BASE_REFUSAL"
    
    if GetResourceState("fb_animals") == "started" then
        local success, res1, res2 = pcall(function() return exports.fb_animals:AttemptAnimalAction(entity, action, params) end)
        if success then 
            ok = res1
            reason = res2
        end
    end

    if not ok then
        ESX.ShowNotification(getAnimalRefusalMessage(reason))
        return false
    end
    return true
end

local function commandFollowVariant(entity, variant)
    local ok = false
    local reason = "BASE_REFUSAL"

    if GetResourceState("fb_animals") == "started" then
        local success, res1, res2 = pcall(function() return exports.fb_animals:CommandAnimalFollow(entity, variant) end)
        if success then
            ok = res1
            reason = res2
        end
    end

    if not ok then
        ESX.ShowNotification(getAnimalRefusalMessage(reason))
        return false
    end
    return true
end

local function stopAnimalFollowCommand(entity)
    if GetResourceState("fb_animals") == "started" then
        pcall(function() exports.fb_animals:StopAnimalFollow(entity) end)
    end
end

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    -- Check for carried animal
    local carriedAnimal = nil
    if GetResourceState("fb_animals") == "started" then
        local success, result = pcall(function() return exports.fb_animals:GetMyCarriedAnimal() end)
        if success then carriedAnimal = result end
    end

    if carriedAnimal then
            local detachBtn = ECM:AddItem(0, "Détacher l'animal")
            ECM:OnActivate(detachBtn, function()
                DetachEntity(carriedAnimal, true, true)
                ClearPedTasks(PlayerPedId())
            end)
        end

    local ped = hitEntity
    local playerIndex = NetworkGetPlayerIndexFromPed(ped)
    if playerIndex ~= -1 then
        local serverId = GetPlayerServerId(playerIndex)
        local idText = "ID : " .. tostring(serverId)
        local idItem = ECM:AddItem(0, idText)
        ECM:OnActivate(idItem, function()
            lib.setClipboard(tostring(serverId))
            Notification(idText, "📋 Copié dans le presse-papier", 3000)
        end)
    end

    if DoesEntityExist(hitEntity) and IsEntityAPed(hitEntity) and NetworkGetPlayerIndexFromPed(ped) == -1 then
        
        -- ANIMAL LOGIC START
        local model = GetEntityModel(ped)
        local isAnimal = IsAnimal(model)
        local isOwned = isAnimal and IsOwnedAnimal(ped)

        if isAnimal then
            if isOwned then
                refreshDogFaceMemoryFromEntity(ped)
            end

            -- Animations (Blocked = not isAnimal, so available for all animals)
            local animMenu = ECM:AddSubmenu(0, "Animations Animal")
            
            local function playAnim(dict, name, duration, loop)
                RequestAnimDict(dict)
                while not HasAnimDictLoaded(dict) do Wait(10) end
                local flags = 0
                if loop then flags = 1 end
                TaskPlayAnim(ped, dict, name, 8.0, -8.0, duration or -1, flags, 0, false, false, false)
            end

            local animItems = {
                {label = "Annuler", action = function() ClearPedTasksImmediately(ped) stopPipiFx(ped) end},
                {label = "Se gratter", action = function() stopPipiFx(ped) playAnim("creatures@rottweiler@amb@world_dog_sitting@idle_a", "idle_a", 2000) end},
                {label = "Assis", action = function() stopPipiFx(ped) playAnim("creatures@rottweiler@amb@world_dog_sitting@base", "base", -1, true) end},
                {label = "Indiquer devant", action = function() stopPipiFx(ped) playAnim("creatures@rottweiler@indication@", "indicate_ahead", -1, true) end},
                {label = "Indiquer bas", action = function() stopPipiFx(ped) playAnim("creatures@rottweiler@indication@", "indicate_low", -1, true) end},
                {label = "Indiquer haut", action = function() stopPipiFx(ped) playAnim("creatures@rottweiler@indication@", "indicate_high", -1, true) end},
                {label = "Assis voiture", action = function() stopPipiFx(ped) playAnim("creatures@rottweiler@incar@", "sit", -1, true) end},
                {label = "Couché", action = function() stopPipiFx(ped) playAnim("creatures@rottweiler@amb@sleep_in_kennel@", "sleep_in_kennel", -1, true) end},
                {label = "Aboyer", action = function() stopPipiFx(ped) playAnim("creatures@rottweiler@amb@world_dog_barking@idle_a", "idle_a", -1, true) end},
                {label = "Taunt", action = function() stopPipiFx(ped) playAnim("creatures@rottweiler@amb@world_dog_barking@idle_a", "idle_c", -1, true) end},
                {label = "Faire pipi gauche", action = function() 
                    stopPipiFx(ped)
                    playAnim("creatures@rottweiler@move", "pee_left_idle", -1, true)
                    if not HasNamedPtfxAssetLoaded("scr_amb_chop") then
                        RequestNamedPtfxAsset("scr_amb_chop")
                        while not HasNamedPtfxAssetLoaded("scr_amb_chop") do Wait(10) end
                    end
                    SetPtfxAssetNextCall("scr_amb_chop")
                    local ptfx = StartParticleFxLoopedOnEntity("ent_anim_dog_peeing", ped, -0.15, -0.35, 0.0, 0.0, 90.0, 180.0, 1.0)
                    if ptfx then activePipiFx[ped] = ptfx end
                end},
                {label = "Faire pipi droite", action = function() 
                    stopPipiFx(ped)
                    playAnim("creatures@rottweiler@move", "pee_right_idle", -1, true)
                    if not HasNamedPtfxAssetLoaded("scr_amb_chop") then
                        RequestNamedPtfxAsset("scr_amb_chop")
                        while not HasNamedPtfxAssetLoaded("scr_amb_chop") do Wait(10) end
                    end
                    SetPtfxAssetNextCall("scr_amb_chop")
                    local ptfx = StartParticleFxLoopedOnEntity("ent_anim_dog_peeing", ped, 0.15, -0.35, 0.0, 0.0, 90.0, 0.0, 1.0)
                    if ptfx then activePipiFx[ped] = ptfx end
                end},
                {label = "Attaquer", action = function()
                    exports['fb_ui']:displayPrompt("Animal", "Ordonner d'attaquer ?", false, {
                        {
                            text = 'Attaquer',
                            style = { color = 'red', active = true, icon = 'confirm' },
                            cb = function()
                                stopPipiFx(ped)
                                local playerPed = PlayerPedId()
                                local distance = #(GetEntityCoords(ped) - GetEntityCoords(playerPed))
                                if attemptAnimalAction(ped, 'attack', { distance = distance }) then
                                    exports.fb_animals:StopAnimalFollow(ped, { keepTask = true })
                                    TaskCombatPed(ped, playerPed, 0, 16)
                                end
                            end
                        },
                        {
                            text = 'Annuler',
                            style = { color = 'green', active = true, icon = 'cancel' },
                            cb = function() end
                        }
                    })
                end}
            }
            
            for _, anim in ipairs(animItems) do
                local btn = ECM:AddItem(animMenu, anim.label)
                ECM:OnActivate(btn, anim.action)
            end

            if isOwned then
                -- Récupérer l'animal
                local retrieveBtn = ECM:AddItem(0, "Récupérer l'animal")
                ECM:OnActivate(retrieveBtn, function()
                    stopPipiFx(ped)
                    local success = exports.fb_animals:RetrieveAnimal(ped)
                    if not success then
                        ESX.ShowNotification('~r~Impossible de récupérer cet animal')
                    end
                end)

                -- Porter
                local carryMenu = ECM:AddSubmenu(0, "Porter l'animal")
                local carryOptions = {
                    {label = "Sur le dos", x=0.0, y=-0.5, z=0.3, xr=0.0, yr=0.0, zr=0.0},
                    {label = "Sur l'épaule", x=0.3, y=0.0, z=0.5, xr=0.0, yr=90.0, zr=0.0},
                    {label = "À l'avant", x=0.0, y=0.5, z=0.3, xr=0.0, yr=0.0, zr=0.0},
                    {label = "Trainer", x=0.0, y=-1.0, z=0.0, xr=0.0, yr=0.0, zr=0.0},
                }
                for _, opt in ipairs(carryOptions) do
                    local btn = ECM:AddItem(carryMenu, opt.label)
                    ECM:OnActivate(btn, function()
                        AttachEntityToEntity(ped, PlayerPedId(), 0, opt.x, opt.y, opt.z, opt.xr, opt.yr, opt.zr, false, false, false, false, 2, true)
                    end)
                end
                local detachBtn = ECM:AddItem(carryMenu, "Détacher")
                ECM:OnActivate(detachBtn, function() DetachEntity(ped, true, true) end)

                -- Me suivre
                local followMenu = ECM:AddSubmenu(0, "Me suivre")
                local stopFollowBtn = ECM:AddItem(followMenu, "Arrêter de suivre")
                ECM:OnActivate(stopFollowBtn, function() stopAnimalFollowCommand(ped) end)
                
                for i = 1, 5 do
                    local speedBtn = ECM:AddItem(followMenu, "Vitesse " .. i)
                    ECM:OnActivate(speedBtn, function() commandFollowVariant(ped, i) end)
                end

                -- Retrouver un(e) ami(e)
                local friendMenu = ECM:AddSubmenu(0, "Retrouver un(e) ami(e)")
                local friendNames = DogFaceMemory.friend
                if friendNames and #friendNames > 0 then
                    for _, name in ipairs(friendNames) do
                        local btn = ECM:AddItem(friendMenu, name)
                        ECM:OnActivate(btn, function()
                            ESX.ShowNotification(("~o~Vous demandez au chien de retrouver %s"):format(name))
                        end)
                    end
                else
                    ECM:AddItem(friendMenu, "Aucun ami mémorisé")
                end

                -- Retrouver un(e) ennemi(e)
                local enemyMenu = ECM:AddSubmenu(0, "Retrouver un(e) ennemi(e)")
                local enemyNames = DogFaceMemory.enemy
                if enemyNames and #enemyNames > 0 then
                    for _, name in ipairs(enemyNames) do
                        local btn = ECM:AddItem(enemyMenu, name)
                        ECM:OnActivate(btn, function()
                            ESX.ShowNotification(("~o~Vous demandez au chien de retrouver %s"):format(name))
                        end)
                    end
                else
                    ECM:AddItem(enemyMenu, "Aucun ennemi mémorisé")
                end

                -- Caresser
                local petBtn = ECM:AddItem(0, "Caresser")
                ECM:OnActivate(petBtn, function()
                    if not ped or not DoesEntityExist(ped) then return end

                    local playerPed = PlayerPedId()
                    -- Se tourner vers l'animal
                    TaskTurnPedToFaceEntity(playerPed, ped, 1000)
                    Wait(1000)

                    local animDict = "creatures@rottweiler@tricks@"
                    local animName = "petting_franklin"
                    RequestAnimDict(animDict)
                    while not HasAnimDictLoaded(animDict) do Wait(10) end

                    local duration = 5000
                    TriggerEvent('fb_animals:setProgressBusy', true)
                    
                    local success = true

                    -- Utilisation de ox_lib ou rprogress avec l'animation incluse
                    if GetResourceState('rprogress') == 'started' or GetResourceState('rprogress') == 'running' then
                        -- Pour rprogress, on joue l'animation via le module
                        success = exports['rprogress']:Custom({
                            Async = false,
                            Duration = duration,
                            Label = "Vous caressez l'animal...",
                            DisableControls = { Mouse = false, Player = true, Vehicle = true },
                            Animation = {
                                animationDictionary = animDict,
                                animationName = animName,
                            }
                        })
                    else
                        -- Fallback manuel
                        TaskPlayAnim(playerPed, animDict, animName, 8.0, -8.0, duration, 1, 0, false, false, false)
                        Wait(duration)
                        success = true
                    end
                    
                    TriggerEvent('fb_animals:setProgressBusy', false)
                    ClearPedTasks(playerPed)
                    RemoveAnimDict(animDict)

                    if success then
                        local ok, reason = exports.fb_animals:CommandAnimalCaress(ped, { playerPed = playerPed })
                        if ok then
                            ESX.ShowNotification("~g~Vous avez caressé l'animal")
                        elseif reason then
                            ESX.ShowNotification(getAnimalRefusalMessage(reason))
                        end
                    end
                end)
                

                -- Changer l'apparence
                local skinBtn = ECM:AddItem(0, "Changer l'apparence")
                ECM:OnActivate(skinBtn, function()
                    local ok, data = exports.fb_animals:CycleAnimalAppearance(ped)
                    if not ok then
                        if data == 'NO_VARIATIONS' then
                            ESX.ShowNotification('~r~Aucune autre apparence disponible')
                        else
                            ESX.ShowNotification('~r~Impossible de changer l\'apparence')
                        end
                    end
                end)

                -- Utiliser Item
                local useItemMenu = ECM:AddSubmenu(0, "Utiliser item sur animal")
                local itemList = {"croquettes", "bone_fragment", "dog_collar", "dog_food", "foin", "carrot", "salad", "seed", "water", "treat"}
                for _, itemName in ipairs(itemList) do
                    local count = exports.ox_inventory:GetItemCount(itemName)
                    if count > 0 then
                        local itemData = exports.ox_inventory:Items()[itemName]
                        local btn = ECM:AddItem(useItemMenu, string.format("%s (x%d)", itemData.label, count))
                        ECM:OnActivate(btn, function()
                            if itemName == 'dog_collar' then
                                -- Collar logic
                                local customName = exports["fb_ui"]:ShowInput('Nom de l\'animal', false, 30, "small_text")
                                if customName and customName ~= "" then
                                    local phoneNumber = exports["fb_ui"]:ShowInput('Numéro de téléphone', false, 20, "small_text")
                                    if phoneNumber and phoneNumber ~= "" then
                                        TriggerServerEvent('fb_animals:applyCollar', ped, customName, phoneNumber)
                                    else
                                        ESX.ShowNotification('~r~Numéro de téléphone manquant')
                                    end
                                end
                            else
                                local animalData = exports.fb_animals:GetAnimalData(ped)
                                if animalData and animalData.animalConfig then
                                    local netId = NetworkGetNetworkIdFromEntity(ped)
                                    TriggerServerEvent('fb_animals:useItemOnAnimal', netId, itemName, animalData.animalConfig.type)
                                end
                            end
                        end)
                    end
                end
            end
        end
        -- ANIMAL LOGIC END

        local huntItem = HuntAnimals[model]
        if huntItem then
            local cutItem = ECM:AddItem(0, "Découper la viande")
            ECM:OnActivate(cutItem, function()
                local player = PlayerPedId()
                local pcoords = GetEntityCoords(player)
                local pedCoords = GetEntityCoords(ped)
                local dist = #(pcoords - pedCoords)
                if dist > 2.0 then
                    ESX.ShowNotification("~r~Trop loin de l'animal")
                    return
                end

                if not IsPedDeadOrDying(ped, true) and GetEntityHealth(ped) > 0 then
                    ESX.ShowNotification("~o~L'animal doit être ~r~mort~s~ pour le découper")
                    return
                end

                local inZone = #(pcoords - HuntZone.coords) <= (HuntZone.radius or 300.0)
                if not inZone then
                    ESX.ShowNotification("~y~Hors zone de chasse")
                    return
                end
                local netId = NetworkGetNetworkIdFromEntity(ped)
                TriggerEvent('Chasse:contextDecoupeTry', netId)
            end)

            return
        end

        local netId = NetworkGetNetworkIdFromEntity(ped)
        if pnjDejaVendu[netId] then
            ESX.ShowNotification("~r~Tu as déjà vendu à cette personne.")
            return
        end
        
        -- BLOCK SELLING DRUGS TO OWNED ANIMALS
        if not isOwned then 
            local sellMenu = ECM:AddSubmenu(0, "Vendre un item")
    
            local itemsAVendre = {
                {label = "Pochon de Cannabis", item = "pochonweed"},
                {label = "Pochon de Coke", item = "pochoncoke"},
                {label = "Méthamphétamine", item = "pochonmeth"}
            }
            
            local hasItemToSell = false
            
            for _, data in pairs(itemsAVendre) do
                local count = exports.ox_inventory:Search("count", data.item) or 0
            
                if count > 0 then
                    hasItemToSell = true
                    local labelText = ("%s ~p~(%sx)"):format(data.label, count)
                    local itemBtn = ECM:AddItem(sellMenu, labelText)
    
               -- TriggerServerEvent("u_dispatch:serverDrugSale", GetEntityCoords(PlayerPedId()))
    
            
                    ECM:OnActivate(itemBtn, function()
                        local netId = NetworkGetNetworkIdFromEntity(ped)
                        local playerCoords = GetEntityCoords(PlayerPedId())
                        local pedCoords = GetEntityCoords(ped)
                        local distance = #(playerCoords - pedCoords)
            
                        if distance > 3.0 then
                            ESX.ShowNotification("~w~Tu es trop loin de cette personne.")
                            return
                        end
            
                        if pnjDejaVendu[netId] then
                            ESX.ShowNotification("~w~Tu as déjà vendu à cette personne.")
                            return
                        end
            
                        pnjDejaVendu[netId] = true
            
                        if math.random(1, 100) <= 25 then
                            ESX.ShowNotification("~w~Ce PNJ a refusé de faire affaire et s'est enfui.")
                            ClearPedTasksImmediately(ped)
                            TaskSmartFleePed(ped, PlayerPedId(), 100.0, -1, false, false)
                            return
                        end
                        TriggerServerEvent("u_dispatch:serverDrugSale", GetEntityCoords(PlayerPedId()))
                        ClearPedTasksImmediately(ped)
                        TaskStandStill(ped, 3000)
            
                        RequestAnimDict("mp_common")
                        while not HasAnimDictLoaded("mp_common") do Wait(0) end
                        TaskPlayAnim(PlayerPedId(), "mp_common", "givetake1_a", 8.0, -8.0, 1500, 0, 0, false, false, false)
    
                        Wait(1200)
                        TriggerServerEvent("fb_context:SellItemToNPC", data.item)
                        CreateThread(function()
                            Wait(500) 
                            TriggerEvent("fb_context:checkStopDrugSelling")
                        end)
    
                        CreateThread(function()
                            Wait(1500)
                            if DoesEntityExist(ped) and not IsPedDeadOrDying(ped) then
                                ClearPedTasksImmediately(ped)
                                TaskWanderStandard(ped, 1.0, 10)
                                SetPedKeepTask(ped, true)
                            end
                        end)
                    end)
                end
            end
            
            if not hasItemToSell then
                local nothing = ECM:AddItem(sellMenu, "~c~Aucun item disponible")
            end
        end
        
        
        local DebugPed = ECM:AddSubmenu(0, "Outils de debug")
        local DebugPedPED = ECM:AddItem(DebugPed, GetEntityArchetypeName(hitEntity))
        local DebugPedPos = ECM:AddItem(DebugPed, GetEntityCoords(ped))
        ECM:OnActivate(DebugPedPED, function()
            lib.setClipboard(GetEntityArchetypeName(hitEntity))
            Notification(GetEntityArchetypeName(hitEntity), "Copier dans le presse papier.", 3500)
        end)
        ECM:OnActivate(DebugPedPos, function()
            lib.setClipboard(""..GetEntityCoords(ped))
            Notification(""..GetEntityCoords(ped), "Copier dans le presse papier.", 3500)
        end)


        if ESX.PlayerData and ESX.PlayerData.group and (
            ESX.PlayerData.group == 'fondateur' or
            ESX.PlayerData.group == 'admin' or
            ESX.PlayerData.group == 'moderateur'
       ) then
        
            ECM:AddSeparator(0)
            local PedAdmin = ECM:AddSubmenu(0, "~p~(Admin)~w~ Options")
            
            local PedAdminDelete = ECM:AddItem(PedAdmin, "Supprimer")
            ECM:OnActivate(PedAdminDelete, function()
                if (ped ~= nil and DoesEntityExist(ped)) then
                    SetEntityAsMissionEntity(ped)
                    DeleteEntity(ped)
                    Notification(nil, "Ped supprimé.", 3500)
                end
            end)

            local PedAdminTp = ECM:AddSubmenu(PedAdmin, "Téléport")

            local PedAdminTpMe = ECM:AddItem(PedAdminTp, "Me to Ped")
            ECM:OnActivate(PedAdminTpMe, function()
                SetEntityCoords(PlayerPedId(), GetEntityCoords(ped))
                Notification(nil, "Téléporté sur le ped.", 3500)
            end)

            local PedAdminTpPed = ECM:AddItem(PedAdminTp, "Ped to Me")
            ECM:OnActivate(PedAdminTpPed, function()
                SetEntityCoords(ped, GetEntityCoords(PlayerPedId()))
                Notification(nil, "Ped téléporté sur vous.", 3500)
            end)

            local PedAdminGestion = ECM:AddSubmenu(PedAdmin, "Gestion")

            local PedAdminFreeze = ECM:AddItem(PedAdminGestion, "Freeze")
            ECM:OnActivate(PedAdminFreeze, function()
                FreezeEntityPosition(ped, true)
                Notification(nil, "Ped freezé.", 3500)
            end)

            local PedAdminUnfreeze = ECM:AddItem(PedAdminGestion, "Unfreeze")
            ECM:OnActivate(PedAdminUnfreeze, function()
                FreezeEntityPosition(ped, false)
                Notification(nil, "Ped unfreezé.", 3500)
            end)

            ECM:AddSeparator(PedAdminGestion)

            local PedAdminApaiser = ECM:AddItem(PedAdminGestion, "Apaiser")
            ECM:OnActivate(PedAdminApaiser, function()
                ClearPedTasksImmediately(ped)
                Notification(nil, "Ped apaisé.", 3500)
            end)

            local PedAdminFuir = ECM:AddItem(PedAdminGestion, "Faire Fuir")
            ECM:OnActivate(PedAdminFuir, function()
                TaskSmartFleePed(ped, PlayerPedId(), 100.0, -1, false, false)
                Notification(nil, "Ped en fuite.", 3500)
            end)

            local PedAdminClone = ECM:AddItem(PedAdminGestion, "Cloner")
            ECM:OnActivate(PedAdminClone, function()
                local coords = GetEntityCoords(hitEntity)
                local ped = ClonePed(hitEntity, true, true, true)
                SetEntityCoords(ped, coords.x +1, coords.y +1, coords.z, coords.h)
                Notification(nil, "Ped dupliquer.", 3500)
            end)

            local PedAdminClone = ECM:AddItem(PedAdminGestion, "Donner mon apparence")
            ECM:OnActivate(PedAdminClone, function()
                local coords = GetEntityCoords(hitEntity)
                SetEntityAsMissionEntity(hitEntity)
                DeleteEntity(hitEntity)
                local ped = ClonePed(PlayerPedId(), true, true, true)
                SetEntityCoords(ped, coords.x, coords.y, coords.z -1, coords.h)
                Notification(nil, "Le ped a pris votre skin.", 3500)
            end)

            local PedAdminRagdoll = ECM:AddItem(PedAdminGestion, "Radgoll (5 secondes)")
            ECM:OnActivate(PedAdminRagdoll, function()
                SetPedToRagdoll(hitEntity, 5000, 5000, 0, false, false, false)
                Notification(nil, "Ped en ragdoll.", 3500)
            end)

            ECM:AddSeparator(PedAdminGestion)

            local PedAdminKill = ECM:AddItem(PedAdminGestion, "Tuer")
            ECM:OnActivate(PedAdminKill, function()
                SetEntityHealth(ped, 0)
                Notification(nil, "Ped tué.", 3500)
            end)

            local PedAdminRevive = ECM:AddItem(PedAdminGestion, "Réanimer")
            ECM:OnActivate(PedAdminRevive, function()
                if not IsPedDeadOrDying(ped, true) then
                    Notification(nil, "Le ped est déjà en vie.", 3500)
                else
                    local model = GetEntityModel(ped)
                    local coords = GetEntityCoords(ped)
                    DeleteEntity(ped)
                    local ReaPed = CreatePed(4, model, coords, 0.0, false, false)
                    TaskWanderStandard(ReaPed, 10.0, 10)
                    Notification(nil, "Ped réanimé.", 3500)
                end
            end)
        end
        return
    end
end)

function Mettreuneclaque(ped) 
    pram = {
        ['Requester'] = {
            ['Type'] = 'animation', ['Dict'] = 'melee@unarmed@streamed_variations', ['Anim'] = 'plyr_takedown_front_slap', ['Flags'] = 0,
        },
        ['Accepter'] = {
            ['Type'] = 'animation', ['Dict'] = 'melee@unarmed@streamed_variations', ['Anim'] = 'victim_takedown_front_slap', ['Flags'] = 0, ['Attach'] = {
                ['Bone'] = 9816,
                ['xP'] = 0.05,
                ['yP'] = 1.15,
                ['zP'] = -0.05,
            
                ['xR'] = 0.0,
                ['yR'] = 0.0,
                ['zR'] = 180.0,
            }
        }
    }
    local posPlayer = GetEntityCoords(PlayerPedId())
    local dist = #(GetEntityCoords(ped)-posPlayer)
    
    if dist > 3 then
        Notification("Erreur", "Trop loin...", 3500)
        return
    end

    ClearPedTasksImmediately(ped)
    ClearPedTasksImmediately(PlayerPedId())
    RequestAnimDict(pram['Requester']['Dict'])
    while not HasAnimDictLoaded(pram['Requester']['Dict']) do
        Citizen.Wait(0)
    end
    AttachEntityToEntity(PlayerPedId(), ped, GetPedBoneIndex(ped, pram['Accepter']['Attach']['Bone']), pram['Accepter']['Attach']['xP'], pram['Accepter']['Attach']['yP'], pram['Accepter']['Attach']['zP'], pram['Accepter']['Attach']['xR'], pram['Accepter']['Attach']['yR'], pram['Accepter']['Attach']['zR'], true, true, false, true, 1, true)
    TaskPlayAnim(PlayerPedId(), pram['Requester']['Dict'], pram['Requester']['Anim'], 8.0, -8.0, -1, pram['Requester']['Flags'], 0, false, false, false)
    TaskPlayAnim(ped, pram['Accepter']['Dict'], pram['Accepter']['Anim'], 8.0, -8.0, -1, pram['Accepter']['Flags'], 0, false, false, false)
    Citizen.Wait(1000)
    while IsEntityPlayingAnim(PlayerPedId(), pram['Requester']['Dict'], pram['Requester']['Anim'], 3) do
        Citizen.Wait(0)    
    end
    DetachEntity(PlayerPedId(), true, false)
    if math.random(1, 100) <= 25 then
        SetEntityHealth(ped, 0)
        Notification(nil, "Vous avez tuer le citoyen.", 3500)
    end
    if GetEntityHealth(ped) > 0 then 
        ClearPedTasksImmediately(ped)
        Notification(nil, "Le citoyen ce relève.", 3500)
        SetPedToRagdoll(ped, 0, 0, 0)
    end
    ClearPedTasksImmediately(PlayerPedId())

end
function CarryPed(ped)
    pram = {
        ['Requester'] = {
            ['Type'] = 'animation', ['Dict'] = 'missfinale_c2mcs_1', ['Anim'] = 'fin_c2_mcs_1_camman', ['Flags'] = 49,
        },
        ['Accepter'] = {
            ['Type'] = 'animation', ['Dict'] = 'nm', ['Anim'] = 'firemans_carry', ['Flags'] = 33, ['Attach'] = {
                ['Bone'] = 9816,
                ['xP'] = 0.075,
                ['yP'] = 1.0,
                ['zP'] = 0.0,

                ['xR'] = 0.27,
                ['yR'] = 0.0,
                ['zR'] = 180.0,
            }
        }
    }

    local posPlayer = GetEntityCoords(PlayerPedId())
    local dist = #(GetEntityCoords(ped)-posPlayer)
    
    if dist > 3 then
        Notification("Erreur", "Trop loin...", 3500)
        return
    end

    ClearPedTasksImmediately(ped)
    ClearPedTasksImmediately(PlayerPedId())
    RequestAnimDict(pram['Requester']['Dict'])
    while not HasAnimDictLoaded(pram['Requester']['Dict']) do
        Citizen.Wait(0)
    end
    AttachEntityToEntity(PlayerPedId(), ped, GetPedBoneIndex(ped, pram['Accepter']['Attach']['Bone']), pram['Accepter']['Attach']['xP'], pram['Accepter']['Attach']['yP'], pram['Accepter']['Attach']['zP'], pram['Accepter']['Attach']['xR'], pram['Accepter']['Attach']['yR'], pram['Accepter']['Attach']['zR'], true, true, false, true, 1, true)
    TaskPlayAnim(PlayerPedId(), pram['Requester']['Dict'], pram['Requester']['Anim'], 8.0, -8.0, -1, pram['Requester']['Flags'], 0, false, false, false)
    TaskPlayAnim(ped, pram['Accepter']['Dict'], pram['Accepter']['Anim'], 8.0, -8.0, -1, pram['Accepter']['Flags'], 0, false, false, false)
    Citizen.Wait(1000)
    while IsEntityPlayingAnim(PlayerPedId(), pram['Requester']['Dict'], pram['Requester']['Anim'], 3) do
        Citizen.Wait(0)
    end
    DetachEntity(PlayerPedId(), true, false)

    ClearPedTasksImmediately(ped)
    ClearPedTasksImmediately(PlayerPedId())
end

function Serrerlamain(ped) 
    pram = {
        ['Requester'] = {
            ['Type'] = 'animation', ['Dict'] = 'mp_common', ['Anim'] = 'givetake1_a', ['Flags'] = 0,
        },
        ['Accepter'] = {
            ['Type'] = 'animation', ['Dict'] = 'mp_common', ['Anim'] = 'givetake1_b', ['Flags'] = 0, ['Attach'] = {
                ['Bone'] = 9816,
                ['xP'] = 0.075,
                ['yP'] = 1.0,
                ['zP'] = 0.0,

                ['xR'] = 0.0,
                ['yR'] = 0.0,
                ['zR'] = 180.0,
            }
        }
    }

    local posPlayer = GetEntityCoords(PlayerPedId())
    local dist = #(GetEntityCoords(ped)-posPlayer)
    
    if dist > 3 then
        Notification("Erreur", "Trop loin...", 3500)
        return
    end

    FreezeEntityPosition(PlayerPedId(), true)
    ClearPedTasksImmediately(ped)
    ClearPedTasksImmediately(PlayerPedId())
    RequestAnimDict(pram['Requester']['Dict'])
    while not HasAnimDictLoaded(pram['Requester']['Dict']) do
        Citizen.Wait(0)
    end
    AttachEntityToEntity(PlayerPedId(), ped, GetPedBoneIndex(ped, pram['Accepter']['Attach']['Bone']), pram['Accepter']['Attach']['xP'], pram['Accepter']['Attach']['yP'], pram['Accepter']['Attach']['zP'], pram['Accepter']['Attach']['xR'], pram['Accepter']['Attach']['yR'], pram['Accepter']['Attach']['zR'], true, true, false, true, 1, true)
    TaskPlayAnim(PlayerPedId(), pram['Requester']['Dict'], pram['Requester']['Anim'], 8.0, -8.0, -1, pram['Requester']['Flags'], 0, false, false, false)
    TaskPlayAnim(ped, pram['Accepter']['Dict'], pram['Accepter']['Anim'], 8.0, -8.0, -1, pram['Accepter']['Flags'], 0, false, false, false)
    Citizen.Wait(1000)
    while IsEntityPlayingAnim(PlayerPedId(), pram['Requester']['Dict'], pram['Requester']['Anim'], 3) do
        Citizen.Wait(0)
    end
    DetachEntity(PlayerPedId(), true, false)
    FreezeEntityPosition(PlayerPedId(), false)
    ClearPedTasksImmediately(ped)
    ClearPedTasksImmediately(PlayerPedId())
end
