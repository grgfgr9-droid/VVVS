local nuiReady = false

CreateThread(function()
    while not ESX.PlayerLoaded do
        Wait(100)

        if NetworkIsPlayerActive(PlayerId()) then
            if exports and exports.spawnmanager and exports.spawnmanager.setAutoSpawn then
                exports.spawnmanager:setAutoSpawn(false)
            end
            DoScreenFadeOut(0)
            Multicharacter:SetupCharacters()
            break
        end
    end
end)

-- Events

RegisterNetEvent("esx_multicharacter:SetupUI", function(data, slots)
    if Multicharacter and Multicharacter.SetupUI then
        Multicharacter:SetupUI(data, slots)
    else
        print("^1[ERROR]^0 Multicharacter:SetupUI is nil.")
    end
end)

RegisterNetEvent('esx:playerLoaded', function(playerData, isNew, skin)
    Multicharacter:PlayerLoaded(playerData, isNew, skin)
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    DoScreenFadeOut(500)
    Wait(5000)

    Multicharacter.spawned = false

    Multicharacter:SetupCharacters()
    TriggerEvent("esx_skin:resetFirstSpawn")
end)

-- Relog

if Config.Relog then
    RegisterCommand("relog", function()
        if Multicharacter.canRelog then
            Multicharacter.canRelog = false
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local heading = GetEntityHeading(ped)
            TriggerServerEvent("esx_multicharacter:relog", {
                x = coords.x,
                y = coords.y,
                z = coords.z,
                heading = heading,
            })

            ESX.SetTimeout(10000, function()
                Multicharacter.canRelog = true
            end)
        end
    end, false)
end

RegisterNuiCallback('nuiReady', function(_, cb)
    nuiReady = true
    cb(1)
end)
