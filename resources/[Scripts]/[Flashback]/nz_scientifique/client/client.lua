local ESX = exports.es_extended:getSharedObject()
local PlayerJob = {}

Citizen.CreateThread(function()
    while not ESX do
        ESX = exports.es_extended:getSharedObject()
        Citizen.Wait(100)
    end
    
    while not ESX.GetPlayerData().job do
        Citizen.Wait(100)
    end
    
    PlayerJob = ESX.GetPlayerData().job
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerJob = job
end)

local isScientifiqueEnabled = false -- Flag to track if scientifique mode is enabled
local dataFilePath = "data/data.json" -- Path to the data JSON file
local resourceName = "nz_scientifique" -- Resource name
local dataFileContent = LoadResourceFile(resourceName, dataFilePath) -- Load the content of the data file

local jsonData = json.decode(dataFileContent or "[]") -- Decode the JSON data, default to empty array if file not found

-- Function to draw 3D text on the screen
local function draw3DText(position, text)
  local onScreen, screenX, screenY = GetScreenCoordFromWorldCoord(position.x, position.y, position.z)
  
  if onScreen then
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(screenX, screenY)
  end
end

local function hasJobForEvidence(evidenceType)
    return true -- Removed job check logic
end

-- Function to draw a 3D line between two points
local function drawLine3D(startPosition, endPosition, red, green, blue, alpha)
  DrawLine(startPosition.x, startPosition.y, startPosition.z, endPosition.x, endPosition.y, endPosition.z, red, green, blue, alpha)
end

DrawLine3D = drawLine3D -- Assign the drawLine3D function to a global variable

-- Register network event to refresh evidence
RegisterNetEvent("nz:scientifique:refreshEvidence", function(evidenceData)
  jsonData = evidenceData -- Update the local evidence data with the received data
end)

-- Create a thread for handling shooting and damage events
Citizen.CreateThread(function()
  while true do
    Citizen.Wait(10) -- Wait for a short duration

    if IsPedShooting(PlayerPedId()) then -- Check if the player is shooting
      local playerPed = PlayerPedId() -- Get the player's ped
      local playerCoords = GetEntityCoords(playerPed) -- Get player's coordinates
      local currentWeapon = exports.ox_inventory:getCurrentWeapon() -- Get the current weapon from ox_inventory

      local weaponSerial = currentWeapon.metadata.serial -- Get the weapon's serial number
      local weaponRegistered = currentWeapon.metadata.registered -- Get the weapon registration status
      local weaponAmmo = currentWeapon.ammo -- Get current ammo
      local boneIndex = GetPedBoneIndex(playerPed, 57005)
      local muzzleCoords = GetWorldPositionOfEntityBone(playerPed, boneIndex)
      TriggerServerEvent("nz:scientifique:createDouilleEvidence", playerCoords, weaponSerial, weaponAmmo, weaponRegistered)

      local cameraCoords = GetGameplayCamCoords() -- Get camera coordinates
      local cameraRotation = GetGameplayCamRot(0) -- Get camera rotation
      local sinValue = -math.sin(math.rad(cameraRotation.z)) * math.abs(math.cos(math.rad(cameraRotation.x)))
      local cosValue = math.cos(math.rad(cameraRotation.z)) * math.abs(math.cos(math.rad(cameraRotation.x)))
      local directionVector = vector3(sinValue, cosValue, math.sin(math.rad(cameraRotation.x)))
      
      local weaponRange = GetMaxRangeOfCurrentPedWeapon(playerPed)
      
      local raycastEndCoords = vector3(
          muzzleCoords.x + directionVector.x * weaponRange,
          muzzleCoords.y + directionVector.y * weaponRange,
          muzzleCoords.z + directionVector.z * weaponRange
      )

      local rayHandle = StartShapeTestRay(muzzleCoords.x, muzzleCoords.y, muzzleCoords.z, raycastEndCoords.x, raycastEndCoords.y, raycastEndCoords.z, -1, playerPed, 0)

      local retval, hit, hitPosition, normal, entityHit = GetShapeTestResult(rayHandle)

      if hit == 1 or hit == true then
        local distanceToHit = Vdist(muzzleCoords.x, muzzleCoords.y, muzzleCoords.z, hitPosition.x, hitPosition.y, hitPosition.z)
        if weaponRange >= distanceToHit then
          TriggerServerEvent("nz:scientifique:createBulletImpactEvidence", hitPosition, weaponSerial, weaponAmmo, weaponRegistered, muzzleCoords)
        end
      end
    else
      if HasEntityBeenDamagedByWeapon(PlayerPedId(), 0, 2) then -- Check if the player has been damaged by a weapon
        ClearEntityLastDamageEntity(PlayerPedId()) -- Clear the last damage entity
        local playerCoords = GetEntityCoords(PlayerPedId()) -- Get player's coordinates
        local playerId = GetPlayerServerId(PlayerId()) -- Get player's server ID
        TriggerServerEvent("nz:scientifique:createBloodEvidence", playerCoords, playerId) -- Trigger server event to create blood evidence
      end
    end
  end
end)

-- Create a thread to manage scientifique mode activation
Citizen.CreateThread(function()
  while true do
    Citizen.Wait(100) -- Wait for a short duration

    local playerPed = PlayerPedId() -- Get the player's ped
    local selectedWeaponHash = GetSelectedPedWeapon(playerPed) -- Get the hash of the selected weapon

    if selectedWeaponHash == config.weaponHash then -- Check if the selected weapon matches the configured weapon hash
      if IsControlPressed(1, 25) then -- Check if the specified control is pressed
        if not isScientifiqueEnabled then -- Check if scientifique mode is not already enabled
          isScientifiqueEnabled = true -- Enable scientifique mode
        end
      end
    else
      if isScientifiqueEnabled then -- Check if scientifique mode is enabled
        isScientifiqueEnabled = false -- Disable scientifique mode
      end
    end
  end
end)

-- Create a thread to handle evidence display and interaction
Citizen.CreateThread(function()
  while true do
    if isScientifiqueEnabled then -- Check if scientifique mode is enabled
      if jsonData then -- Check if evidence data is available
        local playerPed = PlayerPedId() -- Get the player's ped
        local playerCoords = GetEntityCoords(playerPed) -- Get player's coordinates
        local closestEvidence = nil -- Initialize closest evidence variable
        local closestDistance = 7 -- Maximum distance to consider evidence

        for evidenceKey, evidenceData in pairs(jsonData) do -- Iterate through the evidence data
          local distanceToEvidence = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, evidenceData.pos.x, evidenceData.pos.y, evidenceData.pos.z) -- Calculate distance to evidence

          if distanceToEvidence < 7 then -- Check if evidence is within range
            if closestDistance > distanceToEvidence then -- Check if this evidence is closer than the current closest
              closestDistance = distanceToEvidence -- Update closest distance
              closestEvidence = { -- Store the evidence data
                key = evidenceKey,
                data = evidenceData,
                distance = distanceToEvidence
              }
            end

            if evidenceData.type == "douille" then -- Check if the evidence type is "douille"
              draw3DText(evidenceData.pos, "douille ~n~E pour ramasser") -- Display 3D text for "douille" evidence
            elseif evidenceData.type == "impact" then -- Check if the evidence type is "impact"
              draw3DText(evidenceData.pos, "Impact de balle ~n~E pour ramasser") -- Display 3D text for "impact" evidence
              if evidenceData.shooterPos then -- Check if shooter position is available
                local shooterPosition = vector3(evidenceData.shooterPos.x, evidenceData.shooterPos.y, evidenceData.shooterPos.z)
                local impactPosition = vector3(evidenceData.pos.x, evidenceData.pos.y, evidenceData.pos.z)
                drawLine3D(shooterPosition, impactPosition, 255, 0, 0, 200)
              end
            elseif evidenceData.type == "blood" then -- Check if the evidence type is "blood"
              draw3DText(evidenceData.pos, "trace de sang ~n~E pour ramasser") -- Display 3D text for "blood" evidence
            end
          end
        end

        if closestEvidence then -- Check if there is a closest evidence
          if IsControlJustPressed(0, 38) then -- Check if the interaction control is pressed
            TriggerServerEvent("nz:scientifique:catchevidence", closestEvidence, closestEvidence.key) -- Trigger server event to collect evidence
            jsonData[closestEvidence.key] = nil -- Optimistic removal to hide text immediately
          end
        end
      end
    else
      Citizen.Wait(1000) -- Wait longer if scientifique mode is not enabled
    end
    Citizen.Wait(0) -- Yield the thread
  end
end)