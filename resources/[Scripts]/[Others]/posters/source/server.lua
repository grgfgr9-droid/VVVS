local RegisteredPosters = {}

local function loadPostersFromFile()
  local data = LoadResourceFile(GetCurrentResourceName(), POSTERS.FILES.DATA_FILE) or "[]"
  local ok, decoded = pcall(json.decode, data)
  if ok and type(decoded) == "table" then
    RegisteredPosters = decoded
  else
    RegisteredPosters = {}
  end
end

local function savePostersToFile()
  SaveResourceFile(GetCurrentResourceName(), POSTERS.FILES.DATA_FILE, json.encode(RegisteredPosters), -1)
end

-- Charger depuis le fichier au démarrage
loadPostersFromFile()

RegisterNetEvent(POSTERS.EVENTS.ADD_NEW_IMAGE, function(data)
    local _source = source
    RegisteredPosters[#RegisteredPosters+1] = data
    savePostersToFile()
    TriggerClientEvent(POSTERS.EVENTS.CLIENT_SEND_ADDED_IMAGE, -1, data)
end)

RegisterNetEvent(POSTERS.EVENTS.DELETE_IMAGE, function(id, isOwner)
    if not isOwner then
        return
    end
    for k,v in pairs(RegisteredPosters) do
        if v.id == id then
            table.remove(RegisteredPosters, k)
            savePostersToFile()
            TriggerClientEvent(POSTERS.EVENTS.CLIENT_DELETE_IMAGE, -1, id)
        end
    end
end)

-- Listing complet pour les clients
RegisterNetEvent(POSTERS.EVENTS.REQUEST_ALL, function()
    local _source = source
    TriggerClientEvent(POSTERS.EVENTS.CLIENT_SEND_ALL, _source, RegisteredPosters)
end)

-- Utilisation d'un item pour ouvrir la suppression
RegisterNetEvent(POSTERS.EVENTS.USE_REMOVER_ITEM, function()
    local _source = source
    TriggerClientEvent(POSTERS.EVENTS.REMOVE_POSTER, _source)
end)

-- (Commande retirée, remplacée par l'item utilisable)
-- RegisterCommand("removeposter", function(source, args, raw)
--     TriggerClientEvent(POSTERS.EVENTS.REMOVE_POSTER, source)
-- end)

-- Export ox_inventory: utiliser l'item pour lancer la suppression
exports('usePosterRemover', function(event, item, inventory, slot, data)
    -- Déterminer le joueur qui utilise l'item
    local player = inventory and type(inventory.id) == 'number' and inventory.id or nil
    if not player and inventory and type(inventory.owner) == 'number' then
        player = inventory.owner
    end

    -- Déclencher le mode suppression pour les deux événements
    if event == 'usingItem' or event == 'usedItem' then
        if player then
            TriggerClientEvent(POSTERS.EVENTS.REMOVE_POSTER, player)
        end
    end
end)