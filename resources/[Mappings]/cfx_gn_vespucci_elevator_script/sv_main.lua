local ElevatorStates = {}

local function debugPrint(...)
    if Elevator.Config and Elevator.Config.IsDev then
        print("[gn:elevator]", ...)
    end
end

local function now()
    return GetNetworkTime and GetNetworkTime() or GetGameTimer()
end

local function setStateKey(elevatorId, suffix, value)
    local key = GetStateKey(elevatorId, suffix)
    if key then
        GlobalState[key] = value
    end
end

local function setStateValue(elevatorId, newState)
    local state = ElevatorStates[elevatorId]
    if not state then return end

    state.state = newState
    setStateKey(elevatorId, "state", newState)
    setStateKey(elevatorId, "time", now())
end

local function setCurrentFloor(elevatorId, floor)
    local state = ElevatorStates[elevatorId]
    if not state then return end

    state.currentFloor = floor
    setStateKey(elevatorId, "currentFloor", floor)
end

local function setTargetFloor(elevatorId, floor)
    local state = ElevatorStates[elevatorId]
    if not state then return end

    state.targetFloor = floor
    setStateKey(elevatorId, "targetFloor", floor)
end

local function getElevatorConfig(elevatorId)
    local cfg = Elevator and Elevator.Config and Elevator.Config.States
    if cfg then
        return cfg[elevatorId]
    end
    return nil
end

local function getDefaultFloor(cfg)
    if not cfg or not cfg.floors then
        return 1
    end

    if cfg.defaultFloor and cfg.floors[cfg.defaultFloor] then
        return cfg.defaultFloor
    end

    return 1
end

local function secondsToMs(value)
    return math.floor(math.max(0, (value or 0) * 1000))
end

local function initializeElevator(elevatorId, cfg)
    local defaultFloor = getDefaultFloor(cfg)

    ElevatorStates[elevatorId] = {
        currentFloor = defaultFloor,
        targetFloor = defaultFloor,
        queue = {},
        busy = false,
        state = "idle"
    }

    setCurrentFloor(elevatorId, defaultFloor)
    setTargetFloor(elevatorId, defaultFloor)
    setStateValue(elevatorId, "idle")
end

local function initializeAllElevators()
    local configs = Elevator and Elevator.Config and Elevator.Config.States
    if not configs then return end

    for elevatorId, cfg in pairs(configs) do
        initializeElevator(elevatorId, cfg)
    end
end

AddEventHandler("onResourceStart", function(resName)
    if resName ~= GetCurrentResourceName() then return end
    initializeAllElevators()
end)

if GetResourceState(GetCurrentResourceName()) == "started" then
    initializeAllElevators()
end

local function playDoorSequence(elevatorId)
    local cfg = Elevator.Config
    local openTime = secondsToMs(cfg.DoorOpenTime or 2.0)
    local waitTime = secondsToMs(cfg.DoorWaitTime or 1.0)
    local closeTime = secondsToMs(cfg.DoorCloseTime or 2.0)

    setStateValue(elevatorId, "doors_opening")
    Wait(openTime)

    setStateValue(elevatorId, "doors_open")
    Wait(waitTime)

    setStateValue(elevatorId, "doors_closing")
    Wait(closeTime)

    setStateValue(elevatorId, "idle")
end

local function runElevatorSequence(elevatorId, targetFloor)
    local cfg = getElevatorConfig(elevatorId)
    local state = ElevatorStates[elevatorId]
    if not cfg or not state then return end

    local currentFloor = state.currentFloor or targetFloor

    if currentFloor ~= targetFloor then
        local closeTime = secondsToMs(Elevator.Config.DoorCloseTime or 2.0)
        setStateValue(elevatorId, "doors_closing")
        Wait(closeTime)

        setStateValue(elevatorId, "moving")
        setStateKey(elevatorId, "time", now())

        local floorsToTravel = math.max(1, math.abs(targetFloor - currentFloor))
        local travelTime = floorsToTravel * secondsToMs(Elevator.Config.MoveTime or 4.0)
        Wait(travelTime)

        setCurrentFloor(elevatorId, targetFloor)
        setStateKey(elevatorId, "time", now())
    else
        setStateKey(elevatorId, "time", now())
    end

    playDoorSequence(elevatorId)
end

local function processNextInQueue(elevatorId)
    local state = ElevatorStates[elevatorId]
    if not state or state.busy then return end

    local nextFloor = table.remove(state.queue, 1)
    if not nextFloor then return end

    state.busy = true
    setTargetFloor(elevatorId, nextFloor)

    CreateThread(function()
        local ok, err = pcall(runElevatorSequence, elevatorId, nextFloor)
        if not ok then
            print(("[gn:elevator] Failed to process elevator %s: %s"):format(elevatorId, err))
        end
        state.busy = false
        processNextInQueue(elevatorId)
    end)
end

local function queueElevatorRequest(elevatorId, floor)
    local cfg = getElevatorConfig(elevatorId)
    local state = ElevatorStates[elevatorId]
    if not cfg or not state then return end
    if type(floor) ~= "number" or not cfg.floors or not cfg.floors[floor] then return end

    if state.busy then
        if state.targetFloor == floor then return end
        for _, queuedFloor in ipairs(state.queue) do
            if queuedFloor == floor then
                return
            end
        end
        table.insert(state.queue, floor)
        debugPrint("Queueing elevator", elevatorId, "for floor", floor)
    else
        state.busy = true
        setTargetFloor(elevatorId, floor)
        CreateThread(function()
            local ok, err = pcall(runElevatorSequence, elevatorId, floor)
            if not ok then
                print(("[gn:elevator] Failed to process elevator %s: %s"):format(elevatorId, err))
            end
            state.busy = false
            processNextInQueue(elevatorId)
        end)
    end
end

RegisterNetEvent("gn:elevator", function(action, payload)
    if type(action) ~= "string" or type(payload) ~= "table" then return end

    local elevatorId = payload.elevator
    local floor = payload.floor

    if type(elevatorId) ~= "string" or type(floor) ~= "number" then return end

    elevatorId = elevatorId
    floor = math.floor(floor)

    if action == "call" or action == "move" then
        queueElevatorRequest(elevatorId, floor)
    end
end)
