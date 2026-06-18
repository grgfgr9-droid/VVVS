-- FB Progressbar Client Script
local isProgressing = false

print("[FB Progressbar] Le script a demarre !")

function Progress(data)
    if isProgressing then return false end
    
    local duration = data.duration or 5000
    local label = data.label or "Action..."
    local canCancel = data.canCancel
    local useWhileDead = data.useWhileDead
    local disable = data.disable or {}
    local anim = data.anim
    local prop = data.prop
    
    local playerPed = PlayerPedId()
    
    if not useWhileDead and IsPedDeadOrDying(playerPed) then
        return false
    end
    
    isProgressing = true
    
    SendNUIMessage({
        action = 'start',
        duration = duration,
        label = label
    })
    
    if anim then
        Citizen.CreateThread(function()
            if anim.dict then
                RequestAnimDict(anim.dict)
                while not HasAnimDictLoaded(anim.dict) do Wait(0) end
                TaskPlayAnim(playerPed, anim.dict, anim.clip, 8.0, -8.0, duration, anim.flag or 1, 0, false, false, false)
            elseif anim.scenario then
                TaskStartScenarioInPlace(playerPed, anim.scenario, 0, true)
            end
        end)
    end
    
    local startTime = GetGameTimer()
    local cancelled = false
    
    while GetGameTimer() - startTime < duration do
        if not useWhileDead and IsPedDeadOrDying(playerPed) then
            cancelled = true
            break
        end
        
        if canCancel and (IsControlJustPressed(0, 177) or IsControlJustPressed(0, 73)) then
            cancelled = true
            ClearPedTasks(playerPed)
            break
        end
        
        if disable.move then
            DisableControlAction(0, 30, true)
            DisableControlAction(0, 31, true)
            DisableControlAction(0, 21, true)
        end
        if disable.mouse then
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
        end
        if disable.combat then
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisablePlayerFiring(PlayerId(), true)
        end
        if disable.car then
            DisableControlAction(0, 75, true)
        end
        
        Wait(0)
    end
    
    SendNUIMessage({ action = 'stop' })
    
    if anim then
        if not cancelled then
            ClearPedTasks(playerPed)
        end
    end
    
    isProgressing = false
    return not cancelled
end

exports('Progress', Progress)

RegisterNetEvent('fb_progressbar:client:Progress', function(data)
    Progress(data)
end)

RegisterCommand('testbar', function()
    local success = Progress({
        duration = 5000,
        label = 'Test de la barre...',
        useWhileDead = false,
        canCancel = true,
        disable = {
            move = true,
            car = true,
            combat = true
        },
        anim = {
            dict = 'mini@repair',
            clip = 'fixing_a_ped'
        }
    })

    if success then
        print('Test reussi !')
    else
        print('Test annule ou echoue.')
    end
end, false)
