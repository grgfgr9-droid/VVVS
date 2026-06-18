function GetPearlColorFromRGB(r, g, b)
    r = tonumber(r) or 0
    g = tonumber(g) or 0
    b = tonumber(b) or 0


    local pearlColors = {
        { index = 0,   r = 0,   g = 0,   b = 0 },   -- Black
        { index = 1,   r = 245, g = 245, b = 245 }, -- Graphite
        { index = 2,   r = 99,  g = 115, b = 128 }, -- Black Steel
        { index = 3,   r = 99,  g = 98,  b = 92 },  -- Dark Steel
        { index = 4,   r = 181, g = 181, b = 181 }, -- Silver
        { index = 5,   r = 132, g = 132, b = 132 }, -- Bluish Silver
        { index = 6,   r = 225, g = 225, b = 225 }, -- Rolled Steel
        { index = 7,   r = 132, g = 148, b = 165 }, -- Shadow Silver
        { index = 8,   r = 138, g = 101, b = 99 },  -- Stone Silver
        { index = 9,   r = 189, g = 191, b = 153 }, -- Midnight Silver
        { index = 10,  r = 190, g = 190, b = 190 }, -- Cast Iron Silver
        { index = 11,  r = 181, g = 181, b = 181 }, -- Anthracite Black

        -- Rouges
        { index = 27,  r = 255, g = 0,   b = 0 },  -- Red
        { index = 28,  r = 191, g = 0,   b = 0 },  -- Torino Red
        { index = 29,  r = 190, g = 33,  b = 33 }, -- Formula Red
        { index = 30,  r = 222, g = 15,  b = 45 }, -- Blaze Red
        { index = 31,  r = 173, g = 17,  b = 17 }, -- Grace Red

        -- Bleus
        { index = 64,  r = 0,   g = 0,   b = 255 }, -- Blue
        { index = 65,  r = 0,   g = 57,  b = 160 }, -- Galaxy Blue
        { index = 66,  r = 0,   g = 106, b = 196 }, -- Dark Blue
        { index = 67,  r = 0,   g = 152, b = 234 }, -- Saxon Blue
        { index = 68,  r = 44,  g = 94,  b = 145 }, -- Blue

        -- Verts
        { index = 55,  r = 0,   g = 255, b = 0 },  -- Lime Green
        { index = 56,  r = 98,  g = 166, b = 10 }, -- Racing Green
        { index = 57,  r = 45,  g = 66,  b = 32 }, -- Dark Green

        -- Jaunes et oranges
        { index = 42,  r = 255, g = 255, b = 0 },  -- Yellow
        { index = 43,  r = 255, g = 201, b = 31 }, -- Race Yellow
        { index = 44,  r = 219, g = 135, b = 45 }, -- Bronze
        { index = 46,  r = 255, g = 191, b = 0 },  -- Dew Yellow

        -- Autres couleurs communes
        { index = 88,  r = 255, g = 255, b = 255 }, -- White
        { index = 89,  r = 252, g = 239, b = 199 }, -- Frost White
        { index = 120, r = 140, g = 0,   b = 255 }, -- Purple
        { index = 135, r = 255, g = 128, b = 0 },   -- Orange
        { index = 136, r = 255, g = 192, b = 203 }, -- Pink
    }

    local function colorDistance(r1, g1, b1, r2, g2, b2)
        r1, g1, b1 = tonumber(r1) or 0, tonumber(g1) or 0, tonumber(b1) or 0
        r2, g2, b2 = tonumber(r2) or 0, tonumber(g2) or 0, tonumber(b2) or 0
        return math.sqrt((r1 - r2) ^ 2 + (g1 - g2) ^ 2 + (b1 - b2) ^ 2)
    end

    local closestColor = 0
    local minDistance = 99999

    for _, color in ipairs(pearlColors) do
        local distance = colorDistance(r, g, b, color.r, color.g, color.b)
        if distance < minDistance then
            minDistance = distance
            closestColor = color.index
        end
    end

    return closestColor
end

function ExtractRGBFromString(color)
    local r, g, b = string.match(color, "rgb%((%d+),%s*(%d+),%s*(%d+)%)")
    return tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0
end

function GetNeonsState(veh, pos)
    return IsVehicleNeonLightEnabled(veh, pos)
end

FBCustom.Functions.OpenMenu = function()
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
end