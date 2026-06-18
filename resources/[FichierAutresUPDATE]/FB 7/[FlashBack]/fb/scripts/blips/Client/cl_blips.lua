-- Copyright (c) Rabate Developer - All Rights Reserved
-- Unauthorized using, copying, modifying and/or distributing of this file,
-- via any medium is strictly prohibited. This code is confidential.

local blipData = {
    {title="Mairie", colour=0, id=419, coords = vector3(-555.7, -599.77, 34.68)},
    {title="Chasse", colour=0, id=141, coords = vector3(-567.27, 5253.18, 70.466)},
    {title="Boucherie", colour=0, id=106, coords = vector3(-71.5, 6251.3, 31.09)},
    {title="Traitement Petrol", colour=17, id=525, coords = vector3(2757.4,1710.9,24.62)},
    {title="Ammunation", colour=17, id=110, coords = vector3(251.90, -49.02, 69.94)},
    {title="Ammunation", colour=17, id=110, coords = vector3(-249.47, -1942.31, 27.02)},
}

local function createBlip(info)
    local blip = AddBlipForCoord(info.coords.x, info.coords.y, info.coords.z)
    SetBlipSprite(blip, info.id)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 0.5)
    SetBlipColour(blip, info.colour)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(info.title)
    EndTextCommandSetBlipName(blip)
end

Citizen.CreateThread(function()
    for _, info in pairs(blipData) do
        createBlip(info)
    end
end)