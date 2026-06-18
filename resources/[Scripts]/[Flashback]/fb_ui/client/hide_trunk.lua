-- Hide in Trunk System
-- Allows players to hide in vehicle trunks (French locale)

-- Get ESX framework
local ESX = exports.es_extended:getSharedObject()

-- Track if player is currently in trunk
local isPlayerInTrunk = false

-- Export function: Enter trunk
exports("enterTrunk", function(vehicleEntity)
  local playerPed = PlayerPedId()
  
  -- Don't allow entering trunk if already in a vehicle
  if IsPedInAnyVehicle(playerPed, false) then
    return
  end
  
  -- Check if trunk is unlocked (door lock status 1 = unlocked)
  local trunkLockStatus = GetVehicleDoorLockStatus(vehicleEntity)
  
  if trunkLockStatus == 1 then
    -- Open the trunk (door index 5 = trunk)
    SetVehicleDoorOpen(vehicleEntity, 5, false, false)
    
    -- Attach player to trunk
    AttachEntityToEntity(
      playerPed,
      vehicleEntity,
      -1,
      0.0, -2.2, 0.5,  -- Position offset
      0.0, 0.0, 0.0,   -- Rotation
      false, false, false, false, 20, true
    )
    
    -- Load and play lying down animation
    ESX.Streaming.RequestAnimDict("timetable@floyd@cryingonbed@base")
    TaskPlayAnim(
      playerPed,
      "timetable@floyd@cryingonbed@base",
      "base",
      8.0, -8.0, -1, 1, 0,
      false, false, false
    )
    
    -- Wait for animation to start
    Wait(50)
    
    -- Mark player as in trunk
    isPlayerInTrunk = true
    
    -- Hide player and darken screen
    SetEntityVisible(playerPed, false, false)
    SetTimecycleModifier("NG_blackout")
    SetTimecycleModifierStrength(0.9999)
    DisplayRadar(false)
    
    -- Create thread to show trunk messages and handle escape
    Citizen.CreateThread(function()
      while isPlayerInTrunk do
        Wait(0)
        
        -- Display trunk messages
        DrawTextAtBottom("Vous êtes dans un coffre")
        ESX.ShowHelpNotification("Appuyez sur G pour sortir")
      end
    end)
  else
    -- Trunk is locked
    ESX.ShowNotification("~r~Le coffre est fermé.")
  end
end)

-- Main thread: Handle exiting trunk (G key = 47)
Citizen.CreateThread(function()
  while true do
    Wait(0)
    
    if isPlayerInTrunk then
      if IsControlJustReleased(0, 47) then  -- G key
        local playerPed = PlayerPedId()
        local attachedToVehicle = GetEntityAttachedTo(playerPed)
        
        if DoesEntityExist(attachedToVehicle) then
          -- Close trunk door
          SetVehicleDoorShut(attachedToVehicle, 5, false)
          
          -- Detach player from trunk
          DetachEntity(playerPed, true, true)
          
          -- Clear animations and restore player
          ClearPedTasks(playerPed)
          SetEntityVisible(playerPed, true, false)
          SetEntityCollision(playerPed, true, true)
          
          -- Restore screen effects
          ClearTimecycleModifier()
          DisplayRadar(true)
          
          -- Teleport player outside vehicle (behind it)
          local ejectPosition = GetOffsetFromEntityInWorldCoords(attachedToVehicle, 0.0, -3.0, 0.0)
          SetEntityCoords(playerPed, ejectPosition)
          
          isPlayerInTrunk = false
        else
          -- Vehicle no longer exists
          ESX.ShowNotification("~r~Problème avec le véhicule.")
          isPlayerInTrunk = false
        end
      end
    else
      Wait(500)
    end
  end
end)

-- Draw text at bottom of screen (utility function)
function DrawTextAtBottom(text)
  SetTextFont(0)
  SetTextProportional(true)
  SetTextScale(0.5, 0.5)
  SetTextColour(255, 255, 255, 255)
  SetTextJustification(1)
  SetTextEntry("STRING")
  AddTextComponentString(text)
  DrawText(0.4, 0.95)
end