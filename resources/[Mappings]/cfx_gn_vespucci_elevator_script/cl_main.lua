--[[
    FiveM Elevator System - Client Script
    
    This script manages elevator entities, floor transitions, door states, and player interactions.
    Features:
    - Multi-floor elevator system
    - Smooth movement transitions between floors
    - Automatic door management
    - Entity attachment when moving
    - Render target displays for floor indicators
    - Sound effects for movement
    - IPL and interior entity set management
]]

-- =====================================================
-- STATE MANAGEMENT
-- =====================================================

--- @class ElevatorState
--- @field isNearby boolean Whether player is near this elevator
--- @field entity number The elevator entity handle
--- @field renderTarget number Primary render target ID
--- @field renderTarget2 number Secondary render target ID
--- @field soundId number Active sound effect ID
--- @field previousState string Previous elevator state for transition detection
--- @field loadedIpls table<string, boolean> IPLs loaded for this elevator
--- @field loadedInteriors table<number, table> Interior IDs and their entity sets
--- @field leftDoor number Left door entity handle
--- @field rightDoor number Right door entity handle
--- @field doorOffset vector3 Offset from base door position
--- @field doorDimensions vector3 Door model dimensions
--- @field isInElevator boolean Whether player is currently inside
--- @field isAttached boolean Whether entities are attached during movement
--- @field attachedEntities table<number, boolean> Map of attached entity handles
--- @field isCalling boolean Whether elevator call animation is in progress

local elevatorStates = {}
local controllerState = {}

-- Controls to disable when elevator interface is visible
local DISABLED_CONTROLS = {
    0, 1, 2, 3, 4, 5, 6, 18, 24, 25, 37, 68, 69, 70, 
    81, 82, 91, 92, 142, 182, 199, 200, 245, 257
}

-- =====================================================
-- LOCALIZATION
-- =====================================================

--- Get the appropriate localization table based on config
--- @return table Localized phrases
local function GetLocalizedPhrases()
    local phrases = Elevator.Config.Phrases[Elevator.Config.Language]
    if not phrases then
        phrases = Elevator.Config.Phrases.en -- Fallback to English
    end
    return phrases
end

local phrases = GetLocalizedPhrases()

-- =====================================================
-- UTILITY FUNCTIONS
-- =====================================================

--- Get entity matrix (Right, Forward, Up, Position)
--- @param entity number Entity handle
--- @return vector3 Right vector
--- @return vector3 Forward vector
--- @return vector3 Up vector
--- @return vector3 Position
local function GetEntityMatrix(entity)
    local f = GetEntityForwardVector(entity)
    local u = vector3(0, 0, 1)
    local r = vector3(f.y, -f.x, 0) -- Cross(Forward, Up)
    local p = GetEntityCoords(entity)
    return r, f, u, p
end

-- =====================================================
-- INITIALIZATION
-- =====================================================

--- Initialize elevator state entries for all configured elevators
local function InitializeElevatorStates()
    for elevatorId, _ in pairs(Elevator.Config.States) do
        elevatorStates[elevatorId] = {
            isNearby = false,
            entity = nil,
            renderTarget = nil,
            soundId = nil,
            previousState = nil
        }
    end
end

-- =====================================================
-- IPL AND INTERIOR MANAGEMENT
-- =====================================================

--- Load required IPLs and entity sets for a specific elevator state
--- @param elevatorId string The elevator identifier
local function LoadElevatorInteriors(elevatorId)
    local config = Elevator.Config.States[elevatorId]
    if not config then return end
    
    local state = elevatorStates[elevatorId]
    if not state then return end
    
    -- Initialize tracking tables
    state.loadedIpls = state.loadedIpls or {}
    state.loadedInteriors = state.loadedInteriors or {}
    
    -- Load IPLs
    if config.ipls then
        for _, iplName in ipairs(config.ipls) do
            if iplName and iplName ~= "" then
                if not IsIplActive(iplName) then
                    RequestIpl(iplName)
                    state.loadedIpls[iplName] = true
                end
            end
        end
    end
    
    -- Load and activate interior entity sets
    if config.entitySets then
        for _, entitySet in ipairs(config.entitySets) do
            if entitySet and entitySet.name and entitySet.position then
                local interiorId = GetInteriorAtCoords(
                    entitySet.position.x,
                    entitySet.position.y,
                    entitySet.position.z
                )
                
                if interiorId ~= 0 and IsValidInterior(interiorId) then
                    PinInteriorInMemory(interiorId)
                    ActivateInteriorEntitySet(interiorId, entitySet.name)
                    RefreshInterior(interiorId)
                    
                    -- Track loaded interior
                    if not state.loadedInteriors[interiorId] then
                        state.loadedInteriors[interiorId] = {
                            pinned = true,
                            sets = {}
                        }
                    end
                    state.loadedInteriors[interiorId].sets[entitySet.name] = true
                end
            end
        end
    end
end

--- Unload IPLs and interiors for a specific elevator
--- @param elevatorId string The elevator identifier
local function UnloadElevatorInteriors(elevatorId)
    local state = elevatorStates[elevatorId]
    if not state then return end
    
    -- Deactivate and unpin interiors
    if state.loadedInteriors then
        for interiorId, interiorData in pairs(state.loadedInteriors) do
            if interiorData and interiorData.sets then
                for setName, _ in pairs(interiorData.sets) do
                    if IsInteriorEntitySetActive(interiorId, setName) then
                        DeactivateInteriorEntitySet(interiorId, setName)
                    end
                end
                RefreshInterior(interiorId)
            end
            
            if interiorData and interiorData.pinned then
                UnpinInterior(interiorId)
            end
        end
        state.loadedInteriors = nil
    end
    
    -- Remove IPLs
    if state.loadedIpls then
        for iplName, _ in pairs(state.loadedIpls) do
            if IsIplActive(iplName) then
                RemoveIpl(iplName)
            end
        end
        state.loadedIpls = nil
    end
end

-- =====================================================
-- ELEVATOR MOVEMENT AND POSITIONING
-- =====================================================

--- Update elevator and door positions based on current state
--- @param elevatorId string The elevator identifier
--- @param forceUpdate boolean Force position update regardless of movement state
local function UpdateElevatorPosition(elevatorId, forceUpdate)
    local state = elevatorStates[elevatorId]
    if not state or not state.entity then return end
    
    local elevatorState = GlobalState[GetStateKey(elevatorId, "state")] or "idle"
    
    -- Skip if not moving and not forcing update
    if elevatorState ~= "moving" and not forceUpdate then
        return
    end
    
    local config = Elevator.Config.States[elevatorId]
    local currentFloor = GlobalState[GetStateKey(elevatorId, "currentFloor")] or 1
    local targetFloor = GlobalState[GetStateKey(elevatorId, "targetFloor")] or 1
    local moveStartTime = GlobalState[GetStateKey(elevatorId, "time")] or 0
    
    local currentFloorData = config.floors[currentFloor]
    local targetFloorData = config.floors[targetFloor]
    
    if not currentFloorData then return end
    
    local elevatorPos = currentFloorData.position
    local leftDoorPos = vec3(
        config.doorLeft.position.x + state.doorOffset.x,
        config.doorLeft.position.y + state.doorOffset.y,
        elevatorPos.z + config.doorOffset
    )
    local rightDoorPos = vec3(
        config.doorRight.position.x + state.doorOffset.x,
        config.doorRight.position.y + state.doorOffset.y,
        elevatorPos.z + config.doorOffset
    )
    
    -- Calculate interpolated position if moving
    if elevatorState == "moving" and targetFloorData then
        local currentTime = GetNetworkTime()
        local elapsedTime = currentTime - moveStartTime
        local floorDifference = math.abs(targetFloor - currentFloor)
        local totalMoveTime = Elevator.Config.MoveTime * 1000 * floorDifference
        
        if elapsedTime < totalMoveTime then
            local progress = math.min(elapsedTime / totalMoveTime, 1.0)
            
            -- Interpolate elevator position
            elevatorPos = VecLerp(currentFloorData.position, targetFloorData.position, progress)
            
            -- Update door positions
            leftDoorPos = vec3(
                config.doorLeft.position.x,
                config.doorLeft.position.y,
                elevatorPos.z + config.doorOffset
            )
            rightDoorPos = vec3(
                config.doorRight.position.x,
                config.doorRight.position.y,
                elevatorPos.z + config.doorOffset
            )
        else
            -- Movement complete, use target floor position
            elevatorPos = targetFloorData.position
            leftDoorPos = vec3(
                config.doorLeft.position.x,
                config.doorLeft.position.y,
                targetFloorData.position.z + config.doorOffset
            )
            rightDoorPos = vec3(
                config.doorRight.position.x,
                config.doorRight.position.y,
                targetFloorData.position.z + config.doorOffset
            )
        end
    end
    
    -- Apply positions to entities
    SetEntityCoordsNoOffset(state.entity, elevatorPos.x, elevatorPos.y, elevatorPos.z, true, true, false)
    SetEntityCoordsNoOffset(state.leftDoor, leftDoorPos.x, leftDoorPos.y, leftDoorPos.z, true, true, false)
    SetEntityCoordsNoOffset(state.rightDoor, rightDoorPos.x, rightDoorPos.y, rightDoorPos.z, true, true, false)
end

-- =====================================================
-- DOOR MANAGEMENT
-- =====================================================

--- Update door states and positions for all floors
--- @param elevatorId string The elevator identifier
local function UpdateDoorStates(elevatorId)
    local config = Elevator.Config.States[elevatorId]
    local elevatorState = GlobalState[GetStateKey(elevatorId, "state")] or "idle"
    local moveStartTime = GlobalState[GetStateKey(elevatorId, "time")] or 0
    local currentFloor = GlobalState[GetStateKey(elevatorId, "currentFloor")] or 1
    
    local currentFloorData = config.floors[currentFloor]
    local state = elevatorStates[elevatorId]
    
    if not currentFloorData then return end
    
    local currentTime = GetNetworkTime()
    local elapsedTime = currentTime - moveStartTime
    
    -- Calculate door opening ratio and state
    local doorRatio = 0.0
    local doorState = 1
    
    if elevatorState == "doors_opening" then
        local openTime = Elevator.Config.DoorOpenTime * 1000
        doorRatio = 0.0 + (-1.0 * math.min(elapsedTime / openTime, 1.0))
        doorState = 3
    elseif elevatorState == "doors_open" then
        doorRatio = -1.0
        doorState = 3
    elseif elevatorState == "doors_closing" then
        local closeTime = Elevator.Config.DoorCloseTime * 1000
        doorRatio = -1.0 + (1.0 * math.min(elapsedTime / closeTime, 1.0))
        doorState = 3
    elseif elevatorState == "idle" then
        doorRatio = 0.0
        doorState = 4
    else
        doorRatio = 0.0
        doorState = 4
    end
    
    local firstFloor = config.floors[1]
    
    -- Update each floor's doors
    for floorIndex, floorData in pairs(config.floors) do
        if floorIndex == currentFloor then
            -- Current floor - apply active door state
            DoorSystemSetDoorState(floorData.leftHash, doorState, false, true)
            DoorSystemSetDoorState(floorData.rightHash, doorState, false, true)
            DoorSystemSetOpenRatio(floorData.leftHash, doorRatio, false, true)
            DoorSystemSetOpenRatio(floorData.rightHash, doorRatio, false, true)
            
            -- Update physical door positions during door opening/closing
            if elevatorState == "doors_opening" or elevatorState == "doors_closing" or 
               elevatorState == "doors_open" or elevatorState == "idle" then
                
                local leftDoorForward, _ = GetEntityMatrix(state.leftDoor)
                local rightDoorForward, _ = GetEntityMatrix(state.rightDoor)
                
                -- Calculate door positions with offset
                local leftBasePos = vec3(
                    firstFloor.doors.left.position.x + state.doorOffset.x,
                    firstFloor.doors.left.position.y + state.doorOffset.y,
                    0
                )
                local leftOffset = leftDoorForward * (state.doorDimensions.x * doorRatio)
                local leftDoorPos = leftBasePos + leftOffset
                
                local rightBasePos = vec3(
                    firstFloor.doors.right.position.x + state.doorOffset.x,
                    firstFloor.doors.right.position.y + state.doorOffset.y,
                    0
                )
                local rightOffset = rightDoorForward * (state.doorDimensions.x * doorRatio)
                local rightDoorPos = rightBasePos + rightOffset
                
                -- Apply door positions
                SetEntityCoordsNoOffset(
                    state.leftDoor,
                    leftDoorPos.x,
                    leftDoorPos.y,
                    floorData.position.z + config.doorOffset,
                    true, true, false
                )
                SetEntityCoordsNoOffset(
                    state.rightDoor,
                    rightDoorPos.x,
                    rightDoorPos.y,
                    floorData.position.z + config.doorOffset,
                    true, true, false
                )
            end
        else
            -- Other floors - keep doors closed
            DoorSystemSetDoorState(floorData.leftHash, 4, false, true)
            DoorSystemSetDoorState(floorData.rightHash, 4, false, true)
            DoorSystemSetOpenRatio(floorData.leftHash, 0.0, false, true)
            DoorSystemSetOpenRatio(floorData.rightHash, 0.0, false, true)
        end
    end
end

-- =====================================================
-- SOUND MANAGEMENT
-- =====================================================

--- Manage elevator movement sounds
--- @param elevatorId string The elevator identifier
local function UpdateElevatorSounds(elevatorId)
    local config = Elevator.Config.States[elevatorId]
    local elevatorState = GlobalState[GetStateKey(elevatorId, "state")] or "idle"
    local state = elevatorStates[elevatorId]
    
    if not state or not state.entity then return end
    
    -- Play arrival sound when transitioning from moving to doors opening
    if state.previousState == "moving" and elevatorState == "doors_opening" then
        local elevatorCoords = GetEntityCoords(state.entity)
        local soundId = GetSoundId()
        
        PlaySoundFromCoord(
            soundId,
            "INFO",
            elevatorCoords.x,
            elevatorCoords.y,
            elevatorCoords.z,
            "HUD_FRONTEND_DEFAULT_SOUNDSET",
            false,
            5.0,
            false
        )
        ReleaseSoundId(soundId)
    end
    
    -- Update previous state
    if state.previousState ~= elevatorState then
        state.previousState = elevatorState
    end
    
    -- Manage movement sound
    if elevatorState == "moving" then
        if not state.soundId then
            local elevatorCoords = GetEntityCoords(state.entity)
            state.soundId = GetSoundId()
            
            PlaySoundFromCoord(
                state.soundId,
                "FREIGHT_ELEVATOR_01_MOTOR",
                elevatorCoords.x,
                elevatorCoords.y,
                elevatorCoords.z,
                "",
                false,
                25.0,
                false
            )
        end
    elseif elevatorState ~= "moving" then
        if state.soundId then
            StopSound(state.soundId)
            ReleaseSoundId(state.soundId)
            state.soundId = nil
        end
    end
    
    -- Update sound position if playing
    if state.soundId then
        local elevatorCoords = GetEntityCoords(state.entity)
        UpdateSoundCoord(state.soundId, elevatorCoords.x, elevatorCoords.y, elevatorCoords.z)
    end
end

-- =====================================================
-- FLOOR CALCULATION
-- =====================================================

--- Calculate the current interpolated floor during movement
--- @param elevatorId string The elevator identifier
--- @return number Current floor number (may be interpolated during movement)
local function CalculateCurrentFloor(elevatorId)
    local config = Elevator.Config.States[elevatorId]
    local elevatorState = GlobalState[GetStateKey(elevatorId, "state")] or "idle"
    local currentFloor = GlobalState[GetStateKey(elevatorId, "currentFloor")] or 1
    local targetFloor = GlobalState[GetStateKey(elevatorId, "targetFloor")] or 1
    local moveStartTime = GlobalState[GetStateKey(elevatorId, "time")] or 0
    
    if elevatorState ~= "moving" then
        return currentFloor
    end
    
    local currentTime = GetNetworkTime()
    local elapsedTime = currentTime - moveStartTime
    local floorDifference = math.abs(targetFloor - currentFloor)
    local totalMoveTime = Elevator.Config.MoveTime * 1000 * floorDifference
    
    -- Movement complete
    if elapsedTime >= totalMoveTime then
        return targetFloor
    end
    
    -- Calculate progress
    local progress = math.min(elapsedTime / totalMoveTime, 1.0)
    
    if currentFloor < targetFloor then
        -- Moving up
        local floorsProgressed = progress * floorDifference
        local baseFloor = currentFloor + math.floor(floorsProgressed)
        local fractionalProgress = floorsProgressed - math.floor(floorsProgressed)
        
        -- Advance to next floor if 90% through current floor segment
        if fractionalProgress >= 0.9 and targetFloor > baseFloor then
            baseFloor = baseFloor + 1
        end
        
        return math.min(baseFloor, targetFloor)
    else
        -- Moving down
        local floorsProgressed = progress * floorDifference
        local baseFloor = currentFloor - math.floor(floorsProgressed)
        local fractionalProgress = floorsProgressed - math.floor(floorsProgressed)
        
        -- Advance to next floor if 90% through current floor segment
        if fractionalProgress >= 0.9 and targetFloor < baseFloor then
            baseFloor = baseFloor - 1
        end
        
        return math.max(baseFloor, targetFloor)
    end
end

-- =====================================================
-- ELEVATOR SPAWNING AND CLEANUP
-- =====================================================

--- Spawn an elevator and its components
--- @param elevatorId string The elevator identifier
local function SpawnElevator(elevatorId)
    local config = Elevator.Config.States[elevatorId]
    if not config then return end
    
    -- Request required resources
    RequestStreamedTextureDict(config.baseTexture, false)
    RequestModel(config.model)
    RequestScriptAudioBank("Freight_Elevator", false)
    
    -- Wait for model to load
    while not HasModelLoaded(config.model) do
        Wait(0)
    end
    
    local firstFloor = config.floors[1]
    
    -- Clean up any existing elevator entity
    ClearAreaOfObjects(
        config.position.x,
        config.position.y,
        firstFloor.position.z,
        5.0,
        17
    )
    
    local existingEntity = GetClosestObjectOfType(
        config.position.x,
        config.position.y,
        firstFloor.position.z,
        5.0,
        config.model,
        false, false, false
    )
    
    if existingEntity then
        SetEntityAsMissionEntity(existingEntity, true, true)
        DeleteEntity(existingEntity)
    end
    
    -- Create elevator entity
    local elevatorEntity = CreateObjectNoOffset(
        config.model,
        config.position.x,
        config.position.y,
        firstFloor.position.z,
        false, true, true
    )
    
    SetModelAsNoLongerNeeded(config.model)
    SetEntityRotation(elevatorEntity, config.rotation.x, config.rotation.y, config.rotation.z, 2, true)
    SetEntityInvincible(elevatorEntity, true)
    FreezeEntityPosition(elevatorEntity, true)
    SetEntityAsMissionEntity(elevatorEntity, true, true)
    
    elevatorStates[elevatorId].entity = elevatorEntity
    
    -- Create door entities
    local leftDoor = CreateObjectNoOffset(config.doorLeft.model, 0.0, 0.0, 0.0, false, true, true)
    local rightDoor = CreateObjectNoOffset(config.doorRight.model, 0.0, 0.0, 0.0, false, true, true)
    
    -- Position doors
    SetEntityCoordsNoOffset(
        leftDoor,
        config.doorLeft.position.x,
        config.doorLeft.position.y,
        firstFloor.position.z + config.doorOffset,
        false, false, false
    )
    SetEntityCoordsNoOffset(
        rightDoor,
        config.doorRight.position.x,
        config.doorRight.position.y,
        firstFloor.position.z + config.doorOffset,
        false, false, false
    )
    
    -- Set door rotations
    SetEntityRotation(leftDoor, config.doorLeft.rotation.x, config.doorLeft.rotation.y, config.doorLeft.rotation.z, 2, true)
    SetEntityRotation(rightDoor, config.doorRight.rotation.x, config.doorRight.rotation.y, config.doorRight.rotation.z, 2, true)
    
    -- Configure door physics
    SetEntityHasGravity(leftDoor, false)
    SetEntityHasGravity(rightDoor, false)
    SetEntityRecordsCollisions(leftDoor, false)
    SetEntityRecordsCollisions(rightDoor, false)
    SetEntityInvincible(leftDoor, true)
    SetEntityInvincible(rightDoor, true)
    FreezeEntityPosition(leftDoor, true)
    FreezeEntityPosition(rightDoor, true)
    
    elevatorStates[elevatorId].leftDoor = leftDoor
    elevatorStates[elevatorId].rightDoor = rightDoor
    
    -- Calculate door offset and dimensions
    local baseDoorPos = vec3(config.doorLeft.position.x, config.doorLeft.position.y, 0.0)
    local firstFloorDoorPos = vec3(firstFloor.doors.left.position.x, firstFloor.doors.left.position.y, 0.0)
    local doorOffset = baseDoorPos - firstFloorDoorPos
    
    local minDims, maxDims = GetModelDimensions(config.doorLeft.model)
    
    elevatorStates[elevatorId].doorOffset = doorOffset
    elevatorStates[elevatorId].doorDimensions = vec3(maxDims.x, maxDims.y, 0.0)
    
    -- Register doors for each floor
    for floorIndex, floorData in pairs(config.floors) do
        -- Generate door hashes if not already present
        if not floorData.leftHash then
            floorData.leftHash = GetHashKey("VESP_DOOR_" .. elevatorId .. "_" .. floorIndex .. "_LEFT")
            floorData.rightHash = GetHashKey("VESP_DOOR_" .. elevatorId .. "_" .. floorIndex .. "_RIGHT")
        end
        
        -- Add doors to door system
        AddDoorToSystem(
            floorData.leftHash,
            config.doorLeft.model,
            floorData.doors.left.position.x,
            floorData.doors.left.position.y,
            floorData.position.z + config.doorOffset,
            false, false, true
        )
        AddDoorToSystem(
            floorData.rightHash,
            config.doorRight.model,
            floorData.doors.right.position.x,
            floorData.doors.right.position.y,
            floorData.position.z + config.doorOffset,
            false, false, true
        )
        
        -- Set initial door states
        DoorSystemSetDoorState(floorData.leftHash, 1, false, true)
        DoorSystemSetDoorState(floorData.rightHash, 1, false, true)
    end
    
    -- Create render targets for floor displays
    elevatorStates[elevatorId].renderTarget = CreateNamedRenderTargetForModel(
        config.rtTexture,
        GetHashKey(config.rtModel)
    )
    elevatorStates[elevatorId].renderTarget2 = CreateNamedRenderTargetForModel(
        config.rtTexture2,
        GetHashKey(config.rtModel2)
    )
    
    -- Force initial position update
    UpdateElevatorPosition(elevatorId, true)
    UpdateDoorStates(elevatorId)
end

--- Clean up elevator entities and resources (without unloading interiors)
--- @param elevatorId string The elevator identifier
local function CleanupElevatorEntities(elevatorId)
    local config = Elevator.Config.States[elevatorId]
    if not config then return end
    
    local state = elevatorStates[elevatorId]
    if not state then return end
    
    -- Release resources
    ReleaseNamedScriptAudioBank("Freight_Elevator")
    SetStreamedTextureDictAsNoLongerNeeded(config.baseTexture)
    
    -- Remove doors from system
    for _, floorData in pairs(config.floors) do
        RemoveDoorFromSystem(floorData.leftHash)
        RemoveDoorFromSystem(floorData.rightHash)
    end
    
    -- Release render targets
    if IsNamedRendertargetRegistered(config.rtTexture) then
        ReleaseNamedRendertarget(config.rtTexture)
    end
    if IsNamedRendertargetRegistered(config.rtTexture2) then
        ReleaseNamedRendertarget(config.rtTexture2)
    end
    
    -- Detach any attached entities
    if state.attachedEntities then
        for entity, _ in pairs(state.attachedEntities) do
            DetachEntity(entity, false, false)
        end
    end
    
    -- Delete door entities
    if state.leftDoor then
        DeleteEntity(state.leftDoor)
        state.leftDoor = nil
    end
    if state.rightDoor then
        DeleteEntity(state.rightDoor)
        state.rightDoor = nil
    end
    
    -- Clear state
    state.renderTarget = nil
    state.renderTarget2 = nil
    state.attachedEntities = nil
    state.isInElevator = nil
    
    -- Delete elevator entity
    if state.entity then
        DeleteEntity(state.entity)
        state.entity = nil
    end
    
    -- Stop sounds
    if state.soundId then
        StopSound(state.soundId)
        ReleaseSoundId(state.soundId)
        state.soundId = nil
    end
end

--- Full cleanup including interiors
--- @param elevatorId string The elevator identifier
local function DespawnElevator(elevatorId)
    local config = Elevator.Config.States[elevatorId]
    if not config then return end
    
    local state = elevatorStates[elevatorId]
    if not state then return end
    
    -- Unload interiors first
    UnloadElevatorInteriors(elevatorId)
    
    -- Then cleanup entities
    CleanupElevatorEntities(elevatorId)
end

-- =====================================================
-- ELEVATOR CALLING SYSTEM
-- =====================================================

--- Call elevator to a specific floor with animation
--- @param elevatorId string The elevator identifier
--- @param targetFloor number Floor number to call elevator to
function CallElevatorAtFloor(elevatorId, targetFloor)
    local state = elevatorStates[elevatorId]
    if state and state.isCalling then return end
    
    state.isCalling = true
    
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local config = Elevator.Config.States[elevatorId]
    
    if not config then return end
    
    -- Find call panel
    local panelEntity = GetClosestObjectOfType(
        playerCoords.x,
        playerCoords.y,
        playerCoords.z,
        5.0,
        config.outsidePanel.model,
        false, false, false
    )
    
    if panelEntity then
        -- Calculate animation position
        local animPos = GetOffsetFromEntityInWorldCoords(
            panelEntity,
            config.outsidePanel.animOffset.x,
            config.outsidePanel.animOffset.y,
            config.outsidePanel.animOffset.z
        )
        local panelHeading = GetEntityHeading(panelEntity)
        local targetRotation = vec3(0.0, 0.0, panelHeading)
        
        -- Request animation
        local animDict = "mp_doorbell"
        local animName = "ring_bell_b"
        RequestAnimDict(animDict)
        
        -- Walk to panel
        TaskGoStraightToCoord(playerPed, animPos.x, animPos.y, animPos.z + 1, 1.0, -1, targetRotation.z, 0.5)
        
        -- Wait for player to reach position
        local timeout = GetGameTimer() + 2000
        while GetScriptTaskStatus(playerPed, 2106541073) ~= 7 or not HasAnimDictLoaded(animDict) do
            if GetGameTimer() > timeout then break end
            Wait(0)
        end
        
        -- Play button press animation
        local animDuration = 1600
        TaskPlayAnim(playerPed, animDict, animName, 8.0, -4.0, animDuration, 48, 0.0, true, true, true)
        RemoveAnimDict(animDict)
        
        Wait(animDuration)
        state.isCalling = false
    end
    
    state.isCalling = false
    
    -- Send server event to call elevator
    TriggerServerEvent("gn:elevator", "call", {
        elevator = elevatorId,
        floor = targetFloor
    })
end

-- =====================================================
-- MAIN UPDATE LOOP
-- =====================================================

--- Main elevator update function for a specific elevator
--- @param elevatorId string The elevator identifier
local function UpdateElevator(elevatorId)
    local config = Elevator.Config.States[elevatorId]
    if not config then return end
    
    local state = elevatorStates[elevatorId]
    if not state then return end
    
    local currentFloor = GlobalState[GetStateKey(elevatorId, "currentFloor")] or 1
    local currentFloorData = config.floors[currentFloor]
    if not currentFloorData then return end
    
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    -- Check if elevator interface is open
    local isInterfaceVisible = IsElevatorInterfaceVisible()
    
    if isInterfaceVisible then
        -- Disable controls while interface is open
        for _, control in pairs(DISABLED_CONTROLS) do
            DisableControlAction(0, control, true)
        end
        
        -- Close interface on cancel
        if IsControlJustReleased(0, 177) then -- BACKSPACE
            CloseElevatorInterface()
        end
    end
    
    -- Check if player is inside elevator
    state.isInElevator = IsEntityTouchingEntity(playerPed, state.entity)
    local elevatorState = GlobalState[GetStateKey(elevatorId, "state")] or "idle"
    
    if state.isInElevator then
        -- Show interaction prompt
        if not Elevator.Config.DisableInteraction then
            DrawTopNotification(phrases.select_floor)
        end
        
        -- Handle keypad opening
        if not Elevator.Config.DisableInteraction and IsControlJustReleased(0, 51) or controllerState.openKeypadNow then
            controllerState.openKeypadNow = nil
            OpenElevatorInterface(elevatorId)
        end
        
        -- Handle entity attachment during movement
        if elevatorState == "moving" then
            if not state.isAttached then
                state.isAttached = true
                state.attachedEntities = {}
                
                -- Attach all peds touching the elevator
                for _, ped in pairs(GetGamePool("CPed")) do
                    if IsEntityTouchingEntity(ped, state.entity) then
                        NetworkAllowRemoteAttachmentModification(ped, true)
                        
                        local pedCoords = GetEntityCoords(ped)
                        local offset = GetOffsetFromEntityGivenWorldCoords(state.entity, pedCoords.x, pedCoords.y, pedCoords.z)
                        local pedRotation = GetEntityRotation(ped)
                        local elevatorRotation = GetEntityRotation(state.entity)
                        local rotationOffset = pedRotation - elevatorRotation
                        
                        AttachEntityToEntity(
                            ped,
                            state.entity,
                            -1,
                            offset.x, offset.y, offset.z,
                            0.0, 0.0, rotationOffset.z,
                            false, false, false, false,
                            2,
                            false
                        )
                        
                        state.attachedEntities[ped] = true
                    end
                end
            end
        else
            -- Detach entities when not moving
            if state.isAttached then
                state.isAttached = false
                for entity, _ in pairs(state.attachedEntities) do
                    DetachEntity(entity, false, false)
                end
            end
        end
    else
        -- Player is outside elevator
        if isInterfaceVisible then
            CloseElevatorInterface()
        end
        
        -- Check for call panel interaction at each floor
        for floorIndex, floorData in pairs(config.floors) do
            -- Allow calling if not at current floor OR if at current floor but closed/closing
            if floorIndex ~= currentFloor or (elevatorState == "idle" or elevatorState == "doors_closing") or Elevator.Config.IsDev then
                local distanceToPanel = GetDistanceBetweenCoords(
                    playerCoords.x, playerCoords.y, playerCoords.z,
                    config.outsidePanel.position.x,
                    config.outsidePanel.position.y,
                    floorData.position.z,
                    true
                )
                
                if distanceToPanel < config.outsidePanel.radius then
                    -- Show call prompt
                    if not Elevator.Config.DisableInteraction then
                        DrawTopNotification(phrases.call_elevator)
                    end
                    
                    -- Handle call button press
                    if not Elevator.Config.DisableInteraction and IsControlJustReleased(0, 51) or controllerState.callElevatorNow then
                        controllerState.callElevatorNow = nil
                        CreateThread(function()
                            CallElevatorAtFloor(elevatorId, floorIndex)
                        end)
                    end
                end
            end
        end
    end
    
    -- Update elevator systems
    UpdateElevatorPosition(elevatorId)
    UpdateDoorStates(elevatorId)
    UpdateElevatorSounds(elevatorId)
    
    -- Update floor displays
    local displayFloor = CalculateCurrentFloor(elevatorId)
    local displayFloorData = config.floors[displayFloor]
    if not displayFloorData then return end
    
    -- Render primary display
    SetTextRenderId(state.renderTarget)
    SetScriptGfxDrawOrder(4)
    SetScriptGfxDrawBehindPausemenu(true)
    DrawSprite("gn_vspd_script_rt_txd", displayFloorData.texture, 0.5, 0.5, 1.0, 1.0, 0.0, 255, 255, 255, 255)
    SetTextRenderId(GetDefaultScriptRendertargetRenderId())
    SetScriptGfxDrawBehindPausemenu(false)
    
    -- Render secondary display
    SetTextRenderId(state.renderTarget2)
    SetScriptGfxDrawOrder(4)
    SetScriptGfxDrawBehindPausemenu(true)
    DrawSprite("gn_vspd_script_rt_txd", displayFloorData.texture, 0.5, 0.5, 1.0, 1.0, 0.0, 255, 255, 255, 255)
    SetTextRenderId(GetDefaultScriptRendertargetRenderId())
    SetScriptGfxDrawBehindPausemenu(false)
end

-- =====================================================
-- THREADING AND LIFECYCLE
-- =====================================================

-- Main initialization thread
CreateThread(function()
    InitializeElevatorStates()
    
    -- Load interiors for all elevators
    for elevatorId, _ in pairs(Elevator.Config.States) do
        LoadElevatorInteriors(elevatorId)
    end
    
    -- Main proximity loop
    while true do
        Wait(1000)
        local playerCoords = GetEntityCoords(PlayerPedId())
        
        for elevatorId, config in pairs(Elevator.Config.States) do
            if config.position then
                local distance = #(vec2(playerCoords.x, playerCoords.y) - vec2(config.position.x, config.position.y))
                local state = elevatorStates[elevatorId]
                
                if not state.isNearby and distance < config.distance then
                    -- Player entered proximity - spawn elevator
                    SpawnElevator(elevatorId)
                    state.isNearby = true
                    
                    -- Start update thread
                    CreateThread(function()
                        while elevatorStates[elevatorId].isNearby do
                            Wait(0)
                            UpdateElevator(elevatorId)
                        end
                    end)
                elseif state.isNearby and distance > (config.distance + 5) then
                    -- Player left proximity - cleanup
                    state.isNearby = false
                    CleanupElevatorEntities(elevatorId)
                end
            end
        end
    end
end)

-- =====================================================
-- UTILITY FUNCTIONS
-- =====================================================

--- Create named render target for a model
--- @param textureName string Texture name
--- @param modelHash number Model hash
--- @return number Render target ID
function CreateNamedRenderTargetForModel(textureName, modelHash)
    local renderId = 0
    
    if not IsNamedRendertargetRegistered(textureName) then
        RegisterNamedRendertarget(textureName, false)
    end
    
    if not IsNamedRendertargetLinked(modelHash) then
        LinkNamedRendertarget(modelHash)
    end
    
    if IsNamedRendertargetRegistered(textureName) then
        renderId = GetNamedRendertargetRenderId(textureName)
    end
    
    return renderId
end

--- Linear interpolation between two values
--- @param startValue number Starting value
--- @param endValue number Ending value
--- @param progress number Progress (0.0 to 1.0)
--- @return number Interpolated value
function Lerp(startValue, endValue, progress)
    return startValue + ((endValue - startValue) * progress)
end

--- Vector linear interpolation
--- @param startVec vector3 Starting vector
--- @param endVec vector3 Ending vector
--- @param progress number Progress (0.0 to 1.0)
--- @param clamp boolean Whether to clamp progress to 0-1
--- @return vector3 Interpolated vector
function VecLerp(startVec, endVec, progress, clamp)
    if clamp then
        progress = math.max(0.0, math.min(1.0, progress))
    end
    
    return vector3(
        Lerp(startVec.x, endVec.x, progress),
        Lerp(startVec.y, endVec.y, progress),
        Lerp(startVec.z, endVec.z, progress)
    )
end

--- Draw notification at top of screen
--- @param text string Text to display
function DrawTopNotification(text)
    AddTextEntry("SHOP_JUGG_NONE", text)
    BeginTextCommandDisplayHelp("SHOP_JUGG_NONE")
    EndTextCommandDisplayHelp(0, false, false, -1)
end

-- =====================================================
-- EVENT HANDLERS
-- =====================================================

-- Cleanup on resource stop
AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        for elevatorId, _ in pairs(Elevator.Config.States) do
            DespawnElevator(elevatorId)
        end
    end
end)

-- =====================================================
-- EXPORTS
-- =====================================================

--- Open the elevator keypad interface
function OpenElevatorKeypad()
    controllerState.openKeypadNow = true
end
exports("OpenElevatorKeypad", OpenElevatorKeypad)

--- Call the elevator to current position
function CallElevator()
    controllerState.callElevatorNow = true
end
exports("CallElevator", CallElevator)

--- Get the current floor of an elevator
--- @param elevatorId string The elevator identifier
--- @return number Current floor number
function GetElevatorCurrentFloor(elevatorId)
    return GlobalState[GetStateKey(elevatorId, "currentFloor")] or 1
end
exports("GetElevatorCurrentFloor", GetElevatorCurrentFloor)

--- Check if player is in a specific elevator
--- @param elevatorId string The elevator identifier
--- @return boolean True if player is in the elevator
function IsInElevator(elevatorId)
    return elevatorStates[elevatorId].isInElevator
end
exports("IsInElevator", IsInElevator)

--- Check if player is in any elevator
--- @return boolean True if player is in any elevator
function IsInAnyElevator()
    for _, state in pairs(elevatorStates) do
        if state.isInElevator then
            return true
        end
    end
    return false
end
exports("IsInAnyElevator", IsInAnyElevator)

-- =====================================================
-- DEVELOPER COMMANDS
-- =====================================================

if Elevator.Config.IsDev then
    -- Debug command to print elevator state
    RegisterCommand("prelevator_state", function()
        print(json.encode(elevatorStates, { indent = true }))
    end, false)
end