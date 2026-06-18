-- Get ESX shared object
ESX = exports.es_extended.getSharedObject(exports.es_extended)

-- Event to save a data point
RegisterServerEvent("nz:scientifique:saveDataPoint")
function SaveDataPoint(dataPoint)
  local fileName = "data/point.json"
  local resourceName = "nz_scientifique"

  -- Load the data points file
  local fileContent = LoadResourceFile(resourceName, fileName)

  -- If the file doesn't exist, create a new one
  if not fileContent then
    print("Impossible de charger " .. fileName .. " depuis " .. resourceName .. ". Création d'un nouveau fichier.")
    fileContent = "[]" -- Initialize with an empty JSON array
  end

  -- Decode the JSON data
  local dataPoints = json.decode(fileContent)
  if not dataPoints then
    dataPoints = {} -- Initialize as an empty table if decoding fails
  end

  -- Insert the new data point
  table.insert(dataPoints, dataPoint)

  -- Save the updated data points to the file
  local encodedData = json.encode(dataPoints)
  local saveSuccess = SaveResourceFile(resourceName, fileName, encodedData, -1)

  if saveSuccess then
    -- Debug print of JSON
    -- local indentOptions = { indent = true }
    -- print(json.encode(dataPoints, indentOptions))

    -- Trigger client events to update data points
    TriggerClientEvent("nz:scientifique:updateDataPoints", -1, dataPoints)
    TriggerClientEvent("nz:scientifique:refreshPoint", -1)
  end
end

-- Event to rename a data point
RegisterNetEvent("nz:scientifique:renamePoint")
function RenameDataPoint(pointId, newName)
  if not pointId or not newName then
    return -- Exit if ID or new name is missing
  end

  local fileName = "data/point.json"
  local resourceName = "nz_scientifique"

  -- Load the data points file
  local fileContent = LoadResourceFile(resourceName, fileName)
  if not fileContent then
    return -- Exit if file loading fails
  end

  -- Decode the JSON data
  local dataPoints = json.decode(fileContent)
  if not dataPoints then
    dataPoints = {} -- Initialize as an empty table if decoding fails
  end

  local pointFound = false
  -- Iterate through the data points to find the one with the matching ID
  for i, point in ipairs(dataPoints) do
    if point.id == pointId then
      point.name = newName
      pointFound = true
      break -- Exit the loop once the point is found and updated
    end
  end

  if not pointFound then
    return -- Exit if point not found
  end

  -- Save the updated data points to the file
  local encodedData = json.encode(dataPoints)
  local saveSuccess = SaveResourceFile(resourceName, fileName, encodedData, -1)

  if saveSuccess then
    -- Trigger client events to update data points
    TriggerClientEvent("nz:scientifique:updateDataPoints", -1, dataPoints)
    TriggerClientEvent("nz:scientifique:refreshPoint", -1)
  end
end

-- Event to change a data point's position
RegisterNetEvent("nz:scientifique:changePointPos")
function ChangeDataPointPosition(pointId, newPosition)
  if not pointId or not newPosition then
    return -- Exit if ID or new position is missing
  end

  local fileName = "data/point.json"
  local resourceName = "nz_scientifique"

  -- Load the data points file
  local fileContent = LoadResourceFile(resourceName, fileName)
  if not fileContent then
    return -- Exit if file loading fails
  end

  -- Decode the JSON data
  local dataPoints = json.decode(fileContent)
  if not dataPoints then
    dataPoints = {} -- Initialize as an empty table if decoding fails
  end

  local pointFound = false
  -- Iterate through the data points to find the one with the matching ID
  for i, point in ipairs(dataPoints) do
    if point.id == pointId then
      point.pos = newPosition
      pointFound = true
      break -- Exit the loop once the point is found and updated
    end
  end

  if not pointFound then
    return -- Exit if point not found
  end

  -- Save the updated data points to the file
  local encodedData = json.encode(dataPoints)
  local saveSuccess = SaveResourceFile(resourceName, fileName, encodedData, -1)

  if saveSuccess then
    -- Trigger client events to update data points
    TriggerClientEvent("nz:scientifique:updateDataPoints", -1, dataPoints)
    TriggerClientEvent("nz:scientifique:refreshPoint", -1)
  end
end

-- Event to delete a data point
RegisterNetEvent("nz:scientifique:deletePoint")
function DeleteDataPoint(pointId)
  if not pointId then
    return -- Exit if ID is missing
  end

  local fileName = "data/point.json"
  local resourceName = "nz_scientifique"

  -- Load the data points file
  local fileContent = LoadResourceFile(resourceName, fileName)
  if not fileContent then
    return -- Exit if file loading fails
  end

  -- Decode the JSON data
  local dataPoints = json.decode(fileContent)
  if not dataPoints then
    dataPoints = {} -- Initialize as an empty table if decoding fails
  end

  local pointFound = false
  -- Iterate through the data points to find the one with the matching ID
  for i, point in ipairs(dataPoints) do
    if point.id == pointId then
      table.remove(dataPoints, i)
      pointFound = true
      break -- Exit the loop once the point is found and removed
    end
  end

  if not pointFound then
    return -- Exit if point not found
  end

  -- Save the updated data points to the file
  local encodedData = json.encode(dataPoints)
  local saveSuccess = SaveResourceFile(resourceName, fileName, encodedData, -1)

  if saveSuccess then
    -- Trigger client events to update data points
    TriggerClientEvent("nz:scientifique:updateDataPoints", -1, dataPoints)
    TriggerClientEvent("nz:scientifique:refreshPoint", -1)
  end
end

-- Callback to get the next available ID
ESX.RegisterServerCallback("nz:scientifique:getNextId", function(source, cb)
  local fileName = "data/point.json"
  local resourceName = "nz_scientifique"

  -- Load the data points file
  local fileContent = LoadResourceFile(resourceName, fileName)
  if not fileContent then
    cb(1) -- If file doesn't exist, start with ID 1
    return
  end

  -- Decode the JSON data
  local dataPoints = json.decode(fileContent)
  if not dataPoints then
    dataPoints = {} -- Initialize as an empty table if decoding fails
  end

  local maxId = 0
  -- Iterate through existing data points to find the maximum ID
  for i, point in ipairs(dataPoints) do
    if point.id and maxId < point.id then
      maxId = point.id
    end
  end

  cb(maxId + 1) -- Return the next available ID
end)

-- Callback to get all data points
ESX.RegisterServerCallback("nz:scientifique:getAllPoints", function(source, cb)
  local fileName = "data/point.json"
  local resourceName = "nz_scientifique"

  -- Load the data points file
  local fileContent = LoadResourceFile(resourceName, fileName)
  if not fileContent then
    cb({}) -- If file doesn't exist, return an empty table
    return
  end

  -- Decode the JSON data
  local dataPoints = json.decode(fileContent)
  if not dataPoints then
    dataPoints = {} -- Initialize as an empty table if decoding fails
  end

  cb(dataPoints) -- Return all data points
end)