local ESX = exports.es_extended:getSharedObject()
local labPoints = {}

-- Function to update local points
local function updateLabPoints(points)
    labPoints = points or {}
end

-- Listen for server updates
RegisterNetEvent("nz:scientifique:updateDataPoints", function(points)
    updateLabPoints(points)
end)

-- Initial fetch of points
Citizen.CreateThread(function()
    while not ESX do
        Citizen.Wait(100)
        ESX = exports.es_extended:getSharedObject()
    end

    ESX.TriggerServerCallback("nz:scientifique:getAllPoints", function(points)
        updateLabPoints(points)
    end)
end)

-- Main interaction loop
Citizen.CreateThread(function()
    while true do
        local wait = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        for _, point in ipairs(labPoints) do
            if point.pos then
                local pointCoords = vector3(point.pos.x, point.pos.y, point.pos.z)
                local distance = #(playerCoords - pointCoords)

                if distance <= 10.0 then
                    wait = 0
                    DrawMarker(23, pointCoords.x, pointCoords.y, pointCoords.z - 0.93, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 3, 0, 138, 150, false, true, 2, nil, nil, false)

                    if distance <= 1.5 then
                        if config.showHelpNotification then
                            BeginTextCommandDisplayHelp("STRING")
                            AddTextComponentSubstringPlayerName("Appuyez sur ~INPUT_CONTEXT~ pour accéder au laboratoire")
                            EndTextCommandDisplayHelp(0, false, false, -1)
                        end

                        if IsControlJustReleased(0, config.interactionKey) then
                            TriggerEvent("nz:scientifique:openLab")
                        end
                    end
                end
            end
        end
        Citizen.Wait(wait)
    end
end)
