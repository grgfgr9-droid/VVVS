ESX = exports.es_extended:getSharedObject()

local isNearPump = false
local isFueling = false
local currentFuel = 0.0
local currentCost = 0.0
local currentCash = 1000
local fuelSynced = false
local inBlacklisted = false
local activeDuiStation = nil  

-- Variables de paiement/rollback
local lastPaymentPending = false
local lastPaymentMethod = nil -- 'money' ou 'bank'
local lastRefuelVehicle = nil
local lastFuelBefore = nil
local lastPendingCost = 0

local function ManageFuelUsage(vehicle)
	if not DecorExistOn(vehicle, ConfigFuel.FuelDecor) then
		SetFuel(vehicle, math.random(200, 800) / 10)
	elseif not fuelSynced then
		SetFuel(vehicle, GetFuel(vehicle))

		fuelSynced = true
	end

	if IsVehicleEngineOn(vehicle) then
		SetFuel(vehicle, GetVehicleFuelLevel(vehicle) - ConfigFuel.FuelUsage[Round(GetVehicleCurrentRpm(vehicle), 1)] * (ConfigFuel.Classes[GetVehicleClass(vehicle)] or 1.0) / 10)
	end
end

local function RevertLastRefuel()
    if lastRefuelVehicle and lastFuelBefore then
        SetFuel(lastRefuelVehicle, lastFuelBefore)
        if DecorExistOn(lastRefuelVehicle, ConfigFuel.FuelDecor) then
            DecorSetFloat(lastRefuelVehicle, ConfigFuel.FuelDecor, lastFuelBefore)
        end
    end
    lastPaymentPending = false
    lastPaymentMethod = nil
    lastRefuelVehicle = nil
    lastFuelBefore = nil
    lastPendingCost = 0
end

Citizen.CreateThread(function()
	DecorRegister(ConfigFuel.FuelDecor, 1)

	for index = 1, #ConfigFuel.Blacklist do
		if type(ConfigFuel.Blacklist[index]) == 'string' then
			ConfigFuel.Blacklist[GetHashKey(ConfigFuel.Blacklist[index])] = true
		else
			ConfigFuel.Blacklist[ConfigFuel.Blacklist[index]] = true
		end
	end

	for index = #ConfigFuel.Blacklist, 1, -1 do
		table.remove(ConfigFuel.Blacklist, index)
	end

	while true do
		Citizen.Wait(1000)

		local ped = PlayerPedId()

		if IsPedInAnyVehicle(ped) then
			local vehicle = GetVehiclePedIsIn(ped)

			if ConfigFuel.Blacklist[GetEntityModel(vehicle)] then
				inBlacklisted = true
			else
				inBlacklisted = false
			end

			if not inBlacklisted and GetPedInVehicleSeat(vehicle, -1) == ped then
				ManageFuelUsage(vehicle)
			end
		else
			if fuelSynced then
				fuelSynced = false
			end

			if inBlacklisted then
				inBlacklisted = false
			end
		end
	end
end)

Citizen.CreateThread(function()
	while true do
		Citizen.Wait(250)

		local pumpObject, pumpDistance = FindNearestFuelPump()

		if pumpDistance < 2.5 then
			isNearPump = pumpObject

			if ConfigFuel.UseESX then
				local playerData = ESX.GetPlayerData()
				for i=1, #playerData.accounts, 1 do
					if playerData.accounts[i].name == 'money' then
						currentCash = playerData.accounts[i].money
						break
					end
				end
			end
		else
			isNearPump = false

			Citizen.Wait(math.ceil(pumpDistance * 20))
		end
	end
end)



AddEventHandler('fuel:startFuelUpTick', function(pumpObject, ped, vehicle)
    currentFuel = GetVehicleFuelLevel(vehicle)

    Citizen.CreateThread(function()
        while isFueling do
            Citizen.Wait(500)

            local oldFuel = DecorGetFloat(vehicle, ConfigFuel.FuelDecor)
            local fuelToAdd = math.random(10, 20) / 10.0
            
            local multiplier = ConfigFuel.CostMultiplier
            local pedCoords = GetEntityCoords(ped)
            for _, station in ipairs(customStations or {}) do
                local sCoords = vector3(station.coords.x, station.coords.y, station.coords.z)
                if #(pedCoords - sCoords) < 10.0 then
                    multiplier = station.price
                    break
                end
            end

            local extraCost = fuelToAdd / 1.5 * multiplier

            -- Si le joueur utilise un jerrycan
            if not pumpObject then
                if GetAmmoInPedWeapon(ped, 883325847) - fuelToAdd * 100 >= 0 then
                    currentFuel = oldFuel + fuelToAdd
                    SetPedAmmo(ped, 883325847, math.floor(GetAmmoInPedWeapon(ped, 883325847) - fuelToAdd * 100))
                else
                    isFueling = false
                end
            else
                currentFuel = oldFuel + fuelToAdd
            end

            -- Ne pas dépasser 100%
            if currentFuel > 100.0 then
                currentFuel = 100.0
                isFueling = false
            end

            currentCost = currentCost + extraCost

            -- Toujours remplir, même sans cash; la décision de paiement se fait à la fin
            SetFuel(vehicle, currentFuel)
            if activeDuiStation then
                TriggerEvent('UpdateFuelStation', currentCost, currentFuel)
            end
        end

        -- Paiement à la station
        if pumpObject and currentCost > 0 then
            local costToPay = math.floor(currentCost) -- capture avant reset

            -- Lancer le flux de paiement dynamique: récupérer la liste de cartes d'abord
            lastRefuelVehicle = vehicle
            -- lastFuelBefore est déjà fixé au début du remplissage dans fuel:refuelFromPump
            lastPaymentPending = true
            lastPaymentMethod = nil
            lastPendingCost = costToPay

            TriggerServerEvent('fuel:getCards', costToPay)

            -- Reset après la demande
            currentCost = 0.0
        end
    end)
end)

AddEventHandler('fuel:refuelFromPump', function(pumpObject, ped, vehicle)
    TaskTurnPedToFaceEntity(ped, vehicle, 1000)
    Citizen.Wait(1000)
    SetCurrentPedWeapon(ped, -1569615261, true)
    LoadAnimDict("timetable@gardener@filling_can")
    TaskPlayAnim(ped, "timetable@gardener@filling_can", "gar_ig_5_filling_can", 2.0, 8.0, -1, 50, 0, 0, 0, 0)

    -- mémoriser l'état initial pour rollback si besoin
    lastRefuelVehicle = vehicle
    lastFuelBefore = GetVehicleFuelLevel(vehicle)

    -- Petite période de grâce pour éviter l'annulation instantanée avec la touche E
    local cancelGraceUntil = GetGameTimer() + 1500

    TriggerEvent('fuel:startFuelUpTick', pumpObject, ped, vehicle)

    Citizen.Wait(200)
	TriggerEvent('Start3DFuelStation', pumpObject, currentCost or 0, currentFuel or 0)
 
    CreateThread(function()
        while isFueling do
            TriggerEvent('UpdateFuelStation', currentCost or 0, currentFuel or 0, pumpObject)
            Citizen.Wait(350)
        end
    end)

    while isFueling do
        for _, controlIndex in pairs(ConfigFuel.DisableKeys) do
            DisableControlAction(0, controlIndex)
        end

        local vehicleCoords = GetEntityCoords(vehicle)

        if pumpObject then
            if ConfigFuel.UseESX then
                ESX.ShowHelpNotification(ConfigFuel.Strings.CancelFuelingPump)
            end  
        end

        if not IsEntityPlayingAnim(ped, "timetable@gardener@filling_can", "gar_ig_5_filling_can", 3) then
            TaskPlayAnim(ped, "timetable@gardener@filling_can", "gar_ig_5_filling_can", 2.0, 8.0, -1, 50, 0, 0, 0, 0)
        end

        -- Ne pas considérer le relâchement initial de E juste après l'ouverture du menu
        if ((GetGameTimer() >= cancelGraceUntil) and IsControlJustReleased(0, 38)) or DoesEntityExist(GetPedInVehicleSeat(vehicle, -1)) or (pumpObject and GetEntityHealth(pumpObject) <= 0) then
            isFueling = false
			break 	
        end

        Citizen.Wait(0)
    end
 
	ClearPedTasks(ped)
	RemoveAnimDict("timetable@gardener@filling_can")
	TriggerEvent('StopFuelStation')
	isFueling = false  
end)

Citizen.CreateThread(function()
	while true do
		local ped = PlayerPedId()

		if not isFueling and ((isNearPump and GetEntityHealth(isNearPump) > 0) or (GetSelectedPedWeapon(ped) == 883325847 and not isNearPump)) then
			if IsPedInAnyVehicle(ped) and GetPedInVehicleSeat(GetVehiclePedIsIn(ped), -1) == ped then
				local pumpCoords = GetEntityCoords(isNearPump)

				DrawText3Ds(pumpCoords.x, pumpCoords.y, pumpCoords.z + 1.2, ConfigFuel.Strings.ExitVehicle)
			else
				local vehicle = GetPlayersLastVehicle()
				local vehicleCoords = GetEntityCoords(vehicle)

				if DoesEntityExist(vehicle) and GetDistanceBetweenCoords(GetEntityCoords(ped), vehicleCoords) < 2.5 then
					if not DoesEntityExist(GetPedInVehicleSeat(vehicle, -1)) then
						local stringCoords = GetEntityCoords(isNearPump)
						local canFuel = true

						if GetSelectedPedWeapon(ped) == 883325847 then
							stringCoords = vehicleCoords

							if GetAmmoInPedWeapon(ped, 883325847) < 100 then
								canFuel = false
							end
						end

						if GetVehicleFuelLevel(vehicle) < 95 and canFuel then
							-- Autoriser le remplissage même sans cash
							ESX.ShowHelpNotification("Appuyez ~INPUT_PICKUP~ pour remplir le véhicule")

							if IsControlJustReleased(0, 38) then
								isFueling = true

								TriggerEvent('fuel:refuelFromPump', isNearPump, ped, vehicle)
								LoadAnimDict("timetable@gardener@filling_can")
							end
						else
							if not canFuel then
								DrawText3Ds(stringCoords.x, stringCoords.y, stringCoords.z + 1.2, ConfigFuel.Strings.JerryCanEmpty)
							else
								DrawText3Ds(stringCoords.x, stringCoords.y, stringCoords.z + 1.2, 'Réservoir plein')
							end
						end
					end 
				end
			end
		else
			Citizen.Wait(250)
		end

		Citizen.Wait(0)
	end
end)

 
Citizen.CreateThread(function()
	for _, gasStationCoords in pairs(ConfigFuel.GasStations) do
		CreateBlip(gasStationCoords)
	end
end) 

exports('getVehFuel', function(veh)
	local fuel = tostring(math.ceil(GetVehicleFuelLevel(veh)))
	return fuel
end)


RegisterNetEvent('fuel:receiveCards')
AddEventHandler('fuel:receiveCards', function(cards, amount)
    -- cards: array of { iban = string, label = string }
    local list = cards or {}
    local cost = tonumber(amount) or 0

    if cost <= 0 then
        ESX.ShowNotification("⛽ ~y~Aucun montant à payer.")
        return
    end

    local options = {}

    -- Option cash toujours disponible
    table.insert(options, {
        text = "Payer en espèces",
        style = { color = "green", active = true, icon = "money" },
        cb = function()
            lastPaymentMethod = 'money'
            TriggerServerEvent('fuel:pay', cost, 'money')
        end
    })

    if list and #list > 0 then
        -- Ajouter chaque carte comme option supplémentaire
        for _, c in ipairs(list) do
            local label = c.label or c.iban or "Carte"
            local iban = c.iban or ""
            if (not c.label or c.label == '') and iban ~= '' then
                label = ("Carte ****%s"):format(string.sub(iban, -4))
            end
            table.insert(options, {
                text = label,
                style = { color = "blue", active = true, icon = "credit_card" },
                cb = function()
                    lastPaymentMethod = 'bank'
                    exports['fb_ui']:OpenKeypad(function(pin)
                        if not pin or type(pin) ~= 'string' then return end
                        TriggerServerEvent('fuel:pay', cost, 'bank', iban, pin)
                    end, 'Entrez le code de la carte')
                end
            })
        end
    end

    -- Option Annuler toujours présente
    table.insert(options, {
        text = "Annuler",
        style = { color = "red", active = true, icon = "cancel" },
        cb = function()
            ESX.ShowNotification("⛽ ~r~Paiement annulé.")
            if lastPaymentPending then
                RevertLastRefuel()
            end
        end
    })

    -- Afficher le prompt via fb_ui si disponible
    if exports and exports['fb_ui'] and exports['fb_ui'].displayPrompt then
        exports['fb_ui']:displayPrompt('Moyen de paiement', 'Sélectionnez comment payer ' .. tostring(cost) .. ' $', false, options)
        return
    end

    -- Fallback menu ESX si fb_ui indisponible
    local elements = {
        { label = ("Payer en espèces (~g~$%s~s~)"):format(cost), value = {mode = 'money'} }
    }
    if list and #list > 0 then
        for _, c in ipairs(list) do
            local iban = c.iban or ""
            local label = c.label or (iban ~= '' and ("Carte ****%s"):format(string.sub(iban, -4)) or "Carte")
            table.insert(elements, { label = label, value = {mode = 'bank', iban = iban} })
        end
    end
    table.insert(elements, { label = "Annuler", value = {mode = 'cancel'} })

    if ESX and ESX.UI and ESX.UI.Menu and ESX.UI.Menu.Open then
        ESX.UI.Menu.CloseAll()
        ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'fb_fuel_payment', {
            title = 'Moyen de paiement',
            align = 'top-left',
            elements = elements
        }, function(data, menu)
            local val = data.current.value or {}
            if val.mode == 'money' then
                lastPaymentMethod = 'money'
                TriggerServerEvent('fuel:pay', cost, 'money')
                menu.close()
            elseif val.mode == 'bank' then
                lastPaymentMethod = 'bank'
                exports['fb_ui']:OpenKeypad(function(pin)
                    if not pin or type(pin) ~= 'string' then return end
                    TriggerServerEvent('fuel:pay', cost, 'bank', val.iban, pin)
                end, 'Entrez le code de la carte')
                menu.close()
            elseif val.mode == 'cancel' then
                ESX.ShowNotification("⛽ ~r~Paiement annulé.")
                if lastPaymentPending then
                    RevertLastRefuel()
                end
                menu.close()
            end
        end, function(menu)
            -- Fermeture sans choix -> annuler si en attente
            if lastPaymentPending then
                RevertLastRefuel()
            end
            menu.close()
        end)
    else
        -- Fallback final sans UI: notifier et tenter paiement cash
        ESX.ShowNotification(("⛽ Paiement espèces ~g~$%s~s~" ):format(cost))
        lastPaymentMethod = 'money'
        TriggerServerEvent('fuel:pay', cost, 'money')
    end
end)

RegisterNetEvent('fb_ui:fuel:pinbad')
AddEventHandler('fb_ui:fuel:pinbad', function(remaining, payload)
    local amt = payload and payload.amount or 0
    local iban = payload and payload.iban or ''
    if remaining and remaining <= 0 then return end
    exports['fb_ui']:OpenKeypad(function(pin)
        if not pin or type(pin) ~= 'string' then return end
        TriggerServerEvent('fuel:pay', amt, 'bank', iban, pin)
    end, 'Entrez le code de la carte')
end)

RegisterNetEvent('fb_fuel:notif:notenough')
AddEventHandler('fb_fuel:notif:notenough', function(msg)
    ESX.ShowNotification(msg or "~r~Vous n'avez pas assez d'argent.")
    -- Si échec de paiement cash -> annuler (rollback)
    if lastPaymentPending and lastPaymentMethod == 'money' then
        RevertLastRefuel()
    end
end)

RegisterNetEvent('fb_fuel:notif:notcb')
AddEventHandler('fb_fuel:notif:notcb', function()
    ESX.ShowNotification("~r~Vous n'avez pas de CB.")
end)


RegisterNetEvent('fb_fuel:notif:notcompte')
AddEventHandler('fb_fuel:notif:notcompte', function()
    ESX.ShowNotification("~r~Compte bancaire introuvable.")
end)

RegisterNetEvent('fb_fuel:notif:noterreur')
AddEventHandler('fb_fuel:notif:noterreur', function()
    ESX.ShowNotification("~r~Erreur de données.")
end)

RegisterNetEvent('fb_fuel:notif:notfound')
AddEventHandler('fb_fuel:notif:notfound', function()
    ESX.ShowNotification("~r~Fonds insuffisants.")
end)

-- Succès achat -> confirmer et fermer le cycle
RegisterNetEvent('fb_fuel:notif:youbought')
AddEventHandler('fb_fuel:notif:youbought', function(model, price)
    ESX.ShowNotification(('⛽ ~g~Carburant payé (%s) : $%s'):format(model or 'bank', tostring(price or 0)))
    lastPaymentPending = false
    lastPaymentMethod = nil
    lastPendingCost = 0
end)

RegisterNetEvent('fb_fuel:startRefuelFromContext')
AddEventHandler('fb_fuel:startRefuelFromContext', function(pumpObject, ped, vehicle)
    -- Empêche le double démarrage
    if isFueling then return end

    -- Validation simple
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) then return end
    if pumpObject and pumpObject ~= 0 and not DoesEntityExist(pumpObject) then return end

    isFueling = true
    -- Démarre le processus standard du script fuel
    TriggerEvent('fuel:refuelFromPump', pumpObject, ped, vehicle)
end)

local customStations = {}
local spawnedProps = {}
local spawnedBlips = {}

RegisterNetEvent('fuel:syncStations')
AddEventHandler('fuel:syncStations', function(stations)
    customStations = stations
    RefreshStations()
end)

function RefreshStations()
    -- Clear old
    for _, prop in pairs(spawnedProps) do
        if DoesEntityExist(prop) then DeleteEntity(prop) end
    end
    spawnedProps = {}
    
    for _, blip in pairs(spawnedBlips) do
        RemoveBlip(blip)
    end
    spawnedBlips = {}

    -- Spawn new
    for _, station in ipairs(customStations) do
        local coords = vector3(station.coords.x, station.coords.y, station.coords.z)
        
        local model = GetHashKey("prop_gas_pump_1d")
        RequestModel(model)
        local timeout = 0
        while not HasModelLoaded(model) and timeout < 500 do 
            Citizen.Wait(10)
            timeout = timeout + 1
        end
        
        if HasModelLoaded(model) then
            local prop = CreateObject(model, coords.x, coords.y, coords.z - 1.0, false, false, false)
            PlaceObjectOnGroundProperly(prop)
            FreezeEntityPosition(prop, true)
            SetEntityHeading(prop, station.coords.w or 0.0)
            table.insert(spawnedProps, prop)
        end
        
        -- Blip
        local blip = AddBlipForCoord(coords)
        SetBlipSprite(blip, 361)
        SetBlipScale(blip, 0.6)
        SetBlipColour(blip, 4)
        SetBlipDisplay(blip, 4)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Station Service (Custom)")
        EndTextCommandSetBlipName(blip)
        table.insert(spawnedBlips, blip)
    end
end

Citizen.CreateThread(function()
    Citizen.Wait(1000) -- Wait for server to register callback
    ESX.TriggerServerCallback('fuel:getStations', function(stations)
        customStations = stations
        RefreshStations()
    end)
end)

function GetNearestCustomStation()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local closest = nil
    local minDist = 5.0
    
    for _, station in ipairs(customStations) do
        local sCoords = vector3(station.coords.x, station.coords.y, station.coords.z)
        local dist = #(coords - sCoords)
        if dist < minDist then
            minDist = dist
            closest = station
        end
    end
    return closest
end
exports('GetNearestCustomStation', GetNearestCustomStation)
