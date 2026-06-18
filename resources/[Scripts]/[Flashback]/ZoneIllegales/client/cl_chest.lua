ESX = exports['es_extended']:getSharedObject()

local stashes = {}
local isInMarker = false
local currentStash = nil

-- Récupère les stashes depuis le serveur
RegisterNetEvent("stash:sendStashes")
AddEventHandler("stash:sendStashes", function(data)
    stashes = data
end)

Citizen.CreateThread(function()
    TriggerServerEvent("stash:requestStashes")
end)

-- Dessine les markers et vérifie si le joueur est dedans
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        isInMarker = false
        currentStash = nil

        for _, stash in ipairs(stashes) do

            local distance = #(playerCoords - vector3(stash.x, stash.y, stash.z))


            if distance < 10 then
                DrawMarker(23, stash.x, stash.y, stash.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.7, 0.7, 0.7, 255, 0, 0, 150, false, false, 2, false, nil, nil, false)
            end

            
            if distance < 1.5 then
                isInMarker = true
                currentStash = stash
            end
        end

        if isInMarker then
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le coffre")
            if IsControlJustPressed(0, 51) then
                ESX.TriggerServerCallback('Exost:server:CanAccessStash', function(canAccess)
                    if canAccess then
                        OpenStash(currentStash)
                    else
                        ESX.ShowNotification("~r~Vous n'avez pas accès à ce coffre.")
                    end
                end, currentStash.id)
            end
        end
    end
end)

function OpenStash(stash)
    local stashName = 'GroupStash-' .. stash.id
    local StashOpen = exports.ox_inventory:openInventory('stash', stashName)

    if not StashOpen then
        TriggerServerEvent('Exost:server:CreateStash', stash.id, stash.weight, stash.slots)
        Citizen.Wait(500)
        local StashOpen2 = exports.ox_inventory:openInventory('stash', stashName)

        if not StashOpen2 then
            ESX.ShowNotification("~r~ERREUR : Le coffre ne s'est pas créé.")
        end
    end
end

