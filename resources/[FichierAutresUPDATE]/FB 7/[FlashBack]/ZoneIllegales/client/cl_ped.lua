ESX = exports['es_extended']:getSharedObject()

local spawnedPeds = {}
local zones = {}
local currentZone = nil
local currentBenefice = 0 
local riskPercentage = 0

local pedMenu = RageUI.CreateMenu('Zone', 'Controle de Zone')
local InfosSubMenu = RageUI.CreateSubMenu(pedMenu, 'Zone', 'Informations de la zone')
local ActionsSubMenu = RageUI.CreateSubMenu(pedMenu, 'Zone', 'Actions sur la zone')

local IllegalShopMenu = RageUI.CreateSubMenu(ActionsSubMenu, 'Zone', 'Shop de la zone')

-- 
-- 
--

function GetZoneRisk()
    if currentZone and currentZone.owned and currentZone.owned ~= "NULL" then
        ESX.TriggerServerCallback('Exost:server:GetZoneRisk', function(risk)
            riskPercentage = risk
        end, currentZone.id, currentZone.owned)
    else
        riskPercentage = 0
    end
end

function GetZoneBenefice()
    if currentZone and currentZone.owned and currentZone.owned ~= "NULL" then
        ESX.TriggerServerCallback('Exost:server:GetGroupBenefice', function(benefice)
            currentBenefice = benefice
        end, currentZone.owned, currentZone.id)
    else
        currentBenefice = 0
    end
end

function ReloadZonePed(callback)
    ESX.TriggerServerCallback('Exost:server:GetZones', function(result)
        zones = result
        if callback then callback() end 
    end)
end

function SpawnZonePeds()
    for _, ped in pairs(spawnedPeds) do
        if DoesEntityExist(ped.entity) then
            DeleteEntity(ped.entity)
        end
    end
    spawnedPeds = {} 

    for _, zone in ipairs(zones) do
        if zone.pedCoords and zone.pedCoords ~= "" then
            local pedCoords = json.decode(zone.pedCoords)

            if pedCoords and pedCoords.x and pedCoords.y and pedCoords.z then
                local pedModel = `g_m_y_pologoon_01` 
                RequestModel(pedModel)
                while not HasModelLoaded(pedModel) do
                    Citizen.Wait(100)
                end

                local ped = CreatePed(4, pedModel, pedCoords.x, pedCoords.y, pedCoords.z - 1, pedCoords.heading, false, true)
                SetEntityHeading(ped, pedCoords.heading) 
                SetEntityInvincible(ped, true) 
                FreezeEntityPosition(ped, true) 
                SetBlockingOfNonTemporaryEvents(ped, true) 

                spawnedPeds[#spawnedPeds + 1] = {entity = ped, coords = pedCoords, zoneData = zone} -- Ajout de zoneData
            end
        end
    end
end

-- 
--
--


Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local isNearPed = false

        for _, pedData in ipairs(spawnedPeds) do
            local ped = pedData.entity
            local pedCoords = pedData.coords
            local distance = #(playerCoords - vector3(pedCoords.x, pedCoords.y, pedCoords.z))

            if distance <= 1.0 then 
                isNearPed = true
                currentZone = pedData.zoneData

                DrawText3D(0.5, 0.95, "Appuyez sur ~b~E~w~ pour parler au gérant de la zone", 0.7)

                if IsControlJustReleased(0, 38) then 
                    if currentZone then 
                        ESX.TriggerServerCallback('Exost:server:GetPlayerGroup', function(playerGroup)
                            if playerGroup then
                                if playerGroup == currentZone.owned then
                                    RageUI.Visible(pedMenu, not RageUI.Visible(pedMenu))
                                else
                                    ESX.TriggerServerCallback('Exost:server:GetGroupBenefice', function(playerProfit)
                                        ESX.TriggerServerCallback('Exost:server:GetGroupBenefice', function(controllerProfit)
                                            OpenZoneBattleMenu(playerProfit, currentZone.owned, controllerProfit)
                                        end, currentZone.owned, currentZone.id)
                                    end, playerGroup, currentZone.id)
                                end
                            else
                                ESX.ShowNotification("~r~Erreur : impossible de récupérer ton groupe.")
                            end
                        end)
                    else
                        ESX.ShowNotification("~r~Erreur : zone non définie !")
                    end
                    TriggerServerEvent('ex:log', 'Interaction avec le gérant de zone', 'Le joueur a interagi avec le gérant de la zone: ' .. (currentZone and currentZone.name or 'Inconnue'))
                end
            end
        end

        if not isNearPed then
            currentZone = nil 
            Citizen.Wait(500) 
        end
    end
end)



function DrawText3D(x, y, text, scale)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextScale(scale, scale)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextCentre(1)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end


-- 
--
--

Citizen.CreateThread(function()
    while true do
        local sleep = 500

        if RageUI.Visible(pedMenu) or RageUI.Visible(ActionsSubMenu) or RageUI.Visible(IllegalShopMenu) or RageUI.Visible(InfosSubMenu) then
            sleep = 0

            RageUI.IsVisible(pedMenu, function()
                RageUI.Button('Informations de la zone', nil, {RightLabel = '→'}, true, {}, InfosSubMenu)
                RageUI.Button('Actions sur la zone', nil, {RightLabel = '→'}, true, {}, ActionsSubMenu)
            end)

            RageUI.IsVisible(ActionsSubMenu, function()
                if playerGroupType == 'Illégal' then
                    RageUI.Button('Ouvrir le shop de la zone', nil, {RightLabel = '→'}, true, {
                        onSelected = function()
                            TriggerServerEvent('ex:log', 'Ouverture du shop illégal', 'Le joueur a ouvert le shop illégal dans la zone: ' .. (currentZone and currentZone.name or 'Inconnue'))
                        end
                    }, IllegalShopMenu)

                    RageUI.Button('Faire une alliance', nil, {RightLabel = '→'}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback('Exost:server:GetPlayerGroup', function(playerGroup)
                                if playerGroup then
                                    local AllianceGroup = exports["input"]:ShowSync("Nom du groupe ?", true, 20, "small_text")
                                    TriggerServerEvent('Exost:server:RequestAlliance', playerGroup, AllianceGroup)
                                    TriggerServerEvent('ex:log', 'Demande d\'alliance', 'Le joueur a demandé une alliance pour la zone: ' .. (currentZone and currentZone.name or 'Inconnue'))
                                else
                                    ESX.ShowNotification("~r~Erreur : impossible de récupérer ton groupe.")
                                end
                            end)
                        end
                    })

                    RageUI.Button('Rompres les alliance', nil, {RightLabel = '→'}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback('Exost:server:GetPlayerGroup', function(playerGroup)
                                if playerGroup then
                                    TriggerServerEvent('Exost:server:CutAlliance', playerGroup)
                                    TriggerServerEvent('ex:log', 'Rompure d\'alliance', 'Le joueur a rompu les alliances pour la zone: ' .. (currentZone and currentZone.name or 'Inconnue'))
                                else
                                    ESX.ShowNotification("~r~Erreur : impossible de récupérer ton groupe.")
                                end
                            end)
                        end
                    })
                else
                    RageUI.Separator('~o~Actions de zone réservées aux groupes illégaux')
                end
            end)

            RageUI.IsVisible(IllegalShopMenu, function()
                if playerGroupType == 'Illégal' then
                    RageUI.Separator("~r~Objets illégaux")
                    for _, shopItem in pairs(Config.ShopItem) do
                        RageUI.Button(shopItem.item, nil, {RightLabel = "~g~$" .. shopItem.price}, true, {
                            onSelected = function()
                                TriggerServerEvent('Exost:server:BuyIllegalItem', shopItem.item, shopItem.price)
                                TriggerServerEvent('ex:log', 'Achat d\'objet illégal', 'Le joueur a acheté l\'objet: ' .. shopItem.item .. ' pour $' .. shopItem.price .. ' dans la zone: ' .. (currentZone and currentZone.name or 'Inconnue'))
                            end
                        })
                    end
                else
                    RageUI.Separator('~o~Shop illégal réservé aux groupes illégaux')
                end
            end)

            RageUI.IsVisible(InfosSubMenu, function()
                RageUI.Button('Nom de la zone', nil, {RightLabel = currentZone.name}, true, {})
                RageUI.Button('Propriétaire de la zone', nil, {RightLabel = currentZone.owned}, true, {})
                RageUI.Separator(' ')
                RageUI.Button('Bénéfice du groupe', nil, {RightLabel = "~g~$" .. currentBenefice}, true, {})
                RageUI.Button('Risque de perdre la zone', nil, {RightLabel = "~r~" .. riskPercentage .. "%"}, true, {})
            end)
        end

        Citizen.Wait(sleep)
    end
end)

--
--
--

local playerGroupType = nil
Citizen.CreateThread(function()
    ESX.TriggerServerCallback('Exost:server:GetPlayerGroupType', function(gtype)
        playerGroupType = gtype
    end)
end)


--
--
--



--
--
--


--
--
--

Citizen.CreateThread(function()
    ReloadZonePed(SpawnZonePeds)
end)

Citizen.CreateThread(function ()
    while true do 
        Citizen.Wait(1000) 
        GetZoneBenefice()
        GetZoneRisk()
    end
end)


--
--
--

function OpenZoneBattleMenu(profit, owned, controllerProfit)
    local battleMenu = RageUI.CreateMenu("Combat de Zone", "Bénéfice réalisé")

    RageUI.Visible(battleMenu, true)
    while battleMenu do
        Citizen.Wait(0)

        RageUI.IsVisible(battleMenu, function()
            RageUI.Button("Contrôleurs : ~y~" .. (owned or "Inconnue"), nil, {}, true, {})
            RageUI.Button("Bénéfice de zone : ~g~$" .. profit, nil, {}, true, {})

            RageUI.Separator("")

            local attackColor = "~r~" 
            if profit >= controllerProfit then
                attackColor = "~g~" 

                RageUI.Button(attackColor .. "Récupérer la zone", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('Exost:server:StartZoneBattle', currentZone.id)
                        TriggerServerEvent('ex:log', 'Début de la bataille de zone', 'Le joueur a commencé une bataille pour la zone: ' .. (currentZone and currentZone.name or 'Inconnue') .. ' contrôlée par: ' .. (owned or 'Inconnue'))
                        Wait(300)
                        ReloadZonePed(SpawnZonePeds)
                        RageUI.CloseAll()
                    end
                })
            else
                RageUI.Button(attackColor .. "Attaquer la zone", nil, {}, false, {})
            end
        end)

        if not RageUI.Visible(battleMenu) then
            battleMenu = nil
        end
    end
end
