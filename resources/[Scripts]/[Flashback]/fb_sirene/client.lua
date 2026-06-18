-- Vehicle Siren Sound System - Client Side
-- Manages emergency vehicle siren sounds with multiple styles and gyroscope control

-- ============================================================================
-- Configuration Loading
-- ============================================================================

-- Load configuration from Config table
local showGyroHelp = Config.showGyroHelp
local gyroToggleKey = Config.Key.gyroToggleKey
local sirenSoundKey = Config.Key.sirenSoundKey
local styleNextKey = Config.Key.styleNextKey
local stylePrevKey = Config.Key.stylePrevKey
local allowedVehicles = Config.allowedVehicles
local sirenSounds = Config.SirensSound
local totalSirenStyles = #sirenSounds

-- ============================================================================
-- State Variables
-- ============================================================================

-- Current state flags
local isGyroEnabled = false
local isSirenActive = false
local currentSirenStyle = 1
local scaleformInstructionsHandle = nil

-- Table to store active sounds by vehicle entity
local vehicleSoundIds = {}

-- ============================================================================
-- Vehicle Validation
-- ============================================================================

-- Check if vehicle is in allowed vehicles list
-- Parameters:
--   vehicle: Vehicle entity handle
-- Returns: Boolean indicating if vehicle is allowed
local function IsVehicleAllowed(vehicle)
	local vehicleModel = GetEntityModel(vehicle)
	
	-- Iterate through allowed vehicles
	for _, allowedVehicleName in ipairs(allowedVehicles) do
		local allowedModelHash = GetHashKey(allowedVehicleName)
		
		if vehicleModel == allowedModelHash then
			return true
		end
	end
	
	return false
end

-- ============================================================================
-- Sound Management
-- ============================================================================

-- Play or stop siren sound on vehicle
-- Parameters:
--   vehicle: Vehicle entity handle
--   soundStyle: Index of siren sound style (0 to stop)
local function PlayVehicleSirenSound(vehicle, soundStyle)
	-- Validate vehicle exists and is not dead
	if not DoesEntityExist(vehicle) or IsEntityDead(vehicle) then
		return
	end
	
	-- Stop existing sound if playing
	if vehicleSoundIds[vehicle] ~= nil then
		StopSound(vehicleSoundIds[vehicle])
		ReleaseSoundId(vehicleSoundIds[vehicle])
		vehicleSoundIds[vehicle] = nil
	end
	
	-- Start new sound if style is not 0 (stop)
	if soundStyle ~= 0 then
		vehicleSoundIds[vehicle] = GetSoundId()
		
		PlaySoundFromEntity(
			vehicleSoundIds[vehicle],
			sirenSounds[soundStyle].AudioString,
			vehicle,
			sirenSounds[soundStyle].Ref,
			0,
			0
		)
	end
end

-- Stop all siren sounds
local function StopAllSirens()
	for vehicle, soundId in pairs(vehicleSoundIds) do
		StopSound(soundId)
		ReleaseSoundId(soundId)
		vehicleSoundIds[vehicle] = nil
	end
end

-- ============================================================================
-- Network Events
-- ============================================================================

-- Stop all sounds across network
RegisterNetEvent("Sirene:StopAllSound")
AddEventHandler("Sirene:StopAllSound", function(networkId)
	local vehicle = NetworkGetEntityFromNetworkId(networkId)
	
	-- Stop and release sound for this vehicle
	StopSound(vehicleSoundIds[vehicle])
	ReleaseSoundId(vehicleSoundIds[vehicle])
	vehicleSoundIds[vehicle] = nil
end)

-- Play siren sound across network
RegisterNetEvent("Sirene:PlaySirenSound")
AddEventHandler("Sirene:PlaySirenSound", function(networkId, soundStyle)
	local vehicle = NetworkGetEntityFromNetworkId(networkId)
	local playerPed = PlayerPedId()
	local playerCoords = GetEntityCoords(playerPed)
	local vehicleCoords = GetEntityCoords(vehicle)
	
	-- Calculate distance to vehicle
	local distance = #(playerCoords - vehicleCoords)
	local maxAudioDistance = 300.0
	
	-- Only play sound if within audio range
	if distance < maxAudioDistance then
		PlayVehicleSirenSound(vehicle, soundStyle)
	end
end)

-- Sync siren state with server
CreateThread(function()
	TriggerServerEvent("Sirene:ServerSyncSiren")
end)

-- Receive siren synchronization from server
RegisterNetEvent("Sirene:ClientSyncSiren")
AddEventHandler("Sirene:ClientSyncSiren", function(sirenData)
	if not sirenData then
		return
	end
	
	-- Iterate through all siren data and apply
	for networkId, soundStyle in pairs(sirenData) do
		TriggerEvent("Sirene:PlaySirenSound", networkId, soundStyle)
	end
end)

-- ============================================================================
-- UI and Help Text
-- ============================================================================

-- Update and display instructional button overlay
local function UpdateInstructionalButtons()
	-- Load scaleform if not already loaded
	if not scaleformInstructionsHandle then
		scaleformInstructionsHandle = RequestScaleformMovie("INSTRUCTIONAL_BUTTONS")
		
		while not HasScaleformMovieLoaded(scaleformInstructionsHandle) do
			Citizen.Wait(0)
		end
	end
	
	-- Clear all previous buttons
	BeginScaleformMovieMethod(scaleformInstructionsHandle, "CLEAR_ALL")
	EndScaleformMovieMethod()
	
	local buttonSlot = 0
	
	-- Show siren activation button if gyro is enabled
	if isGyroEnabled then
		BeginScaleformMovieMethod(scaleformInstructionsHandle, "SET_DATA_SLOT")
		ScaleformMovieMethodAddParamInt(buttonSlot)
		
		-- Get siren sound toggle key
		local sirenKeyString = GetControlInstructionalButton(2, sirenSoundKey, true)
		PushScaleformMovieMethodParameterString(sirenKeyString)
		
		-- Show toggle text based on state
		local sirenText = isSirenActive and "Désactiver les sirènes" or "Activer les sirènes"
		PushScaleformMovieMethodParameterString(sirenText)
		
		EndScaleformMovieMethod()
		buttonSlot = buttonSlot + 1
		
		-- Style change buttons
		BeginScaleformMovieMethod(scaleformInstructionsHandle, "SET_DATA_SLOT")
		ScaleformMovieMethodAddParamInt(buttonSlot)
		
		-- Get previous and next style keys
		local prevKeyString = GetControlInstructionalButton(2, stylePrevKey, true)
		local nextKeyString = GetControlInstructionalButton(2, styleNextKey, true)
		local styleKeyString = prevKeyString .. " / " .. nextKeyString
		
		PushScaleformMovieMethodParameterString(styleKeyString)
		
		-- Display current style name
		local styleLabel = string.format("Style sirène (%s)", sirenSounds[currentSirenStyle].Name)
		PushScaleformMovieMethodParameterString(styleLabel)
		
		EndScaleformMovieMethod()
		buttonSlot = buttonSlot + 1
	end
	
	-- Gyroscope toggle button (always show)
	BeginScaleformMovieMethod(scaleformInstructionsHandle, "SET_DATA_SLOT")
	ScaleformMovieMethodAddParamInt(buttonSlot)
	
	local gyroKeyString = GetControlInstructionalButton(2, gyroToggleKey, true)
	PushScaleformMovieMethodParameterString(gyroKeyString)
	
	local gyroText = isGyroEnabled and "Désactiver le gyro" or "Activer le gyro"
	PushScaleformMovieMethodParameterString(gyroText)
	
	EndScaleformMovieMethod()
end

-- Draw the instructional buttons on screen
local function DrawInstructionalButtons()
	if scaleformInstructionsHandle then
		DrawScaleformMovieFullscreen(scaleformInstructionsHandle, 255, 255, 255, 255, 0)
	end
end

-- ============================================================================
-- Main Game Loop
-- ============================================================================

CreateThread(function()
	while true do
		Wait(0) -- Update every frame
		
		-- Get player ped and vehicle
		local playerPed = PlayerPedId()
		local playerVehicle = GetVehiclePedIsIn(playerPed, false)
		
		-- Check if player is in a vehicle
		if playerVehicle ~= 0 then
			-- Check if vehicle is allowed
			if IsVehicleAllowed(playerVehicle) then
				-- Handle key inputs
				if IsControlJustReleased(0, gyroToggleKey) then
					isGyroEnabled = not isGyroEnabled
				end
				
				-- Handle siren sound toggle if gyro enabled
				if isGyroEnabled then
					if IsControlJustReleased(0, sirenSoundKey) then
						isSirenActive = not isSirenActive
						
						-- Play or stop siren
						local soundStyle = isSirenActive and currentSirenStyle or 0
						TriggerServerEvent("Sirene:ToggleSiren", GetEntityAsNetworkId(playerVehicle), soundStyle)
					end
					
					-- Handle style navigation
					if IsControlJustReleased(0, styleNextKey) then
						currentSirenStyle = currentSirenStyle + 1
						if currentSirenStyle > totalSirenStyles then
							currentSirenStyle = 1
						end
						
						-- Update siren sound if active
						if isSirenActive then
							TriggerServerEvent("Sirene:ToggleSiren", GetEntityAsNetworkId(playerVehicle), currentSirenStyle)
						end
					end
					
					if IsControlJustReleased(0, stylePrevKey) then
						currentSirenStyle = currentSirenStyle - 1
						if currentSirenStyle < 1 then
							currentSirenStyle = totalSirenStyles
						end
						
						-- Update siren sound if active
						if isSirenActive then
							TriggerServerEvent("Sirene:ToggleSiren", GetEntityAsNetworkId(playerVehicle), currentSirenStyle)
						end
					end
				end
				
				-- Update and draw instructions if gyro help is enabled
				if showGyroHelp then
					UpdateInstructionalButtons()
					DrawInstructionalButtons()
				end
			end
		else
			-- Not in vehicle - reset state
			isGyroEnabled = false
			isSirenActive = false
			
			-- Stop all sirens when exiting vehicle
			StopAllSirens()
		end
	end
end)

-- ============================================================================
-- Cleanup on Resource Stop
-- ============================================================================

AddEventHandler("onResourceStop", function(resourceName)
	if GetCurrentResourceName() == resourceName then
		-- Stop all playing sirens
		StopAllSirens()
		
		-- Release scaleform handle
		if scaleformInstructionsHandle then
			SetScaleformMovieAsNoLongerNeeded(scaleformInstructionsHandle)
		end
	end
end)

-- ============================================================================
-- Helper Functions
-- ============================================================================

-- Get entity network ID
-- Parameters:
--   entity: Entity handle
-- Returns: Network ID of entity
function GetEntityAsNetworkId(entity)
	if DoesEntityExist(entity) then
		return PedToNet(entity) or VehToNet(entity) or ObjToNet(entity)
	end
	return nil
end

-- Get current siren style information
-- Returns: Current siren style table
function GetCurrentSirenStyle()
	return sirenSounds[currentSirenStyle]
end

-- Check if sirens are active
-- Returns: Boolean indicating if sirens are playing
function AreSirensActive()
	return isSirenActive
end

-- Check if gyro is enabled
-- Returns: Boolean indicating if gyroscope UI is shown
function IsGyroEnabled()
	return isGyroEnabled
end