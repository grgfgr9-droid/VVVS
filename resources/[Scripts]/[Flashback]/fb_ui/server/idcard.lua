local _CH_ESX_TYPE = Config._CH_VERSION_ESX
local _CH_INVENTORY_TYPE = Config._CH_INVENTAIRE
local _CH_SCREEN_RESSOURCE = Config._CH_RESSOURCE_NAME_SCREEN
local items = exports.ox_inventory:GetInventory(source).items

if _CH_ESX_TYPE == 'old' then
    ESX = nil
    TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
elseif _CH_ESX_TYPE == 'new' then
    ESX = exports[Config._CH_NOM_FRAMEWORK]:getSharedObject()
end

local function handleScreenshot(source, itemname, description, extraData, ownerInfos)
    local playerIdentifier = GetPlayerIdentifier(source, 0)
    if not playerIdentifier then return end

    local license = string.gsub(playerIdentifier, "license:", "")
    local imageData = exports[_CH_SCREEN_RESSOURCE]:takeServerImage(source, { name = license, description = description })

    if imageData and imageData.url then

        local xPlayer = ESX.GetPlayerFromId(source)
        local metaData

        if ownerInfos then
            local owner = MySQL.scalar.await('SELECT `owner` FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1', {extraData})

            if not owner then
                xPlayer.showNotification("~r~Aucun propriétaire trouvé")
            else
                local user = MySQL.single.await('SELECT `firstname`, `lastname`, `dateofbirth`, `sex`, `height` FROM `users` WHERE `identifier` = ? LIMIT 1', {owner})
                metaData = {
                    firstname = user.firstname,
                    lastname = user.lastname,
                    dateofbirth = user.dateofbirth,
                    sex = user.sex,
                    height = user.height
                }
            end
        else
            metaData = {
                firstname = xPlayer.get("firstName"),
                lastname = xPlayer.get("lastName"),
                dateofbirth = xPlayer.get("dateofbirth"),
                sex = xPlayer.get("sex"),
                height = xPlayer.get("height"),
            }
        end

        metaData.image_url = imageData.url
        metaData.extradata = extraData
        
        if itemname == "vehicle_card" and extraData then
            TriggerEvent('police_mdt:saveVehicleImageExternal', extraData, imageData.url)
        end

        if _CH_INVENTORY_TYPE == 'avp_inv_4' then
            exports["avp_inv_4"]:AddItem(xPlayer.identifier, itemname, 1, metaData)
        elseif _CH_INVENTORY_TYPE == 'ox_inventory' then
            exports.ox_inventory:AddItem(source, itemname, 1, metaData)
        elseif _CH_INVENTORY_TYPE == 'esx' then
            xPlayer.addInventoryItem(itemname, 1)
        end
    end
end

RegisterNetEvent('_CH:_CH_ID_CARD_SCREENSHOT', function(source, itemname)
    handleScreenshot(source, itemname, "IDCARD SCREENSHOT")
end, true)

RegisterNetEvent('_CH:_CH_CAR_CARD_SCREENSHOT', function(source, plate, ownerInfos)
    handleScreenshot(source, "vehicle_card", "CARTE GRISE SCREENSHOT", plate, ownerInfos)
end, true)

--exports('_CH_OPEN_ID_CARD', function(source, itemname)
  --  TriggerClientEvent("_CH:_CH_OPEN_ID_CARD", source, itemname)
--end)

exports('_CH_OPEN_ID_CARD', function(source, itemname)
    TriggerClientEvent('_CH:_CH_OPEN_ID_CARD_SERVER', source, itemname)
end)

RegisterNetEvent('_CH:_CH_SHOW_ID_CARD_NEARBY')
AddEventHandler('_CH:_CH_SHOW_ID_CARD_NEARBY', function(idCardData)
    local _source = source
    local players = GetPlayers()
    for _, playerId in pairs(players) do
        if playerId ~= _source and #(GetEntityCoords(GetPlayerPed(playerId)) - GetEntityCoords(GetPlayerPed(_source))) < 5.0 then
            TriggerClientEvent('_CH:_CH_DISPLAY_ID_CARD', playerId, idCardData)
        end
    end
end)

RegisterNetEvent('_CH:_CH_OPEN_ID_CARD_SERVER')
AddEventHandler('_CH:_CH_OPEN_ID_CARD_SERVER', function(itemname)
    local _source = source
    print("Demande d'ouverture de la carte pour l'item : "..tostring(itemname))  -- <== Ajoute ça
    local inventory = nil
    local itemToSend = nil

    if _CH_INVENTORY_TYPE == 'ox_inventory' then
        inventory = exports.ox_inventory:GetInventory(_source)
        if inventory and inventory.items then
            for _, item in pairs(inventory.items) do
               print("Inventaire complet du joueur " .. tostring(_source) .. ":")
                if item.name == itemname then
                    print("Item trouvé : " .. item.name .. " avec metadata : " .. json.encode(item.metadata))
                    itemToSend = item
                    break
                end
            end
        end
    elseif _CH_INVENTORY_TYPE == 'avp_inv_4' then
        -- Ajoute la gestion avp_inv_4 ici si nécessaire
    elseif _CH_INVENTORY_TYPE == 'esx' then
        local xPlayer = ESX.GetPlayerFromId(_source)
        if xPlayer then
            local items = xPlayer.getInventory()
            for _, item in pairs(items) do
                if item.name == itemname then
                    itemToSend = item
                    break
                end
            end
        end
    end

    if itemToSend then
        TriggerClientEvent("_CH:_CH_OPEN_ID_CARD", _source, true, itemToSend)
    else
        print("Aucun item '" .. tostring(itemname) .. "' trouvé dans l'inventaire du joueur " .. tostring(_source))
    end
end)

RegisterNetEvent('fb_ui:requestGiveDriverLicense')
AddEventHandler('fb_ui:requestGiveDriverLicense', function()
    local _source = source
    giveDriverLicenseWithMetadata(_source)
end)


local function giveDriverLicenseWithMetadata(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local metaData = {
        firstname = xPlayer.get("firstName") or "Inconnu",
        lastname = xPlayer.get("lastName") or "Inconnu",
        dateofbirth = xPlayer.get("dateofbirth") or "Inconnu",
        sex = xPlayer.get("sex") or "Inconnu",
        height = xPlayer.get("height") or "Inconnu",
        image_url = ""
    }

    if Config._CH_INVENTAIRE == 'ox_inventory' then
        exports.ox_inventory:AddItem(source, "driver_license", 1, metaData)
    elseif Config._CH_INVENTAIRE == 'avp_inv_4' then
        exports["avp_inv_4"]:AddItem(xPlayer.identifier, "driver_license", 1, metaData)
    elseif Config._CH_INVENTAIRE == 'esx' then
        xPlayer.addInventoryItem("driver_license", 1)
    end

    TriggerClientEvent('esx:showNotification', source, "Vous avez reçu votre permis de conduire !")
end


--ppa
local function givePPAWithMetadata(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local metaData = {
        firstname = xPlayer.get("firstName") or "Inconnu",
        lastname = xPlayer.get("lastName") or "Inconnu",
        dateofbirth = xPlayer.get("dateofbirth") or "Inconnu",
        sex = xPlayer.get("sex") or "Inconnu",
        height = xPlayer.get("height") or "Inconnu",
        image_url = ""
    }

    if Config._CH_INVENTAIRE == 'ox_inventory' then
        exports.ox_inventory:AddItem(source, "ppa", 1, metaData)
    elseif Config._CH_INVENTAIRE == 'avp_inv_4' then
        exports["avp_inv_4"]:AddItem(xPlayer.identifier, "ppa", 1, metaData)
    elseif Config._CH_INVENTAIRE == 'esx' then
        xPlayer.addInventoryItem("ppa", 1)
    end
    TriggerClientEvent('esx:showNotification', source, "Vous avez reçu votre permis de conduire !")
end

RegisterNetEvent('fb_ui:requestGiveDriverLicense')
AddEventHandler('fb_ui:requestGiveDriverLicense', function()
    local _source = source
    givePPAWithMetadata(_source)
end)
