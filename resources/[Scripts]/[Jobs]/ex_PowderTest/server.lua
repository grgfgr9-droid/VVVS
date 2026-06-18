local GunpowderTestDuration = 20 * 60 -- 20 minutes in seconds
local FalseNegativeChance = 0.80 -- 15% chance of false negative

local playerShots = {}

RegisterServerEvent('gunpowder:recordShot')
AddEventHandler('gunpowder:recordShot', function()
    local playerId = source
    playerShots[playerId] = os.time()
end)

RegisterServerEvent('gunpowder:performTest')
AddEventHandler('gunpowder:performTest', function(targetId)
    local sourceId = source
    local currentTime = os.time()
    local shotTime = playerShots[targetId] or 0

    local isPositive = (currentTime - shotTime) <= GunpowderTestDuration
    
    if isPositive and math.random() < FalseNegativeChance then
        isPositive = false
    end

    
    Wait(1000)

    TriggerClientEvent('gunpowder:testResult', sourceId, isPositive)
end)
