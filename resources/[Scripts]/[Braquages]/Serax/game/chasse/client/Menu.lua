ESX = exports['es_extended']:getSharedObject()

Citizen.CreateThread(function()
    while ESX == nil do
        ESX.PlayerData = ESX.GetPlayerData()
        Wait(500)
    end
    while ESX.GetPlayerData().job == nil do
        Wait(500)
    end
    if ESX.IsPlayerLoaded() then
        ESX.PlayerData = ESX.GetPlayerData()
    end
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
end)
RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData.job = job
end)

openedMenu = false

local chasseMenu = RageUI.CreateMenu("", "Chasse")
chasseMenu.Closed = function() FreezeEntityPosition(PlayerPedId(), false) openedMenu = false hasChasse = nil end

function openMenu(chasse)
    if openedMenu then
        openedMenu = false
        RageUI.Visible(chasseMenu, false)
        return
    else
        openedMenu = true
        hasChasse = nil
        canHunt = nil
        RageUI.Visible(chasseMenu, true)
        FreezeEntityPosition(PlayerPedId(), true)
        Citizen.CreateThread(function()
            while openedMenu  and hasChasse == nil do
                Wait(250)
                ESX.TriggerServerCallback('Chasse:check', function(returnChasse)
                    hasChasse = returnChasse
                end, GetEntityCoords(PlayerPedId()))
            end
        end)
        Citizen.CreateThread(function()
            while openedMenu and canHunt == nil do
                Wait(250)
                ESX.TriggerServerCallback('Chasse:hasCard', function(hasCard)
                    canHunt = hasCard
                end)
            end
        end)
        Citizen.CreateThread(function()
            while ESX.GetPlayerData().job == nil do
                Wait(500)
            end
            if ESX.IsPlayerLoaded() then
                ESX.PlayerData = ESX.GetPlayerData()
            end
            while openedMenu do
                Wait(1.0)
                RageUI.IsVisible(chasseMenu, function()
                    RageUI.Separator("~c~↓~s~ Actions disponible ~c~↓~s~")
                    RageUI.Separator("")
                    if hasChasse == nil or canHunt == nil then
                        RageUI.Separator("")
                        RageUI.Separator("~c~Chargement ...")
                        RageUI.Separator("")
                    else
                        if not hasChasse then
                            local style = { RightLabel = "→→" }
                            if not canHunt then
                                style.RightBadge = RageUI.BadgeStyle.Lock
                            end
                            RageUI.Button("Commencer la chasse", nil, style, true, {
                                onSelected = function()
                                    if not canHunt then
                                        ESX.ShowNotification("Il vous faut le ~p~permis de chasse~s~")
                                        return
                                    end
                                    TriggerServerEvent("Chasse:start", GetEntityCoords(PlayerPedId()), chasse)
                                end
                            })
                        else
                            RageUI.Button("Arrêter la chasse", nil, {RightLabel = "→→"}, true, {
                                onSelected = function()
                                    TriggerServerEvent("Chasse:stop", true, GetEntityCoords(PlayerPedId()), chasse)
                                end
                            })
                        end
                    end
                end)
            end
        end)
    end
end

RegisterNetEvent("Chasse:addCount")
AddEventHandler("Chasse:addCount", function(name, count)
    for k,v in pairs(Chasse.Boucherie.Items) do
        if v.itemViande == name or v.itemMorviande == name then
            v.count = v.count+count
        end
    end
end)

RegisterNetEvent("Chasse:removeCount")
AddEventHandler("Chasse:removeCount", function(name, count)
    for k,v in pairs(Chasse.Boucherie.Items) do
        if v.itemViande == name or v.itemMorviande == name then
            v.count = v.count-count
        end
    end
end)

RegisterNetEvent("core:addCountFish")
AddEventHandler("core:addCountFish", function(name, count)
    for k,v in pairs(Chasse.Poissonnerie.Items) do
        if v.itemFish == name or v.itemMorfish == name then
            v.count = v.count+count
        end
    end
end)

RegisterNetEvent("core:removeCountFish")
AddEventHandler("core:removeCountFish", function(name, count)
    for k,v in pairs(Chasse.Poissonnerie.Items) do
        if v.itemFish == name or v.itemMorfish == name then
            v.count = v.count-count
        end
    end
end)

function sChasseInput(textEntry, inputText, maxLength)
    AddTextEntry('FMMC_KEY_TIP1', textEntry)
    DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1',  '', inputText, '', '', '', maxLength)
    while (UpdateOnscreenKeyboard() ~= 1) and (UpdateOnscreenKeyboard() ~= 2) do
         DisableAllControlActions(0)
         Wait(0)
    end

    if UpdateOnscreenKeyboard() ~= 2 then
         return GetOnscreenKeyboardResult()
    else
         return nil
    end
end
