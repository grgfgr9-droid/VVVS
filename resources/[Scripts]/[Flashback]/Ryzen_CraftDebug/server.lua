local ox_inventory = exports.ox_inventory

-- Define the craft table location (from Ryzen_Craft config)
local craftTableCoords = vector3(232.30418395996, 108.17682647705, 93.90811920166)

-- Define the ingredients to give
local debugItems = {
    -- Glock
    { name = 'glock_lower', count = 1 },
    { name = 'glock_upper', count = 1 },
    { name = 'glock_canon', count = 1 },
    
    -- Sawnoff
    { name = 'sawnoff_main', count = 1 },
    { name = 'sawnoff_canon', count = 1 },
    { name = 'sawnoff_poignee', count = 1 },
    
    -- AK-47
    { name = 'assaultrifle_main', count = 1 },
    { name = 'assaultrifle_canon', count = 1 },
    { name = 'assaultrifle_clip', count = 1 },
    { name = 'assaultrifle_cross', count = 1 },
    { name = 'assaultrifle_poignee', count = 1 },
}

RegisterCommand('craftdebug', function(source, args, rawCommand)
    local playerPed = GetPlayerPed(source)
    
    -- Teleport player
    SetEntityCoords(playerPed, craftTableCoords.x, craftTableCoords.y, craftTableCoords.z, false, false, false, false)
    
    -- Give items
    for _, item in ipairs(debugItems) do
        ox_inventory:AddItem(source, item.name, item.count)
    end
    
    print(('^2[Ryzen_CraftDebug] Player %s teleported and received craft items.^0'):format(GetPlayerName(source)))
end, false) -- Restricted to false so everyone can use it for now as requested for testing
