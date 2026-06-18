-- Copyright (c) Rabate Developer - All Rights Reserved
-- Unauthorized using, copying, modifying and/or distributing of this file,
-- via any medium is strictly prohibited. This code is confidential.

Citizen.CreateThread(function()
    local isRadarExtended = false

    while true do
        Citizen.Wait(0)

        if IsControlPressed(0, 20) then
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