local registerNetEvent = RegisterNetEvent

-- Event to create a shell casing evidence
registerNetEvent("nz:scientifique:createDouilleEvidence", function(position, weaponId, ammoCount, isRegistered)
  local evidenceFile = "data/data.json"
  local resourceName = "nz_scientifique"

  -- Load existing evidence data from the JSON file
  local fileContent = LoadResourceFile(resourceName, evidenceFile)
  local evidenceData = json.decode(fileContent or "[]") -- If file doesn't exist, initialize with an empty array

  -- Get the current date and time
  local currentDate = os.date("%Y-%m-%d %H:%M:%S")

  -- Create a new evidence object
  local newEvidence = {}
  newEvidence.pos = {x = position.x, y = position.y, z = position.z - 1} -- Adjust Z position
  newEvidence.weaponId = weaponId
  newEvidence.date = currentDate
  newEvidence.ammo = ammoCount
  newEvidence.registered = isRegistered
  newEvidence.type = "douille" -- Type of evidence: shell casing

  -- Add the new evidence to the existing data
  table.insert(evidenceData, newEvidence)

  -- Save the updated evidence data back to the JSON file
  SaveResourceFile(resourceName, evidenceFile, json.encode(evidenceData), -1)

  -- Trigger a client event to refresh the evidence on the client-side
  TriggerClientEvent("nz:scientifique:refreshEvidence", -1, evidenceData)
end)

-- Event to create a bullet impact evidence
registerNetEvent("nz:scientifique:createBulletImpactEvidence", function(impactPosition, weaponId, ammoCount, isRegistered, shooterPosition)
  local evidenceFile = "data/data.json"
  local resourceName = "nz_scientifique"

  -- Load existing evidence data from the JSON file
  local fileContent = LoadResourceFile(resourceName, evidenceFile)
  local evidenceData = json.decode(fileContent or "[]") -- If file doesn't exist, initialize with an empty array

  -- Get the current date and time
  local currentDate = os.date("%Y-%m-%d %H:%M:%S")

  -- Create a new evidence object
  local newEvidence = {}
  newEvidence.pos = {x = impactPosition.x, y = impactPosition.y, z = impactPosition.z}
  if shooterPosition then
    newEvidence.shooterPos = {x = shooterPosition.x, y = shooterPosition.y, z = shooterPosition.z}
  end
  newEvidence.weaponId = weaponId
  newEvidence.date = currentDate
  newEvidence.ammo = ammoCount
  newEvidence.registered = isRegistered
  newEvidence.type = "impact" -- Type of evidence: bullet impact

  -- Add the new evidence to the existing data
  table.insert(evidenceData, newEvidence)

  -- Save the updated evidence data back to the JSON file
  SaveResourceFile(resourceName, evidenceFile, json.encode(evidenceData), -1)

  -- Trigger a client event to refresh the evidence on the client-side
  TriggerClientEvent("nz:scientifique:refreshEvidence", -1, evidenceData)
end)

-- Get ESX object
ESX = exports.es_extended:getSharedObject()

-- Event to create blood evidence
registerNetEvent("nz:scientifique:createBloodEvidence", function(position, playerId)
  local evidenceFile = "data/data.json"
  local resourceName = "nz_scientifique"

  -- Load existing evidence data from the JSON file
  local fileContent = LoadResourceFile(resourceName, evidenceFile)
  local evidenceData = json.decode(fileContent or "[]") -- If file doesn't exist, initialize with an empty array

  -- Get the current date and time
  local currentDate = os.date("%Y-%m-%d %H:%M:%S")

  -- Get player data from the playerId
  local player = ESX.GetPlayerFromId(playerId)

  -- Create a new evidence object
  local newEvidence = {}
  newEvidence.pos = {x = position.x, y = position.y, z = position.z}
  newEvidence.firstName = player.variables.firstName
  newEvidence.lastName = player.variables.lastName
  newEvidence.date = currentDate
  newEvidence.type = "blood" -- Type of evidence: blood

  -- Add the new evidence to the existing data
  table.insert(evidenceData, newEvidence)

  -- Save the updated evidence data back to the JSON file
  SaveResourceFile(resourceName, evidenceFile, json.encode(evidenceData), -1)

  -- Trigger a client event to refresh the evidence on the client-side
  TriggerClientEvent("nz:scientifique:refreshEvidence", -1, evidenceData)
end)

-- Event to remove evidence by index
registerNetEvent("nz:scientifique:removeEvidence", function(evidenceIndex)
  evidenceIndex = tonumber(evidenceIndex)
  local evidenceFile = "data/data.json"
  local resourceName = "nz_scientifique"

  -- Load existing evidence data from the JSON file
  local fileContent = LoadResourceFile(resourceName, evidenceFile)
  local evidenceData = json.decode(fileContent or "[]") -- If file doesn't exist, initialize with an empty array

  if evidenceData then
    if evidenceData[evidenceIndex] then
      -- Remove the evidence from the data
      table.remove(evidenceData, evidenceIndex)

      -- Save the updated evidence data back to the JSON file
      SaveResourceFile(resourceName, evidenceFile, json.encode(evidenceData), -1)

      -- Trigger a client event to refresh the evidence on the client-side
      TriggerClientEvent("nz:scientifique:refreshEvidence", -1, evidenceData)
    else
      print("id innexistant: ", evidenceIndex) -- Log if the index doesn't exist
    end
  end
end)


-- Lab Management

local pointsFile = "data/point.json"

-- Helper to load points
local function loadPoints()
    local fileContent = LoadResourceFile(GetCurrentResourceName(), pointsFile)
    return json.decode(fileContent or "[]")
end

-- Helper to save points
local function savePoints(points)
    SaveResourceFile(GetCurrentResourceName(), pointsFile, json.encode(points), -1)
    TriggerClientEvent("nz:scientifique:updateDataPoints", -1, points)
end

-- Callback to get all points
ESX.RegisterServerCallback("nz:scientifique:getAllPoints", function(source, cb)
    local points = loadPoints()
    cb(points)
end)

-- Callback to get next ID
ESX.RegisterServerCallback("nz:scientifique:getNextId", function(source, cb)
    local points = loadPoints()
    local maxId = 0
    for _, point in ipairs(points) do
        if point.id and point.id > maxId then
            maxId = point.id
        end
    end
    cb(maxId + 1)
end)

-- Event to save a new point
RegisterNetEvent("nz:scientifique:saveDataPoint", function(newPoint)
    local points = loadPoints()
    table.insert(points, newPoint)
    savePoints(points)
end)

-- Event to rename a point
RegisterNetEvent("nz:scientifique:renamePoint", function(id, newName)
    local points = loadPoints()
    for _, point in ipairs(points) do
        if point.id == id then
            point.name = newName
            break
        end
    end
    savePoints(points)
end)

-- Event to change point position
RegisterNetEvent("nz:scientifique:changePointPos", function(id, newPos)
    local points = loadPoints()
    for _, point in ipairs(points) do
        if point.id == id then
            point.pos = newPos
            break
        end
    end
    savePoints(points)
end)

-- Event to delete a point
RegisterNetEvent("nz:scientifique:deletePoint", function(id)
    local points = loadPoints()
    for i, point in ipairs(points) do
        if point.id == id then
            table.remove(points, i)
            break
        end
    end
    savePoints(points)
end)

