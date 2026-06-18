ESX = exports['es_extended']:getSharedObject()

local open = false
local mainMenu = RageUI.CreateMenu("Agence Immobilière", "Gestion des propriétés")
local createPropertyMenu = RageUI.CreateSubMenu(mainMenu, "Propriétés", "Définir les détails de la propriété")
local managePropertiesMenu = RageUI.CreateSubMenu(mainMenu, "Propriétés", "Liste des propriétés")
local propertyMenu = RageUI.CreateSubMenu(managePropertiesMenu, "Propriétés", "Gestion d'une propriété")
local iplMenu = RageUI.CreateSubMenu(createPropertyMenu, "Type d'IPL", "Choisir le type d'IPL")
local garageMenu = RageUI.CreateMenu("Garage", "Véhicules stockés")
local garageSettingsMenu = RageUI.CreateSubMenu(propertyMenu, "Garage", "Paramètres")
local garageGrid6Menu = RageUI.CreateSubMenu(garageSettingsMenu, "Garage", "Positions 6 places")

local propertyName = ""
local propertyPrice = 0
local selectedIpl = nil
local properties = {}
local selectedProperty = nil
local BypassState = false
local garageSlots = 0
local addGarage = false
local garageEntry = nil
local garageInteriorPos = nil
local garageVehicles = {}
local inGarage = false
local currentGarageBase = nil
local currentGarageOutside = nil
local pendingStore = nil
local currentGarageExitBase = nil
local spawnedGarageVehicles = {}
local serverInteriorSpawning = true
local externalGarageUIOpen = false
local externalGarageLabel = nil
local function ComputeOutside()
    if currentGarageOutside and currentGarageOutside.x and currentGarageOutside.y and currentGarageOutside.z then
        return currentGarageOutside
    end
    if currentProperty then
        if currentProperty.garageEntryX and currentProperty.garageEntryY and currentProperty.garageEntryZ then
            return { x = currentProperty.garageEntryX, y = currentProperty.garageEntryY, z = currentProperty.garageEntryZ }
        end
        if currentProperty.posX and currentProperty.posY and currentProperty.posZ then
            return { x = currentProperty.posX, y = currentProperty.posY, z = currentProperty.posZ }
        end
    end
    local c = GetEntityCoords(PlayerPedId())
    return { x = c.x, y = c.y, z = c.z }
end

local function RotateOffset(h, dx, dy)
    local r = math.rad(h or 0.0)
    local cx = math.cos(r)
    local sx = math.sin(r)
    return dx * cx - dy * sx, dx * sx + dy * cx
end

local function ComputeInteriorPositions(base, count)
    local pos = {}
    local cols = 3
    local spacingX = 3.0
    local spacingY = 6.0
    for i=1, count do
        local col = (i-1) % cols
        local row = math.floor((i-1) / cols)
        local ox = (col - 1) * spacingX
        local oy = row * spacingY
        local rx, ry = RotateOffset(base.h or 0.0, ox, oy)
        table.insert(pos, { x = base.x + rx, y = base.y + ry, z = base.z, h = base.h or 0.0 })
    end
    return pos
end

local function CleanupInteriorVehicles()
    for plate, ent in pairs(spawnedGarageVehicles) do
        if ent and ent ~= 0 then
            if DoesEntityExist(ent) then
                DeleteEntity(ent)
            end
        end
        spawnedGarageVehicles[plate] = nil
    end
end
local function ComputePositionsFromLayout(base, layout, count)
    local positions = {}
    for i=1, count do
        local g = layout[i]
        if g then
            if g.abs then
                positions[i] = { x = g.x, y = g.y, z = g.z, h = g.h or (base.h or 0.0) }
            else
                local dx = g.dx ~= nil and g.dx or (g.x or 0.0)
                local dy = g.dy ~= nil and g.dy or (g.y or 0.0)
                local dz = g.dz ~= nil and g.dz or (g.z or 0.0)
                local rx, ry = RotateOffset(base.h or 0.0, dx, dy)
                positions[i] = { x = base.x + rx, y = base.y + ry, z = base.z + dz, h = (base.h or 0.0) + (g.h or 0.0) }
            end
        end
    end
    return positions
end
local function GetPropertyById(id)
    if not id then return nil end
    for _, p in ipairs(properties) do
        if p.id == id then return p end
    end
    return nil
end

local options = {
    { Name = "Joueur Proche", Value = "nearby" },
    { Name = "ID de joueur", Value = "player_id" },
    { Name = "S'attribuer", Value = "self" },
    { Name = "Attribuer à un groupe", Value = "group" }
}
local selectedOptionIndex = 1
local selectedOption = options[selectedOptionIndex].Value
local OptionValue = true

local ipls = {
    { name = "~b~Ammunation",              ipl = "ammunation_empty",           coords = { x = -3458.367, y = 7505.951, z = 1559.768 },    storage = { x = -3456.79, y = 7513.06, z = 1559.768 }, cam = { x = -3453.77, y = 7516.335, z = 1559.768, heading = 135.5829 }, isGarage = true, garageInterior = "small_warehouse" },
    { name = "~b~Ammunation 2",            ipl = "ammunation_empty2",          coords = { x = -3268.517, y = 7527.144, z = 1563.266 },    storage = { x = -3269.232, y = 7535.377, z = 1563.266 }, cam = { x = -3265.24, y = 7535.848, z = 1563.267, heading = 150.2431 }, isGarage = false },
    { name = "~b~Appartement (Aisé)",      ipl = "easy_apartment_empty",       coords = { x = -3470.477, y = 7557.43, z = 1560.18 },      storage = { x = -3469.758, y = 7562.413, z = 1560.18 }, cam = { x = -3479.108, y = 7564.578, z = 1560.182, heading = 234.8338 }, isGarage = false },
    { name = "~b~Appartement (Aisé) 2",    ipl = "easy_apartment_empty2",      coords = { x = -3304.494, y = 7551.327, z = 1567.41 },     storage = { x = -3304.056, y = 7556.404, z = 1567.41 }, cam = { x = -3313.228, y = 7558.356, z = 1567.409, heading = 228.7913 }, isGarage = false },
    { name = "~b~Appartement Coloré",      ipl = "colored_appartment_empty",   coords = { x = -3307.356, y = 7530.944, z = 1565.552 },    storage = { x = -3311.041, y = 7539.017, z = 1565.546 }, cam = { x = -3301.798, y = 7529.204, z = 1565.546, heading = 33.52548 }, isGarage = false },
    { name = "~g~Appartement (Motel)",     ipl = "motel_apartment",            coords = { x = 151.46, y = -1007.74, z = -99.0 },          storage = { x = 151.34512329102, y = -1003.0447387695, z = -99.0 }, cam = { x = 150.7998, y = -1007.897, z = -99.00002, heading = 323.9086 }, isGarage = false },
    { name = "~b~Appartement (Motel)",     ipl = "motel_apartment_empty",      coords = { x = -3450.245, y = 7537.171, z = 1561.726 },    storage = { x = -3449.542, y = 7543.562, z = 1561.726 }, cam = { x = -3446.416, y = 7537.046, z = 1561.726, heading = 41.90746 }, isGarage = false },
    { name = "~g~Appartement (Motel Aisé)", ipl = "motel_apartment2",          coords = { x = -3437.355, y = 7539.517, z = 1561.695 },    storage = { x = -3437.921, y = 7543.55, z = 1561.695 }, cam = { x = -3433.088, y = 7539.711, z = 1561.695, heading = 55.23858 }, isGarage = false },
    { name = "~b~Appartement (Moyen)",     ipl = "middle_apartment_empty",     coords = { x = -3277.923, y = 7508.92, z = 1565.067 },     storage = { x = -3283.68, y = 7511.51, z = 1564.557 }, cam = { x = -3272.33, y = 7517.88, z = 1564.557, heading = 141.1329 }, isGarage = false },
    { name = "~g~Appartement Luxueux #1",  ipl = "luxury_apartment_1",         coords = { x = -31.55, y = -595.03, z = 79.03 },           storage = { x = -7.784, y = -594.330, z = 79.430 }, cam = { x = -12.14156, y = -580.8345, z = 78.4306, heading = 122.5501 }, isGarage = false },
    { name = "~g~Appartement Luxueux #2",  ipl = "luxury_apartment_2",         coords = { x = -17.766, y = -589.527, z = 89.114 },        storage = { x = -22.417, y = -590.79, z = 90.114 }, cam = { x = -42.24599, y = -571.2186, z = 87.71231, heading = 207.8088 }, isGarage = false },
    { name = "~g~Appartement Luxueux #3",  ipl = "luxury_apartment_3",         coords = { x = -774.1382, y = 342.0316, z = 196.050 },     storage = { x = -764.16, y = 331.25, z = 196.08 }, cam = { x = -770.6729, y = 315.12, z = 194.8864, heading = 26.90598 }, isGarage = false },
    { name = "~g~Appartement Luxueux #4",  ipl = "luxury_apartment_4",         coords = { x = -786.87, y = 315.7497, z = 186.91 },        storage = { x = -796.78894042969, y = 329.40200805664, z = 190.71348571777 }, cam = { x = -781.7661, y = 342.7506, z = 186.5734, heading = 151.8677 }, isGarage = false },
    { name = "~b~Appartement Luxueux #5",  ipl = "luxury_apartment_5_empty",   coords = { x = -3331.104, y = 7502.27, z = 1565.422 },     storage = { x = -3339.448, y = 7503.204, z = 1564.738 }, cam = { x = -3329.461, y = 7490.19, z = 1564.022, heading = 52.27285 }, isGarage = false },
    { name = "~g~Appartement Modeste",     ipl = "modest_apartment",           coords = { x = 266.129, y = -1007.42, z = -102.008 },      storage = { x = 265.828, y = -999.302, z = -99.008 }, cam = { x = 265.5777, y = -995.7113, z = -100.00854, heading = 143.4953 }, isGarage = false },
    { name = "~g~Appartement Modeste",     ipl = "modest_apartment_empty",     coords = { x = -3487.208, y = 7553.574, z = 1556.235 },    storage = { x = -3487.426, y = 7561.91, z = 1558.234 }, cam = { x = -3496.858, y = 7565.693, z = 1558.235, heading = 235.7175 }, isGarage = false },
    { name = "~g~Appartement Moderne",     ipl = "modern_apartment",           coords = { x = 346.613, y = -1012.85, z = -100.196 },      storage = { x = 345.224, y = -996.93, z = -99.19 }, cam = { x = 337.8708, y = -993.2345, z = -100.19617, heading = 223.8278 }, isGarage = false },
    { name = "~b~Appartement Moderne",     ipl = "modern_apartment_empty",     coords = { x = -3461.218, y = 7522.615, z = 1559.574 },    storage = { x = -3457.065, y = 7541.654, z = 1559.574 }, cam = { x = -3469.848, y = 7542.251, z = 1559.574, heading = 226.0665 }, isGarage = false },
    { name = "~b~Appartement Moderne 2",   ipl = "modern_apartment_empty2",    coords = { x = -3480.272, y = 7521.553, z = 1556.572 },    storage = { x = -3476.054, y = 7540.335, z = 1556.572 }, cam = { x = -3488.866, y = 7541.094, z = 1556.572, heading = 229.6171 }, isGarage = false },
    { name = "~b~Appartement Moderne 3",   ipl = "modern_apartment_empty3",    coords = { x = -3474.909, y = 7574.89, z = 1562.261 },     storage = { x = -3471.898, y = 7579.982, z = 1562.26 }, cam = { x = -3483.37, y = 7594.185, z = 1562.27, heading = 224.6846 }, isGarage = false },
    { name = "~g~Bureau",                  ipl = "office",                     coords = { x = -141.1987, y = -620.913, z = 167.8205 },     storage = { x = -138.975, y = -634.139, z = 168.820 }, cam = { x = -142.2357, y = -646.4998, z = 167.8203, heading = 302.8141 }, isGarage = false },
    { name = "~g~Bureau (Avocat)",         ipl = "office_lawyer",              coords = { x = -1902.145, y = -572.377, z = 18.097 },      storage = { x = -1912.501, y = -570.140, z = 19.097 }, cam = { x = -1901.687, y = -573.176, z = 17.0972, heading = 96.08275 }, isGarage = false },
    { name = "~g~Bureau (Stock)",          ipl = "office_stock",               coords = { x = 1173.47, y = -3196.55, z = -40.0 },         storage = { x = 1167.11, y = -3197.11, z = -39.00 }, cam = { x = 1158.604, y = -3199.026, z = -40.20771, heading = 290.7513 }, isGarage = false },
    { name = "~b~Cave",                    ipl = "cave_empty",                 coords = { x = -3295.771, y = 7503.682, z = 1565.317 },    storage = { x = -3295.437, y = 7517.886, z = 1565.317 }, cam = { x = -3297.715, y = 7502.749, z = 1565.317, heading = 341.8584 }, isGarage = false },
    { name = "~b~Cave 2",                  ipl = "cave_empty2",                coords = { x = -3364.981, y = 7507.426, z = 1562.438 },    storage = { x = -3379.049, y = 7507.842, z = 1562.438 }, cam = { x = -3369.881, y = 7514.862, z = 1562.438, heading = 138.5143 }, isGarage = false },
    { name = "~g~Caravane",                ipl = "caravane",                   coords = { x = -3465.508, y = 7571.849, z = 1559.214 },    storage = { x = -3469.154, y = 7572.66, z = 1559.214 }, cam = { x = -3459.21, y = 7575.326, z = 1559.234, heading = 123.7969 }, isGarage = false },
    { name = "~b~Caravane",                ipl = "caravane_empty",             coords = { x = -3309.279, y = 7508.91, z = 1565.271 },     storage = { x = -3312.73, y = 7511.989, z = 1565.272 }, cam = { x = -3302.538, y = 7512.74, z = 1565.354, heading = 119.589 }, isGarage = false },
    { name = "~b~Chalet",                  ipl = "chalet_empty",               coords = { x = -3442.38, y = 7570.961, z = 1559.792 },     storage = { x = -3441.759, y = 7582.611, z = 1559.467 }, cam = { x = -3440.393, y = 7558.034, z = 1559.465, heading = 358.2165 }, isGarage = false },
    { name = "~b~Club Soutterain",         ipl = "club_underground_empty",     coords = { x = -3404.959, y = 7507.377, z = 1562.718 },    storage = { x = -3418.805, y = 7508.118, z = 1562.719 }, cam = { x = -3396.175, y = 7509.325, z = 1562.72, heading = 50.18347 }, isGarage = false },
    { name = "~g~Club de bikers",          ipl = "biker_club",                 coords = { x = 1121.02, y = -3152.78, z = -38.60 },        storage = { x = 1112.28, y = -3145.16, z = -37.06 }, cam = { x = 1125.244, y = -3152.206, z = -38.13916, heading = 46.34984 }, isGarage = false },
    { name = "~g~Conteneur",               ipl = "conteneur",                  coords = { x = -3319.407, y = 7505.461, z = 1566.101 },    storage = { x = -3319.347, y = 7514.951, z = 1566.101 }, cam = { x = -3318.586, y = 7505.286, z = 1566.101, heading = 9.367138 }, isGarage = false },
    { name = "~g~Entrepôt (Grand)",        ipl = "large_warehouse",            coords = { x = 992.40, y = -3097.85, z = -39.99 },         storage = { x = 1003.68, y = -3100.82, z = -38.99 }, cam = { x = 995.25, y = -3110.822, z = -38.99988, heading = 300.5661 }, isGarage = true },
    { name = "~g~Entrepôt (Moyen)",        ipl = "medium_warehouse",           coords = { x = 1048.02, y = -3097.10, z = -39.99 },        storage = { x = 1053.2, y = -3100.72, z = -38.999 }, cam = { x = 1072.644, y = -3094.677, z = -38.95984, heading = 113.3958 }, isGarage = false },
    { name = "~g~Entrepôt (Petit)",        ipl = "small_warehouse",           coords = { x = 1087.35, y = -3099.43, z = -39.80 },        storage = { x = 1100.99, y = -3102.31, z = -38.999 }, cam = { x = 1104.843, y = -3102.143, z = -40.00745, heading = 59.61723 }, isGarage = true },
    { name = "~g~Entrepôt (Vide)",        ipl = "test",           coords = { x = 782.63, y = -2927.83, z = -69.0 },        storage = { x = 1100.99, y = -3102.31, z = -38.999 }, cam = { x = 1104.843, y = -3102.143, z = -40.00745, heading = 59.61723 }, isGarage = true },
    { name = "~g~Grange (Petit Armes)",    ipl = "small_weapons_grange",      coords = { x = -3498.613, y = 7556.855, z = 1555.933 },    storage = { x = -3497.997, y = 7547.82, z = 1555.933 }, cam = { x = -3498.001, y = 7545.808, z = 1555.935, heading = 24.46003 }, isGarage = false },
    { name = "~b~Appartement Délabré",     ipl = "rundown_apartment_empty",   coords = { x = -3402.658, y = 7562.597, z = 1555.963 },    storage = { x = -3401.186, y = 7571.255, z = 1555.963 }, cam = { x = -3396.563, y = 7574.038, z = 1555.964, heading = 150.6642 }, isGarage = false },
    { name = "~b~Cave",   ipl = "test_exost_appartement",   coords = { x = 844.67, y = -3004.88, z = -44.4 },    storage = { x = -3401.186, y = 7571.255, z = 1555.963 }, cam = { x = -3396.563, y = 7574.038, z = 1555.964, heading = 150.6642 }, isGarage = false },   
}   
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5)
        if IsControlJustReleased(0, 167) then
            if ESX.GetPlayerData().job.name == Config.JobName then
                RageUI.Visible(mainMenu, not RageUI.Visible(mainMenu))
                TriggerServerEvent('sn_Property:requestProperties')
            end
        end
    end
end)

function GetStorageCoords(propertyType)
    for _, ipl in ipairs(ipls) do
        if ipl.ipl == propertyType then
            return ipl.storage
        end
    end
    return nil
end

function GetCoords(propertyType)
    for _, ipl in ipairs(ipls) do
        if ipl.ipl == propertyType then
            return ipl.coords
        end
    end
    return nil
end

RegisterCommand('builderproperty', function()
    RageUI.Visible(mainMenu, not RageUI.Visible(mainMenu))
    TriggerServerEvent('sn_Property:requestProperties')
end)

local function GetPropertyData(propertyType)
    for _, property in ipairs(ipls) do
        if property.ipl == propertyType then
            return property
        end
    end
    return nil
end


function GetGarage(propertyType)
    for _, ipl in ipairs(ipls) do
        if ipl.ipl == propertyType then
            return ipl.isGarage
        end
    end
    return nil
end

-- Coordonnées intérieures de garage par type d'IPL (séparées de la maison)
local function GetGarageInteriorCoords(propertyType)
    local garageInteriors = {
        ["two_slots"] = { x = 178.86, y = -1001.46, z = -100.65707, h = 0.0 }, --2 place
        ["imp_dt1_11_modgarage"] = { x = -68.94, y = -814.22, z = 284.0, h = 262.0 }, --4place
        ["sf_garage_sec"] = { x = -1071.83, y = -77.96, z = -95.0, h = 180.0 }, --6 pllace
        ["xm3_garage_fix"] = { x = 529.72, y =-2637.93, z = -50.00, h = 96.0 }, --12 place
        ["imp_dt1_11_cargarage_a"] = { x = -197.91, y = -580.47, z = 135.0, h = 180.0 } --10 place
    }

    local propData = GetPropertyData(propertyType)
    if propData and propData.isGarage == true then
        local gi = propData.garageInterior
        if gi then
            if type(gi) == "string" then
                if garageInteriors[gi] then
                    return garageInteriors[gi]
                end
            elseif type(gi) == "table" then
                local coords = gi.coords or gi
                if coords and coords.x and coords.y and coords.z then
                    return { x = coords.x, y = coords.y, z = coords.z, h = (coords.h or gi.heading or 0.0) }
                end
            end
        end
    end
    return garageInteriors[propertyType]
end

local function GetGarageIplName(propertyType)
    local propData = GetPropertyData(propertyType)
    if not propData or propData.isGarage ~= true then return nil end
    if type(propData.garageIpl) == "string" then
        return propData.garageIpl
    end
    return nil
end

local function RequestGarageIplFor(propertyType)
    local iplName = GetGarageIplName(propertyType)
    if iplName then
        RequestIpl(iplName)
    end
end

local function RemoveGarageIplFor(propertyType)
    local iplName = GetGarageIplName(propertyType)
    if iplName then
        RemoveIpl(iplName)
    end
end

local myPropertyBlips = {}

local function ClearMyPropertyBlips()
    for id, blip in pairs(myPropertyBlips) do
        if blip and blip ~= 0 then
            RemoveBlip(blip)
        end
        myPropertyBlips[id] = nil
    end
end

local function PlayDoorbellSound()
    TriggerEvent('InteractSound_CL:PlayOnOne', 'sonette', 0.6)
end

RegisterNetEvent('sn_Property:myProperties')
AddEventHandler('sn_Property:myProperties', function(rows)
    ClearMyPropertyBlips()
    for i=1, #rows do
        local p = rows[i]
        if p and p.posX and p.posY and p.posZ then
            local blip = AddBlipForCoord(p.posX, p.posY, p.posZ)
            SetBlipSprite(blip, 40)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 0.7)
            SetBlipColour(blip, 2)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(p.name or "Propriété")
            EndTextCommandSetBlipName(blip)
            myPropertyBlips[p.id] = blip
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)

        RageUI.IsVisible(mainMenu, function()
            RageUI.Button("Créer une propriété", nil, {RightLabel = "→"}, true, {}, createPropertyMenu)

            RageUI.Button("Gérer les propriétés", nil, {RightLabel = "→"}, true, {}, managePropertiesMenu)

        end)

        RageUI.IsVisible(createPropertyMenu, function()
            RageUI.Button("Nom de la propriété", nil, {RightLabel = propertyName}, true, {
                onSelected = function()
                    local result = exports["input"]:ShowSync("Nom de la propriété ?", true, 50, "small_text")
                    if result then
                        propertyName = result
                    end
                end
            })

            RageUI.Button("Type d'IPL", nil, {RightLabel = selectedIpl and selectedIpl.name or "→"}, true, {
                onSelected = function()
                end
            }, iplMenu)

            RageUI.Separator(' ')

            RageUI.Button("Prix de la propriété", nil, {RightLabel = propertyPrice}, true, {
                onSelected = function()
                    local result = exports["input"]:ShowSync("Prix de la propriété ?", true, 10, "small_text")
                    if result then
                        propertyPrice = tonumber(result)
                    end
                end
            })

            RageUI.Button("Ajouter un garage", nil, {RightLabel = addGarage and "~g~Oui" or "~r~Non"}, true, {
                onSelected = function()
                    addGarage = not addGarage
                    if not addGarage then garageSlots = 0 end
                end
            })

            if addGarage then
                RageUI.Button("Définir l'entrée du garage ici", "Prend votre position pour le marker extérieur du garage", {RightLabel = garageEntry and "~g~Défini" or "~r~Non défini"}, true, {
                    onSelected = function()
                        local p = PlayerPedId()
                        local c = GetEntityCoords(p)
                        local h = GetEntityHeading(p)
                        garageEntry = { x = c.x, y = c.y, z = c.z, h = h }
                        ESX.ShowNotification("Position du garage définie")
                    end
                })
                RageUI.Button("Définir l'intérieur du garage ici", "Si pas d'IPL, définissez le point intérieur", {RightLabel = garageInteriorPos and "~g~Défini" or "~r~Non défini"}, true, {
                    onSelected = function()
                        local p = PlayerPedId()
                        local c = GetEntityCoords(p)
                        local h = GetEntityHeading(p)
                        garageInteriorPos = { x = c.x, y = c.y, z = c.z, h = h }
                        ESX.ShowNotification("Intérieur du garage défini")
                    end
                })
                RageUI.Button("Nombre de places (garage)", "Définissez la capacité du garage", {RightLabel = tostring(garageSlots)}, true, {
                    onSelected = function()
                        local result = exports["input"]:ShowSync("Nombre de places dans le garage ?", true, 2, "small_text")
                        if result then
                            local n = tonumber(result)
                            if n and (n == 2 or n == 4 or n == 6 or n == 8 or n == 10 or n == 12) then
                                garageSlots = n
                            else
                                ESX.ShowNotification("~r~Choisissez 2, 4, 6, 8, 10 ou 12")
                            end
                        end
                    end
                })
            end

            RageUI.Separator(' ')

            RageUI.Button("Créer la propriété", nil, {}, true, {
                onSelected = function()
                    if propertyName ~= "" and selectedIpl and propertyPrice > 0 then
                        local playerPed = PlayerPedId()
                        local coords = GetEntityCoords(playerPed)
                        local exitPos = selectedIpl.coords
                        local ge = garageEntry or { x = coords.x, y = coords.y, z = coords.z, h = 0.0 }
                        local gi = garageInteriorPos or { x = nil, y = nil, z = nil, h = nil }
                        TriggerServerEvent('sn_Property:createProperty', propertyName, selectedIpl.ipl, propertyPrice, coords.x, coords.y, coords.z, exitPos.x, exitPos.y, exitPos.z, addGarage, garageSlots, ge.x, ge.y, ge.z, ge.h, gi.x, gi.y, gi.z, gi.h)
                        ESX.ShowNotification("Propriété créée : " .. propertyName)
                    else
                        ESX.ShowNotification("Veuillez remplir tous les champs")
                    end
                end
            })
        end)

        RageUI.IsVisible(iplMenu, function()
            for i, ipl in ipairs(ipls) do
                RageUI.Button(ipl.name, nil, {}, true, {
                    onSelected = function()
                        selectedIpl = ipl
                        if selectedIpl.isGarage == true and garageSlots == 0 then
                            garageSlots = 2
                        end
                        RageUI.GoBack()
                    end
                })
            end
        end)

        RageUI.IsVisible(managePropertiesMenu, function()

            RageUI.Separator('Liste des propriétés')

                for _, property in ipairs(properties) do
                    RageUI.Button('(' .. property.id .. ') - ' .. property.name, nil, {RightLabel = property.state == "0" and "🔒" or "🔓"}, true, {
                        onSelected = function()
                            selectedProperty = property
                        end
                    }, propertyMenu)
                end
        end)

        RageUI.IsVisible(propertyMenu, function()
            if selectedProperty then
                RageUI.Separator("Informations")

                RageUI.Button("ID", nil, {RightLabel = tostring(selectedProperty.id)}, true, {})
                RageUI.Button("Nom", nil, {RightLabel = selectedProperty.name}, true, {})
                RageUI.Button("Type", nil, {RightLabel = selectedProperty.type}, true, {})
                RageUI.Button("Prix", nil, {RightLabel = selectedProperty.price .. "$"}, true, {})
                RageUI.Button("Position", nil, {RightLabel = string.format("%.2f, %.2f, %.2f", selectedProperty.posX, selectedProperty.posY, selectedProperty.posZ)}, true, {})
                RageUI.Button("Sortie", nil, {RightLabel = string.format("%.2f, %.2f, %.2f", selectedProperty.exitX, selectedProperty.exitY, selectedProperty.exitZ)}, true, {})
                RageUI.Button("Propriétaire", nil, {RightLabel = selectedProperty.owner and selectedProperty.owner or "Aucun"}, true, {})
                RageUI.Button("État", nil, {RightLabel = selectedProperty.state == "0" and "🔓 Ouvert" or "🔒 Fermé"}, true, {})
                RageUI.Button("Localisation", nil, {RightLabel = "📍"}, true, {
                    onSelected = function()
                        SetNewWaypoint(selectedProperty.posX, selectedProperty.posY)
                        ESX.ShowNotification("Localisation de la propriété ajoutée sur votre GPS.")
                    end
                })

                RageUI.Button("Modifier le garage", nil, {RightLabel = "→"}, true, {}, garageSettingsMenu)


                RageUI.Separator(' Actions ')

                if not selectedProperty.owner then 
                    OptionValue = true
                else 
                    OptionValue = false
                end

                if OptionValue then 
                    RageUI.List("Vente la propriété", options, selectedOptionIndex, nil, {}, true, {
                        onListChange = function(Index, Item)
                            selectedOptionIndex = Index
                            selectedOption = Item.Value
                        end,
                        onSelected = function(Index, Item)
                            local playerId = GetPlayerServerId(PlayerId())
                            local result
                            if selectedOption == "nearby" then
                                local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                                if closestPlayer ~= -1 and closestDistance <= 3.0 then
                                    TriggerServerEvent('sn_Property:assignProperty', selectedProperty.id, GetPlayerServerId(closestPlayer))
                                else
                                    ESX.ShowNotification("~r~Aucun joueur proche trouvé.")
                                end
                            elseif selectedOption == "player_id" then
                                result = exports["input"]:ShowSync("ID du joueur ?", true, 10, "small_text")
                                if result then
                                    TriggerServerEvent('sn_Property:assignProperty', selectedProperty.id, tonumber(result))
                                end
                            elseif selectedOption == "self" then
                                TriggerServerEvent('sn_Property:assignProperty', selectedProperty.id, playerId)
                            elseif selectedOption == "group" then
                                result = exports["input"]:ShowSync("Nom du groupe ?", true, 50, "small_text")
                                if result then
                                    TriggerServerEvent('sn_Property:assignProperty', selectedProperty.id, result)
                                end
                            end
                        end
                    })
                    RageUI.List("Louer la propriété", options, selectedOptionIndex, nil, {}, true, {
                        onListChange = function(Index, Item)
                            selectedOptionIndex = Index
                            selectedOption = Item.Value
                        end,
                        onSelected = function(Index, Item)
                            local playerId = GetPlayerServerId(PlayerId())
                            local result
                            if selectedOption == "nearby" then
                                local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                                if closestPlayer ~= -1 and closestDistance <= 3.0 then
                                    TriggerServerEvent('sn_Property:LocateProperty', selectedProperty.id, GetPlayerServerId(closestPlayer))
                                else
                                    ESX.ShowNotification("~r~Aucun joueur proche trouvé.")
                                end
                            elseif selectedOption == "player_id" then
                                result = exports["input"]:ShowSync("ID du joueur ?", true, 10, "small_text")
                                if result then
                                    TriggerServerEvent('sn_Property:LocateProperty', selectedProperty.id, tonumber(result))
                                end
                            elseif selectedOption == "self" then
                                TriggerServerEvent('sn_Property:LocateProperty', selectedProperty.id, playerId)
                            elseif selectedOption == "group" then
                                result = exports["input"]:ShowSync("Nom du groupe ?", true, 50, "small_text")
                                if result then
                                    TriggerServerEvent('sn_Property:LocateProperty', selectedProperty.id, result)
                                end
                            end
                        end
                    })
                else 
                    RageUI.Button("Choisir une option", nil, {}, false, {})
                end

                
                RageUI.Button("Obtenir une clef", nil, {RightLabel = '🔑'}, true, {
                    onSelected = function()
                        TriggerServerEvent('sn_Property:givePropertyKey', selectedProperty.id)
                    end
                })

                if ESX.GetPlayerData().group == "admin" then

                    RageUI.Separator(' Staff ')

                    RageUI.Button(selectedProperty.state == "0" and "🔒 Forcer fermeture" or "🔓 Forcer ouverture", nil, {}, true, {
                        onSelected = function()
                            TriggerServerEvent('sn_Property:ToggleProperty', selectedProperty.id)
                            selectedProperty.state = selectedProperty.state == "0" and "1" or "0"
                            ESX.ShowNotification(selectedProperty.state == "0" and "La propriété est maintenant ~g~ouverte~w~." or "La propriété est maintenant ~r~fermée~w~.")
                        end
                    })
                    RageUI.Button('~w~Se Téléporter', nil, {RightLabel = '~r~Staff'}, true, {
                        onSelected = function()
                            SetEntityCoords(PlayerPedId(), selectedProperty.posX, selectedProperty.posY, selectedProperty.posZ)
                        end
                    })
                    RageUI.Button('~w~Téléporter le marker', nil, {RightLabel = '~r~Staff'}, true, {
                        onSelected = function()
                            local newCoords = GetEntityCoords(PlayerPedId())
                            TriggerServerEvent('sn_Property:UpdateCoords', selectedProperty.id, newCoords.x, newCoords.y, newCoords.z)
                        end
                    })
                    RageUI.Button('~r~Supprimer la propriété', nil, {}, true, {
                        onSelected = function()
                            local label = ('Supprimer [%s] %s ?'):format(tostring(selectedProperty.id), tostring(selectedProperty.name or ''))
                            exports['fb_ui']:displayPrompt('Propriété', label, false, {
                                {
                                    text = "Supprimer la propriété",
                                    style = { color = "green", active = true, icon = "confirm" },
                                    cb = function()
                                        TriggerServerEvent('sn_Property:deleteProperty', selectedProperty.id)
                                        ESX.ShowNotification("~g~Propriété supprimée")
                                        RageUI.GoBack()
                                    end
                                },
                                {
                                    text = "Annuler",
                                    style = { color = "red", active = true, icon = "cancel" },
                                    cb = function()
                                        ESX.ShowNotification("~r~Suppression annulée ~w~!")
                                    end
                                }
                            })
                        end
                    })
                end
            end
        end)

        for _, property in ipairs(properties) do

            local playerCoords = GetEntityCoords(PlayerPedId())
            local distance = #(playerCoords - vector3(property.posX, property.posY, property.posZ))
            local garageMarkerDist = 99999.0

            if distance < Config.MarkerDistance then
                DrawMarker(23, property.posX, property.posY, property.posZ - 0.98, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 255, 255, 255, 100, false, true, 2, nil, nil, false)
            end
            if (property.isGarage == 1 or property.isGarage == true) and property.garageEntryX and property.garageEntryY and property.garageEntryZ then
                local px, py = playerCoords.x or nil, playerCoords.y or nil
                if not px then px, py = table.unpack(playerCoords) end
                garageMarkerDist = math.sqrt((px - property.garageEntryX)^2 + (py - property.garageEntryY)^2)
                if garageMarkerDist < Config.MarkerDistance then
                    DrawMarker(36, property.garageEntryX, property.garageEntryY, property.garageEntryZ - 0.5, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.8, 0.8, 0.8, 0, 150, 255, 120, false, true, 2, nil, nil, false)
                end
            end

            if (property.isGarage == 1 or property.isGarage == true) and property.garageEntryX and property.garageEntryY and property.garageEntryZ then
                if garageMarkerDist < Config.TextDistance then
                    DrawText3D(property.garageEntryX, property.garageEntryY, property.garageEntryZ + 0.2, "🚗 Garage")
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour entrer dans le garage")
                    if IsControlJustReleased(0, 38) then
                        local hasKeyGarage = exports.ox_inventory:Search('count', 'clef_maison', 'property-' .. property.id)
                        if BypassState or hasKeyGarage > 0 or property.state == "1" or property.state == 1 then
                            local function CountVehiclesNear(center, radius)
                                local count = 0
                                local vehicles = GetGamePool("CVehicle")
                                for _, v in ipairs(vehicles) do
                                    local vc = GetEntityCoords(v)
                                    if #(vc - vector3(center.x, center.y, center.z)) <= radius then
                                        count = count + 1
                                    end
                                end
                                return count
                            end
                            local function GetGarageInteriorBaseForSlots()
                                if property.garageInteriorX and property.garageInteriorY and property.garageInteriorZ then
                                    return { x = property.garageInteriorX, y = property.garageInteriorY, z = property.garageInteriorZ, h = property.garageInteriorH or 0.0 }
                                end
                                local key
                                if property.garageSlots >= 12 then
                                    key = 'xm3_garage_fix'
                                elseif property.garageSlots >= 10 then
                                    key = 'imp_dt1_11_cargarage_a'
                                elseif property.garageSlots >= 8 then
                                    key = 'imp_dt1_11_cargarage_a'
                                elseif property.garageSlots >= 6 then
                                    key = 'sf_garage_sec'
                                else
                                    if property.garageSlots == 2 then
                                        key = 'two_slots'
                                    else
                                        key = 'imp_dt1_11_modgarage'
                                    end
                                end
                                return GetGarageInteriorCoords(key)
                            end
                            local maxSlots = property.garageSlots or 0
                            local base = GetGarageInteriorBaseForSlots()
                            if not base then
                                base = GetGarageInteriorCoords('small_warehouse')
                            end
                            local canEnter = true
                            if not base then
                                ESX.ShowNotification("~r~Garage intérieur indisponible")
                                canEnter = false
                            end
                            local hasGarage = (property.isGarage == 1 or property.isGarage == true or tostring(property.isGarage) == '1') or (property.garageEntryX and property.garageEntryY and property.garageEntryZ)
                            if not hasGarage then
                                ESX.ShowNotification("~r~Cette propriété n’a pas de garage")
                                canEnter = false
                            end
                            if maxSlots <= 0 then
                                maxSlots = 2
                            end
                            local nearCount = base and CountVehiclesNear(base, 6.0) or 0
                            if canEnter and maxSlots > 0 and nearCount >= maxSlots then
                                ESX.ShowNotification("~r~Garage plein : " .. tostring(maxSlots) .. " place(s)")
                                pendingStore = nil
                                inGarage = false
                                currentGarageBase = nil
                                currentGarageOutside = nil
                                RageUI.Visible(garageMenu, false)
                                canEnter = false
                            end
                            if canEnter then
                                local vehicle = IsPedInAnyVehicle(PlayerPedId(), false) and GetVehiclePedIsIn(PlayerPedId(), false) or 0
                                if vehicle ~= 0 then
                                    local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
                                    local plate = GetVehicleNumberPlateText(vehicle)
                                    if not vehicleProps or not plate or plate == "" then
                                        ESX.ShowNotification("~r~Impossible de récupérer les informations du véhicule.")
                                    else
                                        local occupants = {}
                                        local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle) or 0
                                        for seat = -1, maxSeats do
                                            local ped = GetPedInVehicleSeat(vehicle, seat)
                                            if ped ~= 0 and ped ~= nil and ped ~= PlayerPedId() then
                                                local idx = NetworkGetPlayerIndexFromPed(ped)
                                                if idx ~= nil and idx ~= -1 then
                                                    local sid = GetPlayerServerId(idx)
                                                    if sid and sid > 0 then
                                                        table.insert(occupants, { id = sid, seat = seat })
                                                    end
                                                end
                                            end
                                        end
                                        pendingStore = { plate = plate, propertyId = property.id, base = base, outside = { x = property.garageEntryX, y = property.garageEntryY, z = property.garageEntryZ } }
                                        TriggerServerEvent('sn_Property:storeVehicleInGarage', property.id, vehicleProps, plate, base, occupants)
                                    end
                                else
                                    DoScreenFadeOut(500)
                                    Citizen.Wait(1000)
                                    SetEntityCoordsNoOffset(PlayerPedId(), base.x, base.y, base.z, false, false, false)
                                    if base.h then SetEntityHeading(PlayerPedId(), base.h) end
                                    RequestCollisionAtCoord(base.x, base.y, base.z)
                                    SetFocusArea(base.x, base.y, base.z, 0.0, 0.0, 0.0)
                                    local t = GetGameTimer() + 1500
                                    while not HasCollisionLoadedAroundEntity(PlayerPedId()) and GetGameTimer() < t do
                                        Citizen.Wait(0)
                                    end
                                    DoScreenFadeIn(500)
                                    currentProperty = property
                                    if currentProperty and currentProperty.garageSlots then
                                        if currentProperty.garageSlots >= 12 then
                                            RequestIpl('xm3_garage_fix')
                                        elseif currentProperty.garageSlots >= 10 then
                                            RequestIpl('imp_dt1_11_cargarage_a')
                                        elseif currentProperty.garageSlots >= 6 and currentProperty.garageSlots < 8 then
                                            RequestIpl('sf_int_placement_sec_interior_2_dlc_garage_sec_milo_')
                                        end
                                    end
                                    inGarage = true
                                    currentGarageBase = base
                                    currentGarageOutside = { x = property.garageEntryX, y = property.garageEntryY, z = property.garageEntryZ }
                                    if property.garageInteriorExitX and property.garageInteriorExitY and property.garageInteriorExitZ then
                                        currentGarageExitBase = { x = property.garageInteriorExitX, y = property.garageInteriorExitY, z = property.garageInteriorExitZ, h = property.garageInteriorExitH or base.h }
                                    else
                                        currentGarageExitBase = nil
                                    end
                                    TriggerServerEvent('sn_Property:enterGarage', property.id, { x = base.x, y = base.y, z = base.z })
                                    TriggerServerEvent('sn_Property:listStoredVehicles', property.id)
                                    TriggerServerEvent('sn_Property:spawnInteriorVehicles', property.id, { x = base.x, y = base.y, z = base.z, h = base.h or 0.0 })
                                    Citizen.CreateThread(function()
                                        Citizen.Wait(1500)
                                        ClearFocus()
                                    end)
                                end
                            end
                        else
                            ESX.ShowNotification("~r~Vous n'avez pas la clé de cette propriété.")
                        end
                    end
                end
            end

            if distance < Config.TextDistance then
                local info = property.state == "0" and "🔒" or "🔓 H pour fermer"
                DrawText3D(property.posX, property.posY, property.posZ + 0.2, info)

                local hasKey = exports.ox_inventory:Search('count', 'clef_maison', 'property-' .. property.id)
                if property.state == "1" or property.state == 1 then
                    ESX.ShowHelpNotification("E pour entrer dans la propriété")
                else
                    if hasKey > 0 then
                        ESX.ShowHelpNotification("E pour entrer dans la propriété\nH pour ouvrir/fermer la propriété")
                    else
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_DETONATE~ pour ~y~sonner à la porte\n F9 ~r~ Forcer l'entrée (police) ou poser une charge C4")
                    end
                end

                if IsControlJustReleased(0, 56) then
                    if property.state == "0" then
                        local playerData = ESX.GetPlayerData()
                        if playerData.job and playerData.job.name == Config.PoliceJob then
                            local belierCount = exports.ox_inventory:Search('count', 'belier')
                            if belierCount > 0 then
                                ExecuteCommand('me perquisition la propriete')
                                KSPerquisition.Execute(property)
                            else
                                ESX.ShowNotification("~r~Vous avez besoin d'un bélier pour forcer l'entrée.")
                            end
                        else
                            local c4Count = exports.ox_inventory:Search('count', 'bombepropriete')
                            if c4Count > 0 then
                                KSPerquisition.ExecuteWithExplosion(property)
                            else
                                ESX.ShowNotification("~r~Vous avez besoin d'une charge C4 pour forcer l'entrée.")
                            end
                        end
                    else
                        ESX.ShowNotification("La propriété est déjà ~g~ouverte~w~.")
                    end
                end

                local hasKey = exports.ox_inventory:Search('count', 'clef_maison', 'property-' .. property.id)
                if (property.state == "0" or property.state == 0) and hasKey == 0 then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_DETONATE~ pour ~y~sonner à la porte~s~  Appuyez sur ~INPUT_DROP_WEAPON~ pour ~r~ Forcer l'entrée (police) ou poser une charge C4 ")
                    if IsControlJustReleased(0, 47) then
                        TriggerServerEvent('sn_Property:ringDoor', property.id)
                    end
                end

                if IsControlJustReleased(0, 38) and not ((property.isGarage == 1 or property.isGarage == true) and garageMarkerDist < Config.TextDistance) then 
                    if BypassState then
                        ESX.ShowNotification("[BYPASS] - Vous ~g~entrez ~w~dans la propriété.")
                        currentProperty = property
                        CurrentGarageSlots = property.garageSlots or 0
                        local storageCoords = GetStorageCoords(property.type)
                        if storageCoords then
                            currentProperty.storage = storageCoords
                        end
                        TriggerServerEvent('sn_Property:enterProperty', property.id)
                    else
                        -- Autoriser l'entrée si le joueur a la bonne clé, même si la porte est fermée
                        if hasKey > 0 or property.state == "1" then
                            ESX.ShowNotification("Vous ~g~entrez~w~ dans la propriété.")
                            local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
                            if vehicle ~= 0 and (property.isGarage == 1 or property.isGarage == true) then
                                ESX.ShowNotification("~b~Utilisez l'entrée dédiée du garage pour votre véhicule.")
                            else
                                currentProperty = property
                                CurrentGarageSlots = property.garageSlots or 0
                                local storageCoords = GetStorageCoords(property.type)
                                if storageCoords then
                                    currentProperty.storage = storageCoords
                                end
                                TriggerServerEvent('sn_Property:enterProperty', property.id)
                            end
                        else
                            -- Fermée et pas la bonne clé
                            local playerData = ESX.GetPlayerData()
                            if playerData.job and playerData.job.name == Config.PoliceJob then
                                local belierCount = exports.ox_inventory:Search('count', 'belier')
                                if belierCount > 0 then
                                    KSPerquisition.Execute(property)
                                else
                                    ESX.ShowNotification("~r~Vous avez besoin d'un bélier pour forcer l'entrée.")
                                end
                            else
                                ESX.ShowNotification("~r~Vous n'avez pas la bonne clé pour cette propriété.")
                            end
                        end
                    end                    
                end

                if IsControlJustReleased(0, 74) then
                    if BypassState then
                        ESX.ShowNotification("[BYPASS] - Vous ~g~intéragissez ~w~avec la propriété.")                  
                        TriggerServerEvent('sn_Property:ToggleProperty', property.id)
                    else
                        if property.state == "1" or hasKey > 0 then
                            TriggerServerEvent('sn_Property:ToggleProperty', property.id)
                        else
                            ESX.ShowNotification("~r~Vous n'avez pas les clés de cette propriété.")
                        end
                    end
                end

              end
        end

        if currentProperty then
            local propertyData = GetPropertyData(currentProperty.type)
            if propertyData then
                currentProperty.storage = propertyData.storage
            end
        
            local playerCoords = GetEntityCoords(PlayerPedId())
            local distance = #(playerCoords - vector3(currentProperty.exitX, currentProperty.exitY, currentProperty.exitZ))
            local distanceStorage = currentProperty.storage and #(playerCoords - vector3(currentProperty.storage.x, currentProperty.storage.y, currentProperty.storage.z)) or 5
        
            if distance < Config.MarkerDistance then
                DrawMarker(23, currentProperty.exitX, currentProperty.exitY, currentProperty.exitZ - 0.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 255, 255, 255, 100, false, true, 2, nil, nil, false)
            end
        
            if currentProperty.storage and distanceStorage < Config.MarkerDistance then 
                DrawMarker(23, currentProperty.storage.x, currentProperty.storage.y, currentProperty.storage.z - 1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 255, 255, 255, 100, false, true, 2, nil, nil, false)
            end
        
            if currentProperty.storage and distanceStorage < Config.TextDistance then
                local hasKeyGarage = exports.ox_inventory:Search('count', 'clef_maison', 'property-' .. currentProperty.id)
                if IsPedInAnyVehicle(PlayerPedId(), false) then
                    DrawText3D(currentProperty.storage.x, currentProperty.storage.y, currentProperty.storage.z + 0.2, "🚗")
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ranger le véhicule.")
                    if IsControlJustReleased(0, 38) then 
                        if hasKeyGarage > 0 and (currentProperty.isGarage == 1 or currentProperty.isGarage == true) then
                            local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
                            local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
                            local plate = GetVehicleNumberPlateText(vehicle)
                            TriggerServerEvent('sn_Property:storeVehicleInGarage', currentProperty.id, vehicleProps, plate)
                            DeleteEntity(vehicle)
                        else
                            ESX.ShowNotification("~r~Vous n'avez pas la clé de cette propriété.")
                        end
                    end
                else
                    DrawText3D(currentProperty.storage.x, currentProperty.storage.y, currentProperty.storage.z + 0.2, "📦")
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder au stockage.\nAppuyez sur ~INPUT_DETONATE~ pour ouvrir le garage.")
                    if IsControlJustReleased(0, 38) then 
                        local OuvertureCoffre = exports.ox_inventory:openInventory('stash', 'property-' .. currentProperty.id)
                        if not OuvertureCoffre then
                            TriggerServerEvent('sn_Property:createStash', currentProperty.id)
                            exports.ox_inventory:openInventory('stash', 'property-' .. currentProperty.id)
                        end
                    end
                    if IsControlJustReleased(0, 47) then
                        if hasKeyGarage > 0 and (currentProperty.isGarage == 1 or currentProperty.isGarage == true) then
                            local outside = ComputeOutside()
                            local label = ('Propriété-%s'):format(tostring(currentProperty.id))
                            TriggerEvent('garage:openUIExternal', label, { x = outside.x, y = outside.y, z = outside.z, w = (outside.h or 0.0) })
                            externalGarageUIOpen = true
                            externalGarageLabel = label
                            TriggerServerEvent('sn_Property:listStoredVehicles', currentProperty.id)
                        else
                            ESX.ShowNotification("~r~Vous n'avez pas la clé de cette propriété.")
                        end
                    end
                end
            end

            if inGarage and currentGarageBase then
                local exitBase = currentGarageExitBase or currentGarageBase
                local dExit = #(playerCoords - vector3(exitBase.x, exitBase.y, exitBase.z))
                if dExit < Config.MarkerDistance then
                    local exitBase = currentGarageExitBase or currentGarageBase
                    DrawMarker(23, exitBase.x, exitBase.y, exitBase.z + 0.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 255, 255, 255, 100, false, true, 2, nil, nil, false)
                end
                if dExit < Config.TextDistance then
                    local exitBase = currentGarageExitBase or currentGarageBase
                    DrawText3D(exitBase.x, exitBase.y, exitBase.z + 0.6, "Sortie du garage")
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour sortir du garage")
                    if IsControlJustReleased(0, 38) then
                        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
                        local outside = ComputeOutside()
                        if vehicle ~= 0 and currentProperty then
                            local plate = GetVehicleNumberPlateText(vehicle)
                            if plate and plate ~= '' then
                                local occupants = {}
                                local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle) or 0
                                for seat = -1, maxSeats do
                                    local ped = GetPedInVehicleSeat(vehicle, seat)
                                    if ped ~= 0 and ped ~= nil and ped ~= PlayerPedId() then
                                        local idx = NetworkGetPlayerIndexFromPed(ped)
                                        if idx ~= nil and idx ~= -1 then
                                            local sid = GetPlayerServerId(idx)
                                            if sid and sid > 0 then
                                                table.insert(occupants, { id = sid, seat = seat })
                                            end
                                        end
                                    end
                                end
                                local netId = NetworkGetNetworkIdFromEntity(vehicle)
                                TriggerServerEvent('sn_Property:retrieveVehicleFromGarage', currentProperty.id, plate, occupants, netId)
                                Citizen.CreateThread(function()
                                    local t0 = GetGameTimer()
                                    local warped = false
                                    while (GetGameTimer() - t0) < 2000 do
                                        Citizen.Wait(300)
                                        local vehOutside = GetVehiclePedIsIn(PlayerPedId(), false)
                                        if vehOutside ~= 0 then
                                            warped = true
                                            break
                                        end
                                    end
                                    if not warped then
                                        local props = ESX.Game.GetVehicleProperties(vehicle)
                                        DeleteEntity(vehicle)
                                        ESX.Game.SpawnVehicle(props.model or GetEntityModel(vehicle), {x = outside.x, y = outside.y, z = outside.z}, outside.h or 0.0, function(newVehicle)
                                            if props and next(props) ~= nil then
                                                ESX.Game.SetVehicleProperties(newVehicle, props)
                                            end
                                            TaskWarpPedIntoVehicle(PlayerPedId(), newVehicle, -1)
                                        end)
                                        TriggerServerEvent('sn_Property:retrieveVehicleFromGarage', currentProperty.id, plate, occupants, netId, true)
                                        inGarage = false
                                        currentGarageBase = nil
                                        currentGarageOutside = nil
                                        currentGarageExitBase = nil
                                        CleanupInteriorVehicles()
                                        if currentProperty and currentProperty.type then
                                            RemoveGarageIplFor(currentProperty.type)
                                        end
                                        currentProperty = nil
                                    end
                                end)
                            else
                                local occupants = {}
                                local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle) or 0
                                for seat = -1, maxSeats do
                                    local ped = GetPedInVehicleSeat(vehicle, seat)
                                    if ped ~= 0 and ped ~= nil and ped ~= PlayerPedId() then
                                        local idx = NetworkGetPlayerIndexFromPed(ped)
                                        if idx ~= nil and idx ~= -1 then
                                            local sid = GetPlayerServerId(idx)
                                            if sid and sid > 0 then
                                                table.insert(occupants, { id = sid, seat = seat })
                                            end
                                        end
                                    end
                                end
                                local netId = NetworkGetNetworkIdFromEntity(vehicle)
                                TriggerServerEvent('sn_Property:retrieveVehicleFromGarage', currentProperty.id, plate or '', occupants, netId)
                                Citizen.CreateThread(function()
                                    local t0 = GetGameTimer()
                                    local warped = false
                                    while (GetGameTimer() - t0) < 2000 do
                                        Citizen.Wait(300)
                                        local vehOutside = GetVehiclePedIsIn(PlayerPedId(), false)
                                        if vehOutside ~= 0 then
                                            warped = true
                                            break
                                        end
                                    end
                                    if not warped then
                                        local props = ESX.Game.GetVehicleProperties(vehicle)
                                        DeleteEntity(vehicle)
                                        ESX.Game.SpawnVehicle(props.model or GetEntityModel(vehicle), {x = outside.x, y = outside.y, z = outside.z}, outside.h or 0.0, function(newVehicle)
                                            if props and next(props) ~= nil then
                                                ESX.Game.SetVehicleProperties(newVehicle, props)
                                            end
                                            TaskWarpPedIntoVehicle(PlayerPedId(), newVehicle, -1)
                                        end)
                                        TriggerServerEvent('sn_Property:retrieveVehicleFromGarage', currentProperty.id, plate or '', occupants, netId, true)
                                        inGarage = false
                                        currentGarageBase = nil
                                        currentGarageOutside = nil
                                        currentGarageExitBase = nil
                                        CleanupInteriorVehicles()
                                        if currentProperty and currentProperty.type then
                                            RemoveGarageIplFor(currentProperty.type)
                                        end
                                        currentProperty = nil
                                    end
                                end)
                            end
                        else
                            SetEntityCoords(PlayerPedId(), outside.x, outside.y, outside.z)
                            TriggerServerEvent('sn_Property:exitProperty')
                            inGarage = false
                            currentGarageBase = nil
                            currentGarageOutside = nil
                            currentGarageExitBase = nil
                            CleanupInteriorVehicles()
                            if currentProperty and currentProperty.type then
                                RemoveGarageIplFor(currentProperty.type)
                            end
                            if currentProperty and currentProperty.garageSlots then
                                if currentProperty.garageSlots >= 12 then
                                    RemoveIpl('xm3_garage_fix')
                                elseif currentProperty.garageSlots >= 10 then
                                    RemoveIpl('imp_dt1_11_cargarage_a')
                                elseif currentProperty.garageSlots >= 6 and currentProperty.garageSlots < 8 then
                                    RemoveIpl('sf_int_placement_sec_interior_2_dlc_garage_sec_milo_')
                                end
                            end
                            currentProperty = nil
                        end
                    end
                end
                if IsPedInAnyVehicle(PlayerPedId(), false) and IsControlJustReleased(0, 38) then
                    local exitBase = currentGarageExitBase or currentGarageBase
                    local dQuickExit = #(playerCoords - vector3(exitBase.x, exitBase.y, exitBase.z))
                    if dQuickExit >= Config.TextDistance then
                        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
                        local outside = ComputeOutside()
                        if vehicle ~= 0 and currentProperty then
                            local plate = GetVehicleNumberPlateText(vehicle)
                            if plate and plate ~= '' then
                                local occupants = {}
                                local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle) or 0
                                for seat = -1, maxSeats do
                                    local ped = GetPedInVehicleSeat(vehicle, seat)
                                    if ped ~= 0 and ped ~= nil and ped ~= PlayerPedId() then
                                        local idx = NetworkGetPlayerIndexFromPed(ped)
                                        if idx ~= nil and idx ~= -1 then
                                            local sid = GetPlayerServerId(idx)
                                            if sid and sid > 0 then
                                                table.insert(occupants, { id = sid, seat = seat })
                                            end
                                        end
                                    end
                                end
                                local netId = NetworkGetNetworkIdFromEntity(vehicle)
                                TriggerServerEvent('sn_Property:retrieveVehicleFromGarage', currentProperty.id, plate, occupants, netId)
                                Citizen.CreateThread(function()
                                    local t0 = GetGameTimer()
                                    local warped = false
                                    while (GetGameTimer() - t0) < 2000 do
                                        Citizen.Wait(300)
                                        local vehOutside = GetVehiclePedIsIn(PlayerPedId(), false)
                                        if vehOutside ~= 0 then
                                            warped = true
                                            break
                                        end
                                    end
                                    if not warped then
                                        local props = ESX.Game.GetVehicleProperties(vehicle)
                                        DeleteEntity(vehicle)
                                        ESX.Game.SpawnVehicle(props.model or GetEntityModel(vehicle), {x = outside.x, y = outside.y, z = outside.z}, outside.h or 0.0, function(newVehicle)
                                            if props and next(props) ~= nil then
                                                ESX.Game.SetVehicleProperties(newVehicle, props)
                                            end
                                            TaskWarpPedIntoVehicle(PlayerPedId(), newVehicle, -1)
                                        end)
                                        TriggerServerEvent('sn_Property:retrieveVehicleFromGarage', currentProperty.id, plate, occupants, netId, true)
                                        inGarage = false
                                        currentGarageBase = nil
                                        currentGarageOutside = nil
                                        currentGarageExitBase = nil
                                        CleanupInteriorVehicles()
                                        if currentProperty and currentProperty.type then
                                            RemoveGarageIplFor(currentProperty.type)
                                        end
                                        currentProperty = nil
                                    end
                                end)
                            else
                                local occupants = {}
                                local maxSeats = GetVehicleMaxNumberOfPassengers(vehicle) or 0
                                for seat = -1, maxSeats do
                                    local ped = GetPedInVehicleSeat(vehicle, seat)
                                    if ped ~= 0 and ped ~= nil and ped ~= PlayerPedId() then
                                        local idx = NetworkGetPlayerIndexFromPed(ped)
                                        if idx ~= nil and idx ~= -1 then
                                            local sid = GetPlayerServerId(idx)
                                            if sid and sid > 0 then
                                                table.insert(occupants, { id = sid, seat = seat })
                                            end
                                        end
                                    end
                                end
                                local netId = NetworkGetNetworkIdFromEntity(vehicle)
                                TriggerServerEvent('sn_Property:retrieveVehicleFromGarage', currentProperty.id, plate or '', occupants, netId)
                                Citizen.CreateThread(function()
                                    local t0 = GetGameTimer()
                                    local warped = false
                                    while (GetGameTimer() - t0) < 2000 do
                                        Citizen.Wait(300)
                                        local vehOutside = GetVehiclePedIsIn(PlayerPedId(), false)
                                        if vehOutside ~= 0 then
                                            warped = true
                                            break
                                        end
                                    end
                                    if not warped then
                                        local props = ESX.Game.GetVehicleProperties(vehicle)
                                        DeleteEntity(vehicle)
                                        ESX.Game.SpawnVehicle(props.model or GetEntityModel(vehicle), {x = outside.x, y = outside.y, z = outside.z}, outside.h or 0.0, function(newVehicle)
                                            if props and next(props) ~= nil then
                                                ESX.Game.SetVehicleProperties(newVehicle, props)
                                            end
                                            TaskWarpPedIntoVehicle(PlayerPedId(), newVehicle, -1)
                                        end)
                                        TriggerServerEvent('sn_Property:retrieveVehicleFromGarage', currentProperty.id, plate or '', occupants, netId, true)
                                        inGarage = false
                                        currentGarageBase = nil
                                        currentGarageOutside = nil
                                        currentGarageExitBase = nil
                                        CleanupInteriorVehicles()
                                        if currentProperty and currentProperty.type then
                                            RemoveGarageIplFor(currentProperty.type)
                                        end
                                        currentProperty = nil
                                    end
                                end)
                            end
                        else
                            SetEntityCoords(PlayerPedId(), outside.x, outside.y, outside.z)
                            TriggerServerEvent('sn_Property:exitProperty')
                            inGarage = false
                            currentGarageBase = nil
                            currentGarageOutside = nil
                            currentGarageExitBase = nil
                            CleanupInteriorVehicles()
                            if currentProperty and currentProperty.type then
                                RemoveGarageIplFor(currentProperty.type)
                            end
                            if currentProperty and currentProperty.garageSlots then
                                if currentProperty.garageSlots >= 12 then
                                    RemoveIpl('xm3_garage_fix')
                                elseif currentProperty.garageSlots >= 10 then
                                    RemoveIpl('imp_dt1_11_cargarage_a')
                                elseif currentProperty.garageSlots >= 6 and currentProperty.garageSlots < 8 then
                                    RemoveIpl('sf_int_placement_sec_interior_2_dlc_garage_sec_milo_')
                                end
                            end
                            currentProperty = nil
                        end
                    end
                end
                if currentGarageBase then
                    local menuPos = { x = currentGarageBase.x + 2.0, y = currentGarageBase.y + 2.0, z = currentGarageBase.z }
                    local dMenu = #(playerCoords - vector3(menuPos.x, menuPos.y, menuPos.z))
                    if dMenu < Config.MarkerDistance then
                        DrawMarker(23, menuPos.x, menuPos.y, menuPos.z - 0.8, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 150, 150, 255, 100, false, true, 2, nil, nil, false)
                    end
                    if dMenu < Config.TextDistance then
                        DrawText3D(menuPos.x, menuPos.y, menuPos.z - 0.4, "📦 Véhicules stockés")
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_DETONATE~ pour ouvrir le garage")
                        if IsControlJustReleased(0, 47) then
                            if currentProperty then
                                local outside = ComputeOutside()
                                local label = ('Propriété-%s'):format(tostring(currentProperty.id))
                                TriggerEvent('garage:openUIExternal', label, { x = outside.x, y = outside.y, z = outside.z, w = (outside.h or 0.0) })
                                externalGarageUIOpen = true
                                externalGarageLabel = label
                                TriggerServerEvent('sn_Property:listStoredVehicles', currentProperty.id)
                            end
                        end
                    end
                end
            --    ESX.ShowHelpNotification("~INPUT_CONTEXT~ Sortir | ~INPUT_DETONATE~ Garage")
                
                if IsControlJustReleased(0, 47) then
                    if currentProperty then
                        local outside = ComputeOutside()
                        local label = ('Propriété-%s'):format(tostring(currentProperty.id))
                        TriggerEvent('garage:openUIExternal', label, { x = outside.x, y = outside.y, z = outside.z, w = (outside.h or 0.0) })
                        externalGarageUIOpen = true
                        externalGarageLabel = label
                        TriggerServerEvent('sn_Property:listStoredVehicles', currentProperty.id)
                    else
                        ESX.ShowNotification("~r~Garage indisponible")
                    end
                end
            end
            if currentProperty and distance < Config.TextDistance then
                DrawText3D(currentProperty.exitX, currentProperty.exitY, currentProperty.exitZ + 1, currentProperty.state == "0" and "🔒" or "🔓")
                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour sortir de la propriété.\nAppuyez sur ~INPUT_VEH_HEADLIGHT~ pour ouvrir/fermer la propriété.")
            
                local hasKey = exports.ox_inventory:Search('count', 'clef_maison', 'property-' .. currentProperty.id)
            
                if IsControlJustReleased(0, 38) then
                    if BypassState then
                        ESX.ShowNotification("[BYPASS] - Vous ~g~sortez ~w~de la propriété.")
                        SetEntityCoords(PlayerPedId(), currentProperty.posX, currentProperty.posY, currentProperty.posZ)
                        TriggerServerEvent('sn_Property:exitProperty')
                        RemoveGarageIplFor(currentProperty.type)
                        currentProperty = nil
                    else
                        if currentProperty.state == "1" or hasKey > 0 then 
                            ESX.ShowNotification("Vous ~r~sortez ~w~de la propriété.")

                            local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)

                            SetEntityCoords(PlayerPedId(), currentProperty.posX, currentProperty.posY, currentProperty.posZ)
                            TriggerServerEvent('sn_Property:exitProperty')

                            if vehicle ~= 0 then
                                    local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
                                    local modelHash = (vehicleProps and vehicleProps.model) or GetEntityModel(vehicle)
                                    if not modelHash or modelHash == 0 then
                                        ESX.ShowNotification("~r~Impossible de récupérer le modèle du véhicule.")
                                        return
                                    end
                                    local vehicleHealth = GetEntityHealth(vehicle)
                                    local vehicleEngineHealth = GetVehicleEngineHealth(vehicle)
                                    local vehicleBodyHealth = GetVehicleBodyHealth(vehicle)
                                    local vehicleFuelLevel = GetVehicleFuelLevel(vehicle)
                                    local vehicleDirtLevel = GetVehicleDirtLevel(vehicle)
                                    local vehicleColorPrimary, vehicleColorSecondary = GetVehicleColours(vehicle)
                                    local vehiclePearlescentColor, vehicleWheelColor = GetVehicleExtraColours(vehicle)
                                    local vehicleTyreSmokeColor = {GetVehicleTyreSmokeColor(vehicle)}
                                    local vehicleWindowTint = GetVehicleWindowTint(vehicle)
                                    local vehicleNeonColor = {GetVehicleNeonLightsColour(vehicle)}
                                    local vehicleNeonState = {
                                        IsVehicleNeonLightEnabled(vehicle, 0),
                                        IsVehicleNeonLightEnabled(vehicle, 1),
                                        IsVehicleNeonLightEnabled(vehicle, 2),
                                        IsVehicleNeonLightEnabled(vehicle, 3)
                                    }
                                    local vehicleMods = {}
                                    for i = 0, 49 do
                                        vehicleMods[i] = GetVehicleMod(vehicle, i)
                                    end

                                    local plate = GetVehicleNumberPlateText(vehicle)
                                    local coords = GetEntityCoords(vehicle)
                                    local heading = GetEntityHeading(vehicle)
                                    local colorPrimary, colorSecondary = GetVehicleColours(vehicle)
                                    local pearlescentColor, wheelColor = GetVehicleExtraColours(vehicle)
                                    local engineLevel = GetVehicleMod(vehicle, 11)
                                    local brakesLevel = GetVehicleMod(vehicle, 12)
                                    local transmissionLevel = GetVehicleMod(vehicle, 13)
                                    local turboEnabled = IsToggleModOn(vehicle, 18)
                                    local suspensionLevel = GetVehicleMod(vehicle, 15)
                                    local armorLevel = GetVehicleMod(vehicle, 16)
                                    local windowTint = GetVehicleWindowTint(vehicle)
                                    local neonEnabled = IsVehicleNeonLightEnabled(vehicle, 0)
                                    local neonColorR, neonColorG, neonColorB = GetVehicleNeonLightsColour(vehicle)
                                    local tireSmokeEnabled = IsToggleModOn(vehicle, 20)
                                    local tireSmokeColorR, tireSmokeColorG, tireSmokeColorB = GetVehicleTyreSmokeColor(vehicle)
                                    local engineHealth = GetVehicleEngineHealth(vehicle)
                                    local bodyHealth = GetVehicleBodyHealth(vehicle)
                                    local brokenWindows = {}
                                    for i = 0, 7 do
                                        if not IsVehicleWindowIntact(vehicle, i) then
                                            table.insert(brokenWindows, i)
                                        end
                                    end
                                    local burstTires = {}
                                    for i = 0, 5 do
                                        if IsVehicleTyreBurst(vehicle, i, false) then
                                            table.insert(burstTires, i)
                                        end
                                    end
                                    local damagedDoors = {}
                                    for i = 0, 5 do
                                        if IsVehicleDoorDamaged(vehicle, i) then
                                            table.insert(damagedDoors, i)
                                        end
                                    end

                                    DeleteEntity(vehicle)

                                    Citizen.Wait(300)

                                    local outside = { x = currentProperty.posX, y = currentProperty.posY, z = currentProperty.posZ, h = 0.0 }
                                    ESX.Game.SpawnVehicle(modelHash, {x = outside.x, y = outside.y, z = outside.z}, outside.h or 0.0, function(newVehicle)
                                        if vehicleProps and next(vehicleProps) ~= nil then
                                            ESX.Game.SetVehicleProperties(newVehicle, vehicleProps)
                                        end
                                        SetEntityHealth(newVehicle, vehicleHealth)
                                        SetVehicleEngineHealth(newVehicle, vehicleEngineHealth)
                                        SetVehicleBodyHealth(newVehicle, vehicleBodyHealth)
                                        SetVehicleFuelLevel(newVehicle, vehicleFuelLevel)
                                        SetVehicleDirtLevel(newVehicle, vehicleDirtLevel)
                                        SetVehicleColours(newVehicle, vehicleColorPrimary, vehicleColorSecondary)
                                        SetVehicleExtraColours(newVehicle, vehiclePearlescentColor, vehicleWheelColor)
                                        SetVehicleTyreSmokeColor(newVehicle, table.unpack(vehicleTyreSmokeColor))
                                        SetVehicleWindowTint(newVehicle, vehicleWindowTint)
                                        SetVehicleNeonLightsColour(newVehicle, table.unpack(vehicleNeonColor))
                                        for i = 0, 3 do
                                            SetVehicleNeonLightEnabled(newVehicle, i, vehicleNeonState[i + 1])
                                        end
                                        for i = 0, 49 do
                                            SetVehicleMod(newVehicle, i, vehicleMods[i])
                                        end
                                        TaskWarpPedIntoVehicle(PlayerPedId(), newVehicle, -1)
                                    end)
                                    RemoveGarageIplFor(currentProperty.type)
                            end

                            currentProperty = nil
                        else
                            ESX.ShowNotification("~r~La propriété est fermée et vous n'avez pas la clé.")
                        end
                    end
                end
            
                if IsControlJustReleased(0, 74) then
                    if BypassState then
                        ESX.ShowNotification("[BYPASS] - Vous ~g~intéragissez ~w~avec la propriété.")                  
                        TriggerServerEvent('sn_Property:ToggleProperty', currentProperty.id)
                    else
                        if currentProperty.state == "1" or hasKey > 0 then 
                            TriggerServerEvent('sn_Property:ToggleProperty', currentProperty.id)
                        else
                            ESX.ShowNotification("~r~Vous n'avez pas les clés de cette propriété.")
                        end
                    end
                end            
            end            
        end            

    end            
end)            


RegisterNetEvent('sn_Property:updateCurrentProperty')
AddEventHandler('sn_Property:updateCurrentProperty', function(property)
    if currentProperty and currentProperty.id == property.id then
        currentProperty.state = property.state
    end
end)

RegisterNetEvent('sn_Property:updateCurrentPropertyRelog')
AddEventHandler('sn_Property:updateCurrentPropertyRelog', function(property)
    currentProperty = property
end)

RegisterNetEvent('sn_Property:refreshProperties')
AddEventHandler('sn_Property:refreshProperties', function(serverProperties)
    properties = serverProperties
    TriggerServerEvent('sn_Property:requestMyProperties')
end)



RegisterNetEvent('sn_Property:setRoutingBucket')
AddEventHandler('sn_Property:setRoutingBucket', function(coords)
    if coords then
        SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z)
    end
end)


RegisterNetEvent('sn_Property:storedVehicles')
AddEventHandler('sn_Property:storedVehicles', function(rows)
    garageVehicles = {}
    for i=1, #rows do
        local v = rows[i]
        table.insert(garageVehicles, { plate = v.plate, data = v.vehicle })
    end
    if externalGarageUIOpen and externalGarageLabel then
        local list = {}
        for i=1, #rows do
            local v = rows[i]
            local props = nil
            local ok, parsed = pcall(function() return json.decode(v.vehicle) end)
            if ok then props = parsed end
            local model = props and props.model or nil
            local displayLabel = nil
            if props and props.model then
                local displayName = GetDisplayNameFromVehicleModel(props.model)
                displayLabel = (displayName and GetLabelText(displayName)) or nil
            end
            table.insert(list, {
                id = v.id or i,
                model = model,
                label = displayLabel,
                plate = v.plate,
                stored = true,
                garage_name = externalGarageLabel,
                type = 'car'
            })
        end
        TriggerEvent('garage:receiveVehicles', list)
        return
    end
    if inGarage and currentGarageBase and not serverInteriorSpawning then
        CleanupInteriorVehicles()
        RequestCollisionAtCoord(currentGarageBase.x, currentGarageBase.y, currentGarageBase.z)
        SetFocusArea(currentGarageBase.x, currentGarageBase.y, currentGarageBase.z, 0.0, 0.0, 0.0)
        local t0 = GetGameTimer()
        while (not HasCollisionLoadedAroundEntity(PlayerPedId())) and (GetGameTimer() - t0 < 1500) do
            Citizen.Wait(100)
        end
        local positions = nil
        if Config and Config.GarageLayouts and currentProperty and Config.GarageLayouts[tonumber(currentProperty.garageSlots or 0)] then
            positions = ComputePositionsFromLayout(currentGarageBase, Config.GarageLayouts[tonumber(currentProperty.garageSlots)], #garageVehicles)
        end
        if not positions and currentProperty and (currentProperty.garageSlots == 6 or tostring(currentProperty.garageSlots) == '6') and currentProperty.garageGrid6 then
            local grid = nil
            pcall(function() grid = json.decode(currentProperty.garageGrid6) end)
            if type(grid) == 'table' and #grid > 0 then
                positions = {}
                for i=1, #garageVehicles do
                    local g = grid[i]
                    if g and g.x and g.y and g.z then
                        positions[i] = { x = g.x, y = g.y, z = g.z, h = g.h or (currentGarageBase.h or 0.0) }
                    else
                        positions[i] = nil
                    end
                end
                for i=1, #garageVehicles do
                    if not positions[i] then
                        local fallback = ComputeInteriorPositions(currentGarageBase, #garageVehicles)
                        positions[i] = fallback[i]
                    end
                end
            end
        end
        if not positions then
            positions = ComputeInteriorPositions(currentGarageBase, #garageVehicles)
        end
        for i, data in ipairs(garageVehicles) do
            local props = json.decode(data.data)
            local modelHash = props and props.model or nil
            if modelHash then
                local p = positions[i]
                ESX.Game.SpawnVehicle(modelHash, {x = p.x, y = p.y, z = p.z}, p.h or 0.0, function(ent)
                    ESX.Game.SetVehicleProperties(ent, props)
                    FreezeEntityPosition(ent, true)
                    SetVehicleDoorsLocked(ent, 0)
                    SetVehicleOnGroundProperly(ent)
                    spawnedGarageVehicles[props.plate or data.plate] = ent
                end)
            end
        end
        ClearFocus()
    end
end)

RegisterNetEvent('sn_Property:setInteriorVehicleProps')
AddEventHandler('sn_Property:setInteriorVehicleProps', function(netId, vehicleJson, plate)
    local props = json.decode(vehicleJson)
    local tries = 0
    local veh = NetToVeh(netId)
    while (veh == 0 or not DoesEntityExist(veh)) and tries < 50 do
        Citizen.Wait(100)
        veh = NetToVeh(netId)
        tries = tries + 1
    end
    if veh ~= 0 and DoesEntityExist(veh) then
        ESX.Game.SetVehicleProperties(veh, props)
        FreezeEntityPosition(veh, true)
        SetVehicleDoorsLocked(veh, 0)
        SetVehicleOnGroundProperly(veh)
        spawnedGarageVehicles[(props and props.plate) or plate] = veh
    end
end)

RegisterNetEvent('sn_Property:vehicleStored')
AddEventHandler('sn_Property:vehicleStored', function(plate)
    ESX.ShowNotification('Véhicule rangé: '..plate)
    if pendingStore and pendingStore.plate == plate then
        local base = pendingStore.base
        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
        if vehicle ~= 0 then
            DeleteEntity(vehicle)
            Citizen.Wait(500)
        end
        DoScreenFadeOut(800)
        Citizen.Wait(650)
        SetEntityCoordsNoOffset(PlayerPedId(), base.x, base.y, base.z, false, false, false)
        if base.h then SetEntityHeading(PlayerPedId(), base.h) end
        RequestCollisionAtCoord(base.x, base.y, base.z)
        local t = GetGameTimer() + 1500
        while not HasCollisionLoadedAroundEntity(PlayerPedId()) and GetGameTimer() < t do
            Citizen.Wait(0)
        end
        DoScreenFadeIn(400)
        currentProperty = GetPropertyById(pendingStore.propertyId) or currentProperty or selectedProperty
        if not currentProperty then
            TriggerServerEvent('sn_Property:requestProperties')
        end
        if currentProperty and currentProperty.garageSlots then
            if currentProperty.garageSlots >= 12 then
                RequestIpl('xm3_garage_fix')
            elseif currentProperty.garageSlots >= 10 then
                RequestIpl('imp_dt1_11_cargarage_a')
            elseif currentProperty.garageSlots >= 6 and currentProperty.garageSlots < 8 then
                RequestIpl('sf_int_placement_sec_interior_2_dlc_garage_sec_milo_')
            end
        end
        inGarage = true
        currentGarageBase = base
        currentGarageOutside = pendingStore.outside
        if currentProperty and currentProperty.garageInteriorExitX and currentProperty.garageInteriorExitY and currentProperty.garageInteriorExitZ then
            currentGarageExitBase = { x = currentProperty.garageInteriorExitX, y = currentProperty.garageInteriorExitY, z = currentProperty.garageInteriorExitZ, h = currentProperty.garageInteriorExitH or base.h }
        else
            currentGarageExitBase = nil
        end
    TriggerServerEvent('sn_Property:enterGarage', pendingStore.propertyId or (currentProperty and currentProperty.id) or 0, { x = base.x, y = base.y, z = base.z })
    TriggerServerEvent('sn_Property:listStoredVehicles', pendingStore.propertyId or (currentProperty and currentProperty.id) or 0)
    TriggerServerEvent('sn_Property:spawnInteriorVehicles', pendingStore.propertyId or (currentProperty and currentProperty.id) or 0, { x = base.x, y = base.y, z = base.z, h = base.h or 0.0 })
        pendingStore = nil
    end
end)

RegisterNetEvent('sn_Property:spawnVehicleFromGarage')
AddEventHandler('sn_Property:spawnVehicleFromGarage', function(vehicleJson, outside, seatIndex, occupants, propertyId)
    local props = json.decode(vehicleJson)
    local modelHash = nil
    if props then
        modelHash = props.model or props.hash or (props.modelName and GetHashKey(props.modelName)) or (props.name and GetHashKey(props.name))
        if type(modelHash) == 'string' then modelHash = GetHashKey(modelHash) end
    end
    if not modelHash then return end
    local spawn = { x = outside and outside.x or (currentProperty and currentProperty.exitX) or 0.0,
                    y = outside and outside.y or (currentProperty and currentProperty.exitY) or 0.0,
                    z = outside and outside.z or (currentProperty and currentProperty.exitZ) or 0.0,
                    h = outside and outside.h or 0.0 }
    if spawn.x == 0.0 and spawn.y == 0.0 and spawn.z == 0.0 then return end
    SetEntityCoords(PlayerPedId(), spawn.x, spawn.y, spawn.z)
    TriggerServerEvent('sn_Property:exitProperty')
    RequestCollisionAtCoord(spawn.x, spawn.y, spawn.z)
    SetFocusArea(spawn.x, spawn.y, spawn.z, 0.0, 0.0, 0.0)
    local t0 = GetGameTimer()
    while (not HasCollisionLoadedAroundEntity(PlayerPedId())) and (GetGameTimer() - t0 < 1500) do
        Citizen.Wait(150)
    end
    Citizen.Wait(600)
    local function finalizeVehicle(veh)
        ESX.Game.SetVehicleProperties(veh, props)
        FreezeEntityPosition(veh, false)
        SetVehicleDoorsLocked(veh, 0)
        SetVehicleOnGroundProperly(veh)
        if spawn.h then SetEntityHeading(veh, spawn.h) end
        TaskWarpPedIntoVehicle(PlayerPedId(), veh, seatIndex or -1)
        RageUI.Visible(garageMenu, false)
        inGarage = false
        CleanupInteriorVehicles()
        currentGarageBase = nil
        currentGarageOutside = nil
        currentProperty = nil
        externalGarageUIOpen = false
        externalGarageLabel = nil
        if type(occupants) == 'table' and propertyId and NetworkGetNetworkIdFromEntity then
            local netId = NetworkGetNetworkIdFromEntity(veh)
            if netId and netId ~= 0 then
                TriggerServerEvent('sn_Property:warpPassengersToVehicle', propertyId, netId, spawn, occupants)
            end
        end
        Citizen.CreateThread(function()
            Citizen.Wait(1000)
            ClearFocus()
        end)
    end
    if ESX and ESX.Game and ESX.Game.SpawnVehicle then
        ESX.Game.SpawnVehicle(modelHash, {x = spawn.x, y = spawn.y, z = spawn.z}, spawn.h or 0.0, function(newVehicle)
            if newVehicle and DoesEntityExist(newVehicle) then
                finalizeVehicle(newVehicle)
            else
                local veh = CreateVehicle(modelHash, spawn.x, spawn.y, spawn.z, spawn.h or 0.0, true, false)
                if veh and DoesEntityExist(veh) then
                    finalizeVehicle(veh)
                end
            end
        end)
    else
        local veh = CreateVehicle(modelHash, spawn.x, spawn.y, spawn.z, spawn.h or 0.0, true, false)
        if veh and DoesEntityExist(veh) then
            finalizeVehicle(veh)
        end
    end
end)

RegisterNetEvent('sn_Property:warpToVehicle')
AddEventHandler('sn_Property:warpToVehicle', function(netId, outside, seatIndex)
    if not netId or not outside then return end
    local spawn = { x = outside.x, y = outside.y, z = outside.z, h = outside.h or 0.0 }
    SetEntityCoords(PlayerPedId(), spawn.x, spawn.y, spawn.z)
    RequestCollisionAtCoord(spawn.x, spawn.y, spawn.z)
    SetFocusArea(spawn.x, spawn.y, spawn.z, 0.0, 0.0, 0.0)
    Citizen.Wait(500)
    local veh = NetToVeh(netId)
    local tries = 0
    NetworkRequestControlOfNetworkId(netId)
    while (veh == 0 or not DoesEntityExist(veh)) and tries < 100 do
        Citizen.Wait(500)
        veh = NetToVeh(netId)
        tries = tries + 1
    end
    if veh ~= 0 and DoesEntityExist(veh) then
        SetVehicleOnGroundProperly(veh)
        TaskWarpPedIntoVehicle(PlayerPedId(), veh, seatIndex or 0)
    end
    RageUI.Visible(garageMenu, false)
    inGarage = false
    CleanupInteriorVehicles()
    currentGarageBase = nil
    currentGarageOutside = nil
    currentProperty = nil
    TriggerServerEvent('sn_Property:exitProperty')
    Citizen.CreateThread(function()
        Citizen.Wait(1000)
        ClearFocus()
    end)
end)

Citizen.CreateThread(function()
    while true do
        local visible = RageUI.Visible(garageMenu) or RageUI.Visible(garageSettingsMenu) or RageUI.Visible(garageGrid6Menu)
        local sleep = visible and 1 or 400
        RageUI.IsVisible(garageMenu, function()
            if currentProperty and (currentProperty.isGarage == 1 or currentProperty.isGarage == true) then
                for _, v in ipairs(garageVehicles) do
                    RageUI.Button(v.plate, nil, {}, true, {
                        onSelected = function()
                            local ent = spawnedGarageVehicles[v.plate]
                            local occupants = {}
                            if ent and DoesEntityExist(ent) then
                                local maxSeats = GetVehicleMaxNumberOfPassengers(ent) or 0
                                for seat = -1, maxSeats do
                                    local ped = GetPedInVehicleSeat(ent, seat)
                                    if ped ~= 0 and ped ~= nil and ped ~= PlayerPedId() then
                                        local idx = NetworkGetPlayerIndexFromPed(ped)
                                        if idx ~= nil and idx ~= -1 then
                                            local sid = GetPlayerServerId(idx)
                                            if sid and sid > 0 then
                                                table.insert(occupants, { id = sid, seat = seat })
                                            end
                                        end
                                    end
                                end
                            end
                            exports['fb_ui']:displayPrompt('Garage', ('Véhicule [%s]'):format(tostring(v.plate)), false, {
                                {
                                    text = "Sortir le véhicule",
                                    style = { color = "green", active = true, icon = "confirm" },
                                    cb = function()
                                        if ent and DoesEntityExist(ent) then
                                            DeleteEntity(ent)
                                            spawnedGarageVehicles[v.plate] = nil
                                        end
                                        TriggerServerEvent('sn_Property:retrieveVehicleFromGarage', currentProperty.id, v.plate, occupants)
                                        RageUI.Visible(garageMenu, false)
                                    end
                                },
                                {
                                    text = "Supprimer du garage",
                                    style = { color = "orange", active = true, icon = "warning" },
                                    cb = function()
                                        if ent and DoesEntityExist(ent) then
                                            DeleteEntity(ent)
                                            spawnedGarageVehicles[v.plate] = nil
                                        end
                                        TriggerServerEvent('sn_Property:deleteStoredVehicle', currentProperty.id, v.plate)
                                        Citizen.Wait(500)
                                        TriggerServerEvent('sn_Property:listStoredVehicles', currentProperty.id)
                                    end
                                },
                                {
                                    text = "Annuler",
                                    style = { color = "red", active = true, icon = "cancel" },
                                    cb = function()
                                        ESX.ShowNotification("~r~Annulé")
                                    end
                                }
                            })
                        end
                    })
                end
            end
        end)

        RageUI.IsVisible(garageSettingsMenu, function()
            if not selectedProperty then return end
            tempGarageEnabled = tempGarageEnabled == nil and ((selectedProperty.isGarage == 1) or (selectedProperty.isGarage == true) or tostring(selectedProperty.isGarage) == '1') or tempGarageEnabled
            tempGarageSlots = tempGarageSlots or (selectedProperty.garageSlots or 0)
            RageUI.Button("Garage activé", nil, {RightLabel = tempGarageEnabled and "~g~Oui" or "~r~Non"}, true, {
                onSelected = function()
                    tempGarageEnabled = not tempGarageEnabled
                end
            })
            RageUI.Button("Nombre de places", nil, {RightLabel = tostring(tempGarageSlots)}, true, {
                onSelected = function()
                    local result = exports["input"]:ShowSync("Places (2,4,6,8,10,12)", true, 2, "small_text")
                    if result then
                        local n = tonumber(result)
                        if n and (n == 2 or n == 4 or n == 6 or n == 8 or n == 10 or n == 12) then
                            tempGarageSlots = n
                        else
                            ESX.ShowNotification("~r~Valeur invalide")
                        end
                    end
                end
            })
            RageUI.Button("Définir l'entrée ici", nil, {RightLabel = tempGarageEntry and "~g~OK" or "~r~Non"}, true, {
                onSelected = function()
                    local p = PlayerPedId()
                    local c = GetEntityCoords(p)
                    local h = GetEntityHeading(p)
                    tempGarageEntry = { x = c.x, y = c.y, z = c.z, h = h }
                end
            })
            RageUI.Button("Définir l'intérieur ici", nil, {RightLabel = tempGarageInterior and "~g~OK" or "~r~Non"}, true, {
                onSelected = function()
                    local p = PlayerPedId()
                    local c = GetEntityCoords(p)
                    local h = GetEntityHeading(p)
                    tempGarageInterior = { x = c.x, y = c.y, z = c.z, h = h }
                end
            })
            RageUI.Button("Définir la sortie intérieure ici", nil, {RightLabel = tempGarageInteriorExit and "~g~OK" or "~r~Non"}, true, {
                onSelected = function()
                    local p = PlayerPedId()
                    local c = GetEntityCoords(p)
                    local h = GetEntityHeading(p)
                    tempGarageInteriorExit = { x = c.x, y = c.y, z = c.z, h = h }
                end
            })
            RageUI.Button("Définir le spawn véhicule ici", nil, {RightLabel = tempGarageVehicleSpawn and "~g~OK" or "~r~Non"}, true, {
                onSelected = function()
                    local p = PlayerPedId()
                    local c = GetEntityCoords(p)
                    local h = GetEntityHeading(p)
                    tempGarageVehicleSpawn = { x = c.x, y = c.y, z = c.z, h = h }
                end
            })
            if (tempGarageSlots or selectedProperty.garageSlots) == 6 then
                RageUI.Button("Configurer positions 6 places", nil, {}, true, {
                    onSelected = function()
                        RageUI.Visible(garageGrid6Menu, true)
                    end
                })
            end
            RageUI.Button("Enregistrer", nil, {}, true, {
                onSelected = function()
                    local e = tempGarageEntry or { x = selectedProperty.garageEntryX, y = selectedProperty.garageEntryY, z = selectedProperty.garageEntryZ, h = selectedProperty.garageEntryH or 0.0 }
                    local i = tempGarageInterior or { x = selectedProperty.garageInteriorX, y = selectedProperty.garageInteriorY, z = selectedProperty.garageInteriorZ, h = selectedProperty.garageInteriorH or 0.0 }
                    local ix = tempGarageInteriorExit or { x = selectedProperty.garageInteriorExitX, y = selectedProperty.garageInteriorExitY, z = selectedProperty.garageInteriorExitZ, h = selectedProperty.garageInteriorExitH or (i.h or 0.0) }
                    local vs = tempGarageVehicleSpawn or { x = selectedProperty.garageVehicleSpawnX, y = selectedProperty.garageVehicleSpawnY, z = selectedProperty.garageVehicleSpawnZ, h = selectedProperty.garageVehicleSpawnH or e.h }
                    TriggerServerEvent('sn_Property:updateGarageSettings', selectedProperty.id, tempGarageEnabled, tempGarageSlots, e.x, e.y, e.z, e.h, i.x, i.y, i.z, i.h, ix.x, ix.y, ix.z, ix.h, vs.x, vs.y, vs.z, vs.h)
                    tempGarageEnabled = nil
                    tempGarageSlots = nil
                    tempGarageEntry = nil
                    tempGarageInterior = nil
                    tempGarageInteriorExit = nil
                    tempGarageVehicleSpawn = nil
                end
            })
        end)

        RageUI.IsVisible(garageGrid6Menu, function()
            if not selectedProperty then return end
            tempGarageGrid6 = tempGarageGrid6 or (selectedProperty.garageGrid6 and json.decode(selectedProperty.garageGrid6) or {})
            for i=1,6 do
                local ok = tempGarageGrid6[i] ~= nil
                RageUI.Button("Définir Slot "..i.." ici", nil, {RightLabel = ok and "~g~OK" or "~r~Non"}, true, {
                    onSelected = function()
                        local p = PlayerPedId()
                        local c = GetEntityCoords(p)
                        local h = GetEntityHeading(p)
                        tempGarageGrid6[i] = { x = c.x, y = c.y, z = c.z, h = h }
                    end
                })
            end
            RageUI.Button("Enregistrer positions 6 places", nil, {}, true, {
                onSelected = function()
                    local payload = json.encode(tempGarageGrid6 or {})
                    TriggerServerEvent('sn_Property:updateGarageGrid6', selectedProperty.id, payload)
                    ESX.ShowNotification("~g~Grille 6 places enregistrée")
                    tempGarageGrid6 = nil
                end
            })
        end)

        Citizen.Wait(sleep)
    end
end)

function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    SetTextScale(0.35, 0.35)
    SetTextFont(0) 
    SetTextProportional(1)
    SetTextEntry("STRING")
    SetTextCentre(1)
    SetTextColour(255, 255, 255, 255) 
    SetTextOutline()  
    DrawText(_x, _y)
end


RegisterNetEvent('sn_Property:updateCurrentProperty')
AddEventHandler('sn_Property:updateCurrentProperty', function(property)
    if currentProperty and currentProperty.id == property.id then
        currentProperty.state = property.state
    end
end)

RegisterNetEvent('sn_Property:updateCurrentPropertyRelog')
AddEventHandler('sn_Property:updateCurrentPropertyRelog', function(property)
    currentProperty = property
end)

RegisterNetEvent('sn_Property:refreshProperties')
AddEventHandler('sn_Property:refreshProperties', function(serverProperties)
    properties = serverProperties
end)



RegisterNetEvent('sn_Property:setRoutingBucket')
AddEventHandler('sn_Property:setRoutingBucket', function(coords)
    if coords then
        SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z)
    end
end)


RegisterNetEvent('sn_Property:updateProperty')
AddEventHandler('sn_Property:updateProperty', function(updatedProperty)
    for i, property in ipairs(properties) do
        if property.id == updatedProperty.id then
            properties[i] = updatedProperty
            if selectedProperty and selectedProperty.id == updatedProperty.id then
                selectedProperty = updatedProperty
            end
            break
        end
    end
end)

RegisterNetEvent('sn_Property:syncProperties')
AddEventHandler('sn_Property:syncProperties', function(serverProperties)
    properties = serverProperties
    TriggerServerEvent('sn_Property:requestMyProperties')
    if selectedProperty then
        for _, property in ipairs(properties) do
            if property.id == selectedProperty.id then
                selectedProperty = property
                break
            end
        end
    end
end)


RegisterNetEvent('sn_Property:toggleBypass')
AddEventHandler('sn_Property:toggleBypass', function(source)
    if not BypassState then
        ESX.ShowNotification("[BYPASS] - Vous avez ~g~activé ~w~le mode Bypass.")
    else 
        ESX.ShowNotification("[BYPASS] - Vous avez ~r~désactivé ~w~le mode Bypass.")
    end
    BypassState = not BypassState
end)


AddEventHandler('playerSpawned', function()
    Citizen.Wait(5000)
    TriggerServerEvent('sn_Property:requestPlayerProperty')
    TriggerServerEvent('sn_Property:requestMyProperties')
end)

RegisterNetEvent('sn_Property:doorbellPrompt')
AddEventHandler('sn_Property:doorbellPrompt', function(propertyId, ringerId, propertyName)
    local label = ('Quelqu un sonne a votre porte [%s]'):format(tostring(propertyName or propertyId))
    PlayDoorbellSound()
    exports['fb_ui']:displayPrompt('Interphone', label, false, {
        {
            text = "Faire entrer",
            style = { color = "green", active = true, icon = "confirm" },
            cb = function()
                TriggerServerEvent('sn_Property:doorbellResponse', propertyId, ringerId, true)
            end
        },
        {
            text = "Refuser",
            style = { color = "red", active = true, icon = "cancel" },
            cb = function()
                TriggerServerEvent('sn_Property:doorbellResponse', propertyId, ringerId, false)
            end
        }
    })
end)

RegisterCommand('sonette', function()
    TriggerEvent('InteractSound_CL:PlayOnOne', 'sonette', 0.6)
end, false)

RegisterCommand('sonettesv', function()
    TriggerServerEvent('InteractSound_SV:PlayOnSource', 'sonette', 0.6)
end, false)

RegisterCommand('sonettedist', function()
    TriggerServerEvent('InteractSound_SV:PlayWithinDistance', 30.0, 'sonette', 0.6)
end, false)

RegisterCommand('bypass', function()
    if ESX.GetPlayerData().group == "admin" then
        RageUI.Visible(mainMenu, not RageUI.Visible(mainMenu))
    end
end)

RegisterNetEvent('sn_Property:garageStoreFailed')
AddEventHandler('sn_Property:garageStoreFailed', function(reason)
    if pendingStore then
        pendingStore = nil
    end
    inGarage = false
    currentGarageBase = nil
    currentGarageOutside = nil
    RageUI.Visible(garageMenu, false)
end)

RegisterNetEvent('sn_Property:syncEnterGarage')
AddEventHandler('sn_Property:syncEnterGarage', function(propertyId, base, outside)
    if not (propertyId and base and base.x and base.y and base.z) then return end
    DoScreenFadeOut(400)
    Citizen.Wait(450)
    SetEntityCoordsNoOffset(PlayerPedId(), base.x, base.y, base.z, false, false, false)
    if base.h then SetEntityHeading(PlayerPedId(), base.h) end
    RequestCollisionAtCoord(base.x, base.y, base.z)
    SetFocusArea(base.x, base.y, base.z, 0.0, 0.0, 0.0)
    local t = GetGameTimer() + 1500
    while not HasCollisionLoadedAroundEntity(PlayerPedId()) and GetGameTimer() < t do
        Citizen.Wait(0)
    end
    DoScreenFadeIn(400)
    currentProperty = GetPropertyById(propertyId) or currentProperty or selectedProperty
    if currentProperty and currentProperty.garageSlots then
        if currentProperty.garageSlots >= 12 then
            RequestIpl('imp_dt1_02_cargarage_a')
        elseif currentProperty.garageSlots >= 10 then
            RequestIpl('xm3_garage_fix')
        elseif currentProperty.garageSlots >= 6 and currentProperty.garageSlots < 8 then
            RequestIpl('sf_int_placement_sec_interior_2_dlc_garage_sec_milo_')
        end
    end
    inGarage = true
    currentGarageBase = base
    currentGarageOutside = outside
    if currentProperty and currentProperty.garageInteriorExitX and currentProperty.garageInteriorExitY and currentProperty.garageInteriorExitZ then
        currentGarageExitBase = { x = currentProperty.garageInteriorExitX, y = currentProperty.garageInteriorExitY, z = currentProperty.garageInteriorExitZ, h = currentProperty.garageInteriorExitH or base.h }
    else
        currentGarageExitBase = nil
    end
    TriggerServerEvent('sn_Property:enterGarage', propertyId, { x = base.x, y = base.y, z = base.z })
    TriggerServerEvent('sn_Property:listStoredVehicles', propertyId)
    TriggerServerEvent('sn_Property:spawnInteriorVehicles', propertyId, { x = base.x, y = base.y, z = base.z, h = base.h or 0.0 })
    Citizen.CreateThread(function()
        Citizen.Wait(2000)
        ClearFocus()
    end)
end)
