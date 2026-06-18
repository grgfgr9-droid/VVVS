--========================================
-- FiveM Admin Bring Vehicle System
-- Server-side vehicle teleportation for admins
-- Cleaned and Refactored
--========================================

-- Get ESX framework
local ESX = exports.es_extended:getSharedObject()

--========================================
-- Configuration
--========================================

local Config = {
    -- Required admin group to use this command
    AdminGroup = "admin",
    -- Notification messages
    Messages = {
        NoPermission = "~r~Vous n'avez pas la permission pour cette commande.",
        VehicleNotFound = "~r~Véhicule introuvable.",
        VehicleTeleported = "~g~Véhicule téléporté avec succès.",
        Error = "~r~Une erreur est survenue."
    }
}

--========================================
-- Utility Functions
--========================================

--- Checks if a player has admin permissions
--- @param playerId number The player's server ID
--- @return boolean Whether the player is an admin
local function IsPlayerAdmin(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then
        return false
    end
    
    local playerGroup = xPlayer.getGroup()
    return playerGroup == Config.AdminGroup
end

--- Sends a notification to a player
--- @param playerId number The player's server ID
--- @param message string The notification message
local function SendNotification(playerId, message)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if xPlayer then
        xPlayer.showNotification(message)
    end
end

--- Gets a player's current position
--- @param playerId number The player's server ID
--- @return vector3|nil The player's coordinates or nil if not found
local function GetPlayerCoords(playerId)
    local playerPed = GetPlayerPed(playerId)
    if playerPed == 0 then
        return nil
    end
    
    return GetEntityCoords(playerPed)
end

--- Teleports an entity to specified coordinates
--- @param entity number The entity handle
--- @param x number X coordinate
--- @param y number Y coordinate
--- @param z number Z coordinate
local function TeleportEntity(entity, x, y, z)
    if not DoesEntityExist(entity) then
        return false
    end
    
    SetEntityCoords(entity, x, y, z)
    return true
end

--========================================
-- Admin Events
--========================================

--- Event: Bring vehicle to player
--- Teleports a vehicle to the player's current location
--- @param networkId number The network ID of the vehicle to teleport
RegisterNetEvent('admin:bringVehicle', function(networkId)
    local playerId = source
    
    -- Permission check
    if not IsPlayerAdmin(playerId) then
        SendNotification(playerId, Config.Messages.NoPermission)
        return
    end
    
    -- Validate network ID
    if not networkId or not NetworkDoesEntityExistWithNetworkId(networkId) then
        SendNotification(playerId, Config.Messages.VehicleNotFound)
        return
    end
    
    -- Get the vehicle entity from network ID
    local vehicleEntity = NetworkGetEntityFromNetworkId(networkId)
    if vehicleEntity == 0 then
        SendNotification(playerId, Config.Messages.VehicleNotFound)
        return
    end
    
    -- Get player's current position
    local playerCoords = GetPlayerCoords(playerId)
    if not playerCoords then
        SendNotification(playerId, Config.Messages.Error)
        return
    end
    
    -- Teleport vehicle to player
    if TeleportEntity(vehicleEntity, playerCoords.x, playerCoords.y, playerCoords.z) then
        SendNotification(playerId, Config.Messages.VehicleTeleported)
    else
        SendNotification(playerId, Config.Messages.VehicleNotFound)
    end
end)

--========================================
-- Resource Initialization
--========================================

print("^2[Admin Bring] Server script loaded successfully^7")