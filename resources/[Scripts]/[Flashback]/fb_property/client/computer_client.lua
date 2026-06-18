ESX = exports['es_extended']:getSharedObject()

local computerCoords = vector3(Config.ComputerCoords.x, Config.ComputerCoords.y, Config.ComputerCoords.z)

local computerClientCoords = vector3(Config.ComputerClientCoords.x, Config.ComputerClientCoords.y, Config.ComputerClientCoords.z)


local isInMarker = false
local properties = {}
local blips = {}

local ComputerMenu = RageUI.CreateMenu("Ordinateur", "Ordinateur central")
local IplsVisite = RageUI.CreateSubMenu(ComputerMenu, "Visite", "Liste des propriétés")
local EmployeeMenu = RageUI.CreateSubMenu(ComputerMenu, "Employés", "Liste des employés")
local ManageEmployeeMenu = RageUI.CreateSubMenu(EmployeeMenu, "Gestion", "Choisissez une action")
local SelectedEmployee = nil
local Employees = {}

local ComputerMenuClient = RageUI.CreateMenu("Ordinateur", "Ordinateur central")
local IplsVisiteClient = RageUI.CreateSubMenu(ComputerMenuClient, "Visite", "Liste des propriétés")

local isVisiting = false

local ipls = {
    { name = "~b~Ammunation",              ipl = "ammunation_empty",           coords = { x = -3458.367, y = 7505.951, z = 1559.768 },    storage = { x = -3456.79, y = 7513.06, z = 1559.768 }, cam = { x = -3453.77, y = 7516.335, z = 1559.768, heading = 135.5829 }, isGarage = true },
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
    { name = "~g~Local (Tableau)",  ipl = "large_weapons_warehouse",    coords = { x = -3489.054, y = 7583.414, z = 1556.724 },    storage = { x = -3528.976, y = 7585.031, z = 1556.724 }, cam = { x = -3488.425, y = 7578.096, z = 1556.722, heading = 60.40201 }, isGarage = false },
    { name = "~b~Local 2 Place",              ipl = "test", coords = { x = 172.78, y = -1008.41, z = -99.0},    storage = { x = -3456.79, y = 7513.06, z = 1559.768 }, cam = { x = -3453.77, y = 7516.335, z = 1559.768, heading = 135.5829 }, isGarage = true },
    { name = "~b~Local ??",              ipl = "test", coords = { x = 8.57, y = -1399.93, z = -74.0},    storage = { x = -3456.79, y = 7513.06, z = 1559.768 }, cam = { x = -3453.77, y = 7516.335, z = 1559.768, heading = 135.5829 }, isGarage = true },
    { name = "~b~Local Or",              ipl = "test", coords = { x = -422.44, y = 2064.83, z = 118.86},    storage = { x = -3456.79, y = 7513.06, z = 1559.768 }, cam = { x = -3453.77, y = 7516.335, z = 1559.768, heading = 135.5829 }, isGarage = true },
    { name = "~b~Local Or 2",              ipl = "test", coords = { x = 4990.89, y = -5733.82, z = 13.84},    storage = { x = -3456.79, y = 7513.06, z = 1559.768 }, cam = { x = -3453.77, y = 7516.335, z = 1559.768, heading = 135.5829 }, isGarage = true },
    
}

function RefreshEmployees()
    ESX.TriggerServerCallback("sn_Property:getJobEmployees", function(result)
        Employees = result
    end, Config.JobName)
end

Citizen.CreateThread(function()
    while true do
        local sleep = 3000
        local playerCoords = GetEntityCoords(PlayerPedId())
        local distance = #(playerCoords - computerCoords)

        if distance < 50.0 then
            sleep = 150
            if distance < 10.0 then
                sleep = 1
                DrawMarker(23, computerCoords.x, computerCoords.y, computerCoords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 255, 255, 150, false, true, 2, nil, nil, false)
                if distance < 1.5 then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder à l'ordinateur d'agent immobilier")
                    if IsControlJustReleased(0, 38) then
                        if ESX.GetPlayerData().job.name == Config.JobName then
                            OpenComputerMenu()
                        else 
                            ESX.ShowNotification("Vous ~r~n'êtes pas~w~ agent immobilier")
                        end
                    end
                    isInMarker = true
                else
                    isInMarker = false
                end
            else
                isInMarker = false
            end
        else
            isInMarker = false
        end
        Citizen.Wait(sleep)
    end
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 3000
        local playerCoords = GetEntityCoords(PlayerPedId())
        local distance = #(playerCoords - computerClientCoords)

        if distance < 50.0 then
            sleep = 150
            if distance < 10.0 then
                sleep = 1
                DrawMarker(23, computerClientCoords.x, computerClientCoords.y, computerClientCoords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 255, 255, 255, 150, false, true, 2, nil, nil, false)
                if distance < 1.5 then
                    ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder à l'ordinateur des visites")
                    if IsControlJustReleased(0, 38) then
                        RageUI.Visible(ComputerMenuClient, not RageUI.Visible(ComputerMenuClient))
                    end
                    isInMarker = true
                else
                    isInMarker = false
                end
            else
                isInMarker = false
            end
        else
            isInMarker = false
        end
        Citizen.Wait(sleep)
    end
end)

function OpenComputerMenu()
    RageUI.Visible(ComputerMenu, true)
    ESX.TriggerServerCallback('sn_Property:getProperties', function(propertiesData)
        properties = propertiesData
    end)
end

Citizen.CreateThread(function()
    local allBlipsVisible = false
    
    while true do
        local visible = RageUI.Visible(ComputerMenu) or RageUI.Visible(IplsVisite) or RageUI.Visible(EmployeeMenu) or RageUI.Visible(ManageEmployeeMenu)
        local sleep = visible and 1 or 400
        RageUI.IsVisible(ComputerMenu, function()

            RageUI.Separator(' Carte des Propriétés ')

            RageUI.Checkbox("Afficher toutes les propriétés sur le radar", nil, allBlipsVisible, {}, {
                onChecked = function()
                    allBlipsVisible = true
                    for _, property in ipairs(properties) do
                        if not blips[property.name] then
                            local blip = AddBlipForCoord(property.posX, property.posY, property.posZ)
                            SetBlipSprite(blip, 40)
                            SetBlipDisplay(blip, 4)
                            SetBlipScale(blip, 0.6)
                            SetBlipColour(blip, 3)
                            SetBlipAsShortRange(blip, true)
                            BeginTextCommandSetBlipName("STRING")
                            AddTextComponentString("." .. property.name)
                            EndTextCommandSetBlipName(blip)
                            blips[property.name] = blip
                        end
                    end
                end,
                onUnChecked = function()
                    allBlipsVisible = false
                    for _, blip in pairs(blips) do
                        RemoveBlip(blip)
                    end
                    blips = {}
                end
            })

            RageUI.Separator(' Propriétés ')

            RageUI.Button('Visiter une propriété', nil, {}, true, {}, IplsVisite)

            if ESX.GetPlayerData().job.name == Config.JobName and ESX.GetPlayerData().job.grade_name == Config.HigherRank then
                RageUI.Separator("~y~Actions Patron~s~")

                RageUI.Button("Gérer les employés", nil, {}, true, {
                    onSelected = function()
                        RefreshEmployees()
                    end
                }, EmployeeMenu)

            end
        end)

        RageUI.IsVisible(IplsVisite, function()

            RageUI.Separator(' Liste des propriétés ')

            for _, ipl in pairs(ipls) do
                RageUI.Button(ipl.name, nil, {}, true, {
                    onSelected = function()
                        if isVisiting then
                            ESX.ShowNotification("~r~Vous êtes déjà en visite !")
                            return
                        end
            
                        exports['fb_ui']:displayPrompt("Visite", "Visiter "..(ipl.name or "la propriété").." ?", false, {
                            {
                                text = 'Visiter',
                                style = { color = 'green', active = true, icon = 'confirm' },
                                cb = function()
                                    local playerPed = PlayerPedId()
                                    local initialCoords = GetEntityCoords(playerPed) 
                                    isVisiting = true 
                        
                                    -- Téléporte le joueur
                                    SetEntityCoords(playerPed, ipl.coords.x, ipl.coords.y, ipl.coords.z)
                                    ESX.ShowNotification("Vous avez ~g~30 secondes~s~ pour visiter. ~n~~y~Appuyez sur [E] pour annuler la visite.")
                        
                                    Citizen.CreateThread(function()
                                        while true do 
                                            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour annuler la visite")
                                            if IsControlJustReleased(0, 51) then 
                                                ESX.ShowNotification("~r~Fin de la visite anticipée~s~, retour à la position initiale.")
                                                SetEntityCoords(playerPed, initialCoords.x, initialCoords.y, initialCoords.z)
                                                isVisiting = false
                                                return
                                            end
                                            Wait(50)
                                        end
                                    end)
            
            
                                    Citizen.CreateThread(function()
                                        local timer = 30000 
                                        while isVisiting and timer > 0 do
                                            Citizen.Wait(50)
                                            Citizen.Wait(3000)
                                            timer = timer - 1000
                                        end
                        
                                        if isVisiting then
                                            SetEntityCoords(playerPed, initialCoords.x, initialCoords.y, initialCoords.z)
                                            ESX.ShowNotification("~r~Fin de la visite~s~, retour à la position initiale.")
                                            isVisiting = false
                                        end
                                    end)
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
            end
            
        end)

        if RageUI.Visible(EmployeeMenu) then
            RageUI.IsVisible(EmployeeMenu, function()

                RageUI.Separator(' Liste des employés ')

                for _, employee in pairs(Employees) do
                    RageUI.Button(employee.name .. " - " .. employee.gradeLabel, nil, {}, true, {
                        onSelected = function()
                            SelectedEmployee = employee
                        end
                    }, ManageEmployeeMenu)
                end
            end)
        end

        RageUI.IsVisible(ManageEmployeeMenu, function()

            RageUI.Separator(' Gestion de l\'employé')

            RageUI.Button("Promouvoir", nil, {}, true, {
                onSelected = function()
                    exports['fb_ui']:displayPrompt("Employé", "Promouvoir "..(SelectedEmployee and SelectedEmployee.name or "l'employé").." ?", false, {
                        {
                            text = 'Promouvoir',
                            style = { color = 'green', active = true, icon = 'confirm' },
                            cb = function()
                                TriggerServerEvent("sn_Property:promote", SelectedEmployee.identifier)
                                RefreshEmployees()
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

            RageUI.Button("Retrograder", nil, {}, true, {
                onSelected = function()
                    exports['fb_ui']:displayPrompt("Employé", "Rétrograder "..(SelectedEmployee and SelectedEmployee.name or "l'employé").." ?", false, {
                        {
                            text = 'Rétrograder',
                            style = { color = 'green', active = true, icon = 'confirm' },
                            cb = function()
                                TriggerServerEvent("sn_Property:demote", SelectedEmployee.identifier)
                                RefreshEmployees()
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

            RageUI.Button("Licencier", "~r~Attention, action irréversible !", {}, true, {
                onSelected = function()
                    exports['fb_ui']:displayPrompt("Employé", "Licencier "..(SelectedEmployee and SelectedEmployee.name or "l'employé").." ?", false, {
                        {
                            text = 'Licencier',
                            style = { color = 'green', active = true, icon = 'kick' },
                            cb = function()
                                TriggerServerEvent("sn_Property:fire", SelectedEmployee.identifier)
                                RefreshEmployees()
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

            RageUI.Separator(' Informations de l\'employé')

            RageUI.Button("Dernière connexion : " .. (SelectedEmployee and SelectedEmployee.lastSeen or "Inconnu"), nil, {}, false)
        end)

        Citizen.Wait(sleep)
    end
end)



Citizen.CreateThread(function()

    while true do
        local visible = RageUI.Visible(ComputerMenuClient) or RageUI.Visible(IplsVisiteClient)
        local sleep = visible and 1 or 400
        RageUI.IsVisible(ComputerMenuClient, function()

            RageUI.Separator(' Propriétés ')

            RageUI.Button('Visiter une propriété', nil, {}, true, {}, IplsVisiteClient)

        end)

        RageUI.IsVisible(IplsVisiteClient, function()

            RageUI.Separator(' Liste des propriétés ')

            for _, ipl in pairs(ipls) do
                RageUI.Button(ipl.name, nil, {}, true, {
                    onSelected = function()
                        if isVisiting then
                            ESX.ShowNotification("~r~Vous êtes déjà en visite !")
                            return
                        end
            
                        local playerPed = PlayerPedId()
                        local initialCoords = GetEntityCoords(playerPed) 
                        isVisiting = true 
            
                        -- Téléporte le joueur
                        SetEntityCoords(playerPed, ipl.coords.x, ipl.coords.y, ipl.coords.z)
                        ESX.ShowNotification("Vous avez ~g~30 secondes~s~ pour visiter. ~n~~y~Appuyez sur [E] pour annuler la visite.")
            
                        Citizen.CreateThread(function()
                            while true do 
                                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour annuler la visite")
                                if IsControlJustReleased(0, 51) then 
                                    ESX.ShowNotification("~r~Fin de la visite anticipée~s~, retour à la position initiale.")
                                    SetEntityCoords(playerPed, initialCoords.x, initialCoords.y, initialCoords.z)
                                    isVisiting = false
                                    return
                                end
                                Wait(50)
                            end
                        end)


                        Citizen.CreateThread(function()
                            local timer = 30000 
                            while isVisiting and timer > 0 do
                                Citizen.Wait(50)
                                Citizen.Wait(3000)
                                timer = timer - 1000
                            end
            
                            if isVisiting then
                                SetEntityCoords(playerPed, initialCoords.x, initialCoords.y, initialCoords.z)
                                ESX.ShowNotification("~r~Fin de la visite~s~, retour à la position initiale.")
                                isVisiting = false
                            end
                        end)
                    end
                })
            end
            
        end)

        Citizen.Wait(sleep)
    end
end)

