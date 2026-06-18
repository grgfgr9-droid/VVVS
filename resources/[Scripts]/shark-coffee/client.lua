local ox_inventory = exports.ox_inventory
local ECM = exports["fb_context"]

local maxDistance = 3.0

lib.locale()

local function contains(table, val)
    for i = 1, #table do
        if table[i] == val or GetHashKey(table[i]) == val then
            return true
        end
    end
    return false
end

--------- Water
local modelsWater = {
    'prop_vend_water_01',
    'prop_watercooler_dark',
    'prop_vend_fridge01',
    'prop_watercooler',
}
---
local optionsWater = {
    {
        name = locale('shark_water'),
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'water', 1)
            lib.progressBar({
                duration = Config.ProgressBar['water'].duration,
                label = locale('Filling_Water'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = {
                    dict = 'amb@prop_human_atm@male@idle_a',
                    clip = 'idle_a'
                }
            })
        end,
        icon = locale("Water_icon"),
        label = locale("Get_Water"),
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    }
}

--------- Vending Machines
local modelsSoda = {
    'prop_vend_soda_01',
    'prop_vend_soda_02',
    'prop_vend_fridge01',
    'prop_food_bs_soda_01',
    'prop_food_cb_soda_01'
}

local optionsSoda = {
    {
        name = locale('shark_sodasp'),
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'can', 5)
            lib.progressBar({
                duration = Config.ProgressBar['Soda'].duration,
                label = locale('Buying_Soda'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
            })
        end,
        icon = locale('Soda_icon'),
        label = "Acheter un Sprunk",
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
    {
        name = 'shark:sodasl',
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'can', 6)
            lib.progressBar({
                duration = Config.ProgressBar['Soda'].duration,
                label = locale('Buying_Soda'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
            })
        end,
        icon = locale('Soda_icon'),
        label = "Acheter un Sprunk Light",
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
    {
        name = 'shark:sodaot',
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'can', 7)
            lib.progressBar({
                duration = Config.ProgressBar['Soda'].duration,
                label = locale('Buying_Soda'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
            })
        end,
        icon = locale('Soda_icon'),
        label = "Acheter un Jus d'Orange",
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
    {
        name = 'shark:sodaec',
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'can', 8)
            lib.progressBar({
                duration = Config.ProgressBar['Soda'].duration,
                label = locale('Buying_Soda'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
            })
        end,
        icon = locale('Soda_icon'),
        label = "Acheter un Cola",
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
    {
        name = 'shark:sodaed',
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'can', 9)
            lib.progressBar({
                duration = Config.ProgressBar['Soda'].duration,
                label = locale('Buying_Soda'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
            })
        end,
        icon = locale('Soda_icon'),
        label = "Acheter un Cola-Zero",
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
}

--------- Coffee Machine
local modelsCoffee = {
    'apa_mp_h_acc_coffeemachine_01',
    'ex_mp_h_acc_coffeemachine_01',
    'hei_heist_kit_coffeemachine_01',
    'prop_coffee_mac_01',
    'prop_coffee_mac_02',
    'p_ld_coffee_vend_01',
    'prop_vend_coffe_01',
}

local optionsCoffee = {
    {
        name = locale('shark_coffeebl'),
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'coffee', 1)
            lib.progressBar({
                duration = Config.ProgressBar['Cafe'].duration,
                label = locale('Ordering_Coffee'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = {
                    dict = 'amb@prop_human_atm@male@idle_a',
                    clip = 'idle_a'
                }
            })
        end,
        icon = locale('cafe1_icon'),
        label = locale('Make_Black_Coffee'),
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
    {
        name = locale('shark_coffeebl'),
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'coffee', 2)
            lib.progressBar({
                duration = Config.ProgressBar['Cafe'].duration,
                label = locale('Ordering_Coffee'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = {
                    dict = 'amb@prop_human_atm@male@idle_a',
                    clip = 'idle_a'
                }
            })
        end,
        icon = locale('cafe2_icon'),
        label = locale('Make_Coffee_with_Milk'),
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
    {
        name = locale('shark_coffeebl'),
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'coffee', 3)
            lib.progressBar({
                duration = Config.ProgressBar['Cafe'].duration,
                label = locale('Ordering_Coffee'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = {
                    dict = 'amb@prop_human_atm@male@idle_a',
                    clip = 'idle_a'
                }
            })
        end,
        icon = locale('cafe3_icon'),
        label = locale('Make_Coffee_with_Sugar'),
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
    {
        name = locale('shark_coffeebl'),
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'coffee', 4)
            lib.progressBar({
                duration = Config.ProgressBar['Cafe'].duration,
                label = locale('Ordering_Coffee'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = {
                    dict = 'amb@prop_human_atm@male@idle_a',
                    clip = 'idle_a'
                }
            })
        end,
        icon = locale('cafe4_icon'),
        label = locale('Make_Double_Double'),
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
}

local modelschips = {
    'prop_vend_snak_01'
}


local optionschips = {
    {
        name = locale('Chips_ProgressBar'),
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'sunchips',11)
            lib.progressBar({
                duration = Config.ProgressBar['Chips'].duration,
                label = locale('Chips_ProgressBar'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
            })
        end,
        icon = locale('Chips_icon'),
        label = locale('Chips1_label'),
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
    {
        name = locale('Chips_ProgressBar'),
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'sunchips', 10)
            lib.progressBar({
                duration = Config.ProgressBar['Chips'].duration,
                label = locale('Chips_ProgressBar'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
            })
        end,
        icon = locale('Chips_icon'),
        label = locale('Chips2_label'),
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
    {
        name = locale('Chips_ProgressBar'),
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'sunchips', 12)
            lib.progressBar({
                duration = Config.ProgressBar['Chips'].duration,
                label = locale('Chips_ProgressBar'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = { dict = 'mini@sprunk', clip = 'plyr_buy_drink_pt1' },
            })
        end,
        icon = locale('Chips_icon'),
        label = locale('Chips3_label'),
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
}

-- Construire une liste de tous les modèles pour la recherche de fallback
local allModels = {}
for _, t in ipairs({modelsWater, modelsSoda, modelsCoffee, modelschips}) do
    for _, m in ipairs(t) do
        table.insert(allModels, m)
    end
end

-- Register fb_context
ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    -- Si hitEntity est invalide mais qu'on a touché quelque chose (map object sans entité détectée par raycast)
    -- On essaie de trouver un objet proche de l'impact
    local finalEntity = hitEntity
    
    if (not DoesEntityExist(finalEntity) or finalEntity == 0) and hitSomething and worldPosition then
        local pCoords = GetEntityCoords(PlayerPedId())
        -- Optimisation: ne chercher que si on est proche de l'impact
        if #(pCoords - worldPosition) <= maxDistance then
            for _, modelName in ipairs(allModels) do
                local hash = GetHashKey(modelName)
                local obj = GetClosestObjectOfType(worldPosition.x, worldPosition.y, worldPosition.z, 1.0, hash, false, false, false)
                if DoesEntityExist(obj) then
                    finalEntity = obj
                    break
                end
            end
        end
    end

    if not DoesEntityExist(finalEntity) or finalEntity == 0 then return end
    
    local success, model = pcall(GetEntityModel, finalEntity)
    if not success or not model then return end

    local coords = GetEntityCoords(finalEntity)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local dist = #(playerCoords - coords)
    
    if dist > maxDistance then return end

    -- Water
    if contains(modelsWater, model) then
        for _, option in ipairs(optionsWater) do
            if option.canInteract and option.canInteract(finalEntity, dist, coords, option.name) then
                local item = ECM:AddItem(0, option.label)
                ECM:OnActivate(item, function()
                    option.onSelect()
                end)
            end
        end
    end

    -- Soda
    if contains(modelsSoda, model) then
        local submenuId, parentItem = ECM:AddSubmenu(0, "Accéder à la machine")

        for _, option in ipairs(optionsSoda) do
            if option.canInteract and option.canInteract(finalEntity, dist, coords, option.name) then
                local item = ECM:AddItem(submenuId, option.label)
                ECM:OnActivate(item, function()
                    option.onSelect()
                end)
            end
        end
    end

    -- Coffee
    if contains(modelsCoffee, model) then
        for _, option in ipairs(optionsCoffee) do
            if option.canInteract and option.canInteract(finalEntity, dist, coords, option.name) then
                local item = ECM:AddItem(0, option.label)
                ECM:OnActivate(item, function()
                    option.onSelect()
                end)
            end
        end
    end

    -- Chips
    if contains(modelschips, model) then
        for _, option in ipairs(optionschips) do
            if option.canInteract and option.canInteract(finalEntity, dist, coords, option.name) then
                local item = ECM:AddItem(0, option.label)
                ECM:OnActivate(item, function()
                    option.onSelect()
                end)
            end
        end
    end
end)


--[[local modelscigarette = {
    'prop_vend_fags_01'
}


local optioncigarette = {
    {
        name = locale('name_cigarette'),---
        onSelect = function()
            TriggerServerEvent('sharkcoffee:buy', 'cigarette',13)
            lib.progressBar({
                duration = Config.ProgressBar['Cigarette'].duration,
                label = locale('ProgressBar_cigarette'),
                useWhileDead = false,
                canCancel = true,
                disable = {
                    move = true,
                },
                anim = {
                    dict = 'amb@prop_human_atm@male@idle_a',
                    clip = 'idle_a'
                }--
            })
        end,
        icon = locale('icon_cigarette'),--<i class="fa-solid fa-smoking"></i>
        label = locale('target_cigarette'),
        canInteract = function(entity, distance, coords, name, bone)
            return not IsEntityDead(entity) and distance < maxDistance
        end
    },
}

exports.ox_target:addModel(modelscigarette, optioncigarette)]]
