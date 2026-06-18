CreateThread(function()
    local oldinterior = GetInteriorAtCoordsWithType(-257.976929, -2024.02612, 29.145401, 'v_stadium')
    DisableInterior(oldinterior, true)
    UnpinInterior(oldinterior)
end)

Citizen.CreateThread(function()
    while (true) do
        ClearAreaOfPeds(-302.382263, -1961.40491, 21.338, 150.0, false)
        Citizen.Wait(1000 *1)
    end
end)