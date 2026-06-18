ESX = exports['es_extended']:getSharedObject()

-- Table pour stocker la réussite de la théorie par joueur
local theoryPassedPlayers = {}

ESX.RegisterServerCallback('fb_drivingschool:hasDriverLicense', function(source, cb)
    local hasLicense = false
    local items = exports.ox_inventory:Search(source, 'slots', 'driver_license')

    if items and #items > 0 then
        hasLicense = true
    end

    cb(hasLicense)
end)

-- Vérifie uniquement si le joueur a les fonds nécessaires (ne débite pas)
ESX.RegisterServerCallback('fb_drivingschool:payForDrivingTest', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local price = 500

    if xPlayer.getMoney() >= price then
        cb(true)
    else
        cb(false)
    end
end)

-- Débite réellement le joueur quand il démarre l'examen pratique
ESX.RegisterServerCallback('fb_drivingschool:chargeDrivingTest', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local price = 500

    if xPlayer.getMoney() >= price then
        xPlayer.removeMoney(price)
        cb(true)
    else
        cb(false)
    end
end)

-- Callback pour enregistrer la réussite de la théorie
ESX.RegisterServerCallback('fb_drivingschool:setTheoryPassed', function(source, cb)
    theoryPassedPlayers[source] = true
    cb(true)
end)

-- Callback pour vérifier la réussite de la théorie
ESX.RegisterServerCallback('fb_drivingschool:hasTheoryPassed', function(source, cb)
    cb(theoryPassedPlayers[source] == true)
end)