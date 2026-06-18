local storage = 'data.json'
local server_data = {}

get = function(key)
    return server_data[key]
end

load  = function()
    local data = LoadResourceFile(GetCurrentResourceName(), storage)
    if data then
        server_data = json.decode(data)
    end
end

set = function(key, value)
    server_data[key] = value
    SaveResourceFile(GetCurrentResourceName(), storage, json.encode(server_data, { indent = true }), -1)
    save()
end

save = function()
    SaveResourceFile(GetCurrentResourceName(), storage, json.encode(server_data, { indent = true }), -1)
end

load()






--@Author: GunWare
--@Project: OfflineSync

--- Server_player structure
---@class Server_player
---@field identifier string
---@field skin table
---@field coords table
---@field isCarried boolean

--- Table contenant les chaînes de caractères pour la traduction
local Lang = {
    err_invalid_identifier = "Erreur: 'identifier' doit être une chaîne de caractères non vide",
    err_invalid_coords = "Erreur: 'coords' doit être une table contenant les coordonnées x, y, et z",
    err_unsupported_framework = "Framework non supporté: ",
    err_sync_carry = "Erreur lors de l'appel à 'off:sync.carryPed:client': ",
    notif_already_carried = "La personne est déjà portée",
    notif_not_carried = "La personne n'est pas portée",
    err_mysql_result = "Erreur: Résultat MySQL inattendu.",
    err_missing_identifier = "Erreur: 'identifier' manquant ou invalide dans la base de données.",
    err_mysql_query = "Erreur lors de l'exécution de la requête MySQL: ",
    err_player_load = "Erreur: xPlayer ou son identifier est invalide lors du chargement du joueur",
    err_player_drop = "Erreur: xPlayer ou son identifier est invalide lors de la déconnexion du joueur",
    err_mysql_user_not_found = "Erreur: Aucun utilisateur trouvé avec l'identifiant ",
}

--- serverSync table associant les identifiants à des valeurs booléennes
---@type table<string, boolean>
local serverSync = {}

--- Tableau pour stocker les joueurs
---@type table<string, Server_player>
local Server_player = {}

--- Met à jour les coordonnées dans la base de données.
---@param identifier string L'identifiant du joueur
---@param coords table Les nouvelles coordonnées du joueur
local function UpdateDataBaseCoords(identifier, coords)
    assert(type(identifier) == "string" and identifier ~= "", Lang.err_invalid_identifier)
    assert(type(coords) == "table" and coords.x and coords.y and coords.z, Lang.err_invalid_coords)

    if config.framework == "esx" then
        MySQL.Async.execute('UPDATE users SET position = @position WHERE identifier = @identifier', {
            ['@position'] = json.encode(coords),
            ['@identifier'] = identifier
        })
    elseif config.framework == "qbus" then
        exports.oxmysql:execute('UPDATE players SET position = @position WHERE citizenid = @identifier', {
            ['@position'] = json.encode(coords),
            ['@identifier'] = identifier
        })
    else
        error(Lang.err_unsupported_framework .. tostring(config.framework))
    end
end

--- Synchronise le portage d'un joueur.
---@param source number Le source de l'événement
---@param identifier string L'identifiant du joueur
local function SyncCarryPed(source, identifier)
    assert(type(identifier) == "string" and identifier ~= "", Lang.err_invalid_identifier)

    if not serverSync[identifier] then
        local success, err = pcall(function()
            serverSync[identifier] = true
            TriggerClientEvent("off:sync.carryPed:client", source, identifier)
        end)
        if not success then
            print(Lang.err_sync_carry .. tostring(err))
        end
        return
    end

    TriggerClientEvent("off:notif", source, Lang.notif_already_carried)
end

--- Arrête le portage d'un joueur.
---@param source number Le source de l'événement
---@param identifier string L'identifiant du joueur
---@param coords table Les coordonnées actuelles du joueur
local function StopCarryPed(source, identifier, coords)
    assert(type(identifier) == "string" and identifier ~= "", Lang.err_invalid_identifier)
    assert(type(coords) == "table" and coords.x and coords.y and coords.z, Lang.err_invalid_coords)

    if serverSync[identifier] then
        local success, err = pcall(function()
            serverSync[identifier] = false
            TriggerClientEvent("off:sync.stopCarryPed", -1, identifier, coords)
            UpdateDataBaseCoords(identifier, coords)
        end)

        if not success then
            print(Lang.err_sync_carry .. tostring(err))
        end

        return
    end

    TriggerClientEvent("off:notif", source, Lang.notif_not_carried)
end

RegisterNetEvent("off:sync.carryPed")
AddEventHandler("off:sync.carryPed", function(identifier)
    local source = source
    SyncCarryPed(source, identifier)
end)

RegisterNetEvent("off:sync.stopCarryPed")
AddEventHandler("off:sync.stopCarryPed", function(identifier, coords)
    StopCarryPed(source, identifier, coords)
end)

if config.framework == "esx" then

    --- Récupère les joueurs hors ligne depuis la base de données.
    ---@param source number
    ---@param cb function
    local function GetPlayerOffline(source, cb)
        local data = {}

        local success, err = pcall(function()
            MySQL.Async.fetchAll('SELECT * FROM users', {}, function(result)
                if type(result) == "table" then
                    for i = 1, #result do
                        local identifier = result[i].identifier
                        if not identifier or type(identifier) ~= "string" then
                            print(Lang.err_missing_identifier)
                        elseif Server_player[identifier] == nil or Server_player[identifier] == false then
                            Server_player[identifier] = false
                            if not get("offline:entity::"..tostring(identifier)) and whitelistplayer[identifier] then
                                data[identifier] = {
                                    skin = json.decode(result[i].skin),
                                    identifier = identifier,
                                    coords = json.decode(result[i].position),
                                }
                            end
                        end
                    end
                else
                    print(Lang.err_mysql_result)
                end
                cb(data)
            end)
        end)

        if not success then
            print(Lang.err_mysql_query .. tostring(err))
            cb({})
        end
    end

    ESX.RegisterServerCallback('getPlayerOfline', GetPlayerOffline)

    --- Gère le chargement d'un joueur.
    ---@param source number
    local function OnPlayerLoaded(source)
        local xPlayer = ESX.GetPlayerFromId(source)
        assert(xPlayer and xPlayer.identifier, Lang.err_player_load)

        Server_player[xPlayer.identifier] = true
        TriggerClientEvent('removePlayerOfline', -1, xPlayer.identifier)
    end

    AddEventHandler('esx:playerLoaded', OnPlayerLoaded)

    --- Gère la déconnexion d'un joueur.
    ---@param reason string
    local function OnPlayerDropped(reason, source)
        local src = source
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then
            return
        end


        Server_player[xPlayer.identifier] = false

        local player = {
            identifier = xPlayer.identifier,
            coords = xPlayer.getCoords()
        }

        local success, err = pcall(function()
            MySQL.Async.fetchAll('SELECT * FROM users WHERE identifier = @identifier', {
                ['@identifier'] = xPlayer.identifier
            }, function(result)
                if result and type(result) == "table" and #result > 0 then
                    player.skin = json.decode(result[1].skin)
                    if not get("offline:entity::"..xPlayer.identifier) then
                        TriggerClientEvent('addPlayerOfline', -1, player, xPlayer.identifier)
                    end
                else
                    print(Lang.err_mysql_user_not_found .. xPlayer.identifier)
                end
            end)
        end)

        if not success then
            print(Lang.err_mysql_query .. tostring(err))
        end
    end

      AddEventHandler('playerDropped',function(reason)
        source = source
        OnPlayerDropped(reason, source)
    end)
end

if config.framework == "qbus" then
    --- Récupère les informations du joueur hors ligne depuis la base de données.
    ---@param source number
    ---@param cb function
    local function GetPlayerOffline(source, cb)
        local data = {}

        exports.oxmysql:execute([[
            SELECT p.citizenid, p.position, ps.skin 
            FROM players p 
            LEFT JOIN playerskins ps ON p.citizenid = ps.citizenid 
            WHERE ps.active = 1
        ]], {}, function(result)
            if result then
                for i = 1, #result do
                    local identifier = result[i].citizenid
                    if identifier and type(identifier) == "string" then
                        local isPlayerOnline = QBCore.Functions.GetPlayerByCitizenId(identifier)
                        if not isPlayerOnline then
                            data[identifier] = {
                                skin = json.decode(result[i].skin),
                                identifier = identifier,
                                coords = json.decode(result[i].position),
                            }
                            if not Server_player[identifier] then
                                Server_player[identifier] = false
                            end
                        end
                    else
                        print("Erreur: Identifiant manquant ou invalide pour le joueur.")
                    end
                end
            else
                print("Erreur: Aucun résultat trouvé dans la base de données.")
            end
            cb(data)
        end)
    end

    local connectedPlayers = {} -- Initialise la table pour stocker les joueurs connectés

    QBCore.Functions.CreateCallback('getPlayerOfline', GetPlayerOffline)
    
    --- Gère la connexion d'un joueur.
    ---@param playerId number
    ---@param playerData table
    local function OnPlayerLoaded(playerId, playerData)
        local src = tonumber(playerId)
        print("Valeur de la source:", src)
    
        if not src or src <= 0 then
            print("Erreur: La source est invalide ou non définie.", src)
            return
        end
    
        local xPlayer = QBCore.Functions.GetPlayer(src)
        if not xPlayer then
            print("Erreur: xPlayer est nul ou non défini pour le joueur avec source " .. tostring(src))
            return
        elseif not xPlayer.PlayerData then
            print("Erreur: xPlayer.PlayerData est nul ou non défini pour le joueur avec source " .. tostring(src))
            return
        elseif not xPlayer.PlayerData.citizenid then
            print("Erreur: xPlayer.PlayerData.citizenid est nul ou non défini pour le joueur avec source " .. tostring(src))
            return
        end
    
        connectedPlayers[xPlayer.PlayerData.citizenid] = true
        TriggerClientEvent('removePlayerOfline', -1, xPlayer.PlayerData.citizenid)
    end
    
    AddEventHandler('playerLoaded', OnPlayerLoaded)
    
    --- Gère la déconnexion d'un joueur.
    ---@param reason string
    local function OnPlayerDropped(reason, source)
        local src = source
        if not connectedPlayers then
            print("Erreur: La table connectedPlayers est nulle.")
            return
        end
    
        local xPlayer = QBCore.Functions.GetPlayer(src)
        if not xPlayer then
            print("Erreur: xPlayer est nul ou non défini pour le joueur avec source " .. tostring(src))
            return
        elseif not xPlayer.PlayerData then
            print("Erreur: xPlayer.PlayerData est nul ou non défini pour le joueur avec source " .. tostring(src))
            return
        elseif not xPlayer.PlayerData.citizenid then
            print("Erreur: xPlayer.PlayerData.citizenid est nul ou non défini pour le joueur avec source " .. tostring(src))
            return
        end
    
        connectedPlayers[xPlayer.PlayerData.citizenid] = nil
    
        local player = {
            identifier = xPlayer.PlayerData.citizenid,
            coords = xPlayer.PlayerData.coords
        }
    
        exports.oxmysql:execute('SELECT * FROM players WHERE citizenid = @identifier', {
            ['@identifier'] = xPlayer.PlayerData.citizenid
        }, function(result)
            if result and type(result) == "table" and #result > 0 then
                player.skin = json.decode(result[1].skin)
                if not get("offline:entity::"..xPlayer.identifier) then
                    TriggerClientEvent('addPlayerOfline', -1, player, xPlayer.identifier)
                end
            else
                print(Lang.err_mysql_user_not_found .. xPlayer.PlayerData.citizenid)
            end
        end)
    end
    
    AddEventHandler('playerDropped',function(reason)
        source = source
        OnPlayerDropped(reason, source)
    end)
end




RegisterNetEvent("off:sync.stopDraw")
AddEventHandler("off:sync.stopDraw", function(identifier,cache)
    local source = source
    if config.framework == "esx" then
        local xPlayer = ESX.GetPlayerFromId(source)
        if xPlayer.getGroup() ~= "user" then
            if cache then
                set("offline:entity::"..tostring(identifier), 1)
            end
            TriggerClientEvent("DeleteEntityoffline", -1, identifier)
        end
    elseif config.framework == "qbus" then
        local xPlayer = QBCore.Functions.GetPlayer(source)
        if xPlayer.PlayerData.group ~= "user" then
            if cache then
                set("offline:entity::"..tostring(identifier), 1)
            end
            TriggerClientEvent("DeleteEntityoffline", -1, identifier)
        end
    end
end)

RegisterNetEvent("off:sync.carryPed:client.stopDraw")
AddEventHandler("off:sync.carryPed:client.stopDraw", function(identifier)
    TriggerClientEvent("DeleteEntityoffline-alpha-reset", -1, identifier)
end)



whitelistplayer = {}

function loadwhitelist()
    local fichier = io.open(GetResourcePath(GetCurrentResourceName()).."/whitelistplayer.json", "r")
    if fichier then
        local data = fichier:read("*a")
        whitelistplayer = json.decode(data)
        fichier:close()
    end
end

function savewhitelist()
    local fichier = io.open(GetResourcePath(GetCurrentResourceName()).."/whitelistplayer.json", "w+")
    if fichier then
        fichier:write(json.encode(whitelistplayer, { indent = true }))
        fichier:close()
    end
end

loadwhitelist()

RegisterNetEvent("esx:playerLoaded", function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.identifier

    if not whitelistplayer[identifier] then
        whitelistplayer[identifier] = true
        savewhitelist()
    end

    if get("offline:entity::"..tostring(identifier)) then
        set("offline:entity::"..tostring(identifier), nil)
    end
end)