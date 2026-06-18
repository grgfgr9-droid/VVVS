local ESX = nil
ESX = exports['es_extended']:getSharedObject()

local ECM = exports["fb_context"]

local pedData = {
    {
        position = vec3(22.22, -1105.25, 28.80),
        heading = 158.2,
        model = "mp_m_weapexp_01",
        id = "Armurie"
    },
    {
        position = vec3(253.96, -50.31, 68.94),
        heading = 70.26,
        model = "mp_m_weapexp_01",
        id = "Armurie"
    },
    {
        position = vec3(-250.48, -1941.33, 26.02),
        heading = 227.52,
        model = "mp_m_weapexp_01",
        id = "Armurie"
    },
}

function LoadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Citizen.Wait(500)
    end
end

Citizen.CreateThread(function()
    for _, pedInfo in ipairs(pedData) do
        LoadModel(pedInfo.model)

        local ped = CreatePed(4, pedInfo.model, pedInfo.position.x, pedInfo.position.y, pedInfo.position.z, pedInfo.heading, false, true)
        SetEntityAsMissionEntity(ped, true, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)

        ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
            if (not DoesEntityExist(hitEntity) or not IsEntityAPed(hitEntity) or hitEntity ~= ped) then
                return
            end

            local playerData = ESX.GetPlayerData()
                local talkToPed = ECM:AddItem(0, "Ouvrir l'armurerie")
                ECM:OnActivate(talkToPed, function()
                    TriggerEvent('fb:shop:open', pedInfo.id)
                end)
        end)
    end
end)

RegisterNetEvent('fb:shop:open', function(shopId)
    TriggerEvent('fb:disableControlActions', 'shop', true)
end)
