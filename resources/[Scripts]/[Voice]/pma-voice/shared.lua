Cfg = {}

voiceTarget = 1

gameVersion = GetGameName()

-- these are just here to satisfy linting
if not IsDuplicityVersion() then
	LocalPlayer = LocalPlayer
	playerServerId = GetPlayerServerId(PlayerId())
end
Player = Player
Entity = Entity

if GetConvar('voice_useNativeAudio', 'false') == 'true' then
	-- native audio distance seems to be larger then regular gta units
	Cfg.voiceModes = {
		{1.5, ""}, -- Whisper speech distance in gta distance units
		{3.0, ""}, -- Normal speech distance in gta distance units
		{6.0, ""} -- Shout speech distance in gta distance units
	}
else
	Cfg.voiceModes = {
		{3.0, ""}, -- Whisper speech distance in gta distance units
		{7.0, ""}, -- Normal speech distance in gta distance units
		{15.0, ""} -- Shout speech distance in gta distance units
	}
end

logger = {
	log = function(message, ...)
		print((message):format(...))
	end,
	info = function(message, ...)
		if GetConvarInt('voice_debugMode', 0) >= 1 then
			print(('[info] ' .. message):format(...))
		end
	end,
	warn = function(message, ...)
		print(('[^1WARNING^7] ' .. message):format(...))
	end,
	error = function(message, ...)
		error((message):format(...))
	end,
	verbose = function(message, ...)
		if GetConvarInt('voice_debugMode', 0) >= 4 then
			print(('[verbose] ' .. message):format(...))
		end
	end,
}


function tPrint(tbl, indent)
	indent = indent or 0
	for k, v in pairs(tbl) do
		local tblType = type(v)
		local formatting = string.rep("  ", indent) .. k .. ": "

		if tblType == "table" then
			print(formatting)
			tPrint(v, indent + 1)
		elseif tblType == 'boolean' then
			print(formatting .. tostring(v))
		elseif tblType == "function" then
			print(formatting .. tostring(v))
		else
			print(formatting .. v)
		end
	end
end

local function types(args)
    local argType = type(args[1])
    for i = 2, #args do
        local arg = args[i]
        if argType == arg then
            return true, argType
        end
    end
    return false, argType
end

function type_check(...)
    local vars = {...}
    for i = 1, #vars do
        local var = vars[i]
        local matchesType, varType = types(var)
        if not matchesType then
            table.remove(var, 1)
            error(("Invalid type sent to argument #%s, expected %s, got %s"):format(i, table.concat(var, "|"), varType))
        end
    end
end

Config = {}
Config.Radius = true
Config.Notify = false

Config.RadiusColor = {
	r = 116,
	g = 6,
	b = 6,
	opacity = 255
}

Config.RadiusTime = 30

---@param message string
Config.notify = function(message) 
    ESX.ShowNotification(message)
end
---@param voiceRange number 
Config.CreateZone = function(voiceRange)
    local coords = GetEntityCoords(PlayerPedId())
    DrawMarker(1, coords.x, coords.y, coords.z - 1.0, 0, 0, 0, 0, 0, 0, voiceRange * 2.0, voiceRange * 2.0, 0.4, Config.RadiusColor.r, Config.RadiusColor.g, Config.RadiusColor.b, Config.RadiusColor.opacity, 0, 0, 0, 0)
end