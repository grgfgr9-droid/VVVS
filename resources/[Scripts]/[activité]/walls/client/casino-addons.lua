local insideShop = false
local insideMembership = false
local shopAmount = {}

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData.job = job
end)

RegisterNetEvent('esx:setAccountMoney')
AddEventHandler('esx:setAccountMoney', function(account)
    for i = 1, #ESX.PlayerData.accounts, 1 do
        if ESX.PlayerData.accounts[i].name == account.name then
            ESX.PlayerData.accounts[i] = account
            break
        end
    end
end)

RegisterNetEvent('esx:setMoney')
AddEventHandler('esx:setMoney', function(money)
    ESX.PlayerData.money = money
end)

-- RageUI Menus
RMenu.Add('casino', 'main', RageUI.CreateMenu("Casino", "Services"))
RMenu.Add('casino', 'shop', RageUI.CreateSubMenu(RMenu:Get('casino', 'main'), "Boutique du Casino", "Acheter des Jetons"))
RMenu.Add('casino', 'exchange', RageUI.CreateSubMenu(RMenu:Get('casino', 'main'), "Échange de Jetons", "Vendre des Jetons"))
RMenu.Add('casino', 'membership', RageUI.CreateMenu("Adhésion", "Services"))

-- Helper for Keyboard Input
local function KeyboardInput(TextEntry, ExampleText, MaxStringLenght)
    AddTextEntry('FMMC_KEY_TIP1', TextEntry)
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", ExampleText, "", "", "", MaxStringLenght)
    blockinput = true

    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
        Wait(0)
    end

    if UpdateOnscreenKeyboard() ~= 2 then
        local result = GetOnscreenKeyboardResult()
        Wait(500)
        blockinput = false
        return result
    else
        Wait(500)
        blockinput = false
        return nil
    end
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        -- Main Menu
        RageUI.IsVisible(RMenu:Get('casino', 'main'), function()
            RageUI.Button("Échanger des Jetons", "Vendez vos jetons contre de l'argent", {RightLabel = "→"}, true, {}, RMenu:Get('casino', 'exchange'))
            
            RageUI.Button("Acheter des Jetons", "Achetez des jetons pour jouer", {RightLabel = "→"}, true, {}, RMenu:Get('casino', 'shop'))
        end, function() end)

        -- Shop Menu
        RageUI.IsVisible(RMenu:Get('casino', 'shop'), function()
            for k, v in ipairs(Config.CasinoShop) do
                if not shopAmount[k] then shopAmount[k] = 1 end
                
                RageUI.Button(v.name .. " - $" .. v.price, "Appuyez sur Entrée pour acheter", {RightLabel = "x" .. shopAmount[k]}, true, {
                    onSelected = function()
                         local amount = KeyboardInput("Entrer la quantité", tostring(shopAmount[k]), 4)
                         if amount and tonumber(amount) then
                             local count = tonumber(amount)
                             if count > 0 then
                                 shopAmount[k] = count
                                 local totalPrice = v.price * shopAmount[k]
                                 
                                 local hasMoney = false
                                  if ESX.PlayerData.money and ESX.PlayerData.money >= totalPrice then
                                      hasMoney = true
                                  end

                                  if not hasMoney and ESX.PlayerData.accounts then
                                      for _, account in ipairs(ESX.PlayerData.accounts) do
                                          if account.name == 'money' and account.money >= totalPrice then
                                              hasMoney = true
                                              break
                                          end
                                      end
                                  end

                                 if hasMoney then
                                     -- Trigger Purchase
                                     TriggerServerEvent('casino:server:buyItem', v.name, shopAmount[k], v.price)
                                 else
                                     ESX.ShowNotification("Vous n'avez pas assez d'argent")
                                 end
                             else
                                 ESX.ShowNotification("Montant invalide")
                             end
                         end
                    end
                })
            end
        end, function() end)

        -- Exchange Menu
        RageUI.IsVisible(RMenu:Get('casino', 'exchange'), function()
            RageUI.Button("Vendre tous les Jetons Dorés", "Taux actuel : $"..Config.casinoChipPrice, {RightLabel = "Vendre"}, true, {
                onSelected = function()
                    TriggerServerEvent("qb-casino:server:GoldSell")
                    RageUI.CloseAll()
                end
            })

            RageUI.Button("Vendre tous les Jetons", "Taux actuel : $20", {RightLabel = "Vendre"}, true, {
                onSelected = function()
                    TriggerServerEvent("casino:server:SellZetony")
                    RageUI.CloseAll()
                end
            })
        end, function() end)

        -- Membership Menu
        RageUI.IsVisible(RMenu:Get('casino', 'membership'), function()
            RageUI.Button("Acheter l'Adhésion", "Coût : $"..Config.casinoMemberPrice, {RightLabel = "Acheter"}, true, {
                onSelected = function()
                    TriggerServerEvent("doj:server:purchaseMembership")
                end
            })
            
            RageUI.Button("Acheter le VIP", "Coût : $"..Config.casinoVIPPrice, {RightLabel = "Acheter"}, true, {
                onSelected = function()
                    TriggerServerEvent("doj:server:purchaseVIPMembership")
                end
            })
        end, function() end)

    end
end)


CreateThread(function()
    local CasinoShop = CircleZone:Create(vector3(948.591, 34.207, 71.839), 2.0, {
        name="CasinoShop",
        heading=160,
        debugPoly=false,
        useZ=true,
    })
    
    CasinoShop:onPlayerInOut(function(isPointInside)
        insideShop = isPointInside
        if not isPointInside then
            RageUI.CloseAll()
            ESX.ShowHelpNotification("") 
        end
    end)
    
    local CasinoMembership = CircleZone:Create(vector3(920.726, 45.883, 71.073), 5.0, {
        name="CasinoMembership",
        heading=160,
        debugPoly=false,
        useZ=true,
    })
    
    CasinoMembership:onPlayerInOut(function(isPointInside)
        insideMembership = isPointInside
        if not isPointInside then
            RageUI.CloseAll()
            ESX.ShowHelpNotification("") 
        end
    end)
    
    while true do
        Wait(0)
        if insideShop then
            ESX.ShowHelpNotification('Appuyez sur ~INPUT_CONTEXT~ pour ouvrir la Caisse')
            if IsControlJustReleased(0, 38) then
                TriggerEvent("doj:casinoMainMenu")
            end
        elseif insideMembership then
             ESX.ShowHelpNotification('Appuyez sur ~INPUT_CONTEXT~ pour ouvrir les Services d\'Adhésion')
             if IsControlJustReleased(0, 38) then
                 TriggerEvent("doj:casinoMembershipMenu")
             end
        else
            Wait(500)
        end
    end
end)

RegisterNetEvent('doj:casinoMainMenu', function()
    ESX.TriggerServerCallback('doj:server:HasCasinoMembership', function(HasItem)
        if HasItem then
            RageUI.Visible(RMenu:Get('casino', 'main'), true)
        else
            ESX.ShowNotification('Vous n\'êtes pas membre ! Veuillez vous présenter à la réception..')
        end
    end)
end)

RegisterNetEvent('doj:casinoMembershipMenu', function()
    RageUI.Visible(RMenu:Get('casino', 'membership'), true)
end)

RegisterNetEvent('doj:casinoChipMenu', function()
    -- This event was used to open chip menu directly, mapped to submenu now
    RageUI.Visible(RMenu:Get('casino', 'exchange'), true)
end)
