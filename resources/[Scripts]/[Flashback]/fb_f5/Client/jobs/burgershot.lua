ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
	ESX.PlayerData.job = job
end)

local mainmenu = RageUI.CreateMenu("", "Options générales")
--local mainmenu_vigneron = RageUI.CreateSubMenu(mainmenu, "Jobs", "")
local mainmenu_burgershot = RageUI.CreateMenu("", "Menu Vigneron")
local Localisation = RageUI.CreateSubMenu(mainmenu_burgershot, "Localisation", "Choisissez une destination")

-- Ouvrir le menu
function burgershotMenu()
    if RageUI.Visible(mainmenu_burgershot) then
        RageUI.Visible(mainmenu_burgershot, false)
        return
    end

    RageUI.Visible(mainmenu_burgershot, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(mainmenu_burgershot) or RageUI.Visible(Localisation) do
            Citizen.Wait(0)

            -- Menu principal
            RageUI.IsVisible(mainmenu_burgershot, function()
                RageUI.Button("Facture", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        ExecuteCommand('creerfacture')
                    end
                })
            end)
        end
    end)
end
