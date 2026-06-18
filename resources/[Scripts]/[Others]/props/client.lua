local spawnedProps = {}

local function loadModel(hash)
    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(0)
    end
end

local function EnsureProps()
    for i, prop in ipairs(Config.Props) do
        local model = GetHashKey(prop.model)
        local obj = spawnedProps[i]
        if not obj or not DoesEntityExist(obj) then
            loadModel(model)
            obj = CreateObject(model, prop.coords.x, prop.coords.y, prop.coords.z, true, true, false)
            SetEntityHeading(obj, prop.heading)
            SetEntityAsMissionEntity(obj, true, true)
            FreezeEntityPosition(obj, true)
            spawnedProps[i] = obj
            print("[Props] Objet permanent chargé :", prop.model)
        end
    end
end

AddEventHandler('onClientResourceStart', function(resName)
    if resName == GetCurrentResourceName() then
        EnsureProps()
    end
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function()
    EnsureProps()
end)

RegisterNetEvent('esx:onPlayerSpawn')
AddEventHandler('esx:onPlayerSpawn', function()
    EnsureProps()
end)

AddEventHandler('playerSpawned', function()
    EnsureProps()
end)

Citizen.CreateThread(function()
    -- 🔒 Désactive les spawns aléatoires de flics
    for i = 1, 15 do
        EnableDispatchService(i, false)
    end
    SetCreateRandomCops(false)
    SetCreateRandomCopsNotOnScenarios(false)

    -- 🔁 Supprime les véhicules de police déjà présents à Mission Row
    local missionRowCoords = vector3(436.0, -982.0, 30.7)
    local radius = 200.0

    local policeModels = {
        `police`, `police2`, `police3`, `police4`,
        `policeb`, `policet`, `policeold1`, `policeold2`,
        `fbi`, `fbi2`, `sheriff`, `sheriff2`
    }

    while true do
        Citizen.Wait(5000)
        local vehicles = GetGamePool('CVehicle')
        for _, veh in ipairs(vehicles) do
            local model = GetEntityModel(veh)
            local vPos = GetEntityCoords(veh)
            if #(vPos - missionRowCoords) < radius then
                for _, m in ipairs(policeModels) do
                    if model == GetHashKey(m) then
                        SetEntityAsMissionEntity(veh, true, true)
                        DeleteVehicle(veh)
                        break
                    end
                end
            end
        end
    end
end)
