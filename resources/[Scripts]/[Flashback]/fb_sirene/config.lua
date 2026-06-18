-- Vehicle Siren Sound System Configuration
-- Configuration for siren sounds, control keys, and allowed emergency vehicles

-- ============================================================================
-- UI and Display Settings
-- ============================================================================

-- Show gyroscope help text overlay
local showGyroHelp = true

-- ============================================================================
-- Control Key Configuration
-- ============================================================================

-- Control keys for siren system
local Key = {
	-- Toggle gyroscope UI on/off (Z key)
	gyroToggleKey = 45,
	
	-- Toggle siren sound on/off (G key)
	sirenSoundKey = 47,
	
	-- Next siren style (UP arrow)
	styleNextKey = 175,
	
	-- Previous siren style (DOWN arrow)
	stylePrevKey = 174,
}

-- ============================================================================
-- Siren Sound Styles
-- ============================================================================

-- Available siren sound styles and their properties
local SirensSound = {
	-- Standard Police Sirens
	{
		Name = "Airhorn",
		AudioString = "SIRENS_AIRHORN",
		Ref = 0,
	},
	{
		Name = "Wail",
		AudioString = "VEHICLES_HORNS_SIREN_1",
		Ref = 0,
	},
	{
		Name = "Yelp",
		AudioString = "VEHICLES_HORNS_SIREN_2",
		Ref = 0,
	},
	{
		Name = "Priority",
		AudioString = "VEHICLES_HORNS_POLICE_WARNING",
		Ref = 0,
	},
	
	-- Custom Siren Variations
	{
		Name = "CustomA",
		AudioString = "RESIDENT_VEHICLES_SIREN_WAIL_01",
		Ref = 0,
	},
	{
		Name = "CustomB",
		AudioString = "RESIDENT_VEHICLES_SIREN_WAIL_02",
		Ref = 0,
	},
	{
		Name = "CustomC",
		AudioString = "RESIDENT_VEHICLES_SIREN_WAIL_03",
		Ref = 0,
	},
	{
		Name = "CustomD",
		AudioString = "RESIDENT_VEHICLES_SIREN_WAIL_01",
		Ref = 0,
	},
	{
		Name = "CustomE",
		AudioString = "RESIDENT_VEHICLES_SIREN_QUICK_02",
		Ref = 0,
	},
	{
		Name = "CustomF",
		AudioString = "RESIDENT_VEHICLES_SIREN_QUICK_03",
		Ref = 0,
	},
	
	-- Ambulance Sirens
	{
		Name = "Powercall",
		AudioString = "VEHICLES_HORNS_AMBULANCE_WARNING",
		Ref = 0,
	},
	
	-- Fire Department Sirens
	{
		Name = "Fire Horn",
		AudioString = "VEHICLES_HORNS_FIRETRUCK_WARNING",
		Ref = 0,
	},
	{
		Name = "Fire Yelp",
		AudioString = "RESIDENT_VEHICLES_SIREN_FIRETRUCK_WAIL_01",
		Ref = 0,
	},
	{
		Name = "Fire Wail",
		AudioString = "RESIDENT_VEHICLES_SIREN_FIRETRUCK_QUICK_01",
		Ref = 0,
	},
}

-- ============================================================================
-- Allowed Emergency Vehicles
-- ============================================================================

-- List of vehicle models allowed to use siren system
local allowedVehicles = {
	-- BCPD Vehicles
	"bcpd10",
	"polbuffalop",
	"polbuffalop2",
	"poltorencep",
	"polstanierp",
	"flatbed4",
	"polcarap",
	"polfugitivep",
	"swatstoc",
	"coach2",
	"polalamop2",
	"polstalkerp",
	"polspeedop",
	"policebretro",
	"polscoutp",
	"command",
	"swatinsur",
	"swatvanr2",
	"policejpheli",
	"macerick2",
	"gwarden7",
	"gwarden8",
	
	-- SASP Vehicles
	"saspfelon10",
	"saspbuffalop",
	"saspbuffalop2",
	"saspscoutp",
	"sasptorencep",
	"saspstanierp",
	"saspfugitivep",
	"saspcarap",
	"saspspeedop",
	"saspbretro",
	"saspjpheli",
	"saspmaverick2",
	"saspalamop2",
	"saspstalkerp",
	"saspgwarden7",
	"saspgwarden8",
	"saspcoach2",
	"saspcommand",
	"saspswatstoc",
	"swatinsur",
	"swatvanr2",
	
	-- Other Law Enforcement Vehicles
	"halfback2",
	"bufsxtrafpol",
	"hazard2",
	"nscouttrafpol",
	"roadrunner3",
	"trualamo3",
	"trualamo4",
	
	-- Government Vehicles
	"umkalamo",
	"inaugural2",
	"usssflag",
	"ussssuv2",
}

-- ============================================================================
-- Export Configuration Table
-- ============================================================================

Config = {
	showGyroHelp = showGyroHelp,
	Key = Key,
	SirensSound = SirensSound,
	allowedVehicles = allowedVehicles,
}

-- ============================================================================
-- Configuration Helper Functions
-- ============================================================================

-- Get siren sound by index
-- Parameters:
--   sirenIndex: Index of the siren sound (1-based)
-- Returns: Siren sound table or nil if not found
function GetSirenSound(sirenIndex)
	if sirenIndex >= 1 and sirenIndex <= #SirensSound then
		return SirensSound[sirenIndex]
	end
	return nil
end

-- Get total number of siren sounds
-- Returns: Number of available siren styles
function GetTotalSirenSounds()
	return #SirensSound
end

-- Check if vehicle is allowed to use sirens
-- Parameters:
--   vehicleModel: Vehicle model name (string)
-- Returns: Boolean indicating if vehicle can use sirens
function IsVehicleAllowedSiren(vehicleModel)
	for _, allowedVehicle in ipairs(allowedVehicles) do
		if string.lower(vehicleModel) == string.lower(allowedVehicle) then
			return true
		end
	end
	return false
end

-- Get key code by name
-- Parameters:
--   keyName: Name of the key ("gyroToggleKey", "sirenSoundKey", etc.)
-- Returns: Key code number or nil if not found
function GetKeyCode(keyName)
	return Key[keyName]
end

-- Get total number of allowed vehicles
-- Returns: Number of allowed vehicles
function GetTotalAllowedVehicles()
	return #allowedVehicles
end

-- Get siren sound name by index
-- Parameters:
--   sirenIndex: Index of the siren (1-based)
-- Returns: Siren name or nil if not found
function GetSirenName(sirenIndex)
	local siren = GetSirenSound(sirenIndex)
	if siren then
		return siren.Name
	end
	return nil
end

-- Get siren audio string by index
-- Parameters:
--   sirenIndex: Index of the siren (1-based)
-- Returns: Audio string or nil if not found
function GetSirenAudioString(sirenIndex)
	local siren = GetSirenSound(sirenIndex)
	if siren then
		return siren.AudioString
	end
	return nil
end

-- Validate configuration
-- Returns: Boolean indicating if configuration is valid
function ValidateSirenConfig()
	-- Check for empty siren sounds
	if #SirensSound == 0 then
		print("^1[ERROR] No siren sounds configured^7")
		return false
	end
	
	-- Check for empty allowed vehicles
	if #allowedVehicles == 0 then
		print("^1[ERROR] No allowed vehicles configured^7")
		return false
	end
	
	-- Validate all sirens have required fields
	for i, siren in ipairs(SirensSound) do
		if not siren.Name or not siren.AudioString then
			print(string.format("^1[ERROR] Invalid siren configuration at index %d^7", i))
			return false
		end
	end
	
	return true
end

-- Print configuration (debug)
function PrintSirenConfig()
	print("^2[CONFIG] Vehicle Siren System Configuration^7")
	print("^3Show Gyro Help:^7 " .. tostring(showGyroHelp))
	print("^3Total Siren Styles:^7 " .. GetTotalSirenSounds())
	print("^3Total Allowed Vehicles:^7 " .. GetTotalAllowedVehicles())
	print("^3Configuration Valid:^7 " .. tostring(ValidateSirenConfig()))
	
	-- Print first 5 siren styles
	print("^3Available Siren Styles:^7")
	for i = 1, math.min(5, #SirensSound) do
		print(string.format("  %d. %s", i, SirensSound[i].Name))
	end
	if #SirensSound > 5 then
		print(string.format("  ... and %d more", #SirensSound - 5))
	end
end

return Config