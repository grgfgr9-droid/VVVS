ESX = exports["es_extended"]:getSharedObject()

local mainmenu = RageUI.CreateMenu("", "Options générales")

-- ✅ Utilise mainmenu comme parent pour tous les sous-menus
local mainmenu_mechanic = RageUI.CreateSubMenu(mainmenu, "Jobs", "")


local activeBlips = {}
local stopZones = {}
local stoppedVehicles = {}
local trackedPlayers = {}

--local mainmenu_mechanic = RageUI.CreateMenu("", "Menu Police")

local towingVehicle = nil
local isVehicleOnFlatbed = false

local positions = {
    vector4(897.34808349609, -1515.0314941406, 29.560054779053, 209.01876831055),
	vector4(701.93585205078, -1367.4321289062, 25.313104629517, 279.23883056641),
	vector4(685.86614990234, -783.63305664062, 23.826734542847, 235.29187011719),
	vector4(-678.34521484375, -2491.7182617188, 13.352036476135, 19.729904174805),
	vector4(-333.40991210938, -1565.3481445312, 24.639797210693, 78.44017791748),
	vector4(543.17669677734, -3053.4829101562, 5.4760355949402, 359.95050048828),
	vector4(1735.1812744141, -1536.0649414062, 112.1039352417, 231.13230895996),
	vector4(577.81518554688, 126.54685974121, 97.44743347168, 248.28707885742),
	vector4(106.22843933105, 317.72479248047, 111.51700592041, 340.30810546875),
	vector4(-415.79635620117, 1219.3549804688, 325.04724121094, 51.320457458496)
}
local vehicle

local function mission()
    local position = positions[math.random(1, #positions)]
    SetNewWaypoint(position.x, position.y)
    local vehicleModel = "rebla"
    RequestModel(vehicleModel)
    while not HasModelLoaded(vehicleModel) do
        Wait(500)
    end
	vehicle = CreateVehicle(vehicleModel, position.x, position.y, position.z, position.w, true, false)
	SetVehicleOnGroundProperly(vehicle)
	SetEntityInvincible(vehicle, true)
	FreezeEntityPosition(vehicle, true)
	for i = 0, 5 do
		SetVehicleTyreBurst(vehicle, i, true, 1000.0)
	end
	SetVehicleEngineHealth(vehicle, 0.0)
	SetVehicleDoorOpen(vehicle, 4, false, false)
	SetVehicleDoorsLocked(vehicle, 2)
	SetEntityCanBeDamaged(vehicle, false)
	SetVehicleDoorsLockedForAllPlayers(vehicle, true)
end

local showText = false
local zoneVisible = false
local notificationAffichee = false
local interactionTerminee = false

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)

        local playerPed = GetPlayerPed(-1)
        local vehicleCoords = GetEntityCoords(vehicle)
        local distance = GetDistanceBetweenCoords(GetEntityCoords(playerPed), vehicleCoords, true)

        if distance < 5.0 and not showText and not interactionTerminee then
            if not notificationAffichee then
                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour passer à l'Étape Suivante.")
                notificationAffichee = true
            end

            if IsControlJustPressed(1, 51) then
				zoneVisible = true
                FreezeEntityPosition(playerPed, true)
                SetEntityAlpha(playerPed, 150, false)
                TriggerScreenblurFadeIn(1.0)

                local startTime = GetGameTimer()

                while (GetGameTimer() - startTime) < 15000 do
                    Citizen.Wait(0)

                    local elapsedTime = GetGameTimer() - startTime

                    if elapsedTime < 5000 then
                        DrawText2D(0.5, 0.5, "Bien Joué ! Maintenant place le Véhicule sur la Remorque !", 1.0)
                    elseif elapsedTime < 10000 then
                        DrawText2D(0.5, 0.5, "Ensuite, Rendez-vous au Point Final !", 1.0)
                    else
                        DrawText2D(0.5, 0.5, "Rendez-vous au Point sur votre Map !", 1.0)
                    end
                end
				SetNewWaypoint(-1636.5795898438, -811.81158447266)
                FreezeEntityPosition(playerPed, false)
                SetEntityAlpha(playerPed, 255, false)
                TriggerScreenblurFadeOut(1.0)

                ClearAllHelpMessages()
                notificationAffichee = false
                interactionTerminee = true
            end
        elseif distance >= 5.0 then
            ClearAllHelpMessages()
            notificationAffichee = false
        end

		local zoneCoords = vector3(-1636.5795898438, -811.81158447266, 10.173954963684)
        local zoneRadius = 5.0

        if zoneVisible == true then
            DrawMarker(1, zoneCoords.x, zoneCoords.y, zoneCoords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, zoneRadius, zoneRadius, 2.0, 0, 255, 0, 150, false, true, 2, false, false, false, false)

            local playerVehicle = GetVehiclePedIsIn(playerPed, false)
            if playerVehicle ~= 0 then
                local vehicleCoords = GetEntityCoords(playerVehicle)
                local zoneDistance = GetDistanceBetweenCoords(vehicleCoords, zoneCoords, true)

                if zoneDistance < zoneRadius then
                    SetEntityAsMissionEntity(playerVehicle, true, true)
                    DeleteEntity(playerVehicle)
                    TriggerEvent('esx:showNotification', 'Vous avez reçu 1000$ !')
                    TriggerServerEvent("yazho:givecash", 1000)
					zoneVisible = false
                end
            end
        end
    end
end)

function DrawText2D(x, y, text, scale)
    SetTextFont(4)
    SetTextScale(scale, scale)
    SetTextColour(255, 255, 255, 255)
    SetTextCentre(true)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y)
end

local function GetClosestVehicle()
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    local radius = 5.0
    local closestVehicle = nil
    local closestDistance = radius
    for vehicle in EnumerateVehicles() do
        if DoesEntityExist(vehicle) then
            local model = GetEntityModel(vehicle)
            if model ~= GetHashKey("flatbed") then
                local vehiclePos = GetEntityCoords(vehicle)
                local distance = #(playerPos - vehiclePos)
                if distance < closestDistance then
                    closestVehicle = vehicle
                    closestDistance = distance
                end
            end
        end
    end

    return closestVehicle
end

local function GetClosestFlatbed()
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    local radius = 10.0
    local closestFlatbed = nil
    local closestDistance = radius

    for vehicle in EnumerateVehicles() do
        if DoesEntityExist(vehicle) then
            local model = GetEntityModel(vehicle)
            if model == GetHashKey("flatbed") then
                local vehiclePos = GetEntityCoords(vehicle)
                local distance = #(playerPos - vehiclePos)
                if distance < closestDistance then
                    closestFlatbed = vehicle
                    closestDistance = distance
                end
            end
        end
    end

    return closestFlatbed
end

function GetCloseVehi()
    local playerPed = GetPlayerPed(-1)
    local vehicle = GetClosestVehicle(GetEntityCoords(PlayerPedId()),3.0, 0, 70)
    local vCoords = GetEntityCoords(vehicle)
    DrawMarker(36, vCoords.x, vCoords.y, vCoords.z + 1.6, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 255, 0, 150, 0, 1, 2, 1, nil, nil, 0)
end

-- Menu Mécano principal
local mainmenu_mechanic = RageUI.CreateMenu("", "Menu Mécano")

local towingVehicle = nil
local isVehicleOnFlatbed = false
local vehicle = nil

-- Ouvrir le menu
function mechanicMenu()
    if RageUI.Visible(mainmenu_mechanic) then
        RageUI.Visible(mainmenu_mechanic, false)
        return
    end

    RageUI.Visible(mainmenu_mechanic, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(mainmenu_mechanic) do
            Citizen.Wait(0)

            RageUI.IsVisible(mainmenu_mechanic, function()
                -- 🧽 Nettoyer
                RageUI.Button("🧽 Nettoyer le véhicule", nil, {}, true, {
                    onActive = function()
                        GetCloseVehi()
                    end,
                    onSelected = function()
                        local playerPed = PlayerPedId()
                        local vehicle = GetClosestVehicle(GetEntityCoords(playerPed), 5.0, 0, 71)
                        if vehicle then
                            exports['fb_ui']:displayPrompt("Mécano", "Nettoyer ce véhicule ?", false, {
                                {
                                    text = 'Nettoyer',
                                    style = { color = 'green', active = true, icon = 'confirm' },
                                    cb = function()
                                        TaskStartScenarioInPlace(playerPed, "WORLD_HUMAN_MAID_CLEAN", 0, true)
                                        Citizen.Wait(8000)
                                        ClearPedTasksImmediately(playerPed)
                                        SetVehicleDirtLevel(vehicle, 0.0)
                                        ESX.ShowNotification("Le véhicule a été nettoyé.")
                                    end
                                },
                                {
                                    text = 'Annuler',
                                    style = { color = 'red', active = true, icon = 'cancel' },
                                    cb = function() end
                                }
                            })
                        else
                            ESX.ShowNotification("~r~Aucun véhicule à proximité.")
                        end
                    end
                })

                -- 🚔 Fourrière
                RageUI.Button("🚔 Mettre en Fourrière", nil, {}, true, {
                    onActive = function()
                        GetCloseVehi()
                    end,
                    onSelected = function()
                        local playerPed = PlayerPedId()
                        local vehicle = GetClosestVehicle(GetEntityCoords(playerPed), 5.0, 0, 71)
                        if vehicle then
                            exports['fb_ui']:displayPrompt("Mécano", "Mettre en fourrière ?", false, {
                                {
                                    text = 'Confirmer',
                                    style = { color = 'green', active = true, icon = 'confirm' },
                                    cb = function()
                                        TaskStartScenarioInPlace(playerPed, 'CODE_HUMAN_MEDIC_TIME_OF_DEATH', 0, true)
                                        Citizen.Wait(10000)
                                        ClearPedTasksImmediately(playerPed)
                                        ESX.Game.DeleteVehicle(vehicle)
                                        ESX.ShowNotification("Le véhicule a été mis en Fourrière.")
                                    end
                                },
                                {
                                    text = 'Annuler',
                                    style = { color = 'red', active = true, icon = 'cancel' },
                                    cb = function() end
                                }
                            })
                        else
                            ESX.ShowNotification("~r~Aucun véhicule à proximité.")
                        end
                    end
                })

                RageUI.Separator("Actions de Remorquage")

                -- 🛸 Mettre sur plateau
                RageUI.Button("🛸 Mettre sur le Plateau", nil, {}, true, {
                    onActive = function()
                        GetCloseVehi()
                    end,
                    onSelected = function()
                        local playerPed = PlayerPedId()
                        local vehicle = GetClosestVehicle()
                        local flatbed = GetClosestFlatbed()
                        if vehicle and DoesEntityExist(vehicle) then
                            if flatbed and DoesEntityExist(flatbed) then
                                if not isVehicleOnFlatbed then
                                    AttachEntityToEntity(vehicle, flatbed, 20, -0.5, -5.5, 0.85, 0.0, 0.0, 0.0, false, false, true, false, 20, true)
                                    towingVehicle = vehicle
                                    isVehicleOnFlatbed = true
                                    ESX.ShowNotification("Véhicule placé sur le plateau.")
                                else
                                    ESX.ShowNotification("Un véhicule est déjà sur le plateau.")
                                end
                            else
                                ESX.ShowNotification("Aucun flatbed à proximité.")
                            end
                        else
                            ESX.ShowNotification("Aucun véhicule à proximité.")
                        end
                    end
                })

                -- 🛸 Retirer du plateau
                RageUI.Button("🛸 Retirer du Plateau", nil, {}, true, {
                    onActive = function()
                        GetCloseVehi()
                    end,
                    onSelected = function()
                        exports['fb_ui']:displayPrompt("Mécano", "Retirer du plateau ?", false, {
                            {
                                text = 'Valider',
                                style = { color = 'green', active = true, icon = 'confirm' },
                                cb = function()
                                    if towingVehicle and DoesEntityExist(towingVehicle) then
                                        local flatbed = GetClosestFlatbed()
                                        if flatbed and DoesEntityExist(flatbed) then
                                            local flatbedHeading = GetEntityHeading(flatbed)
                                            DetachEntity(towingVehicle, true, true)
                                            local offset = GetOffsetFromEntityInWorldCoords(flatbed, 0.0, -9.0, 0.0)
                                            SetEntityCoords(towingVehicle, offset.x, offset.y, offset.z)
                                            SetEntityHeading(towingVehicle, flatbedHeading)
                                            isVehicleOnFlatbed = false
                                            towingVehicle = nil
                                            ESX.ShowNotification("Véhicule retiré du plateau à l'arrière.")
                                        else
                                            ESX.ShowNotification("Aucun flatbed à proximité pour retirer le véhicule.")
                                        end
                                    else
                                        ESX.ShowNotification("Aucun véhicule sur le plateau.")
                                    end
                                end
                            },
                            {
                                text = 'Annuler',
                                style = { color = 'red', active = true, icon = 'cancel' },
                                cb = function() end
                            }
                        })
                    end
                })

                RageUI.Separator("Missions")

                -- 👷 Mission
                RageUI.Button("👷 Effectuer une Mission", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        exports['fb_ui']:displayPrompt("Mécano", "Lancer une mission ?", false, {
                            {
                                text = 'Lancer',
                                style = { color = 'green', active = true, icon = 'confirm' },
                                cb = function()
                                    mission()
                                    RageUI.CloseAll()
                                    local playerPed = PlayerPedId()
                                    FreezeEntityPosition(playerPed, true)
                                    SetEntityAlpha(playerPed, 150, false)
                                    TriggerScreenblurFadeIn(1.0)
                                    local startTime = GetGameTimer()
                                    while (GetGameTimer() - startTime) < 15000 do
                                        Citizen.Wait(0)
                                        local elapsedTime = GetGameTimer() - startTime
                                        if elapsedTime < 5000 then
                                            DrawText2D(0.5, 0.5, "Mission en cours...", 1.0)
                                        elseif elapsedTime < 10000 then
                                            DrawText2D(0.5, 0.5, "Objectif : Remorquer le Véhicule vers un Point", 1.0)
                                        else
                                            DrawText2D(0.5, 0.5, "Rendez-vous au Point sur votre Map !", 1.0)
                                        end
                                    end
                                    FreezeEntityPosition(playerPed, false)
                                    SetEntityAlpha(playerPed, 255, false)
                                    TriggerScreenblurFadeOut(1.0)
                                end
                            },
                            {
                                text = 'Annuler',
                                style = { color = 'red', active = true, icon = 'cancel' },
                                cb = function() end
                            }
                        })
                    end
                })

            end)
        end
    end)
end
