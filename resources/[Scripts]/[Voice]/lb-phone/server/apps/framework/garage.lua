---@alias VehicleStatistics { engine?: number, body?: number, fuel?: number }
---@alias ImpoundReason { reason?: string, retrievable?: number, price?: number, impounder?: string }
---@alias VehicleData { plate: string, type: string, location: string, model: number, impounded: boolean, statistics: VehicleStatistics, impoundReason?: ImpoundReason }

---Check if a vehicle is out
---@param plate string
---@param vehicles any
---@return boolean out
---@return number | nil vehicle
local function IsVehicleOut(plate, vehicles)
    if not vehicles then
        vehicles = GetAllVehicles()
    end

    for i = 1, #vehicles do
        local vehicle = vehicles[i]
        if DoesEntityExist(vehicle) and GetVehicleNumberPlateText(vehicle):gsub("%s+", "") == plate:gsub("%s+", "") then
            return true, vehicle
        end
    end

    return false
end

local hiddenLocations = {}

---@param plate string
BaseCallback("garage:findCar", function(source, phoneNumber, plate)
    local out, vehicle = IsVehicleOut(plate)

    if out and vehicle then
        return GetEntityCoords(vehicle)
    end

    local status
    local loc = hiddenLocations[plate and plate:gsub("%s+", "")]
    if loc then
        if type(loc.x) == "number" and type(loc.y) == "number" then
            return loc
        else
            status = "hidden"
        end
    end

    if status == nil then
        local persisted = MySQL.single.await("SELECT position FROM persist_car WHERE plate = ? LIMIT 1", { plate })
        if persisted and persisted.position then
            local ok, pos = pcall(json.decode, persisted.position)
            if ok and pos then
                local px = pos.x or pos[1]
                local py = pos.y or pos[2]
                if type(px) == "number" and type(py) == "number" then
                    return { x = px, y = py }
                else
                    status = "hidden"
                end
            else
                status = "hidden"
            end
        end
    end

    if status == nil and GetResourceState("fb_garage") == "started" then
        local v = MySQL.single.await("SELECT * FROM owned_vehicles WHERE plate = ? LIMIT 1", { plate })
        if v then
            local isStored = false
            if v.in_garage ~= nil then
                isStored = (v.in_garage == 1 or v.in_garage == true)
            elseif v.garage ~= nil then
                isStored = v.garage ~= "OUT"
            else
                isStored = (v.stored == 1 or v.stored == true)
            end
            if isStored then
                status = "garage"
            else
                local impExists = false
                if v.id ~= nil then
                    impExists = MySQL.scalar.await("SELECT 1 FROM fourriere_vehicles WHERE vehicle_id = ? LIMIT 1", { v.id }) == 1
                else
                    impExists = MySQL.scalar.await("SELECT 1 FROM fourriere_vehicles fv INNER JOIN owned_vehicles ov ON fv.vehicle_id = ov.id WHERE ov.plate = ? LIMIT 1", { plate }) == 1
                end
                if impExists then
                    status = "impound"
                end
            end
        end
    end

    local content = L("BACKEND.GARAGE.COULDNT_FIND")
    if status == "impound" then
        content = "Le véhicule est en fourrière"
    elseif status == "garage" then
        content = "Votre véhicule est au garage"
    elseif status == "hidden" then
        content = "Votre véhicule est bâché ici"
    end

    SendNotification(phoneNumber, {
        source = source,
        app = "Garage",
        title = L("BACKEND.GARAGE.VALET"),
        content = content,
    })

    return false
end)

RegisterNetEvent("esx_hidecar:storeHiddenVehicle", function(vehPlate, vehicles, vehposition, class, heading)
    local src = source

    local pos = vehposition
    local x = pos and (pos.x or pos[1])
    local y = pos and (pos.y or pos[2])

    if x and y then
        TriggerClientEvent("lb-phone:garage:setWaypointAt", src, x, y)
        hiddenLocations[vehPlate:gsub("%s+", "")] = { x = x, y = y }
    end

end)

BaseCallback("garage:getVehicles", function(source, phoneNumber)
    local vehicles = GetPlayerVehicles(source)
    local allVehicles = #vehicles > 0 and GetAllVehicles() or {}

    for i = 1, #vehicles do
        if IsVehicleOut(vehicles[i].plate, allVehicles) then
            vehicles[i].location = "out"
        end
    end

    return vehicles
end)

---@param plate string
---@param coords vector3
---@param heading number
BaseCallback("garage:valetVehicle", function(source, phoneNumber, plate, coords, heading)
    if not Config.Valet.Enabled then
        infoprint("warning", "Player " .. source .. " attempted to use valet, but it is disabled in the config.")

        return
    end

    if IsVehicleOut(plate) then
        SendNotification(phoneNumber, {
            app = "Garage",
            title = L("BACKEND.GARAGE.VALET"),
            content = L("BACKEND.GARAGE.ALREADY_OUT"),
        })

        return
    end

    if Config.Valet.Price and GetBalance(source) < Config.Valet.Price then
        SendNotification(phoneNumber, {
            app = "Garage",
            title = L("BACKEND.GARAGE.VALET"),
            content = L("BACKEND.GARAGE.NO_MONEY"),
        })

        return
    end

    local vehicleData = GetVehicle(source, plate)

    if not vehicleData then
        debugprint("valetVehicle: No vehicle data found for plate", plate)
        return
    end

    if Config.Valet.Price and not RemoveMoney(source, Config.Valet.Price) then
        SendNotification(phoneNumber, {
            app = "Garage",
            title = L("BACKEND.GARAGE.VALET"),
            content = L("BACKEND.GARAGE.NO_MONEY"),
        })

        return
    end

    SendNotification(phoneNumber, {
        app = "Garage",
        title = L("BACKEND.GARAGE.VALET"),
        content = L("BACKEND.GARAGE.ON_WAY"),
    })

    if not Config.ServerSideSpawn then
        GiveVehicleKey(source, plate)

        return vehicleData
    end

    local vehicle = CreateServerVehicle(vehicleData.model, coords, heading)

    if not vehicle then
        AddMoney(source, Config.Valet.Price)
        debugprint("Failed to create vehicle")

        return
    end

    vehicleData.vehNetId = NetworkGetNetworkIdFromEntity(vehicle)

    if Config.Valet.Drive then
        ---@diagnostic disable-next-line: param-type-mismatch
        local ped = CreateServerPed(Config.Valet.Model, coords + vector3(0.0, 1.0, 1.0), heading)

        if not ped then
            AddMoney(source, Config.Valet.Price)
            DeleteEntity(vehicle)
            debugprint("Failed to create ped")
            return
        end

        vehicleData.pedNetId = NetworkGetNetworkIdFromEntity(ped)
    end

    Entity(vehicle).state.plate = plate

    GiveVehicleKey(source, plate, vehicle)

    return vehicleData
end)
