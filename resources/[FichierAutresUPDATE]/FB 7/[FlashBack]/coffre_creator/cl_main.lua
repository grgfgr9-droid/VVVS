local ActivePoints = {}

local function CreateChestPoint(v)
    -- Si un point existe déjà pour ce coffre, on le supprime d'abord pour éviter les doublons lors d'un update
    if ActivePoints[v.Name] then
        ActivePoints[v.Name]:remove()
        ActivePoints[v.Name] = nil
    end

    local point = lib.points.new({
        coords = v.Coords,
        distance = 3,
        
        nearby = function(self)
            -- Marker
            DrawMarker(6, v.Coords.x, v.Coords.y, v.Coords.z - 1.0, -- ↙️ Z -1.0 pour bien coller au sol
            0.0, 0.0, 0.0, 
            270.0, 0.0, 0.0, 
            0.5, 0.5, 0.5, 
            v.MarkerColor.R, v.MarkerColor.G, v.MarkerColor.B, 150, 
            false, true, 2, false, false, false, false)


            if self.currentDistance < 2 then
                -- Texte natif GTA style
                BeginTextCommandDisplayHelp("STRING")
                AddTextComponentSubstringPlayerName("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le coffre : " .. v.Label)
                EndTextCommandDisplayHelp(0, false, false, -1)

                if IsControlJustReleased(0, 38) then -- Touche E
                    local hasItem = true
                    local hasJob = true

                    if v.Item.ItemRequis then
                        local count = exports.ox_inventory:Search('count', v.Item.ItemName)
                        hasItem = count and count > 0
                        -- Debug
                        if not hasItem then print("Manque item: " .. tostring(v.Item.ItemName)) end
                    end

                    if v.Job.JobRequis then
                        hasJob = ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name == v.Job.JobName
                        -- Debug
                        if not hasJob then 
                            local myJob = ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name or "Aucun"
                            print("Manque job: " .. tostring(v.Job.JobName) .. " | Mon job: " .. myJob) 
                        end
                    end

                    if hasItem and hasJob then
                        exports.ox_inventory:openInventory('stash', { id = v.Name })
                    else
                        exports['fb_ui']:addNotification(nil, nil, nil, "Erreur", "Action impossible...", 5000)
                    end
                end
            end
        end
    })
    
    ActivePoints[v.Name] = point
end

for k, v in ipairs(Config.Chest) do
    -- Les coffres config sont statiques, mais on peut utiliser la même logique si on leur donne un ID unique ou on laisse tel quel
    -- Ici on garde la fonction CreateChestPoint qui gère ActivePoints
    -- Si Config.Chest n'a pas de Name unique garanti, ça peut être problématique pour la clé ActivePoints.
    -- On va supposer que v.Name est unique.
    CreateChestPoint(v)
end

-- Demander la sync au démarrage du script (pour le restart)
Citizen.CreateThread(function()
    TriggerServerEvent('coffre_creator:requestSync')
end)

RegisterNetEvent('coffre_creator:syncChest', function(data)
    CreateChestPoint(data)
end)

RegisterNetEvent('coffre_creator:syncRemoveChest', function(chestName)
    if ActivePoints[chestName] then
        ActivePoints[chestName]:remove()
        ActivePoints[chestName] = nil
    end
end)

RegisterNetEvent('coffre_creator:syncAllChests', function(chests)
    print("Réception de " .. #chests .. " coffres dynamiques.")
    for _, v in pairs(chests) do
        CreateChestPoint(v)
    end
end)
