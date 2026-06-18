ESX = exports['es_extended']:getSharedObject()
local playerChasse = {}

ESX.RegisterServerCallback("Chasse:check", function(source, cb, lastPos)
    if #(GetEntityCoords(GetPlayerPed(source))-lastPos) > 1.5 then  
        xPlayer.ban(0, '(Chasse:check)');
        return
    end
    if playerChasse[source] then
        cb(true)
    else
        cb(false)
    end
end)

ESX.RegisterServerCallback("Chasse:hasCard", function(source, cb)
    local count = exports.ox_inventory:GetItemCount(source, 'card_hunter')
    cb(count and count > 0)
end)

RegisterNetEvent("Chasse:start", function(lastPos, chasse)
    local source = source 
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        if #(GetEntityCoords(GetPlayerPed(source))-lastPos) > 15 then
            xPlayer.ban(0, '(Chasse:start)');
            return
        end
        if exports.ox_inventory:GetItemCount(source, 'card_hunter') <= 0 then
            TriggerClientEvent("esx:showNotification", source, "Vous devez posséder une ~p~carte de chasseur~s~.")
            return
        end
        playerChasse[source] = true
        local itemName = 'weapon_musket'
        local ammoItem = 'ammo-musket'
        if exports.ox_inventory:GetItemCount(source, itemName) > 0 then
            TriggerClientEvent("esx:showNotification", source, "Vous ne pouvez pas prendre deux fois le même ~p~item~s~.")
        else
            if exports.ox_inventory:CanCarryItem(source, itemName, 1) and exports.ox_inventory:CanCarryItem(source, ammoItem, 36) then
                exports.ox_inventory:AddItem(source, itemName, 1, { ammo = 0 })
                exports.ox_inventory:AddItem(source, ammoItem, 36)
            else
                TriggerClientEvent("esx:showNotification", source, "[~r~Impossible~h~] Vous n'avez pas assez de place dans votre inventaire")
                playerChasse[source] = false
                return
            end
        end
        SendLogs(1752220,"Chasse - Start","**"..GetPlayerName(source).."** vient de commencer à chasser \n **License** : "..xPlayer.identifier,"https://discord.com/api/webhooks/1260734784028545185/GmSt6419mdv4w940_R7qMAfaHg9ojOMyPiGG2b1bwziwPv6lT66kvbtfE1L7jwfhB-Hu")
        TriggerClientEvent("Chasse:returnStart", source, chasse)
    end
end)

RegisterServerEvent("Chasse:stop")
AddEventHandler("Chasse:stop", function(message, lastPos, chasse)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local ammoNames = { 'ammo-musket', 'ammo_musket' }
        exports.ox_inventory:RemoveItem(source, 'weapon_musket', 1)
        for i=1, #ammoNames do
            local c = exports.ox_inventory:GetItemCount(source, ammoNames[i])
            if c and c > 0 then
                exports.ox_inventory:RemoveItem(source, ammoNames[i], c)
            end
        end
        playerChasse[source] = false
        TriggerClientEvent("Chasse:returnStop", source, chasse, message)
        SendLogs(1752220,"Chasse - Stop","**"..GetPlayerName(source).."** vient d'arrêter la chasse \n **License** : "..xPlayer.identifier,"https://discord.com/api/webhooks/1260734784028545185/GmSt6419mdv4w940_R7qMAfaHg9ojOMyPiGG2b1bwziwPv6lT66kvbtfE1L7jwfhB-Hu")
    end
end)


RegisterNetEvent("Chasse:addItem", function(itemName, count)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)

    for i = 1, #Chasse.Position[1].animal.model do

        if (Chasse.Position[1].animal.model[i].item == itemName) then
            if xPlayer then
                if playerChasse[source] then
                    if exports.ox_inventory:CanCarryItem(source, itemName, tonumber(count)) then
                        TriggerClientEvent("esx:showNotification", source, "Bien, Vous avez ramassé ~g~x"..count.." viande~s~ !")
                        SendLogs(1752220,"Chasse - Ajout","**"..GetPlayerName(source).."** vient de gagner "..count.."x "..ESX.GetItemLabel(itemName).." \n **License** : "..xPlayer.identifier,"https://discord.com/api/webhooks/1260734784028545185/GmSt6419mdv4w940_R7qMAfaHg9ojOMyPiGG2b1bwziwPv6lT66kvbtfE1L7jwfhB-Hu")
                        exports.ox_inventory:AddItem(source, itemName, tonumber(count))
                    else
                        TriggerClientEvent("esx:showNotification", source, "[~r~Impossible~h~] Vous n'avez pas assez de place sur vous pour récupérer la viande")
                    end
                else
                    xPlayer.ban(0, '(Chasse:addItem)');
                    return
                end
            end
            break;
        end

    end

end)

function SendLogs(name, title, message, web)
    local local_date = os.date('%H:%M:%S', os.time())
  
	local embeds = {
		{
			["title"]= title,
			["description"]= message,
			["type"]= "rich",
			["color"] = 652101,
			["footer"]=  {
				["text"]= "Powered by Story V ©   |  "..local_date.."",
				["icon_url"] = "https://i.imgur.com/.png"
			},
		}
	}
  
    if message == nil or message == '' then return FALSE end
    PerformHttpRequest(web, function(err, text, headers) end, 'POST', json.encode({ username = name,embeds = embeds}), { ['Content-Type'] = 'application/json' })
end
