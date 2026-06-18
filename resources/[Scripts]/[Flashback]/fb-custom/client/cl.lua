uishowed = false
AllVehBefore = {}
ESX = exports["es_extended"]:getSharedObject()

lastMenuOpenTime = 0
cooldownDuration = 5000

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    ESX.SetPlayerData(PlayerData)
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    if PlayerData == nil then PlayerData = {} end
    PlayerData.job = job
end)

if FBCustom.Debug.Enabled then
    RegisterCommand(FBCustom.Debug.CommandName, function()
        local currentTime = GetGameTimer()
        if uishowed then
            return FBCustom.Functions.Notification(_U("already_open"))
        end

        DisableControlAction(0, FBCustom.Keys["F"], true)


        if currentTime - lastMenuOpenTime < cooldownDuration then
            return FBCustom.Functions.Notification("~r~" .. _U("wait"):format(cooldownDuration))
        end

        if IsPedInAnyVehicle(GetPlayerPed(-1), false) then
            local car = GetVehiclePedIsIn(GetPlayerPed(-1), false)

            AllVehBefore = ESX.Game.GetVehicleProperties(car)
            local primaryColor, secondaryColor = GetVehicleColours(car)
            local wheelType = GetVehicleWheelType(car)
            local wheelIndex = GetVehicleMod(car, 23)

            AllVehBefore.colors = { primary = primaryColor, secondary = secondaryColor }
            AllVehBefore.wheelType = wheelType
            AllVehBefore.wheelIndex = wheelIndex

            local availableWheels = {}
            local wheelCategories = {
                [0] = "Sport",
                [1] = "Muscle",
                [2] = "Lowrider",
                [3] = "SUV",
                [4] = "Offroad",
                [5] = "Tuner",
                [6] = "Bike Wheels",
                [7] = "High End",
                [8] = "Benny's Originals",
                [9] = "Benny's Bespoke",
                [10] = "Open Wheel",
                [11] = "Street",
                [12] = "Track"
            }

            for category = 0, 12 do
                if IsThisModelABike(GetEntityModel(car)) and category ~= 6 and category ~= 0 then
                    goto continue
                end

                availableWheels[category + 1] = {
                    name = wheelCategories[category] or "Catégorie " .. category,
                    wheels = {}
                }

                if GetNumVehicleMods(car, 23) > 0 then
                    SetVehicleWheelType(car, category)

                    for i = 0, GetNumVehicleMods(car, 23) - 1 do
                        local wheelName = GetLabelText(GetModTextLabel(car, 23, i))
                        table.insert(availableWheels[category + 1].wheels, {
                            index = i,
                            name = wheelName ~= "NULL" and wheelName or "Roue " .. i
                        })
                    end
                end

                ::continue::
            end

            GetVehicleClass(car)

            local mods = {
                engineModCount = GetNumVehicleMods(car, 11),
                brakeModCount = GetNumVehicleMods(car, 12),
                transmissionModCount = GetNumVehicleMods(car, 13),
                suspensionModCount = GetNumVehicleMods(car, 15),
                turbo = IsToggleModOn(car, 18),
                currentEngineMod = GetVehicleMod(car, 11),
                currentBrakeMod = GetVehicleMod(car, 12),
                currentTransmissionMod = GetVehicleMod(car, 13),
                currentSuspensionMod = GetVehicleMod(car, 15),
                currentNeons = {
                    back = IsVehicleNeonLightEnabled(car, 0),
                    front = IsVehicleNeonLightEnabled(car, 3),
                    left = IsVehicleNeonLightEnabled(car, 2),
                    right = IsVehicleNeonLightEnabled(car, 1)
                },
                window = GetVehicleWindowTint(car),
                MaxWindow = GetNumVehicleWindowTints(),
                currentCategoryWheel = GetVehicleWheelType(car),
                totalWheels = availableWheels,
                carrosserie = {
                    MaxRoof = GetNumVehicleMods(car, 10),
                    currentRoof = GetVehicleMod(car, 10),
                    MaxExaust = GetNumVehicleMods(car, 4),
                    currentExaust = GetVehicleMod(car, 4),
                    MaxSpoiler = GetNumVehicleMods(car, 0),
                    currentSpoiler = GetVehicleMod(car, 0),

                    MaxCapot = GetNumVehicleMods(car, 7),
                    currentCapot = GetVehicleMod(car, 7),
                    MaxHorn = GetNumVehicleMods(car, 14),
                    currentHorn = GetVehicleMod(car, 14),

                    MaxArceau = GetNumVehicleMods(car, 5),
                    currentArceau = GetVehicleMod(car, 5),

                    MaxFrontBumper = GetNumVehicleMods(car, 1),
                    currentFrontBumper = GetVehicleMod(car, 1),
                    MaxBackBumper = GetNumVehicleMods(car, 2),
                    currentBackBumper = GetVehicleMod(car, 2),
                    MaxSideskirt = GetNumVehicleMods(car, 3),
                    currentSideskirt = GetVehicleMod(car, 3),

                    currentPlate = GetVehicleNumberPlateTextIndex(car),
                    MaxPlate = GetNumberOfVehicleNumberPlates()
                }
            }

            mods.extras = {
                extra10 = (DoesExtraExist(car, 10) and IsVehicleExtraTurnedOn(car, 10)) or false,
                extra12 = (DoesExtraExist(car, 12) and IsVehicleExtraTurnedOn(car, 12)) or false
            }

            local prices = {
                performances = FBCustom.Debug.PricePerfomances,
                allPrice = FBCustom.Debug.PricesAlls,
            }

            FreezeEntityPosition(car, true)
            SetEntityCollision(car, false, false)

            SetNuiFocus(true, true)
            SendNUIMessage({
                type = "showMenu",
                mods = mods,
                price = prices,
                logoShow = FBCustom.UI.ShowLogo
            })
            uishowed = true

            lastMenuOpenTime = currentTime
        else
            FBCustom.Functions.Notification("~r~" .. _U("be_in_car"))
        end
    end, false)
end

if FBCustom.Debug.CreateExport then
    exports('FBCustomOpenExportUI', FBCustom.Functions.OpenMenu)
end

if FBCustom.Debug.CreateEvent then
    RegisterNetEvent('FBCustomOpenExportUI', FBCustom.Functions.OpenMenu)
end

Citizen.CreateThread(function()
    while true do
        local waitTime = 200 -- par défaut on attend 200ms
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local inVehicle = IsPedInAnyVehicle(playerPed, false)
        
        for k, coords in pairs(FBCustom.Position) do
            local hasRequiredJob = false
            if coords.jobs then
                local playerJob = ESX.GetPlayerData().job
                if playerJob then
                    for _, job in pairs(coords.jobs) do
                        if job == playerJob.name then
                            hasRequiredJob = true
                            break
                        end
                    end
                end
            end

            if hasRequiredJob and inVehicle then
                local distance = #(playerCoords - coords.pos)

                if distance < FBCustom.MarkerConfig.ShowDistance then
                    waitTime = 0 -- on veut un marker proche = update chaque frame

                    -- draw marker
                    if FBCustom.MarkerConfig.ShowMarker then
                        DrawMarker(
                            FBCustom.MarkerConfig.Type,
                            coords.pos.x, coords.pos.y, coords.pos.z - 0.98,
                            0.0, 0.0, 0.0,
                            270.0, 0.0, 0.0,
                            FBCustom.MarkerConfig.Size,
                            FBCustom.MarkerConfig.Size,
                            FBCustom.MarkerConfig.Size,
                            FBCustom.MarkerConfig.Color.r,
                            FBCustom.MarkerConfig.Color.g,
                            FBCustom.MarkerConfig.Color.b,
                            FBCustom.MarkerConfig.Color.a,
                            false, false, 2, false, nil, nil, false
                        )
                    end

                    -- Help notification
                    if FBCustom.MarkerConfig.ShowHelpNotification.Enabled then
                        if distance < FBCustom.MarkerConfig.ShowHelpNotification.AffichageDistance and GetPedInVehicleSeat(GetVehiclePedIsIn(playerPed, false), -1) then
                            if FBCustom.MarkerConfig.ShowHelpNotification.NeedJob then
                                FBCustom.Functions.HelpNotification(FBCustom.MarkerConfig.ShowHelpNotification.Text)
                            end
                        end
                    end

                    -- Interaction
                    if IsControlJustReleased(0, FBCustom.MarkerConfig.Interaction.key) and distance < FBCustom.MarkerConfig.Interaction.distance and GetPedInVehicleSeat(GetVehiclePedIsIn(playerPed, false), -1) == playerPed then
                        FBCustom.Functions.OpenMenu()
                    end
                end
            end
        end

        Wait(waitTime)
    end
end)