--[[
    FiveM Elevator System - NUI Interface Management
    
    This script manages the elevator floor selection interface:
    - Opening/closing the UI
    - Sending floor data to the NUI
    - Handling floor selection callbacks
    - Managing NUI focus state
]]

-- =====================================================
-- STATE TRACKING
-- =====================================================

--- Tracks whether the elevator interface is currently visible
local isInterfaceVisible = false

-- =====================================================
-- INTERFACE MANAGEMENT FUNCTIONS
-- =====================================================

--- Open the elevator floor selection interface
--- @param elevatorId string The elevator identifier
function OpenElevatorInterface(elevatorId)
    -- Prevent opening if already visible
    if isInterfaceVisible then
        CloseElevatorInterface()
        return
    end
    
    local config = Elevator.Config.States[elevatorId]
    
    -- Build floor button data for the NUI
    local floorButtons = {}
    for floorIndex, floorData in pairs(config.floors) do
        table.insert(floorButtons, {
            floor = floorIndex,
            label = floorData.label,
            indicator = floorData.indicator,
        })
    end
    
    -- Get current elevator state
    local currentFloor = GlobalState[GetStateKey(elevatorId, "currentFloor")] or 1
    local targetFloor = GlobalState[GetStateKey(elevatorId, "targetFloor")] or 1
    
    -- Send floor data to NUI
    SendNUIMessage({
        action = "setFloors",
        data = {
            elevatorId = elevatorId,
            currentFloor = currentFloor,
            floorButtons = floorButtons,
            nextFloor = targetFloor,
        }
    })
    
    -- Show the interface
    SendNUIMessage({
        action = "setVisible",
        data = true
    })
    
    -- Update state and enable NUI focus
    isInterfaceVisible = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
end

--- Close the elevator floor selection interface
function CloseElevatorInterface()
    isInterfaceVisible = false
    
    -- Hide the interface
    SendNUIMessage({
        action = "setVisible",
        data = false
    })
    
    -- Disable NUI focus
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
end

--- Check if the elevator interface is currently visible
--- @return boolean True if interface is visible
function IsElevatorInterfaceVisible()
    return isInterfaceVisible
end

-- =====================================================
-- NUI CALLBACKS
-- =====================================================

--- Handle floor selection from the NUI
--- Triggered when player clicks a floor button
RegisterNUICallback("setNewFloor", function(data, cb)
    local floorIndex = data.floorIndex
    local elevatorId = data.elevatorId
    
    -- Send server event to move elevator
    TriggerServerEvent("gn:elevator", "move", {
        elevator = elevatorId,
        floor = floorIndex
    })
    
    -- Close interface after selection
    CloseElevatorInterface()
    
    -- Acknowledge callback
    cb(true)
end)

--- Handle NUI ready event
--- Triggered when the NUI has finished loading
RegisterNUICallback("ready", function(data, cb)
    cb({ ok = true })
end)

--- Handle NUI close event
--- Triggered when player closes the interface via UI
RegisterNUICallback("close", function(data, cb)
    CloseElevatorInterface()
    cb("ok")
end)

-- =====================================================
-- DEVELOPER COMMANDS
-- =====================================================

if Elevator.Config.IsDev then
    --- Debug command to open the first elevator interface
    RegisterCommand("elevator", function()
        OpenElevatorInterface("first_elevator")
    end, false)
end