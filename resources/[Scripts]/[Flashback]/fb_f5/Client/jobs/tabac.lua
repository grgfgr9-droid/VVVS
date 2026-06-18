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
local mainmenu_tabac = RageUI.CreateMenu("", "Menu Tabac")
local Localisation = RageUI.CreateSubMenu(mainmenu_tabac, "Localisation", "Choisissez une destination")

-- Ouvrir le menu
function tabacMenu()
    if RageUI.Visible(mainmenu_tabac) then
        RageUI.Visible(mainmenu_tabac, false)
        return
    end

    RageUI.Visible(mainmenu_tabac, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(mainmenu_tabac) or RageUI.Visible(Localisation) do
            Citizen.Wait(0)

            -- Menu principal
            RageUI.IsVisible(mainmenu_tabac, function()
                RageUI.Button("Position GPS du circuit", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        RageUI.Visible(Localisation, true)
                    end
                })

                RageUI.Button("Facture", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        ExecuteCommand('creerfacture')
                    end
                })
            end)

            -- Sous-menu Localisation
            RageUI.IsVisible(Localisation, function()
                RageUI.Button("Obtenir la récolte", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        SetNewWaypoint(2906.08, 4497.54, 48.25)
                    end
                })

                RageUI.Button("Obtenir le traitement", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        SetNewWaypoint( 2885.22,4498.28, 48.15)
                    end
                })

                RageUI.Button("Obtenir le traitement 2", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        SetNewWaypoint(-697.39, -859.02, 23.69)
                    end
                })

                RageUI.Button("Obtenir la vente", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        SetNewWaypoint(-158.3, -54.21, 53.4)
                    end
                })
            end)
        end
    end)
end

function Recolte()
    local open = false
    local mainMenu = RageUI.CreateMenu("Récolte Tabac", "Menu")
    mainMenu.Closed = function() open = false end
    if not open then open = true RageUI.Visible(mainMenu, true)
        CreateThread(function()
            while open do
                RageUI.IsVisible(mainMenu, function()
                    RageUI.Button("Lancer/Stopper la Récolte", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            Recolte()
                        end
                    })
                end)
            Wait(0)
            end
        end)
    end
end

function Recolte()
    recolte = not recolte
    while recolte do
        FreezeEntityPosition(PlayerPedId(), true)
        Citizen.Wait(2000)
        TriggerServerEvent("tabac:recolte", "tabachumide")
    end
    if not recolte then
        FreezeEntityPosition(PlayerPedId(), false)
    end
end

local pos = {{x = rdl_tabac.Pos.Recolte.x, y = rdl_tabac.Pos.Recolte.y, z = rdl_tabac.Pos.Recolte.z}}

Citizen.CreateThread(function()
    while true do
        local wait = 900
        for k in pairs(pos) do
            if ESX.PlayerData.job and ESX.PlayerData.job.name == 'tabac' then 
                local coords = GetEntityCoords(GetPlayerPed(-1), false)
                local dist = Vdist(coords.x, coords.y, coords.z, pos[k].x, pos[k].y, pos[k].z)
                if dist <= 20.0 then 
                    wait = 0
                    DrawMarker(rdl_tabac.Marker.Type, rdl_tabac.Pos.Recolte.x, rdl_tabac.Pos.Recolte.y, rdl_tabac.Pos.Recolte.z-1, 0.0, 0.0, 0.0, -90.0, 0.0, 0.0, 0.5, 0.5, 0.5, rdl_tabac.Marker.R, rdl_tabac.Marker.V, rdl_tabac.Marker.B, 255, false, false, p19, false)   
                    if dist <= 15.0 then 
                        wait = 0 
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_TALK~ pour ouvrir la ~p~Récolte Tabac")
                        if IsControlJustPressed(1,51) then 
                            Recolte()
                        end
                    end
                end
            end
        Citizen.Wait(wait)
        end
    end
end)