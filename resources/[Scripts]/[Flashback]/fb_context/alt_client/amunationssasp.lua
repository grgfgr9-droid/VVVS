local ESX = nil
ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('esx:playerLoaded', function(xPlayer)
	ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob', function(job)
	ESX.PlayerData.job = job
end)

local ECM = exports["fb_context"]

local pedData = {
    {
        position = vec3(-1031.85, -814.14, 9.95),
        heading = 126.26,
        model = "s_m_y_cop_01",
        id = "ArmurieSASPSUD"
    },

    {
        position = vec3(-584.8, 5337.37, 69.21),
        heading = 178.09,
        model = "s_m_y_construct_02",
        --id = "ArmurieSASPSUD"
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
            if playerData.job and playerData.job.name == "police" then  -- Check if player has the police job
                local talkToPed = ECM:AddItem(0, "Ouvrir l'armurerie")
                ECM:OnActivate(talkToPed, function()
                    TriggerEvent('fb:shop:open', pedInfo.id)
                end)
            end
        end)
    end
end)

RegisterNetEvent('fb:shop:open', function(shopId)
    TriggerEvent('fb:disableControlActions', 'shop', true)
end)