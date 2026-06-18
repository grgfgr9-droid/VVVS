ESX = exports['es_extended']:getSharedObject()

Citizen.CreateThread(function()
    while not ESX.GetPlayerData().job do
        Wait(10)
    end
    
    -- Blips
    if Config.MeatChest.blip.enabled then
        local blip = AddBlipForCoord(Config.MeatChest.coords)
        SetBlipSprite(blip, Config.MeatChest.blip.sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Config.MeatChest.blip.scale)
        SetBlipColour(blip, Config.MeatChest.blip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.MeatChest.blip.label)
        EndTextCommandSetBlipName(blip)
    end
end)

-- Spawning Props
Citizen.CreateThread(function()
    if Config.FastFoodProps.enabled then
        -- Spawn individual props
        for k, v in pairs(Config.FastFoodProps.props) do
            local model = GetHashKey(v.model)
            RequestModel(model)
            while not HasModelLoaded(model) do Wait(10) end
            
            -- Check if prop already exists to avoid duplication on restart (basic check)
            local existing = GetClosestObjectOfType(v.position.x, v.position.y, v.position.z, 1.0, model, false, false, false)
            if existing == 0 then
                local obj = CreateObject(model, v.position.x, v.position.y, v.position.z, false, false, false)
                SetEntityHeading(obj, v.heading)
                SetEntityRotation(obj, v.rotation.x, v.rotation.y, v.rotation.z, 2, true)
                FreezeEntityPosition(obj, true)
                
                if v.noCollision then
                    SetEntityCollision(obj, false, false)
                end
            end
        end

        -- Spawn stacks
        for name, stackData in pairs(Config.FastFoodProps.stacks) do
            if stackData.enabled then
                -- Find the base prop position
                local baseProp = Config.FastFoodProps.props[name]
                if baseProp then
                    local model = GetHashKey(baseProp.model)
                    RequestModel(model)
                    while not HasModelLoaded(model) do Wait(10) end

                    -- Stack them
                    for i = 1, stackData.count do
                        local zOffset = (i * 0.02) -- Small offset
                        -- Simple spawn logic
                        local obj = CreateObject(model, baseProp.position.x, baseProp.position.y, baseProp.position.z + zOffset, false, false, false)
                        SetEntityHeading(obj, baseProp.heading)
                        SetEntityRotation(obj, baseProp.rotation.x, baseProp.rotation.y, baseProp.rotation.z, 2, true)
                        FreezeEntityPosition(obj, true)
                    end
                end
            end
        end
    end
end)

-- Meat Chest Marker & Interaction (REMOVED)
-- Citizen.CreateThread(function()
-- end)

function ParseColor(colorStr)
    if not colorStr then return 255, 255, 255 end
    local r, g, b = colorStr:match("rgb%((%d+),%s*(%d+),%s*(%d+)%)")
    if r and g and b then
        return tonumber(r), tonumber(g), tonumber(b)
    end
    return 255, 255, 255
end

function DrawText3D(coords, text, scale, r, g, b)
    local onScreen, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    
    if onScreen then
        SetTextScale(scale or 0.35, scale or 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(r or 255, g or 255, b or 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(x, y)
        local factor = (string.len(text)) / 370
        DrawRect(x, y + 0.0125, 0.015 + factor, 0.03, 41, 11, 41, 68)
    end
end

-- ==========================================
-- INTERACTION & CUISINE (NEW SYSTEM)
-- ==========================================

-- Citizen.CreateThread(function()
--     while true do
--         Wait(1000)
--     end
-- end

function StartAction(name, duration, animDict, animClip, coords, successCallback)
    -- Start Animation
    if animDict then
        lib.requestAnimDict(animDict)
        TaskPlayAnim(PlayerPedId(), animDict, animClip, 8.0, -8.0, -1, 1, 0, false, false, false)
    end
    
    -- Start DUI
    local offsetZ = Config.Cooking.progressOffsetZ or 1.0
    local duiCoords = vector3(coords.x, coords.y, coords.z + offsetZ)
    DUI.StartDUI(GetCurrentResourceName(), duration, duiCoords)

    -- Disable controls and wait
    local endTime = GetGameTimer() + duration
    local cancelled = false
    
    while GetGameTimer() < endTime do
        -- Disable controls
        DisableControlAction(0, 24, true) -- Attack
        DisableControlAction(0, 257, true) -- Attack 2
        DisableControlAction(0, 25, true) -- Aim
        DisableControlAction(0, 263, true) -- Melee Attack 1
        DisableControlAction(0, 30, true) -- Move LR
        DisableControlAction(0, 31, true) -- Move UD

        -- Check for cancellation (Backspace)
        if IsControlJustPressed(0, 177) then
            cancelled = true
            break
        end
        
        Citizen.Wait(0)
    end

    ClearPedTasks(PlayerPedId())
    DUI.Destroy() -- Ensure it's destroyed if cancelled early

    if not cancelled then
        if successCallback then successCallback() end
    else
        ESX.ShowNotification("Annulé")
    end
end

function CookFries(coords)
    StartAction('Cuisson des frites...', 10000, 'amb@prop_human_bbq@male@base', 'base', coords, function()
        TriggerEvent('InteractSound_CL:PlayOnOne', 'frite', 0.2)
        TriggerServerEvent('fb_burgershot:processItem', 'fries')
    end)
end

function CookSteak(coords)
    StartAction('Cuisson du steak...', 15000, 'amb@prop_human_bbq@male@base', 'base', coords, function()
        TriggerServerEvent('fb_burgershot:processItem', 'patty')
    end)
end

function AssembleBurger(coords)
    StartAction('Assemblage du burger...', 5000, 'mini@repair', 'fixing_a_ped', coords, function()
        TriggerServerEvent('fb_burgershot:processItem', 'burger')
    end)
end
