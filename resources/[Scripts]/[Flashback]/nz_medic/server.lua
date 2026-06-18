local ESX = exports['es_extended']:getSharedObject()

local Config = {
    StethoscopeItem = "stethoscope",
    AllowedJobs = {
        "ambulance",
        "unemployed",
        "ems"
    }
}

-- Stockage des blessures par joueur (zones 0-100)
local PlayerInjuries = {}

local function defaultInjuries(healthPercentage)
    local hp = math.max(0, math.min(100, healthPercentage or 100))
    return {
        head = hp,
        thorax = hp,
        abdomen = hp,
        left_arm = hp,
        right_arm = hp,
        left_leg = hp,
        right_leg = hp,
        temperature = 36.5
    }
end

local function getPlayerInjuries(playerId)
    if not playerId then return defaultInjuries(100) end
    local injuries = PlayerInjuries[playerId]
    if not injuries then
        local ped = GetPlayerPed(playerId)
        local health = ped and GetEntityHealth(ped) or 200
        local hpPct = (health / 200) * 100
        injuries = defaultInjuries(hpPct)
        PlayerInjuries[playerId] = injuries
    end
    return injuries
end

ESX.RegisterServerCallback('fb_medic:hasStethoscope', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        cb(false)
        return
    end
    
    local hasJob = false
    for _, job in pairs(Config.AllowedJobs) do
        if xPlayer.job.name == job then
            hasJob = true
            break
        end
    end
    
    if not hasJob then
        local stethoscope = xPlayer.getInventoryItem(Config.StethoscopeItem)
        cb(stethoscope and stethoscope.count > 0)
    else
        cb(true)
    end
end)

RegisterNetEvent('fb_medic:requestSelfData', function()
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    local playerData = generatePlayerMedicalData(xPlayer)
    
    if playerData then
        playerData.name = "Vous-même"
    end
    
    TriggerClientEvent('fb_medic:receiveSelfData', source, playerData)
    
    print(string.format("[MEDIC] %s (%s) s'est auto-examiné", 
        xPlayer.getName(), xPlayer.identifier
    ))
end)

RegisterNetEvent('fb_medic:requestPlayerData', function(targetId)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromId(targetId)

    if not xPlayer or not xTarget then
        return
    end
    local playerData = generatePlayerMedicalData(xTarget)
    TriggerClientEvent('fb_medic:receivePlayerData', source, playerData)
    print(string.format("[MEDIC] %s (%s) a examiné %s (%s)",
        xPlayer.getName(), xPlayer.identifier,
        xTarget.getName(), xTarget.identifier
    ))
end)

-- Mise à jour des blessures à la réception du dégât côté client
RegisterNetEvent('fb_medic:recordDamage', function(zone, amount)
    local src = source
    if not zone then return end
    local injuries = getPlayerInjuries(src)
    local dec = tonumber(amount) or math.random(10, 20)
    if injuries[zone] ~= nil then
        injuries[zone] = math.max(0, injuries[zone] - dec)
        PlayerInjuries[src] = injuries
    end
end)

AddEventHandler('playerDropped', function()
    PlayerInjuries[source] = nil
end)

function generatePlayerMedicalData(xPlayer)
    if not xPlayer then return nil end
    local metadata = xPlayer.getMeta() or {}
    local ped = GetPlayerPed(xPlayer.source)
    local health = ped and GetEntityHealth(ped) or 200
    local armor = ped and GetPedArmour(ped) or 0
    local healthPercentage = (health / 200) * 100

    local injuries = getPlayerInjuries(xPlayer.source)
    -- Mettre à jour la température légèrement pour simuler des variations
    injuries.temperature = injuries.temperature + (math.random(-2, 3) / 10)
    injuries.temperature = math.max(35.0, math.min(40.0, injuries.temperature))

    local needs = {
        health = math.floor((health / 200) * 100),
        hunger = metadata.hunger or math.random(60, 100),
        thirst = metadata.thirst or math.random(60, 100),
        temperature = injuries.temperature
    }
    
    return {
        name = xPlayer.getName(),
        id = xPlayer.source,
        job = xPlayer.job.label,
        injuries = injuries,
        needs = needs,
        armor = armor
    }
end

RegisterNetEvent('fb_medic:healPlayer', function(targetId, bodyPart)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xPlayer or not xTarget then
        return
    end
    
    local canHeal = false
    for _, job in pairs(Config.AllowedJobs) do
        if xPlayer.job.name == job then
            canHeal = true
            break
        end
    end
    
    if not canHeal then
        local stethoscope = xPlayer.getInventoryItem(Config.StethoscopeItem)
        if not stethoscope or stethoscope.count <= 0 then
            TriggerClientEvent('esx:showNotification', source, "Vous n'avez pas l'autorisation de soigner", "error")
            return
        end
    end
    
    local targetPed = GetPlayerPed(xTarget.source)
    local currentHealth = GetEntityHealth(targetPed)
    local newHealth = math.min(200, currentHealth + math.random(10, 30))
    TriggerClientEvent('fb_medic:setHealth', xTarget.source, newHealth)

    -- Soigner la zone spécifique
    local injuries = getPlayerInjuries(xTarget.source)
    if bodyPart and injuries[bodyPart] ~= nil then
        injuries[bodyPart] = math.min(100, injuries[bodyPart] + math.random(15, 25))
        PlayerInjuries[xTarget.source] = injuries
        -- envoyer au soigneur pour rafraîchir l'UI
        TriggerClientEvent('fb_medic:updateExaminedInjuries', xPlayer.source, injuries)
    end
    
    TriggerClientEvent('esx:showNotification', source, 
        string.format("Vous avez soigné %s (%s)", xTarget.getName(), bodyPart or "zone"), "success")
    TriggerClientEvent('esx:showNotification', xTarget.source, 
        string.format("Vous avez été soigné par %s", xPlayer.getName()), "success")
    
    print(string.format("[MEDIC] %s a soigné %s (%s)", 
        xPlayer.getName(), xTarget.getName(), bodyPart))
end)

ESX.RegisterCommand('givestethoscope', 'admin', function(xPlayer, args, showError)
    local targetId = tonumber(args.id)
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if xTarget then
        xTarget.addInventoryItem(Config.StethoscopeItem, 1)
        TriggerClientEvent('esx:showNotification', xPlayer.source, 
            string.format("Stéthoscope donné à %s", xTarget.getName()), "success")
        TriggerClientEvent('esx:showNotification', xTarget.source, 
            "Vous avez reçu un stéthoscope", "success")
    else
        TriggerClientEvent('esx:showNotification', xPlayer.source, "Joueur introuvable", "error")
    end
end, true, {help = 'Donner un stéthoscope', validate = true, arguments = {
    {name = 'id', help = 'ID du joueur', type = 'number'}
}})

AddEventHandler('onResourceStart', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        print("^2[MEDIC]^7 Script médecin chargé avec succès!")
    end
end)