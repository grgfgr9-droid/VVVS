local ESX = exports["es_extended"]:getSharedObject()

local open = false
local nearKiosk = false
local ordersOpen = false
local staffTabletEntity = nil
local customerTabletEntity = nil
local customerTabletFollow = false

local function openUI()
    if open then return end
    open = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        items = Config.Items,
        menu = Config.Menu,
        tabletMode = true,
        ui = Config.UI
    })
    if Config.CustomerTablet and Config.CustomerTablet.Enable then
        local mdl = Config.CustomerTablet.Model
        local mhash = joaat(mdl)
        RequestModel(mhash)
        local t = GetGameTimer()
        while not HasModelLoaded(mhash) and GetGameTimer() - t < 5000 do Wait(0) end
    end
end

local function closeUI()
    if not open then return end
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    customerTabletFollow = false
    if customerTabletEntity and DoesEntityExist(customerTabletEntity) then
        DeleteEntity(customerTabletEntity)
        customerTabletEntity = nil
    end
end

RegisterNUICallback("close", function(_, cb)
    closeUI()
    if customerTabletEntity and DoesEntityExist(customerTabletEntity) then
        DeleteEntity(customerTabletEntity)
        customerTabletEntity = nil
    end
    cb("ok")
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if staffTabletEntity and DoesEntityExist(staffTabletEntity) then
        DeleteEntity(staffTabletEntity)
        staffTabletEntity = nil
    end
end)

CreateThread(function()
    Wait(1000)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    ordersOpen = false
    open = false
    if staffTabletEntity and DoesEntityExist(staffTabletEntity) then
        DeleteEntity(staffTabletEntity)
        staffTabletEntity = nil
    end
    if customerTabletEntity and DoesEntityExist(customerTabletEntity) then
        DeleteEntity(customerTabletEntity)
        customerTabletEntity = nil
    end
end)

AddEventHandler('playerSpawned', function()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    ordersOpen = false
    open = false
    if staffTabletEntity and DoesEntityExist(staffTabletEntity) then
        DeleteEntity(staffTabletEntity)
        staffTabletEntity = nil
    end
    if customerTabletEntity and DoesEntityExist(customerTabletEntity) then
        DeleteEntity(customerTabletEntity)
        customerTabletEntity = nil
    end
end)

RegisterNUICallback("closeOrders", function(_, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    ordersOpen = false
    if staffTabletEntity and DoesEntityExist(staffTabletEntity) then
        DeleteEntity(staffTabletEntity)
        staffTabletEntity = nil
    end
    cb("ok")
end)


RegisterNetEvent("burgershot_kiosk:openCustomer", function()
    openUI()
end)


CreateThread(function()
    local jobName = nil
    while true do
        local wait = 1000
        if ESX and ESX.GetPlayerData then
            local pd = ESX.GetPlayerData()
            jobName = pd and pd.job and pd.job.name or jobName
        end
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local inZone = false
        if jobName == Config.JobName then
            for i=1, #(Config.StaffZones or {}) do
                local zone = Config.StaffZones[i]
                local d = #(pos - zone.coords)
                if d < 15.0 then wait = 0 end
                if d <= (zone.radius or 3.0) then
                    inZone = true
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour voir les commandes")
                    if IsControlJustReleased(0, 38) then
                        SendNUIMessage({ action = "authorizeOrders" })
                        TriggerServerEvent("burgershot_kiosk:getOrders")
                    end
                end
            end
        end
        if ordersOpen and not inZone then
            SetNuiFocus(false, false)
            SendNUIMessage({ action = "close" })
            ordersOpen = false
            if staffTabletEntity and DoesEntityExist(staffTabletEntity) then
                DeleteEntity(staffTabletEntity)
                staffTabletEntity = nil
            end
        end
        Wait(wait)
    end
end)

RegisterNetEvent("burgershot_kiosk:openOrders", function(list)
    local pd = ESX and ESX.GetPlayerData and ESX.GetPlayerData() or nil
    local jobName = pd and pd.job and pd.job.name
    if jobName ~= Config.JobName then return end
    local pos = GetEntityCoords(PlayerPedId())
    local inZone = false
    for i=1, #(Config.StaffZones or {}) do
        local zone = Config.StaffZones[i]
        if #(pos - zone.coords) <= (zone.radius or 3.0) then inZone = true break end
    end
    if not inZone then return end
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "openOrders", orders = list })
    ordersOpen = true
    if Config.StaffTablet and Config.StaffTablet.Enable then
        local ped = PlayerPedId()
        local mdl = Config.StaffTablet.Model
        local bone = Config.StaffTablet.Bone
        local ox, oy, oz = Config.StaffTablet.Offset.x, Config.StaffTablet.Offset.y, Config.StaffTablet.Offset.z
        local rx, ry, rz = Config.StaffTablet.Rotation.x, Config.StaffTablet.Rotation.y, Config.StaffTablet.Rotation.z
        local mhash = joaat(mdl)
        RequestModel(mhash)
        local t = GetGameTimer()
        while not HasModelLoaded(mhash) and GetGameTimer() - t < 5000 do Wait(0) end
        if HasModelLoaded(mhash) then
            local obj = CreateObject(mhash, 0.0, 0.0, 0.0, true, true, false)
            SetEntityCollision(obj, false, false)
            AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, bone), ox, oy, oz, rx, ry, rz, true, true, false, true, 1, true)
            SetModelAsNoLongerNeeded(mhash)
            staffTabletEntity = obj
        end
    end
end)

RegisterNetEvent("burgershot_kiosk:orderReadyNotification", function(orderId)
    ESX.ShowNotification("Votre commande #" .. orderId .. " est prête au comptoir !")
    PlaySoundFrontend(-1, "CHECKPOINT_NORMAL", "HUD_MINI_GAME_SOUNDSET", 1)
end)

RegisterNUICallback("readyOrder", function(data, cb)
    local id = data and data.id
    if id then
        TriggerServerEvent("burgershot_kiosk:readyOrder", id)
    end
    cb("ok")
end)

RegisterNUICallback("submitOrder", function(data, cb)
    local items = data.items or {}
    local coords = GetEntityCoords(PlayerPedId())
    local ok, ui = pcall(function() return exports['fb_ui'] end)
    if ok and ui then
        ui:displayPrompt('Paiement commande', 'Choisissez votre moyen de paiement', false, {
            {
                text = 'Payer en espèces',
                style = { color = 'green', active = true, icon = 'money' },
                cb = function()
                    TriggerServerEvent('burgershot_kiosk:submitOrder', items, { x = coords.x, y = coords.y, z = coords.z }, { method = 'cash' })
                    closeUI()
                end
            },
            {
                text = 'Payer par carte bancaire',
                style = { color = 'blue', active = true, icon = 'credit_card' },
                cb = function()
                    local function askPin()
                        ui:OpenKeypad(function(pin)
                            if not pin or type(pin) ~= 'string' then return end
                            TriggerServerEvent('burgershot_kiosk:submitOrder', items, { x = coords.x, y = coords.y, z = coords.z }, { method = 'card', pin = pin })
                        end, 'Entrez le code de la carte')
                    end
                    askPin()
                end
            },
            {
                text = 'Annuler',
                style = { color = 'red', active = true, icon = 'cancel' },
                cb = function() end
            }
        })
        cb('ok')
        return
    end
    TriggerServerEvent('burgershot_kiosk:submitOrder', items, { x = coords.x, y = coords.y, z = coords.z }, { method = 'cash' })
    cb('ok')
end)

RegisterNUICallback("acceptOrder", function(data, cb)
    local id = data and data.id
    if id then
        TriggerServerEvent("burgershot_kiosk:acceptOrder", id)
    end
    cb("ok")
end)

RegisterNUICallback("deleteOrder", function(data, cb)
    local id = data and data.id
    if id then
        TriggerServerEvent("burgershot_kiosk:deleteOrder", id)
    end
    cb("ok")
end)

RegisterNUICallback("refreshOrders", function(_, cb)
    TriggerServerEvent("burgershot_kiosk:getOrders")
    cb("ok")
end)

CreateThread(function()
    while true do
        local wait = 1000
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        nearKiosk = false
        for i = 1, #Config.Kiosks do
            local d = #(pos - Config.Kiosks[i])
            if d < 10.0 then
                wait = 0
            end
            if d <= Config.OpenDistance then
                nearKiosk = true
            end
        end

        if nearKiosk and not open then
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour commander")
            if IsControlJustReleased(0, Config.InteractionKey) then
                openUI()
            end
        end

        Wait(wait)
    end
end)

RegisterNetEvent("burgershot_kiosk:orderConfirmed", function()
    Config.Notification("Commande envoyée")
    if customerTabletEntity and DoesEntityExist(customerTabletEntity) then
        DeleteEntity(customerTabletEntity)
        customerTabletEntity = nil
    end
end)

RegisterNetEvent("burgershot_kiosk:orderFailed", function(message)
    Config.Notification(message or "Paiement refusé")
end)

RegisterNetEvent("burgershot_kiosk:newOrder", function(data)
    local items = data.items or {}
    local parts = {}
    for _, it in ipairs(items) do
        local qty = tonumber(it.qty) or 0
        if qty > 0 then
            parts[#parts + 1] = it.label .. " x" .. tostring(qty)
        end
    end
    local text = table.concat(parts, ", ")
    if text == "" then
        text = "Nouvelle commande"
    end
    Config.Notification(text)
end)

RegisterNetEvent("burgershot_kiosk:showTicket", function(data)
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "openTicket",
        ticket = data
    })
end)

RegisterNUICallback("closeTicket", function(_, cb)
    SetNuiFocus(false, false)
    cb("ok")
end)

RegisterNetEvent("burgershot_kiosk:ordersUpdated", function(list)
    if ordersOpen then
        SendNUIMessage({ action = "updateOrders", orders = list })
    end
end)

RegisterNetEvent("burgershot_kiosk:playBell", function(coords, distance, sound, volume)
    local pos = GetEntityCoords(PlayerPedId())
    local target = vector3(coords.x, coords.y, coords.z)
    if #(pos - target) <= (distance or 20.0) then
        local s = sound or "demo"
        local v = volume or 0.5
        if GetResourceState and GetResourceState('interact-sound') == 'started' then
            TriggerEvent('InteractSound_CL:PlayOnOne', s, v)
            TriggerEvent('InteractSound_CL:PlayOnSource', s, v)
        else
            PlaySoundFrontend(-1, 'CHECKPOINT_AHEAD', 'HUD_MINI_GAME_SOUNDSET', true)
        end
    end
end)
