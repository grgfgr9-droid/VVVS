--========================================
-- FiveM Bring Vehicle Command (Client)
-- Client-side vehicle bring command
-- Cleaned and Refactored
--========================================

--========================================
-- Configuration
--========================================

local Config = {
    -- Command name
    Command = "bringVehicle",
    
    -- Localization
    Locales = {
        fr = {
            commandDescription = "Téléporte un véhicule à votre position",
            parameterName = "vehicleID",
            parameterHelp = "ID du véhicule",
            invalidVehicleId = "Veuillez spécifier un ID de véhicule valide.",
            vehicleNotNumber = "L'ID du véhicule doit être un nombre.",
            commandSent = "~g~Commande envoyée au serveur.",
            error = "~r~Une erreur s'est produite."
        },
        en = {
            commandDescription = "Teleports a vehicle to your position",
            parameterName = "vehicleID",
            parameterHelp = "Vehicle ID",
            invalidVehicleId = "Please specify a valid vehicle ID.",
            vehicleNotNumber = "Vehicle ID must be a number.",
            commandSent = "~g~Command sent to server.",
            error = "~r~An error occurred."
        }
    },
    
    -- Current locale
    CurrentLocale = "fr"
}

--========================================
-- Utility Functions
--========================================

--- Gets current locale configuration
--- @return table The locale configuration
local function GetLocale()
    return Config.Locales[Config.CurrentLocale] or Config.Locales.fr
end

--- Sends a notification to the player
--- @param message string The notification message
local function SendNotification(message)
    TriggerEvent('chat:addMessage', {
        color = {255, 0, 0},
        multiline = true,
        args = {"Vehicle Command", message}
    })
end

--- Sends a console message
--- @param message string The message to log
local function PrintConsole(message)
    print("^2[Bring Vehicle]^7 " .. message)
end

--- Validates vehicle ID
--- @param vehicleIdStr string The vehicle ID as string
--- @return number|nil The vehicle ID as number or nil if invalid
local function ParseVehicleId(vehicleIdStr)
    if not vehicleIdStr or vehicleIdStr == "" then
        return nil
    end
    
    local vehicleId = tonumber(vehicleIdStr)
    
    if not vehicleId or vehicleId < 0 then
        return nil
    end
    
    return vehicleId
end

---Checks if a vehicle is valid
--- @param vehicleId number The vehicle ID
--- @return boolean Whether the vehicle exists locally
local function IsValidVehicleId(vehicleId)
    -- Check if vehicle exists in world
    if GetVehicleNumberPlateText(vehicleId) then
        return true
    end
    
    return false
end

--========================================
-- Commands
--========================================

--- Command: /bringVehicle [vehicleID]
--- Brings a vehicle to the player's location
RegisterCommand(Config.Command, function(source, args, rawCommand)
    local locale = GetLocale()
    
    -- Validate arguments provided
    if not args or #args < 1 then
        PrintConsole(locale.invalidVehicleId)
        return
    end
    
    -- Parse vehicle ID
    local vehicleId = ParseVehicleId(args[1])
    
    if not vehicleId then
        PrintConsole(locale.invalidVehicleId)
        SendNotification(locale.vehicleNotNumber)
        return
    end
    
    -- Validate vehicle exists
    if not IsValidVehicleId(vehicleId) then
        PrintConsole("Vehicle ID " .. vehicleId .. " not found locally")
        SendNotification(locale.invalidVehicleId)
        return
    end
    
    -- Send event to server
    TriggerServerEvent('admin:bringVehicle', vehicleId)
    
    PrintConsole("Sent bring vehicle command for vehicle ID: " .. vehicleId)
    SendNotification(locale.commandSent)
end, false)

--========================================
-- Chat Suggestions
--========================================

--- Register chat suggestion for command
local locale = GetLocale()

TriggerEvent('chat:addSuggestion', 
    "/" .. Config.Command,
    locale.commandDescription,
    {
        {
            name = locale.parameterName,
            help = locale.parameterHelp
        }
    }
)

--========================================
-- Exports
--========================================

exports('BringVehicle', function(vehicleId)
    if not vehicleId or not IsValidVehicleId(vehicleId) then
        return false
    end
    
    TriggerServerEvent('admin:bringVehicle', vehicleId)
    return true
end)

exports('SetLocale', function(localeName)
    if Config.Locales[localeName] then
        Config.CurrentLocale = localeName
        return true
    end
    return false
end)

--========================================
-- Resource Initialization
--========================================

print("^2[Bring Vehicle Command] Client script loaded successfully^7")
print("^2[Bring Vehicle Command] Command: /" .. Config.Command .. "^7")
print("^2[Bring Vehicle Command] Current locale: " .. Config.CurrentLocale .. "^7")