ESX = exports['es_extended']:getSharedObject()

local function Notify(msg)
    if ESX and ESX.ShowNotification then
        ESX.ShowNotification(msg)
    else
        TriggerEvent('esx:showNotification', msg)
    end
end

local rateLimits = {}
local function RateLimiter(id, count, timeout)
    local now = GetGameTimer()
    if not rateLimits[id] then
        rateLimits[id] = { count = 0, expiry = 0 }
    end

    if now > rateLimits[id].expiry then
        rateLimits[id].count = 0
        rateLimits[id].expiry = now + timeout
    end

    if rateLimits[id].count < count then
        rateLimits[id].count = rateLimits[id].count + 1
        return false
    end

    return true
end

local function FormatTime(seconds)
    local mins = math.floor(seconds / 60)
    local secs = seconds % 60
    return string.format('%02d:%02d', mins, secs)
end

local checkpoints = {
    vec3(-782.999939, -1332.77002, 4.392153),
    vec3(-752.395569, -1290.1604, 4.394074),
    vec3(-703.77594, -1246.417114, 9.719123),
    vec3(-695.883667, -1208.458008, 10.062276),
    vec3(-755.958557, -1131.187744, 10.061634),
    vec3(-814.446289, -1028.346436, 12.663873),
    vec3(-778.53894, -983.251648, 13.970051),
    vec3(-742.773438, -859.058655, 21.86425),
    vec3(-662.327576, -845.257629, 23.766113),
    vec3(-646.16272, -939.88916, 21.48704),
    vec3(-721.070496, -1077.46167, 11.964271),
    vec3(-743.253357, -1068.186279, 11.503949),
    vec3(-759.756714, -1071.939697, 11.305918),
    vec3(-757.990967, -1063.500244, 11.343032),
    vec3(-741.972717, -1045.874756, 11.7406),
    vec3(-772.67804, -996.161133, 13.470008),
    vec3(-807.492249, -1003.007202, 12.734259),
    vec3(-786.952759, -1101.785889, 9.946104),
    vec3(-720.245178, -1252.441284, 8.467742),
    vec3(-798.387329, -1314.518555, 4.393402)
}

local running = false

RegisterCommand('demo', function()
    if running then
        Notify('~r~Déjà en cours.~s~')
        return
    end

    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 then
        Notify('~r~Vous devez être dans un véhicule.~s~')
        return
    end

    running = true

    CreateThread(function()
        local startTime = GetGameTimer()
        local exitKeyPressStart

        local currentCheckpointIndex = 1
        local currentBlip
        local faults = 0
        local lastHealth = GetEntityHealth(vehicle)

        while running do
            DisableControlAction(0, 75, true)
            if IsDisabledControlJustPressed(0, 75) then
                exitKeyPressStart = GetGameTimer()
            end
            if IsDisabledControlJustReleased(0, 75) then
                exitKeyPressStart = nil
            end

            if exitKeyPressStart and (GetGameTimer() - exitKeyPressStart) > 2000 then
                Notify('~r~Tentative de sortie échouée~s~')
                break
            end

            if GetVehiclePedIsIn(ped, false) ~= vehicle then
                Notify('~r~Vous avez quitté le véhicule~s~')
                break
            end

            local elapsed = math.floor((GetGameTimer() - startTime) / 1000)
            DrawTextTimerBar('TEMPS', FormatTime(elapsed))
            DrawTextTimerBar('CHECKPOINTS', string.format('%d/%d', currentCheckpointIndex, #checkpoints))

            local health = GetVehicleEngineHealth(vehicle) / 1000.0
            if health > 1.0 then health = 1.0 end
            if health < 0.0 then health = 0.0 end
            DrawBarTimerBar('ETAT VEHICULE', health)

            local speed = GetEntitySpeed(vehicle) * 3.6
            local speedPercent = speed / 70.0
            if speedPercent > 1.0 then speedPercent = 1.0 end
            DrawBarTimerBar('VITESSE MAX', speedPercent)

            local faultsData = { false, false, false }
            for i = 1, 3 do
                faultsData[i] = (faults >= i)
            end
            DrawCheckpointTimerBar('FAUTES', faultsData)

            if speed > 70.0 then
                if not RateLimiter('ds_speed', 1, 10000) then
                    faults = faults + 1
                    Notify('~r~excès de viteesse.~s~')
                end
            end

            local currentHealth = GetEntityHealth(vehicle)
            if currentHealth < (lastHealth - 100) then
                if not RateLimiter('ds_damage', 1, 10000) then
                    faults = faults + 1
                    lastHealth = currentHealth
                    Notify('~r~Faute de dégat')
                end
            end

            if faults >= 3 then
                Notify('~r~Trop de faute')
                break
            end

            if elapsed > 300 then
                Notify('~r~Trop loonngggg')
                break
            end

            if currentCheckpointIndex > #checkpoints then
                Notify('~g~Examen réussi')
                break
            end

            local checkpointPos = checkpoints[currentCheckpointIndex]
            if checkpointPos then
                if not currentBlip then
                    currentBlip = AddBlipForCoord(checkpointPos.x, checkpointPos.y, checkpointPos.z)
                    SetBlipAlpha(currentBlip, 150)
                    SetBlipSprite(currentBlip, 162)
                    SetBlipScale(currentBlip, 0.8)
                    SetBlipColour(currentBlip, 26)
                    SetBlipRoute(currentBlip, true)
                    SetBlipRouteColour(currentBlip, 26)
                end

                DrawMarker(1, checkpointPos.x, checkpointPos.y, checkpointPos.z - 1.0, 0, 0, 0, 0, 0, 0, 5.0, 5.0, 2.0, 255, 255, 255, 127, false, false, 2, nil, nil, false)

                local dist = #(GetEntityCoords(vehicle) - checkpointPos)
                if dist < 5.0 then
                    currentCheckpointIndex = currentCheckpointIndex + 1
                    Notify('~g~Checkpoint atteint')
                    if currentBlip then
                        RemoveBlip(currentBlip)
                        currentBlip = nil
                    end
                end
            end

            Wait(0)
        end

        if currentBlip then
            RemoveBlip(currentBlip)
            currentBlip = nil
        end

        running = false
    end)
end, false)