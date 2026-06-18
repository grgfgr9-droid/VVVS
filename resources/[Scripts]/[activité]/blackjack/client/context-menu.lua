local RMenu = RMenu
local RageUI = RageUI

RMenu.Add('blackjack', 'main', RageUI.CreateMenu("Blackjack", "Actions"))
RMenu:Get('blackjack', 'main').Closable = false 
RMenu:Get('blackjack', 'main'):SetRectangleBanner(0, 0, 0, 255)

local currentMenuState = nil 

Citizen.CreateThread(function()
    while true do
        local sleep = 500
        if RageUI.Visible(RMenu:Get('blackjack', 'main')) then
            sleep = 0
            RageUI.IsVisible(RMenu:Get('blackjack', 'main'), function()
                
                RageUI.Button("Tirer", "Tirer une autre carte", {}, true, {
                    onSelected = function()
                        TriggerEvent('doj:client:blackjackMenu', 1)
                        RageUI.Visible(RMenu:Get('blackjack', 'main'), false)
                    end
                })

                RageUI.Button("Rester", "Terminer votre tour", {}, true, {
                    onSelected = function()
                        TriggerEvent('doj:client:blackjackMenu', 2)
                        RageUI.Visible(RMenu:Get('blackjack', 'main'), false)
                    end
                })

                if currentMenuState == 'hit_doubledown' then
                    RageUI.Button("Doubler", "Doubler votre mise et tirer une carte", {}, true, {
                        onSelected = function()
                            TriggerEvent('doj:client:blackjackMenu', 3)
                            RageUI.Visible(RMenu:Get('blackjack', 'main'), false)
                        end
                    })
                end

                if currentMenuState == 'hit_split' then
                    RageUI.Button("Diviser", "Diviser votre main", {}, true, {
                        onSelected = function()
                            TriggerEvent('doj:client:blackjackMenu', 4)
                            RageUI.Visible(RMenu:Get('blackjack', 'main'), false)
                        end
                    })
                end

            end, function()
            end)
        end
        Citizen.Wait(sleep)
    end
end)

RegisterNetEvent('casino:context:hit&stand', function()
    currentMenuState = 'hit_stand'
    RageUI.Visible(RMenu:Get('blackjack', 'main'), true)
end)

RegisterNetEvent('casino:context:hit&doubledown', function()
    currentMenuState = 'hit_doubledown'
    RageUI.Visible(RMenu:Get('blackjack', 'main'), true)
end)

RegisterNetEvent('casino:context:hit&split', function()
    currentMenuState = 'hit_split'
    RageUI.Visible(RMenu:Get('blackjack', 'main'), true)
end)

function CloseBlackjackMenu()
    RageUI.Visible(RMenu:Get('blackjack', 'main'), false)
end