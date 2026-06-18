local ESX = exports.es_extended:getSharedObject()
-- Module-level variable to track if the UI is open
local isUIOpen = false
-- Module-level variable to store the current UI type (e.g., "document", "app")
local currentUIType = nil

-- Function to open a document UI
local function OpenDocumentUI(data)
  -- Check if the UI is already open
  if isUIOpen then
    return -- Exit if UI is already open
  end

  -- Set focus to the NUI (Native UI)
  SetNuiFocus(true, true)
  isUIOpen = true
  currentUIType = "document"

  -- Send a message to the NUI to show the document
  local nuiMessage = {}
  nuiMessage.action = "showDocument"

  -- Use provided data or create empty table if none provided
  nuiMessage.data = data or {}
  SendNUIMessage(nuiMessage)
end

-- Function to close the document UI
local function CloseDocumentUI()
  -- Check if the UI is the document UI and is open
  if isUIOpen and currentUIType == "document" then
    -- Release NUI focus
    SetNuiFocus(false, false)
    isUIOpen = false
    currentUIType = nil

    -- Send a message to the NUI to hide the document
    local nuiMessage = {}
    nuiMessage.action = "hideDocument"
    SendNUIMessage(nuiMessage)
  end
end

-- Function to open the analysis app UI
local function OpenAnalysisAppUI()
  -- Check if the UI is already open
  if isUIOpen then
    return -- Exit if UI is already open
  end

  -- Set focus to the NUI
  SetNuiFocus(true, true)
  isUIOpen = true
  currentUIType = "app"

  -- Send a message to the NUI to show the app
  local nuiMessage = {}
  nuiMessage.action = "showApp"
  SendNUIMessage(nuiMessage)

  -- Send the configuration to the NUI
  local configMessage = {}
  configMessage.action = "updateConfig"
  configMessage.config = config.analysisTime
  SendNUIMessage(configMessage)
end

-- Function to search for evidence items of a specific type in the inventory
local function GetEvidenceItems(evidenceType)
  local items = {}
  local evidenceItemTypes = {}
  evidenceItemTypes.blood = "evidence_blood"
  evidenceItemTypes.shell = "evidence_case"
  evidenceItemTypes.bullet = "evidence_projectil"

  local itemType = evidenceItemTypes[evidenceType]
  if not itemType then
    return items -- Return empty table if item type is not found
  end

  -- Search the inventory for the specified item type
  local searchResults = exports.ox_inventory:Search("slots", itemType)

  -- If items of the specified type are found
  if searchResults then
    for _, item in pairs(searchResults) do
      -- Populate the items table with the found item's information
      local newItem = {}
      newItem.slot = item.slot
      newItem.label = item.label or itemType -- Use itemType as label if item.label is nil
      newItem.count = item.count or 1      -- Default count to 1 if item.count is nil
      newItem.metadata = item.metadata or {} -- Default metadata to empty table if item.metadata is nil
      table.insert(items, newItem)
    end
  end
  return items
end

-- Register NUI callback for closing the app
RegisterNUICallback("closeApp", function(data, callback)
  -- Check if the analysis app UI is currently open
  if isUIOpen and currentUIType == "app" then
    -- Release NUI focus
    SetNuiFocus(false, false)
    isUIOpen = false
    currentUIType = nil

    -- Release input focus
    SetNuiFocusKeepInput(false)

    -- Send a message to the NUI to close the app
    local nuiMessage = {}
    nuiMessage.action = "closeApp"
    SendNUIMessage(nuiMessage)

    -- Invoke the callback function
    callback("ok")
  end
end)

-- Register NUI callback for getting items of a specific type
RegisterNUICallback("getItems", function(data, callback)
  -- Retrieve the items of the specified type
  local items = GetEvidenceItems(data.type)
  local playerJob = ESX.GetPlayerData().job.name

  -- Filter based on job
  if data.type == "blood" then
    if playerJob ~= "ambulance" then
        TriggerEvent('esx:showNotification', "~r~Vous n'avez pas l'expertise pour analyser ceci (Ambulance uniquement)")
        callback("error")
        return
    end
  else
    if playerJob ~= "police" and playerJob ~= "sheriff" then
        TriggerEvent('esx:showNotification', "~r~Vous n'avez pas l'expertise pour analyser ceci (Forces de l'ordre uniquement)")
        callback("error")
        return
    end
  end

  -- Send the items to the NUI
  local nuiMessage = {}
  nuiMessage.action = "showItemSelection"
  nuiMessage.items = items
  nuiMessage.type = data.type
  SendNUIMessage(nuiMessage)

  -- Invoke the callback
  callback("ok")
end)

-- Register NUI callback for confirming item selection
RegisterNUICallback("confirmItemSelection", function(data, callback)
  local evidenceType = data.type
  local selectedItems = data.selectedItems

  local availableItems = GetEvidenceItems(evidenceType) -- Get all available items

  for _, selectedIndex in pairs(selectedItems) do
    local itemIndex = selectedIndex + 1
    local selectedItem = availableItems[itemIndex]

    if selectedItem then
      -- Remove the item from the inventory on the server
      TriggerServerEvent("nz:scientifique:RemoveItemBySlot", selectedItem, evidenceType)

      -- Add a sample to the analysis app
      local nuiMessage = {}
      nuiMessage.action = "addSample"
      nuiMessage.type = evidenceType
      nuiMessage.data = selectedItem.metadata
      SendNUIMessage(nuiMessage)

      -- Notify the player that a sample has been added
      TriggerEvent("chat:addMessage", {
        args = {"Laboratoire", "Échantillon ajouté à l'analyse."}
      })
    end
  end

  -- Invoke the callback
  callback("ok")
end)

-- Register command to close the UI
RegisterCommand("closeui", function()
  if currentUIType == "document" then
    CloseDocumentUI()
  elseif currentUIType == "app" then
    CloseAnalysisAppUI()
  end
end, false)

-- Register net event for opening a document UI
RegisterNetEvent("nz:scientifique:openDocument", function(data)
  OpenDocumentUI(data)
end)

-- Register net event for opening the lab UI
RegisterNetEvent("nz:scientifique:openLab", function()
  OpenAnalysisAppUI()
end)

-- Register net event for closing the UI
RegisterNetEvent("nz:scientifique:closeUI", function()
  if currentUIType == "document" then
    CloseDocumentUI()
  elseif currentUIType == "app" then
    CloseAnalysisAppUI()
  end
end)

-- Create a thread to disable controls when the UI is open
Citizen.CreateThread(function()
  while true do
    Citizen.Wait(0) -- Yield the thread

    if isUIOpen then
      -- Disable controls to prevent player movement and actions
      DisableControlAction(0, 1, true)   -- LookLeftRight
      DisableControlAction(0, 2, true)   -- LookUpDown
      DisableControlAction(0, 24, true)  -- JUMP
      DisableControlAction(0, 257, true) -- Attack
      DisableControlAction(0, 25, true)  -- Aim
      DisableControlAction(0, 263, true) -- MeleeAttack2
      DisableControlAction(0, 32, true)  -- MOVE_LEFT
      DisableControlAction(0, 33, true)  -- MOVE_RIGHT
      DisableControlAction(0, 34, true)  -- MOVE_FORWARD
      DisableControlAction(0, 35, true)  -- MOVE_BACKWARD
    else
      Citizen.Wait(500) -- Wait longer if UI is not open
    end
  end
end)

-- Export function to show analysis results (called from other scripts)
exports("showAnnalyse", function(source, item)
  local metadata = item.metadata
  local itemType = metadata.type

  if itemType == "blood" then
    -- Show blood analysis results
    TriggerEvent("nz:scientifique:openDocument", {
      annalyse_title = "Rapport d'Analyse d'échantillon de sang",
      diameter_txt = "Prénom:",
      diameter = metadata.firstName,
      depth_txt = "Nom de famille:",
      depth = metadata.lastName,
      material_txt = "Groupe sanguin:",
      material = metadata.bloodType,
      serialNumber_txt = "Présence de poudre:",
      serialNumber = "oui",
      analysisDate = metadata.date,
      weaponType_txt = "Type d'arme",
      weaponType = "Arme à feu"
    })
  else
    -- Show other item analysis results
    local typeLabel = "Projectile"
    if itemType == "shell" then
      typeLabel = "Douille"
    end

    TriggerEvent("nz:scientifique:openDocument", {
      annalyse_title = "Rapport d'Analyse de " .. typeLabel,
      diameter = metadata.diameter,
      depth = "1.2 mm",
      material = metadata.material,
      serialNumber = metadata.weaponId,
      analysisDate = metadata.date,
      weaponType = "Pistolet Glock"
    })
  end
end)

-- Register NUI callback for analysis result callback
RegisterNUICallback("analysisResultCallback", function(data, callback)
  -- Trigger a server event to give the analysis result
  TriggerServerEvent("nz:scientifique:GiveAnnalyse", data)

  -- Invoke the callback to indicate success
  callback({ success = true })
end)

-- Register NUI callback for hiding the document
RegisterNUICallback("hideDocument", function(data, callback)
  -- Close the document UI
  CloseDocumentUI()

  -- Invoke the callback
  callback("ok")
end)