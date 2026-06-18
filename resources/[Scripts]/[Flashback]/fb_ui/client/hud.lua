if IS_RDR2 then return end
local ability = 50
local abilityVisiblity = false
local forceDisplayMinimap = false
local overrideHealthDisplay = nil
local showHud = true

local function GetMinimapAnchor()
    local safezone = GetSafeZoneSize()
    local safezone_x = 1.0 / 20.0
    local safezone_y = 1.0 / 20.0
    local aspect_ratio = GetAspectRatio(0)
    local res_x, res_y = GetActiveScreenResolution()

    local xscale = 1.0 / res_x
    local yscale = 1.0 / res_y
    local Minimap = {}
    Minimap.width = xscale * (res_x / (4 * aspect_ratio))
    Minimap.height = yscale * (res_y / 5.674)
    Minimap.left_x = (xscale * (res_x * (safezone_x * ((math.abs(safezone - 1.0)) * 10))))
    Minimap.bottom_y = 1.0 - yscale * (res_y * (safezone_y * ((math.abs(safezone - 1.0)) * 10)))
    Minimap.right_x = Minimap.left_x + Minimap.width
    Minimap.top_y = Minimap.bottom_y - Minimap.height
    Minimap.x = Minimap.left_x
    Minimap.y = Minimap.top_y
    Minimap.xunit = xscale
    Minimap.yunit = yscale
    return Minimap
end

local lastHudData = nil
local SetHudData = function(hudData)
    if not showHud then return end
    if TableEquals(lastHudData, hudData) then return end
    lastHudData = hudData
    SendReactMessage('Hud:SetHudData', hudData)
end

exports('tmpHideHud', function(value, forceResource)
    if value then
        tmpHideResources[forceResource or GetInvokingResource()] = true
    else
        tmpHideResources[forceResource or GetInvokingResource()] = nil
    end
end)


RegisterNetEvent("Kyz:forceDisplayMinimap")
AddEventHandler("Kyz:forceDisplayMinimap", function(value)
    SetBigmapActive(value, false) -- Active ou désactive la grande carte en fonction de la valeur reçue du serveur
end)

RegisterNetEvent("Kyz:toggleBigmap")
AddEventHandler("Kyz:toggleBigmap", function(value)
    forceDisplayMinimap = value
end)


Citizen.CreateThread(function()
    local isRadarExtended = false

    while true do
        Citizen.Wait(50)                 -- Attendez que la logique de chaque boucle soit terminée avant de passer à la suivante pour améliorer les performances

        if IsControlPressed(0, 20) then -- 20 est la touche Z
            if not isRadarExtended then
                SetRadarBigmapEnabled(true, false)
                isRadarExtended = true
            end
        elseif isRadarExtended then
            SetRadarBigmapEnabled(false, false)
            isRadarExtended = false
            SetRadarZoom(1100)
        end
    end
end)

exports('GetStateHUD', function()
    return showHud
end)