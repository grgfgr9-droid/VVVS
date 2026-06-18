-- Vehicle Siren Sound System - Server Side
-- Manages siren state synchronization across all players and vehicles

-- ============================================================================
-- State Management
-- ============================================================================

-- Store active siren states by vehicle network ID
local activeSirenStates = {}

-- ============================================================================
-- Stop All Sirens Event
-- ============================================================================

-- Handle request to stop all sirens on a vehicle
-- Parameters:
--   source: Player ID making the request
--   networkId: Network ID of the vehicle to stop sirens on
RegisterNetEvent("Sirene:Server:StopAllSound")
AddEventHandler("Sirene:Server:StopAllSound", function(networkId)
	-- Clear siren state for this vehicle
	activeSirenStates[networkId] = nil
	
	-- Broadcast stop command to all clients
	TriggerClientEvent("Sirene:StopAllSound", -1, networkId)
end)

-- ============================================================================
-- Change Siren Style Event
-- ============================================================================

-- Handle siren style change request
-- Parameters:
--   source: Player ID making the request
--   networkId: Network ID of the vehicle
--   sirenStyle: Index of the new siren style
RegisterNetEvent("Sirene:changeSiren")
AddEventHandler("Sirene:changeSiren", function(networkId, sirenStyle)
	-- Store the new siren state
	activeSirenStates[networkId] = sirenStyle
	
	-- Broadcast the siren change to all clients
	TriggerClientEvent("Sirene:PlaySirenSound", -1, networkId, sirenStyle)
end)

-- ============================================================================
-- Siren Synchronization
-- ============================================================================

-- Handle siren sync request from client
-- Parameters:
--   source: Player ID requesting sync
RegisterNetEvent("Sirene:ServerSyncSiren")
AddEventHandler("Sirene:ServerSyncSiren", function()
	local playerId = source
	
	-- Send current siren states to the requesting player
	TriggerClientEvent("Sirene:ClientSyncSiren", playerId, activeSirenStates)
end)

-- ============================================================================
-- Entity Cleanup
-- ============================================================================

-- Clean up siren state when vehicle is removed
-- Parameters:
--   entity: Entity handle of the removed vehicle
AddEventHandler("entityRemoved", function(entity)
	-- Get network ID of the removed entity
	local networkId = NetworkGetNetworkIdFromEntity(entity)
	
	-- Remove siren state if it exists
	if activeSirenStates[networkId] then
		activeSirenStates[networkId] = nil
	end
end)

-- ============================================================================
-- Utility Functions
-- ============================================================================

-- Get current siren state for a vehicle
-- Parameters:
--   networkId: Network ID of the vehicle
-- Returns: Siren style index or nil if no siren active
function GetVehicleSirenState(networkId)
	return activeSirenStates[networkId]
end

-- Set siren state for a vehicle
-- Parameters:
--   networkId: Network ID of the vehicle
--   sirenStyle: Index of siren style (0 to stop)
function SetVehicleSirenState(networkId, sirenStyle)
	activeSirenStates[networkId] = sirenStyle
	
	-- Broadcast to all clients
	TriggerClientEvent("Sirene:PlaySirenSound", -1, networkId, sirenStyle)
end

-- Stop siren on a vehicle
-- Parameters:
--   networkId: Network ID of the vehicle
function StopVehicleSiren(networkId)
	activeSirenStates[networkId] = nil
	
	-- Notify all clients
	TriggerClientEvent("Sirene:StopAllSound", -1, networkId)
end

-- Get all active sirens
-- Returns: Table of all active siren states
function GetAllActiveSirens()
	return activeSirenStates
end

-- Get count of active sirens
-- Returns: Number of vehicles with active sirens
function GetActiveSirenCount()
	local count = 0
	for _ in pairs(activeSirenStates) do
		count = count + 1
	end
	return count
end

-- Clear all sirens (admin command)
function ClearAllSirens()
	activeSirenStates = {}
	TriggerClientEvent("Sirene:StopAllSound", -1, nil)
end