ESX = exports['es_extended']:getSharedObject()

local drugSellingMode = false
local nearbyPeds = {}
local playerGroup = nil
local playerGroupType = nil
local zones = {}
local closestPed = nil
local pedsSold = {}

Citizen.CreateThread(function()
    while playerGroup == nil or playerGroupType == nil do
        ESX.TriggerServerCallback('Exost:server:GetPlayerGroup', function(group)
            playerGroup = group
        end)
        ESX.TriggerServerCallback('Exost:server:GetPlayerGroupType', function(gtype)
            playerGroupType = gtype
        end)
        Citizen.Wait(5000)
    end
end)

function ReloadZoneDrugSell()
    ESX.TriggerServerCallback('Exost:server:GetZones', function(result)
        zones = result
    end)
end

Citizen.CreateThread(function()
    ReloadZoneDrugSell()
    local savedMode = GetResourceKvpInt("DrugSellingMode")
    drugSellingMode = (savedMode == 1)
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        local savedMode = GetResourceKvpInt("DrugSellingMode")
        drugSellingMode = (savedMode == 1)
    end
end)

Citizen.CreateThread(function()
    while true do
        local interval = (drugSellingMode and playerGroupType == 'Illégal') and 500 or 1500
        Citizen.Wait(interval)
        if drugSellingMode and playerGroupType == 'Illégal' then
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local minDist = 4.0
            closestPed = nil
            for ped in EnumeratePeds() do
                if not IsPedAPlayer(ped) and not IsPedDeadOrDying(ped, true) and not pedsSold[ped] then
                    local pedCoords = GetEntityCoords(ped)
                    local distance = #(playerCoords - pedCoords)
                    if distance < minDist then
                        minDist = distance
                        closestPed = ped
                    end
                end
            end
        else
            closestPed = nil
        end
    end
end)

local zoneCheckCache = { state = "not_controlled", last = 0 }

Citizen.CreateThread(function()
    while true do
        local sleep = 500
        if drugSellingMode and playerGroupType == 'Illégal' and closestPed then
            sleep = 0
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local pedCoords = GetEntityCoords(closestPed)

            if (GetGameTimer() - zoneCheckCache.last) >= 1000 then
                local isControlledZone = "not_controlled"
                for _, zone in ipairs(zones) do
                    local distanceToZone = #(playerCoords - vector3(zone.x, zone.y, zone.z))
                    if distanceToZone <= zone.radius then
                        for owner in string.gmatch(zone.owned, '([^,]+)') do
                            local cleanedOwner = string.lower(owner:match("^%s*(.-)%s*$"))
                            if cleanedOwner == string.lower(playerGroup) then
                                isControlledZone = "controlled"
                                break
                            end
                        end
                        break
                    end
                end
                zoneCheckCache.state = isControlledZone
                zoneCheckCache.last = GetGameTimer()
            end

            local markerColor = {0, 255, 0, 200}
            if zoneCheckCache.state == "controlled" then
                markerColor = {0, 0, 255, 200}
            end

            DrawMarker(21, pedCoords.x, pedCoords.y, pedCoords.z + 1.2, 0, 0, 0, 0, 0, 0, 0.5, 0.5, 0.5, markerColor[1], markerColor[2], markerColor[3], markerColor[4], false, true, 2, false, nil, nil, false)

            if #(playerCoords - pedCoords) < 1.5 then
                DrawText3D(pedCoords.x, pedCoords.y, pedCoords.z + 1.0, "~b~Appuyez sur ~g~E~b~ pour vendre")
                if IsControlJustReleased(0, 38) then
                    StartDrugSelling(closestPed)
                end
            end
        end
        Citizen.Wait(sleep)
    end
end)

function StartDrugSelling(ped)
    if playerGroupType ~= 'Illégal' then
        ESX.ShowNotification('~r~Seuls les groupes illégaux peuvent vendre de la drogue.')
        return
    end
    if pedsSold[ped] then
        ESX.ShowNotification("~r~Ce NPC ne veut plus acheter pour le moment.")
        return
    end

    local hasDrugs = false
    local selectedItem = nil

    for item, _ in pairs(Config.DrugsItem) do
        local count = exports.ox_inventory:Search('count', item)
        if count and count > 0 then
            hasDrugs = true
            selectedItem = item
            break
        end
    end

    if not hasDrugs then
        ESX.ShowNotification("~r~Vous n'avez aucune drogue sur vous !")
        return
    end

    ESX.ShowNotification("Vous proposez de la drogue...")
    local playerPed = PlayerPedId()
    local playerHeading = GetEntityHeading(playerPed)
    local playerCoords = GetEntityCoords(playerPed)

    SetEntityHeading(ped, playerHeading + 180)
    FreezeEntityPosition(playerPed, true)
    FreezeEntityPosition(ped, true)
    RequestAnimDict("mp_common")

    while not HasAnimDictLoaded("mp_common") do
        Citizen.Wait(10)
    end

    TaskPlayAnim(playerPed, "mp_common", "givetake1_a", 8.0, -8.0, -1, 50, 0, false, false, false)
    TaskPlayAnim(ped, "mp_common", "givetake1_b", 8.0, -8.0, -1, 50, 0, false, false, false)

    Citizen.Wait(math.random(2000, 5000))

    local chance = math.random(1, 100)
    if chance > Config.DeclinePercentage then
        local amount = math.random(Config.DrugsItem[selectedItem].min, Config.DrugsItem[selectedItem].max)

        local zoneId = nil
        local zoneOwned = nil
        for _, zone in ipairs(zones) do
            local distanceToZone = #(playerCoords - vector3(zone.x, zone.y, zone.z))
            if distanceToZone <= zone.radius then
                zoneId = zone.id
                zoneOwned = zone.owned
                break
            end
        end

        if zoneId and zoneOwned then
            local isControlled = false
            for owner in string.gmatch(zoneOwned, '([^,]+)') do
                local cleanedOwner = string.lower(owner:match("^%s*(.-)%s*$"))
                if cleanedOwner == string.lower(playerGroup) then
                    isControlled = true
                    break
                end
            end

            if isControlled then
                amount = math.floor(amount * Config.ZoneMultiplier)
            end

            TriggerServerEvent('Exost:server:AddZoneProfit', zoneId, amount)
        end

        ESX.ShowNotification("~g~Le citoyen a accepté ! Vous gagnez $" .. amount)
        TriggerServerEvent('Exost:server:RemoveDrugItem', selectedItem)
        TriggerServerEvent('Exost:server:AddDrugMoney', amount)
        TriggerServerEvent('ex:log', 'Vente de drogue', 'Le joueur a vendu de la drogue pour $' .. amount .. ' dans la zone ' .. (zoneId or 'inconnue') .. '.')
    else
        ESX.ShowNotification("~r~Dégage de là avec ta drogue !")
    end

    local chance2 = math.random(1, 100)
    if chance2 <= Config.PolicePercentage then
        local pedCoords = GetEntityCoords(ped)
        TriggerServerEvent('Exost:server:CallPolice', pedCoords)
        TriggerEvent("Exost:client:CreatePoliceBlip", pedCoords)
    end

    pedsSold[ped] = true
    Citizen.SetTimeout(500000, function()
        pedsSold[ped] = nil
    end)

    ClearPedTasks(playerPed)
    ClearPedTasks(ped)
    FreezeEntityPosition(playerPed, false)
    FreezeEntityPosition(ped, false)
end


function DrawText3D(x, y, z, text)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    SetTextCentre(true)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

function EnumeratePeds()
    return coroutine.wrap(function()
        local handle, ped = FindFirstPed()
        if not handle or handle == -1 then return end
        local success
        repeat
            coroutine.yield(ped)
            success, ped = FindNextPed(handle)
        until not success
        EndFindPed(handle)
    end)
end

RegisterNetEvent("Exost:client:CreatePoliceBlip")
AddEventHandler("Exost:client:CreatePoliceBlip", function(coords)
    if ESX.GetPlayerData().job and ESX.GetPlayerData().job.name == "police" then
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, 161)
        SetBlipScale(blip, 1.2)
        SetBlipColour(blip, 1)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(".Transaction suspecte")
        EndTextCommandSetBlipName(blip)

        Citizen.SetTimeout(60000, function()
            RemoveBlip(blip)
        end)
    end
end)
