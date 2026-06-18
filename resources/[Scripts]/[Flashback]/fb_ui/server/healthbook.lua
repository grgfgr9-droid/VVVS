--========================================
-- FiveM Healthbook System
-- Server-side player health and stats management
-- Cleaned and Refactored
--========================================

-- Get ESX framework
local ESX = exports.es_extended:getSharedObject()

--========================================
-- Configuration
--========================================

local Config = {
    -- Command to open healthbook
    Command = "healthbook",
    -- Database table name
    DatabaseTable = "users",
    -- Notification messages
    Messages = {
        CommandReceived = "Commande /healthbook reçue",
        EventReceived = "Événement de modification de healthbook reçu",
        PlayerInfoRetrieved = "Informations du joueur récupérées",
        PlayerInfoUpdated = "Informations du joueur mises à jour",
        HealthbookOpened = "Healthbook ouvert",
        Error = "~r~Une erreur s'est produite",
        InvalidPlayer = "~r~Joueur invalide"
    }
}

--========================================
-- Database Helper Functions
--========================================

--- Retrieves player health stats from database
--- @param characterId number The character ID
--- @param callback function Callback function with results
local function GetPlayerHealthStats(characterId, callback)
    local query = "SELECT health, armor, hunger, thirst FROM " .. Config.DatabaseTable .. " WHERE id = ?"
    local params = { characterId }
    
    MySQL.query(query, params, function(results)
        if callback then
            callback(results)
        end
    end)
end

--- Updates player health stats in database
--- @param characterId number The character ID
--- @param healthData table Contains health, armor, hunger, thirst values
local function UpdatePlayerHealthStats(characterId, healthData)
    local query = "UPDATE " .. Config.DatabaseTable .. " SET health = ?, armor = ?, hunger = ?, thirst = ? WHERE id = ?"
    local params = {
        healthData.health,
        healthData.armor,
        healthData.hunger,
        healthData.thirst,
        characterId
    }
    
    MySQL.update(query, params, function()
        print("^2[Healthbook]^7 Informations du joueur mises à jour (ID: " .. characterId .. ")")
    end)
end

--========================================
-- Utility Functions
--========================================

--- Sends a notification to a player
--- @param playerId number The player's server ID
--- @param message string The notification message
local function SendNotification(playerId, message)
    TriggerClientEvent('esx:showNotification', playerId, message)
end

--- Validates player exists
--- @param playerId number The player's server ID
--- @return boolean Whether the player exists
local function IsValidPlayer(playerId)
    return GetPlayerName(playerId) ~= nil
end

--- Opens the healthbook UI for a player
--- @param playerId number The player's server ID
--- @param characterId number The character ID
--- @param healthData table Contains health, armor, hunger, thirst values
local function OpenHealthbook(playerId, characterId, healthData)
    if not healthData then
        SendNotification(playerId, Config.Messages.Error)
        return
    end
    
    local uiData = {
        characterId = characterId,
        health = healthData.health or 0,
        armor = healthData.armor or 0,
        hunger = healthData.hunger or 0,
        thirst = healthData.thirst or 0
    }
    
    -- Trigger client-side UI to open
    TriggerClientEvent('fb_ui:healthbook:open', playerId, uiData)
    print("^2[Healthbook]^7 " .. Config.Messages.HealthbookOpened .. " (PlayerId: " .. playerId .. ")")
end

--========================================
-- Server Events
--========================================

--- Event: Edit player health stats
--- Updates player health, armor, hunger, and thirst values
--- @param playerId number The player's server ID
--- @param healthData table Contains health, armor, hunger, thirst values
RegisterServerEvent('fb:character:healthbook:edit', function(playerId, healthData)
    if not IsValidPlayer(playerId) then
        print("^1[Healthbook]^7 Joueur invalide ID: " .. playerId)
        return
    end
    
    print("^2[Healthbook]^7 " .. Config.Messages.EventReceived)
    
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then
        return
    end
    
    local characterId = xPlayer.getCharacterId()
    print("^2[Healthbook]^7 Joueur ID: " .. characterId)
    
    -- Validate health data
    if not healthData or not healthData.health then
        print("^1[Healthbook]^7 Données de santé invalides")
        return
    end
    
    -- Update database with new stats
    UpdatePlayerHealthStats(characterId, healthData)
end)

--========================================
-- Commands
--========================================

--- Command: Open healthbook for player
--- Retrieves and displays player health stats
RegisterCommand(Config.Command, function(source, args, rawCommand)
    local playerId = source
    
    if not IsValidPlayer(playerId) then
        SendNotification(playerId, Config.Messages.InvalidPlayer)
        return
    end
    
    print("^2[Healthbook]^7 " .. Config.Messages.CommandReceived .. " (PlayerId: " .. playerId .. ")")
    
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then
        SendNotification(playerId, Config.Messages.Error)
        return
    end
    
    local characterId = xPlayer.getCharacterId()
    print("^2[Healthbook]^7 Joueur ID: " .. characterId)
    
    -- Retrieve player stats from database
    GetPlayerHealthStats(characterId, function(results)
        print("^2[Healthbook]^7 " .. Config.Messages.PlayerInfoRetrieved)
        
        if results and #results > 0 then
            local playerStats = results[1]
            OpenHealthbook(playerId, characterId, playerStats)
        else
            print("^1[Healthbook]^7 Aucune donnée trouvée pour le joueur ID: " .. characterId)
            SendNotification(playerId, Config.Messages.Error)
        end
    end)
end, false)

--========================================
-- Resource Initialization
--========================================

print("^2[Healthbook System] Server script loaded successfully^7")