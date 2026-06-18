local ESX = exports['es_extended']:getSharedObject()

-- Menu Definition
RMenu.Add('housebuilder', 'main', RageUI.CreateMenu("House Builder", "Création de braquage"))
RMenu.Add('housebuilder', 'interiors', RageUI.CreateSubMenu(RMenu:Get('housebuilder', 'main'), "Intérieurs", "Choisir un intérieur"))

-- State
local builderOpen = false
local currentData = {
    coords = nil,
    interior = nil,
    difficulty = 'easy',
    locked = true
}

local difficulties = {'easy', 'medium', 'hard'}
local interiorKeys = {}

-- Helper to refresh interior keys
local function RefreshInteriors()
    interiorKeys = {}
    for k, v in pairs(Config.Interiors) do
        table.insert(interiorKeys, k)
    end
end

-- Command
RegisterCommand('housebuilder', function()
    -- Check permissions or just open. Server side handles security on save.
    builderOpen = not builderOpen
    if builderOpen then
        RefreshInteriors()
        RageUI.Visible(RMenu:Get('housebuilder', 'main'), true)
        currentData.coords = GetEntityCoords(PlayerPedId())
        if #interiorKeys > 0 then currentData.interior = interiorKeys[1] end
    else
        RageUI.CloseAll()
    end
end)

-- Menu Loop
CreateThread(function()
    while true do
        if builderOpen then
            RageUI.IsVisible(RMenu:Get('housebuilder', 'main'), function()
                
                -- Coords
                local coordsLabel = currentData.coords and string.format("~g~%.2f, %.2f, %.2f", currentData.coords.x, currentData.coords.y, currentData.coords.z) or "~r~Non défini"
                RageUI.Button("Position de l'entrée", "Prendre votre position actuelle", {RightLabel = coordsLabel}, true, {
                    onSelected = function()
                        currentData.coords = GetEntityCoords(PlayerPedId())
                    end
                })

                -- Interior
                local intLabel = currentData.interior or "~r~Non défini"
                RageUI.Button("Type d'intérieur", "Choisir l'intérieur", {RightLabel = intLabel}, true, {
                    onSelected = function()
                        -- Open submenu
                    end
                }, RMenu:Get('housebuilder', 'interiors'))

                -- Difficulty
                RageUI.List("Difficulté", difficulties, (currentData.difficulty == 'easy' and 1 or (currentData.difficulty == 'medium' and 2 or 3)), "Difficulté du crochetage", {}, true, {
                    onListChange = function(Index, Item)
                        currentData.difficulty = Item
                    end
                })

                -- Save
                RageUI.Button("~g~Sauvegarder la maison", "Créer le braquage", {}, currentData.coords ~= nil and currentData.interior ~= nil, {
                    onSelected = function()
                        TriggerServerEvent('Exost_HouseRobbery:addHouse', currentData)
                        builderOpen = false
                        RageUI.CloseAll()
                    end
                })

            end)

            RageUI.IsVisible(RMenu:Get('housebuilder', 'interiors'), function()
                for _, intName in ipairs(interiorKeys) do
                    RageUI.Button(intName, nil, {RightLabel = (currentData.interior == intName and "~g~Sélectionné" or "")}, true, {
                        onSelected = function()
                            currentData.interior = intName
                            RageUI.GoBack()
                        end
                    })
                end
            end)
        end
        Wait(0)
    end
end)
