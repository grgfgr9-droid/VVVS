actionsBlips, chasseBlips, chassePed = {}, {}, {}
currentAnimalPed = nil
currentAnimalItem = nil
currentAnimalBlip = nil
currentAnimalDecoupe = false
Citizen.CreateThread(function()
    -- ESX
    getESX()
    -- Ped
    for k,v in pairs(Chasse.Position) do
        local hash = GetHashKey(v.pedModel)
        RequestModel(hash)
        while not HasModelLoaded(hash) do
            Wait(250)
        end
        local ped = CreatePed(7, hash, v.pedPos.x, v.pedPos.y, v.pedPos.z-1.0, v.pedHeading, false, false)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        FreezeEntityPosition(ped, true)
        Citizen.CreateThread(function()
            Wait(250)
            GiveWeaponToPed(ped, v.pedWeapon, 250, true, true)
        end)
    end
    -- Pos
    while true do
        local pos = GetEntityCoords(PlayerPedId())
        local nofps = false
        for k,v in pairs(Chasse.Position) do
            if not openedMenu then
                if #(pos-v.pedPos) < 1.5 then
                    nofps = true
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour parler au ~c~Gérant des Chasseurs~s~ !")
                    if IsControlJustReleased(0, 38) then
                        openMenu(v)
                    end
                end
            end
        end
        if nofps then
            Wait(1)
        else
            Wait(850)
        end
    end
end)

local EnteredChasse = false
Citizen.CreateThread(function()
    while true do
        local InChasse = false
        if playerInTheChasse then
            for k,v in pairs(Chasse.Position) do
                local pCoords = GetEntityCoords(PlayerPedId(), false)
                local PlayerPos = #(vector3(-567.24816894531,5211.8745117188,83.624855041504)-pCoords)
                if PlayerPos <= 600.0 then
                    InChasse = true
                    if not EnteredChasse then
                        EnteredChasse = true
                    end
                    break
                end
            end
            if InChasse then
                Wait(1)
            else
                if EnteredChasse then
                    if lastChasse ~= nil then
                        TriggerServerEvent("Chasse:stop", false, GetEntityCoords(PlayerPedId()), lastChasse)
                    end
                end
                Wait(500)
            end
        else
            Wait(850)
        end
    end
end)

RegisterNetEvent("Chasse:returnStart")
AddEventHandler("Chasse:returnStart", function(chasse)
    if openedMenu then
        RageUIv3.CloseAll()
        FreezeEntityPosition(PlayerPedId(), false) 
        openedMenu = false 
        resultLicense = nil
    end
    ESX.ShowNotification("Bonne chasse ! Je t'ai mis un fusil dans ton sac et un véhicule proche de toi")
    local hash = GetHashKey("rebel2")
    if not ESX.Game.IsSpawnPointClear(chasse.spawnVeh, 5.0) then
        ESX.ShowNotification("Impossible de faire apparaître le véhicule")
    else
        ESX.Game.SpawnVehicle(hash, chasse.spawnVeh, chasse.headingVeh, function(chasseVehicle)
            lastVehicle = chasseVehicle
            local plate = GetVehicleNumberPlateText(chasseVehicle)
            TriggerEvent('persistent-vehicles/register-vehicle', chasseVehicle)
        end)
    end
    playerInTheChasse = true
    lastChasse = chasse
    launchAnimal(lastChasse)
end)

function LoadAnimDict(dict)
    while (not HasAnimDictLoaded(dict)) do
        RequestAnimDict(dict)
        Wait(10)
    end    
end


RegisterNetEvent("Chasse:contextDecoupeTry")
AddEventHandler("Chasse:contextDecoupeTry", function(netId)
    if not playerInTheChasse or not lastChasse then return end
    if not currentAnimalPed or not DoesEntityExist(currentAnimalPed) then return end
    local cid = NetworkGetNetworkIdFromEntity(currentAnimalPed)
    if cid ~= netId then return end
    if GetEntityHealth(currentAnimalPed) > 0 then return end
    if currentAnimalDecoupe then return end

    TaskPlayAnim(PlayerPedId(), "amb@medic@standing@kneel@base" ,"base" ,8.0, -8.0, -1, 1, 0, false, false, false )
    TaskPlayAnim(PlayerPedId(), "anim@gangops@facility@servers@bodysearch@" ,"player_search" ,8.0, -8.0, -1, 48, 0, false, false, false )
    local success = exports['fb_progressbar']:Progress({
        duration = 5000,
        label = "Découpe de l'animal...",
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true,
            mouse = false
        }
    })

    ClearPedTasksImmediately(PlayerPedId())

    if success then
        ESX.ShowNotification("[~g~Succès~s~] Vous avez réussi à découper l'animal")
        TriggerServerEvent("Chasse:addItem", currentAnimalItem, 1)
        currentAnimalDecoupe = true
    else
        ESX.ShowNotification("[~r~Annulé~s~] Découpe annulée.")
    end
end)

function launchAnimal(chasse)
    local randomModel = math.random(1, #chasse.animal.model)
    local hash = GetHashKey(chasse.animal.model[randomModel].model)
    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(250)
    end
    local randomPos = math.random(1, #chasse.animal.pos)
    currentAnimalPed = CreatePed(9, hash, chasse.animal.pos[randomPos].random, 250.0, false, false)
    currentAnimalItem = chasse.animal.model[randomModel].item
    local blipToPed = AddBlipForEntity(currentAnimalPed)
    SetBlipDisplay(blipToPed, 4)
    SetBlipScale(blipToPed, 0.8)
    SetBlipColour(blipToPed, 1)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentSubstringPlayerName("[Chasse] Animal à tuer")
    EndTextCommandSetBlipName(blipToPed)
    table.insert(chassePed, currentAnimalPed)
    table.insert(chasseBlips, blipToPed)
    TaskWanderStandard(currentAnimalPed, true, true)
    SetEntityAsMissionEntity(currentAnimalPed, true, true)
    currentAnimalBlip = blipToPed

    while currentAnimalPed ~= nil and GetEntityHealth(currentAnimalPed) > 0 do
        Wait(50)
    end

    SetBlipColour(blipToPed, 3)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentSubstringPlayerName("Animal à découper")
    EndTextCommandSetBlipName(blipToPed)

    LoadAnimDict('amb@medic@standing@kneel@base')
    LoadAnimDict('anim@gangops@facility@servers@bodysearch@')

    currentAnimalDecoupe = false
    
    while not currentAnimalDecoupe do
        local nofps = false
        local entityCoords = GetEntityCoords(currentAnimalPed)
        
        if #(GetEntityCoords(PlayerPedId())-entityCoords) < 1.5 then
            nofps = true
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour découper l'animal")
            if IsControlJustReleased(0, 38) then
                TaskPlayAnim(PlayerPedId(), "amb@medic@standing@kneel@base" ,"base" ,8.0, -8.0, -1, 1, 0, false, false, false )
                TaskPlayAnim(PlayerPedId(), "anim@gangops@facility@servers@bodysearch@" ,"player_search" ,8.0, -8.0, -1, 48, 0, false, false, false )
                local success = exports['fb_progressbar']:Progress({
                    duration = 5000,
                    label = "Découpe de l'animal...",
                    useWhileDead = false,
                    canCancel = true,
                    disable = {
                        move = true,
                        car = true,
                        combat = true,
                        mouse = false
                    }
                })

                ClearPedTasksImmediately(PlayerPedId())
                ESX.ShowNotification("[~g~Succès~s~] Vous avez réussi à découper l'animal")
                TriggerServerEvent("Chasse:addItem", currentAnimalItem, 1)
                currentAnimalDecoupe = true
            end
        end

        if nofps then
            Wait(1)
        else
            Wait(850)
        end

    end

    for k,v in pairs(chasseBlips) do
        if DoesBlipExist(v) then
            RemoveBlip(v)
        end
    end

    for k,v in pairs(chassePed) do
        if DoesEntityExist(v) then
            DeleteEntity(v)
        end
    end

    currentAnimalPed = nil
    currentAnimalItem = nil
    currentAnimalBlip = nil
    currentAnimalDecoupe = false

    if not playerInTheChasse then
        return
    end

    launchAnimal(chasse)

end

 

RegisterNetEvent("Chasse:returnStop")
AddEventHandler("Chasse:returnStop", function(chasse, message)
    
    if openedMenu then
        RageUIv3.CloseAll()
        FreezeEntityPosition(PlayerPedId(), false) 
        openedMenu = false 
        resultLicense = nil
    end
    if message then
        if weaponHash == GetHashKey('weapon_musket') then
            RemoveWeaponFromPed(PlayerPedId(), GetHashKey('weapon_musket'))
        end
        ESX.ShowNotification("Bon retour parmis nous, j'ai pris ton fusil inutile de le chercher")
    else
        ESX.ShowNotification("Mes affaires c'est en options ? Hahaha, repasse quand tu veux")
    end
    if DoesEntityExist(lastVehicle) then
        TriggerEvent('persistent-vehicles/forget-vehicle', lastVehicle)
        DeleteEntity(lastVehicle)
    end

    for k,v in pairs(chasseBlips) do
        if DoesBlipExist(v) then
            RemoveBlip(v)
        end
    end

    for k,v in pairs(chassePed) do
        if DoesEntityExist(v) then
            DeleteEntity(v)
        end
    end

    if #actionsBlips ~= 0 then
        for k,v in pairs(actionsBlips) do
            RemoveBlip(v)
        end
    else
    end
    playerInTheChasse = false
    lastChasse = nil
end)
