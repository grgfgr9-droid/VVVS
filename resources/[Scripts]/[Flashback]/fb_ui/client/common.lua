-- Common Utilities
-- Shared functions for UI messaging, ped prop tracking, and screen calculations

-- Track hat/hat texture properties when player exits vehicles
Citizen.CreateThread(function()
  local savedHatPropIndex = 0
  local savedHatTextureIndex = 0
  local vehicleExitTime = 0
  local playerPed = PlayerPedId()
  
  while true do
    Wait(1000)
    
    playerPed = PlayerPedId()
    local inVehicle = IsPedInAnyVehicle(playerPed, true)
    
    if not inVehicle then
      -- Player on foot: save current hat properties
      savedHatPropIndex = GetPedPropIndex(playerPed, 0)
      savedHatTextureIndex = GetPedPropTextureIndex(playerPed, 0)
    else
      -- Player entered vehicle: record time
      vehicleExitTime = GetGameTimer()
      
      -- Wait up to 2 seconds for player to exit vehicle
      while true do
        local stillInVehicle = IsPedInAnyVehicle(playerPed, false)
        
        if stillInVehicle then
          local timeSinceExit = vehicleExitTime + 2000
          local currentTime = GetGameTimer()
          
          if not (timeSinceExit < currentTime) then
            break
          end
        end
        
        Wait(0)
      end
      
      -- After exiting, restore saved hat properties
      local hasExitedVehicle = IsPedInAnyVehicle(playerPed, false)
      
      if hasExitedVehicle then
        SetPedPropIndex(playerPed, 0, savedHatPropIndex, savedHatTextureIndex, 0)
        
        -- Wait until player gets back in vehicle
        while true do
          local backInVehicle = IsPedInAnyVehicle(playerPed, false)
          
          if not backInVehicle then
            break
          end
          
          Wait(1000)
        end
      end
    end
  end
end)

-- Frontend encoding function for tables
-- Converts table keys from numbers to strings with "*" prefix
function FEencode(data)
  local dataType = type(data)
  
  if dataType ~= "table" then
    return data
  end
  
  local encodedTable = {}
  
  for key, value in pairs(data) do
    if type(key) == "number" then
      -- Convert numeric keys to string with "*" prefix
      local stringKey = "*" .. tostring(key)
      encodedTable[stringKey] = FEencode(value)
    else
      -- Recursively encode value
      encodedTable[key] = FEencode(value)
    end
  end
  
  return encodedTable
end

-- Send React message with frontend encoding
function SendReactMessageFE(action, data)
  local messagePayload = {
    action = action,
    data = FEencode(data),
    fe = true
  }
  
  SendNUIMessage(messagePayload)
end

-- Send React message without encoding
function SendReactMessage(action, data)
  local messagePayload = {
    action = action,
    data = data
  }
  
  SendNUIMessage(messagePayload)
end

-- Event handler for external React messages
AddEventHandler("fb_ui:SendReactMessage", function(action, data)
  SendReactMessage(action, data)
end)

-- Calculate minimap anchor position based on safe zone and screen resolution
function GetMinimapAnchor()
  local safeZoneSize = GetSafeZoneSize()
  local safeZoneX = 0.05
  local safeZoneY = 0.05
  
  local aspectRatio = GetAspectRatio(0)
  local screenWidth, screenHeight = GetActiveScreenResolution()
  
  local widthUnit = 1.0 / screenWidth
  local heightUnit = 1.0 / screenHeight
  
  local anchorData = {}
  
  -- Calculate minimap dimensions
  anchorData.width = widthUnit * (screenWidth / (4 * aspectRatio))
  anchorData.height = heightUnit * (screenHeight / 5.674)
  
  -- Calculate safe zone offset
  local safeZoneOffset = math.abs(safeZoneSize - 1.0) * 10
  
  -- Calculate positions
  anchorData.left_x = widthUnit * (screenWidth * safeZoneX * safeZoneOffset)
  anchorData.bottom_y = 1.0 - (heightUnit * (screenHeight * safeZoneY * safeZoneOffset))
  
  -- Calculate corners
  anchorData.right_x = anchorData.left_x + anchorData.width
  anchorData.top_y = anchorData.bottom_y - anchorData.height
  
  -- Set origin point
  anchorData.x = anchorData.left_x
  anchorData.y = anchorData.top_y
  
  -- Store unit sizes for scaling
  anchorData.xunit = widthUnit
  anchorData.yunit = heightUnit
  
  return anchorData
end

-- Linear interpolation (lerp) helper
math.lerp = function(a, b, t)
  return a * (1 - t) + b * t
end