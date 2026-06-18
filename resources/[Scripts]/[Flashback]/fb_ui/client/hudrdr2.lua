if not IS_RDR2 then return end
local tmpHideResources = {}
local alwaysDisplayMinimap = false
local overrideHealthDisplay = nil
local hideMinimap = false

local lastHudData = nil
local SetHudData = function(hudData)
    if TableEquals(lastHudData, hudData) then return end
    lastHudData = hudData

    SendReactMessage('Hud:SetHudData', hudData)
end


AddEventHandler('onResourceStop', function(resourceName)
    if 'fb_ui' ~= resourceName then return end
	for i=0, 12 do
		UitutorialSetRpgIconVisibility(i, 0)
	end
end)

exports('tmpHideHud', function(value, forceResource)
    if value then
        tmpHideResources[forceResource or GetInvokingResource()] = true
    else
        tmpHideResources[forceResource or GetInvokingResource()] = nil
    end
end)

exports('overrideHealthDisplay', function(value)
    overrideHealthDisplay = value
end)


exports('hideMinimap', function(value)
    hideMinimap = value
end)
