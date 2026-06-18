-- Health Book UI System
-- Character health information display and editing

-- Store current character ID being viewed
local currentCharacterId = nil

-- Network Event: Open health book UI
RegisterNetEvent("fb_ui:healthbook:open", function(healthData)
  -- Extract character ID from the data
  currentCharacterId = healthData and healthData.characterId or nil
  
  -- Send health data to UI
  SendReactMessage("HealthBook:SetInfo", healthData)
  
  -- Give focus to healthbook UI
  AddNuiFocus("healthbook")
end)

-- NUI Callback: Health book UI closed
RegisterNUICallback("HealthBook:Closed", function(data, cb)
  -- Remove focus from healthbook UI
  RemoveNuiFocus("healthbook")
  cb("ok")
end)

-- NUI Callback: Health book entry edited
RegisterNUICallback("HealthBook:Edit", function(editData, cb)
  -- Send edited health data to server
  TriggerServerEvent("fb:character:healthbook:edit", currentCharacterId, editData)
  cb("ok")
end)

-- Command: /openhealthbook - Open health book for current player
RegisterCommand("openhealthbook", function(source, args, rawCommand)
  local playerPed = PlayerPedId()
  local playerServerId = GetPlayerServerId(PlayerId())
  
  -- Store server ID
  currentCharacterId = playerServerId
  
  -- Create health book data table
  local healthData = {
    characterId = currentCharacterId,
    name = "John Doe",
    age = 30,
    healthStatus = "Good"
  }
  
  -- Trigger the open event
  TriggerEvent("fb_ui:healthbook:open", healthData)
end, false)