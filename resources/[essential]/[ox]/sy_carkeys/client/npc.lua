lib.locale()
local KeysMenu = RageUI.CreateMenu("", "Obtenir vos clés de voitures")
local menuState = false
KeysMenu.Closed = function()
    menuState = false
end

function openMenu()
    if menuState then
        return
    end
    menuState = true

    local KeyMenu = {}
    local vehicles = lib.callback.await('sy_carkeys:getVehicles') -- Récupérer les véhicules du joueur

    if not vehicles or #vehicles == 0 then
        TriggerEvent('sy_carkeys:Notification', locale('title'), locale('nopropio'), 'alert')
        return
    end

    for i, vehicle in ipairs(vehicles) do
        local data = vehicles[i]
        local name = GetDisplayNameFromVehicleModel(data.vehicle.model)
        local marca = GetMakeNameFromVehicleModel(data.vehicle.model)
        local plate = data.plate or (data.vehicle and data.vehicle.plate)
        local price = Keys.CopyPrice
        if plate and name then
        table.insert(KeyMenu, {
            title = plate .. ' - ' .. name,
            iconColor = 'green',
            icon = 'car',
            arrow = true,
            description = locale('matricula', plate) .. " | Modèle: " .. name, 
            onSelect = function()
                exports['fb_ui']:displayRequest(
                    locale('buy_key_confirm1'),
                    locale('buy_key_confirm2', plate, marca, name, price),
                    function()
                        exports.rprogress:Start("", 1000)
                        TriggerServerEvent('sy_carkeys:BuyKeys', plate, name)
                    end,
                    function()
                        TriggerEvent('sy_carkeys:Notification', locale('title'), locale('vuelve'), 'alert')
                    end
                )
            end,
            metadata = {
                { label = locale('precio'), value = price .. locale('dollar') },
            }
        })
        end
    end
    
    CreateThread(function()
        RageUI.Visible(KeysMenu, true)
        while menuState do
            Wait(0)
            RageUI.IsVisible(KeysMenu, function()
                for _, vehicle in ipairs(KeyMenu) do
                    RageUI.Button(vehicle.title, vehicle.description, {}, true, {
                        onSelected = vehicle.onSelect
                    })
                end
            end)
        end
    end)
end

AddEventHandler('sy_carkeys:obtenerLlaves', function()
    openMenu()
end)

CreateThread(function()
    for k, v in pairs(Keys.NpcReclameKey) do
    local npcList = (Keys and Keys.NpcReclameKey) or {}
    for k, v in pairs(npcList) do
        -- RequestModel(v.hash)
        -- while not HasModelLoaded(v.hash) do
         --    Wait(1)
        -- end

         local NPC = CreatePed(2, v.hash, v.pos.x, v.pos.y, v.pos.z, v.heading, false, false)
         SetPedFleeAttributes(NPC, 0, 0)
         SetPedDiesWhenInjured(NPC, false)
         TaskStartScenarioInPlace(NPC, "missheistdockssetup1clipboard@base", 0, true)
         SetPedKeepTask(NPC, true)
         SetBlockingOfNonTemporaryEvents(NPC, true)
         SetEntityInvincible(NPC, true)
         FreezeEntityPosition(NPC, true)

         if v.blip then
             local blip = AddBlipForCoord(v.pos.x, v.pos.y, v.pos.z)
             SetBlipSprite(blip, 186)
             SetBlipDisplay(blip, 4)
             SetBlipScale(blip, 1.0)
             SetBlipColour(blip, 4)
             SetBlipAsShortRange(blip, true)
             BeginTextCommandSetBlipName("STRING")
             AddTextComponentString(locale('cerrajero'))
             EndTextCommandSetBlipName(blip)
         end

         CreateThread(function()
             while true do
                 Wait(0)
                 local playerPed = PlayerPedId()
                 local playerPos = GetEntityCoords(playerPed)
                 local npcPos = v.pos
                 local distance = #(playerPos - vector3(npcPos.x, npcPos.y, npcPos.z))

                 if distance < 2.0 then
                     SetTextComponentFormat("STRING")
                     ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour " .. v.label)
                     DisplayHelpTextFromStringLabel(0, 0, 1, -1)

                     if IsControlJustReleased(0, 51) then
                         TriggerEvent('sy_carkeys:obtenerLlaves')
                     end
                 end
             end
         end)
     end
 end
end)
