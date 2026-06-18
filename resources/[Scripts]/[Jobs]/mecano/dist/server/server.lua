--=========================================================
-- 📦 LIFT SYSTEM (Server-Side)
--=========================================================

local lifts = {}

------------------------------------------------------------
-- 🔹 Event: Add a lift position
------------------------------------------------------------
RegisterNetEvent("lift:addLift")
AddEventHandler("lift:addLift", function(position)
    table.insert(lifts, position)
end)

------------------------------------------------------------
-- 🔹 Event: Remove a nearby lift
------------------------------------------------------------
RegisterNetEvent("lift:removeLift")
AddEventHandler("lift:removeLift", function(position)
    local updatedLifts = {}

    for _, liftPos in ipairs(lifts) do
        -- Vérifie la distance entre le lift existant et celui à retirer
        local distance = #(liftPos - position)

        -- Si la distance est > 2.5, on le garde
        if distance > 2.5 then
            table.insert(updatedLifts, liftPos)
        end
    end

    lifts = updatedLifts
end)

------------------------------------------------------------
-- 🔹 Event: Check if player is near a lift
------------------------------------------------------------
RegisterNetEvent("lift:checkNearbyLift")
AddEventHandler("lift:checkNearbyLift", function(playerCoords)
    local src = source
    local nearby = false

    for _, liftPos in ipairs(lifts) do
        local distance = #(liftPos - playerCoords)
        if distance < 3.0 then
            nearby = true
            break
        end
    end

    TriggerClientEvent("lift:checkNearbyLiftResult", src, nearby)
end)

------------------------------------------------------------
-- 🔹 Event: Remove an item when used
------------------------------------------------------------
RegisterNetEvent("items:used")
AddEventHandler("items:used", function(itemName)
    local src = source
    exports.ox_inventory:RemoveItem(src, itemName, 1)
end)

------------------------------------------------------------
-- 🔹 Event: Add an item (maybe refund?)
------------------------------------------------------------
RegisterNetEvent("items:usedd")
AddEventHandler("items:usedd", function(itemName)
    local src = source
    exports.ox_inventory:AddItem(src, itemName, 1)
end)
