RegisterNUICallback('close', function(data, cb)
	TriggerEvent('nui:nz_lockpicking:close')
	cb('ok')
end)

RegisterNUICallback('failure', function(data, cb)
	TriggerEvent('nui:nz_lockpicking:failure')
	cb('ok')
end)

RegisterNUICallback('complete', function(data, cb)
	TriggerEvent('nui:nz_lockpicking:complete')
	cb('ok')
end)

AddEventHandler('nuiMessage', function(resource, ...)
    if GetCurrentResourceName() == resource then
        SendNUIMessage(...)
    end
end)

AddEventHandler('nuiFocus', function(resource, ...)
    if GetCurrentResourceName() == resource then
        SetNuiFocus(...)
    end
end)

AddEventHandler('nuiFocusKeepInput', function(resource, ...)
    if GetCurrentResourceName() == resource then
        SetNuiFocusKeepInput(...)
    end
end)  

RegisterCommand("closelockpick", function()
    TriggerEvent('nui:nz_lockpicking:close')
end, false) 

RegisterNetEvent("nui:nz_lockpicking:startLockpicking", function(vehicle)
    SendNUIMessage({
        open = true,
        padding = 1,
        solveDist = 25,
        damage = 10,
        health = 100,
        pins = 3
    })
    SetNuiFocus(true, true) 
end)

RegisterNetEvent("nui:nz_lockpicking:complete", function()
    TriggerEvent('nui:nz_lockpicking:close')
end)

RegisterNetEvent("nui:nz_lockpicking:failure", function()
    TriggerEvent('nui:nz_lockpicking:close')
end)

RegisterNetEvent("nui:nz_lockpicking:close", function()
    SendNUIMessage({ close = true }) 
    SetNuiFocus(false, false)
end) 

