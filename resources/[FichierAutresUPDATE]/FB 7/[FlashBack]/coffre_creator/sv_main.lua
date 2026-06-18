local DynamicChests = {}

local function LoadData()
    local loadFile = LoadResourceFile(GetCurrentResourceName(), "data.json")
    if loadFile then
        local data = json.decode(loadFile)
        if data then
            DynamicChests = data
            for _, v in pairs(DynamicChests) do
                exports.ox_inventory:RegisterStash(v.Name, v.Label, v.Slots, v.Poid, v.Personnel)
            end
            print("^2[Coffre Creator] ^7" .. #DynamicChests .. " coffres dynamiques chargés.")
        end
    else
        SaveResourceFile(GetCurrentResourceName(), "data.json", "[]", -1)
    end
end

-- Chargement au démarrage
Citizen.CreateThread(function()
    LoadData()
    for k,v in ipairs(Config.Chest) do
        exports.ox_inventory:RegisterStash(v.Name, v.Label, v.Slots, v.Poid, v.Personnel)
    end
end)

RegisterNetEvent('coffre_creator:saveChest', function(data)
    local source = source
    -- Simple validation
    if not data.Name or not data.Coords then return end

    table.insert(DynamicChests, data)
    SaveResourceFile(GetCurrentResourceName(), "data.json", json.encode(DynamicChests, {indent=true}), -1)
    
    -- Enregistrer côté serveur
    exports.ox_inventory:RegisterStash(data.Name, data.Label, data.Slots, data.Poid, data.Personnel)
    
    -- Sync avec tous les clients
    TriggerClientEvent('coffre_creator:syncChest', -1, data)
    TriggerClientEvent('ox_lib:notify', source, {type = 'success', description = 'Coffre créé avec succès !'})
end)

RegisterNetEvent('coffre_creator:updateChest', function(data)
    local source = source
    if not data.Name then return end

    local found = false
    for k, v in ipairs(DynamicChests) do
        if v.Name == data.Name then
            DynamicChests[k] = data
            found = true
            break
        end
    end

    if found then
        SaveResourceFile(GetCurrentResourceName(), "data.json", json.encode(DynamicChests, {indent=true}), -1)
        
        -- Mettre à jour ox_inventory (si possible, sinon on ré-enregistre)
        -- Ox inventory permet de ré-enregistrer pour écraser
        exports.ox_inventory:RegisterStash(data.Name, data.Label, data.Slots, data.Poid, data.Personnel)

        -- Sync update (on renvoie tout le data, le client recréera le point)
        TriggerClientEvent('coffre_creator:syncChest', -1, data)
        TriggerClientEvent('ox_lib:notify', source, {type = 'success', description = 'Coffre mis à jour !'})
    end
end)

RegisterNetEvent('coffre_creator:deleteChest', function(chestName)
    local source = source
    local foundIndex = nil
    
    for k, v in ipairs(DynamicChests) do
        if v.Name == chestName then
            foundIndex = k
            break
        end
    end

    if foundIndex then
        table.remove(DynamicChests, foundIndex)
        SaveResourceFile(GetCurrentResourceName(), "data.json", json.encode(DynamicChests, {indent=true}), -1)
        
        -- On ne peut pas "unregister" un stash ox_inventory dynamiquement via export simple, 
        -- mais ce n'est pas grave, il ne sera juste plus accessible via le point.
        
        TriggerClientEvent('coffre_creator:syncRemoveChest', -1, chestName)
        TriggerClientEvent('ox_lib:notify', source, {type = 'success', description = 'Coffre supprimé !'})
    end
end)

-- Envoyer les coffres dynamiques aux joueurs qui se connectent (ou restart)
RegisterNetEvent('esx:playerLoaded', function(player, xPlayer, isNew)
    TriggerClientEvent('coffre_creator:syncAllChests', player, DynamicChests)
end)

RegisterNetEvent('coffre_creator:requestSync', function()
    local source = source
    TriggerClientEvent('coffre_creator:syncAllChests', source, DynamicChests)
end)

-- Commande admin pour ouvrir le menu
ESX.RegisterCommand('createcoffre', 'admin', function(xPlayer, args, showError)
    xPlayer.triggerEvent('coffre_creator:openMenu')
end, true, {help = "Créer un coffre (Admin)", validate = true})
