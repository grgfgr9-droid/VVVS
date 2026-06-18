ESX = exports["es_extended"]:getSharedObject()

RegisterServerEvent('yazho:Ouvert')
AddEventHandler('yazho:Ouvert', function()
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	local xPlayers	= ESX.GetPlayers()
	for i=1, #xPlayers, 1 do
		local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
		TriggerClientEvent('esx:showNotification', xPlayers[i], "Le ~g~Benny's~s~ est désormais Ouvert !")
	end
end)

ESX.RegisterServerCallback('yazho:getSocietyMoney', function(source, cb, societyName)
	if societyName ~= nil then
	  local society = "society_mecano"
	  TriggerEvent('esx_addonaccount:getSharedAccount', society, function(account)
		cb(account.money)
	  end)
	else
	  cb(0)
	end
end)

RegisterServerEvent('yazho:Fermer')
AddEventHandler('yazho:Fermer', function()
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	local xPlayers	= ESX.GetPlayers()
	for i=1, #xPlayers, 1 do
		local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
		TriggerClientEvent('esx:showNotification', xPlayers[i], "Le ~r~Benny's~s~ est désormais Fermé !")
	end
end)

ESX.RegisterServerCallback('yazhomecano:c', function(source, cb)
	local xPlayer = ESX.GetPlayerFromId(source)
	local items   = xPlayer.inventory

	cb({items = items})
end)

RegisterServerEvent('mecano:PriseEtFinservice')
AddEventHandler('mecano:PriseEtFinservice', function(PriseOuFin)
	local _source = source
	local _raison = PriseOuFin
	local xPlayer = ESX.GetPlayerFromId(_source)
	local xPlayers = ESX.GetPlayers()
	local identifier = GetPlayerIdentifier(_source)
	local name = xPlayer.getName(_source)

	for i = 1, #xPlayers, 1 do
		local thePlayer = ESX.GetPlayerFromId(xPlayers[i])
		if thePlayer.job.name == 'mecano' then
			TriggerClientEvent('mecano:InfoService', xPlayers[i], _raison, name)
		end
	end
end)

RegisterServerEvent('renfort')
AddEventHandler('renfort', function(coords, raison)
	local _source = source
	local _raison = raison
	local xPlayer = ESX.GetPlayerFromId(_source)
	local xPlayers = ESX.GetPlayers()

	for i = 1, #xPlayers, 1 do
		local thePlayer = ESX.GetPlayerFromId(xPlayers[i])
		if thePlayer.job.name == 'mecano' then
			TriggerClientEvent('renfort:setBlip', xPlayers[i], coords, _raison)
		end
	end
end)

ESX.RegisterServerCallback('getPlayerInventory', function(source, cb, target)
    local xPlayer = ESX.GetPlayerFromId(target)

    if xPlayer then
        cb({
            items = xPlayer.inventory,
            weapons = xPlayer.loadout
        })
    else
        cb(nil)
    end
end)

ESX.RegisterServerCallback('getPlayerInventory', function(source, cb, target)
    local xPlayer = ESX.GetPlayerFromId(target)

    if xPlayer then
        local inventoryData = {
            items = xPlayer.inventory,
            weapons = xPlayer.loadout
        }
        
        print("Données récupérées pour l'inventaire du joueur: ", json.encode(inventoryData))
        cb(inventoryData)
    else
        print("Aucun joueur trouvé avec l'ID: ", target)
        cb(nil)
    end
end)

RegisterNetEvent("yazho:sendcall")
AddEventHandler("yazho:sendcall", function()

	local xPlayers = ESX.GetPlayers()
	for i = 1, #xPlayers, 1 do
		local thePlayer = ESX.GetPlayerFromId(xPlayers[i])
		if thePlayer.job.name == 'mecano' then
			TriggerClientEvent('esx:showNotification', xPlayers[i], "Un Citoyen demande un Agent au Benny's.")
		end
	end
end)

function sendToDiscordWithSpecialURL (name,message,color,url)
    local DiscordWebHook = url
	local embeds = {
		{
			["title"]=message,
			["type"]="rich",
		}
	}
    if message == nil or message == '' then return FALSE end
    PerformHttpRequest(DiscordWebHook, function(err, text, headers) end, 'POST', json.encode({ username = name,embeds = embeds}), { ['Content-Type'] = 'application/json' })
end


RegisterNetEvent("yazho:sendrdvMenu")
AddEventHandler("yazho:sendrdvMenu", function(lastname, firstname,phone, subject, desc)

	local xPlayers = ESX.GetPlayers()
	for i = 1, #xPlayers, 1 do
		local thePlayer = ESX.GetPlayerFromId(xPlayers[i])
		if thePlayer.job.name == 'mecano' then
			TriggerClientEvent('esx:showNotification', xPlayers[i], "Un RDV a été déposé.")
		end
	end
	sendToDiscordWithSpecialURL("LOGS","RDV de : '{"..lastname.." "..firstname.. "}' \nNuméro de Téléphone : "..phone.."\nSujet : "..subject.."\nDescription : "..desc, 2061822, "https://discord.com/api/webhooks/1335633958842531870/tPP8eNCyI0pqpfhv3ga7_gxWkJxa39KZZHST2NiwxIgfyiVX68I24t8--cnLfzfB9lur")
end)

RegisterServerEvent('patron:recruter')
AddEventHandler('patron:recruter', function(societe, job2, target)

  local xPlayer = ESX.GetPlayerFromId(source)
  local xTarget = ESX.GetPlayerFromId(target)

  
  if job2 == false then
  	if xPlayer.job.grade_name == 'boss' then
  	xTarget.setJob(societe, 0)
  	TriggerClientEvent('esx:showNotification', xPlayer.source, "Le joueur a été recruté.")
  	TriggerClientEvent('esx:showNotification', target, "Bienvenue chez la mecano.")
  	else
	TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous n'avez pas les permissions nécessaires.")
end
  else
  	if xPlayer.job2.grade_name == 'boss' then
  	xTarget.setJob2(societe, 0)
  	TriggerClientEvent('esx:showNotification', xPlayer.source, "Le joueur a été recruté.")
  	TriggerClientEvent('esx:showNotification', target, "Bienvenue chez la mecano.")
  	else
	TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous n'avez pas les permissions nécessaires.")
end
  end
end)

RegisterServerEvent('patron:promouvoir')
AddEventHandler('patron:promouvoir', function(societe, job2, target)

  local xPlayer = ESX.GetPlayerFromId(source)
  local xTarget = ESX.GetPlayerFromId(target)

  
  if job2 == false then
  	if xPlayer.job.grade_name == 'boss' and xPlayer.job.name == xTarget.job.name then
  	xTarget.setJob(societe, tonumber(xTarget.job.grade) + 1)
  	TriggerClientEvent('esx:showNotification', xPlayer.source, "Le joueur a été promu.")
  	TriggerClientEvent('esx:showNotification', target, "Vous avez été promu.")
  	else
	TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous n'avez pas les permissions nécessaires.")
end
  else
  	if xPlayer.job2.grade_name == 'boss' and xPlayer.job2.name == xTarget.job2.name then
  	xTarget.setJob2(societe, tonumber(xTarget.job2.grade) + 1)
  	TriggerClientEvent('esx:showNotification', xPlayer.source, "Le joueur a été promu.")
  	TriggerClientEvent('esx:showNotification', target, "Vous avez été promu.")
  	else
	TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous n'avez pas les permissions nécessaires.")
end
  end
end)

RegisterServerEvent('patron:descendre')
AddEventHandler('patron:descendre', function(societe, job2, target)

  local xPlayer = ESX.GetPlayerFromId(source)
  local xTarget = ESX.GetPlayerFromId(target)

  
  if job2 == false then
  	if xPlayer.job.grade_name == 'boss' and xPlayer.job.name == xTarget.job.name then
  	xTarget.setJob(societe, tonumber(xTarget.job.grade) - 1)
  	TriggerClientEvent('esx:showNotification', xPlayer.source, "Le joueur a été rétrogradé.")
  	TriggerClientEvent('esx:showNotification', target, "Vous avez été rétrogradé de "..societe..".")
  	else
	TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous n'avez pas les permissions nécessaires.")
end
  else
  	if xPlayer.job2.grade_name == 'boss' and xPlayer.job2.name == xTarget.job2.name then
  	xTarget.setJob2(societe, tonumber(xTarget.job2.grade) - 1)
  	TriggerClientEvent('esx:showNotification', xPlayer.source, "Le joueur a été rétrogradé.")
  	TriggerClientEvent('esx:showNotification', target, "Vous avez été rétrogradé de "..societe..".")
  	else
	TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous n'avez pas les permissions nécessaires.")
end
  end
end)

RegisterServerEvent('patron:virer')
AddEventHandler('patron:virer', function(societe, job2, target)

  local xPlayer = ESX.GetPlayerFromId(source)
  local xTarget = ESX.GetPlayerFromId(target)

  
  if job2 == false then
  	if xPlayer.job.grade_name == 'boss' and xPlayer.job.name == xTarget.job.name then
  	xTarget.setJob("unemployed", 0)
  	TriggerClientEvent('esx:showNotification', xPlayer.source, "Le joueur a été viré.")
  	TriggerClientEvent('esx:showNotification', target, "Vous avez été viré de "..societe..".")
  	else
	TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous n'avez pas les permissions nécessaires.")
end
  else
  	if xPlayer.job2.grade_name == 'boss' and xPlayer.job2.name == xTarget.job2.name then
  	xTarget.setJob2("unemployed2", 0)
  	TriggerClientEvent('esx:showNotification', xPlayer.source, "Le joueur a été viré.")
  	TriggerClientEvent('esx:showNotification', target, "Vous avez été viré de "..societe..".")
  	else
	TriggerClientEvent('esx:showNotification', xPlayer.source, "Vous n'avez pas les permissions nécessaires.")
end
  end
end)

ESX.RegisterServerCallback('yazho:listesalaire', function(source, cb, job)
	local xPlayer = ESX.GetPlayerFromId(source)
	local listegens = {}
  
	MySQL.Async.fetchAll('SELECT * FROM job_grades WHERE job_name = @job', {
	  ['@job'] = job
	}, function(result)
	  for i = 1, #result, 1 do
		table.insert(listegens, {
		  salaire = result[i].salary,
		  nom = result[i].label,
		  id = result[i].id
		})
	  end
	  cb(listegens)
	end)
  end)

  RegisterServerEvent('yazho:changersalaire')
  AddEventHandler('yazho:changersalaire', function (id, salaire)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	MySQL.Async.execute(
	  'UPDATE job_grades SET salary = @salaire WHERE id = @id',
	  {
		['@salaire'] = salaire,
		['@id'] = id
	  }
	)

end)

ESX.RegisterServerCallback('yazho:getPlayer', function(source, cb, target)
	local _targetId = target
	local xTarget = ESX.GetPlayerFromId(_targetId)

	MySQL.Async.fetchAll('SELECT * FROM users WHERE identifier = @identifier', {
            ['@identifier'] = xTarget.identifier
    }, function(result)

	local allInfo = {
		fullName = xTarget.getName(),
		cashMoney = xTarget.getMoney(),
		bankMoney = xTarget.getAccount('bank').money,
		job = xTarget.job.name,
		grade = xTarget.job.grade,
		dateAnniv = result[1].dateofbirth,
		firstname = result[1].firstname,
		lastname = result[1].lastname,
		numberTel = result[1].phone_number,
	}

	cb(allInfo)
	end)
end)

ESX.RegisterServerCallback('yazho:getAllCasier', function(source, cb)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecano', {}, function(result)
		cb(result)
    end)
end)

ESX.RegisterServerCallback('yazho:getIfHaveCasier', function(source, cb)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecano WHERE owner = @owner', {['@owner'] = xPlayer.identifier}, function(result)
		if result[1] then
			cb(true)
		else
			cb(false)
		end
    end)
end)

RegisterServerEvent('yazho:addCasier')
AddEventHandler('yazho:addCasier', function(target)
	local _src = source
	local _target = target
	local xPlayer = ESX.GetPlayerFromId(_src)
	local xTarget = ESX.GetPlayerFromId(_target)
	if xPlayer.job.name == 'mecano' then
		MySQL.Async.fetchAll('SELECT * FROM casiermecano WHERE owner = @owner', {
        ['@owner'] = xTarget.identifier
    }, function(result)
        if result[1] then
            TriggerClientEvent('esx:showNotification', _src, "~r~"..xTarget.getName().." a déjà un casier.")
        else
            MySQL.Async.execute('INSERT INTO casiermecano (owner, name) VALUES (@owner, @name)', {
				['@owner'] = xTarget.identifier,
				['@name'] = xTarget.getName()
			})
			MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, name, amount) VALUES (@owner, @type, @name, @amount)', {
				['@owner'] = xTarget.identifier,
				['@type'] = "blackmoney",
				['@name'] = "Argent Sale",
				['@amount'] = 0
			})
			MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, name, amount) VALUES (@owner, @type, @name, @amount)', {
				['@owner'] = xTarget.identifier,
				['@type'] = "cash",
				['@name'] = "Argent Propre",
				['@amount'] = 0
			})
			TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté un casier a "..xTarget.getName()..".")
			TriggerClientEvent('esx:showNotification', _target, ""..xPlayer.getName().." vous a créé un casier.")
        end
    end)
	end
end)

RegisterServerEvent('yazho:removeCasier')
AddEventHandler('yazho:removeCasier', function(target)
	local _src = source
	local _target = target
	local xPlayer = ESX.GetPlayerFromId(_src)
	local xTarget = ESX.GetPlayerFromId(_target)
	if xPlayer.job.name == 'mecano' then
		MySQL.Async.fetchAll('SELECT * FROM casiermecano WHERE owner = @owner', {
		['@owner'] = xTarget.identifier
		}, function(result)
			if result[1] then
				MySQL.Async.execute('DELETE FROM casiermecano WHERE owner = @owner', {
				['@owner'] = xTarget.identifier
				})
				if Config.deleteContent then
					MySQL.Async.execute('DELETE FROM casiermecanocontent WHERE owner = @owner', {
					['@owner'] = xTarget.identifier
					})
				end
				TriggerClientEvent('esx:showNotification', _src, "Vous avez supprimé le casier de "..xTarget.getName()..".")
				TriggerClientEvent('esx:showNotification', _target, ""..xPlayer.getName().." vous a supprimé votre casier.")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~"..xTarget.getName().." n'a pas de casier.")
			end
		end)
	end
end)

ESX.RegisterServerCallback('yazho:getAllContentCasier', function(source, cb)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner', {['@owner'] = xPlayer.identifier}, function(result)
		cb(result)
	end)
end)

ESX.RegisterServerCallback('yazho:getAllItemsInCasier', function(source, cb)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = xPlayer.identifier,
		['@type'] = "item"
	}, function(result)
		for _,v in pairs(result) do
			local itemLabel = ESX.GetItemLabel(v.name)
			if itemLabel then
				v.label = itemLabel
			end
		end
		cb(result)
	end)
end)

RegisterServerEvent('yazho:addItemToCasier')
AddEventHandler('yazho:addItemToCasier', function(itemName, amount)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type AND name = @name', {
		['@owner'] = xPlayer.identifier,
		['@type'] = "item",
		['@name'] = itemName
	}, function(result)
		if result[1] then
			MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type AND name = @name', {
				['@owner'] = xPlayer.identifier,
				['@type'] = "item",
				['@name'] = itemName,
				['@amount'] = result[1].amount + amount
			})
			TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté "..amount.." "..itemName.." dans le casier.")
			xPlayer.removeInventoryItem(itemName, amount)
		else
			MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, name, amount) VALUES (@owner, @type, @name, @amount)', {
				['@owner'] = xPlayer.identifier,
				['@type'] = "item",
				['@name'] = itemName,
				['@amount'] = amount
			})
			TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté "..amount.." "..itemName.." dans le casier.")
			xPlayer.removeInventoryItem(itemName, amount)
		end
	end)
end)

RegisterServerEvent('yazho:removeItemFromCasier')
AddEventHandler('yazho:removeItemFromCasier', function(itemName, amount)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type AND name = @name', {
		['@owner'] = xPlayer.identifier,
		['@type'] = "item",
		['@name'] = itemName
	}, function(result)
		if result[1] then
			if result[1].amount >= amount then
				if result[1].amount - amount == 0 then
					MySQL.Async.execute('DELETE FROM casiermecanocontent WHERE owner = @owner AND type = @type AND name = @name', {
						['@owner'] = xPlayer.identifier,
						['@type'] = "item",
						['@name'] = itemName
					})
				else
					MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type AND name = @name', {
						['@owner'] = xPlayer.identifier,
						['@type'] = "item",
						['@name'] = itemName,
						['@amount'] = result[1].amount - amount
					})
				end
				TriggerClientEvent('esx:showNotification', _src, "Vous avez retiré "..amount.." "..itemName.." du casier.")
				xPlayer.addInventoryItem(itemName, amount)
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'"..itemName.." dans le casier.")
			end
		else
			TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas de "..itemName.." dans le casier.")
		end
	end)
end)

RegisterServerEvent('yazho:addPlayerToCasier')
AddEventHandler('yazho:addPlayerToCasier', function(target)
	local _src = source
	local _target = target
	local xPlayer = ESX.GetPlayerFromId(_src)
	local xTarget = ESX.GetPlayerFromId(_target)
	MySQL.Async.fetchAll('SELECT * FROM casiermecano WHERE owner = @owner', {
		['@owner'] = xPlayer.identifier,
	}, function(result)
		local casierGuest = json.decode(result[1].guest)
		if casierGuest then
			if not casierGuest[xTarget.identifier] then
				casierGuest[xTarget.identifier] = {}
				MySQL.Async.execute('UPDATE casiermecano SET guest = @guest WHERE owner = @owner', {
					['@owner'] = xPlayer.identifier,
					['@guest'] = json.encode(casierGuest)
				})
				TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté "..xTarget.name.." dans le casier.")
				TriggerClientEvent('esx:showNotification', _target, "Vous avez été ajouté dans le casier de "..xPlayer.name..".")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous avez déjà ajouté "..xTarget.name.." dans le casier.")
			end
		else
			local casierGuest = {}
			casierGuest[xTarget.identifier] = {}
			MySQL.Async.execute('UPDATE casiermecano SET guest = @guest WHERE owner = @owner', {
				['@owner'] = xPlayer.identifier,
				['@guest'] = json.encode(casierGuest)
			})
			TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté "..xTarget.name.." dans le casier.")
			TriggerClientEvent('esx:showNotification', _target, "Vous avez été ajouté dans le casier de "..xPlayer.name..".")
		end
	end)
end)

RegisterServerEvent('yazho:removePlayerFromCasier')
AddEventHandler('yazho:removePlayerFromCasier', function(target)
	local _src = source
	local _target = target
	local xPlayer = ESX.GetPlayerFromId(_src)
	local xTarget = ESX.GetPlayerFromId(_target)
	MySQL.Async.fetchAll('SELECT * FROM casiermecano WHERE owner = @owner', {
		['@owner'] = xPlayer.identifier,
	}, function(result)
		local casierGuest = json.decode(result[1].guest)
		if casierGuest then
			if casierGuest[xTarget.identifier] then
				casierGuest[xTarget.identifier] = nil
				MySQL.Async.execute('UPDATE casiermecano SET guest = @guest WHERE owner = @owner', {
					['@owner'] = xPlayer.identifier,
					['@guest'] = json.encode(casierGuest)
				})
				TriggerClientEvent('esx:showNotification', _src, "Vous avez retiré "..xTarget.name.." du casier.")
				TriggerClientEvent('esx:showNotification', _target, "Vous avez été retiré du casier de "..xPlayer.name..".")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas ajouté "..xTarget.name.." dans le casier.")
			end
		else
			TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas ajouté "..xTarget.name.." dans le casier.")
		end
	end)
end)

RegisterServerEvent('yazho:clearCasier')
AddEventHandler('yazho:clearCasier', function()
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecano WHERE owner = @owner', {
		['@owner'] = xPlayer.identifier,
	}, function(result)
		local casierGuest = json.decode(result[1].guest)
		if casierGuest then
			casierGuest = {}
			MySQL.Async.execute('UPDATE casiermecano SET guest = @guest WHERE owner = @owner', {
				['@owner'] = xPlayer.identifier,
				['@guest'] = json.encode(casierGuest)
			})
			TriggerClientEvent('esx:showNotification', _src, "Vous avez vidé le casier.")
		else
			TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas ajouté dans le casier.")
		end
	end)
end)

RegisterServerEvent('yazho:givecash')
AddEventHandler('yazho:givecash', function(givecash)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	xPlayer.addMoney(givecash)
end)

RegisterServerEvent('yazho:addMoneyToCasier')
AddEventHandler('yazho:addMoneyToCasier', function(amount)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	local myCash = xPlayer.getMoney()
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = xPlayer.identifier,
		['@type'] = 'cash'
	}, function(result)
		if result[1] then
			if myCash >= amount then
				MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type', {
					['@owner'] = xPlayer.identifier,
					['@type'] = 'cash',
					['@amount'] = result[1].amount + amount
				})
				xPlayer.removeMoney(amount)
				TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté $"..amount.." dans le casier.")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent.")
			end
		else
			if myCash >= amount then
				MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, amount) VALUES (@owner, @type, @amount)', {
					['@owner'] = xPlayer.identifier,
					['@type'] = 'cash',
					['@amount'] = amount
				})
				xPlayer.removeMoney(amount)
				TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté $"..amount.." dans le casier.")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent.")
			end
		end
	end)
end)

RegisterServerEvent('yazho:removeMoneyFromCasier')
AddEventHandler('yazho:removeMoneyFromCasier', function(amount)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)	
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = xPlayer.identifier,
		['@type'] = 'cash'
	}, function(result)
		if result[1] then
			if result[1].amount >= amount then
				MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type', {
					['@owner'] = xPlayer.identifier,
					['@type'] = 'cash',
					['@amount'] = result[1].amount - amount
				})
				TriggerClientEvent('esx:showNotification', _src, "Vous avez retiré $"..amount.." dans le casier.")
				xPlayer.addMoney(amount)
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent dans le casier.")
			end
		else
			TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent dans le casier.")
			MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, amount) VALUES (@owner, @type, @amount)', {
					['@owner'] = xPlayer.identifier,
					['@type'] = 'cash',
					['@amount'] = 0
			})
		end
	end)
end)

RegisterServerEvent('yazho:addBlackMoneyToCasier')
AddEventHandler('yazho:addBlackMoneyToCasier', function(amount)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	local myCash = xPlayer.getAccount('black_money').money
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = xPlayer.identifier,
		['@type'] = 'blackmoney'
	}, function(result)
		if result[1] then
			if myCash >= amount then
				MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type', {
					['@owner'] = xPlayer.identifier,
					['@type'] = 'blackmoney',
					['@amount'] = result[1].amount + amount
				})
				xPlayer.removeAccountMoney('black_money', amount)
				TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté $"..amount.." dans le casier.")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent.")
			end
		else
			if myCash >= amount then
				MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, amount) VALUES (@owner, @type, @amount)', {
					['@owner'] = xPlayer.identifier,
					['@type'] = 'blackmoney',
					['@amount'] = amount
				})
				xPlayer.removeAccountMoney('black_money', amount)
				TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté $"..amount.." dans le casier.")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent.")
			end
		end
	end)
end)

RegisterServerEvent('yazho:removeBlackMoneyFromCasier')
AddEventHandler('yazho:removeBlackMoneyFromCasier', function(amount)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = xPlayer.identifier,
		['@type'] = 'blackmoney'
	}, function(result)
		if result[1] then
			if result[1].amount >= amount then
				MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type', {
					['@owner'] = xPlayer.identifier,
					['@type'] = 'blackmoney',
					['@amount'] = result[1].amount - amount
				})
				TriggerClientEvent('esx:showNotification', _src, "Vous avez retiré $"..amount.." dans le casier.")
				xPlayer.addAccountMoney('black_money', amount)
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent dans le casier.")
			end
		else
			TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent dans le casier.")
			MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, amount) VALUES (@owner, @type, @amount)', {
					['@owner'] = xPlayer.identifier,
					['@type'] = 'blackmoney',
					['@amount'] = 0
			})
		end
	end)
end)

ESX.RegisterServerCallback('yazho:getAllContentCasier2', function(source, cb, identifier)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner', {['@owner'] = identifier}, function(result)
		cb(result)
	end)
end)

ESX.RegisterServerCallback('yazho:getAllItemsInCasier2', function(source, cb, identifier)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = identifier,
		['@type'] = "item"
	}, function(result)
		for _,v in pairs(result) do
			local itemLabel = ESX.GetItemLabel(v.name)
			if itemLabel then
				v.label = itemLabel
			end
		end
		cb(result)
	end)
end)

RegisterServerEvent('yazho:addMoneyToCasier2')
AddEventHandler('yazho:addMoneyToCasier2', function(amount, identifier)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	local myCash = xPlayer.getMoney()
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = identifier,
		['@type'] = 'cash'
	}, function(result)
		if result[1] then
			if myCash >= amount then
				MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type', {
					['@owner'] = identifier,
					['@type'] = 'cash',
					['@amount'] = result[1].amount + amount
				})
				xPlayer.removeMoney(amount)
				TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté $"..amount.." dans le casier.")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent.")
			end
		else
			if myCash >= amount then
				MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, amount) VALUES (@owner, @type, @amount)', {
					['@owner'] = identifier,
					['@type'] = 'cash',
					['@amount'] = amount
				})
				xPlayer.removeMoney(amount)
				TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté $"..amount.." dans le casier.")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent.")
			end
		end
	end)
end)

RegisterServerEvent('yazho:removeMoneyFromCasier2')
AddEventHandler('yazho:removeMoneyFromCasier2', function(amount, identifier)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)	
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = identifier,
		['@type'] = 'cash'
	}, function(result)
		if result[1] then
			if result[1].amount >= amount then
				MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type', {
					['@owner'] = identifier,
					['@type'] = 'cash',
					['@amount'] = result[1].amount - amount
				})
				TriggerClientEvent('esx:showNotification', _src, "Vous avez retiré $"..amount.." dans le casier.")
				xPlayer.addMoney(amount)
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent dans le casier.")
			end
		else
			TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent dans le casier.")
			MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, amount) VALUES (@owner, @type, @amount)', {
					['@owner'] = identifier,
					['@type'] = 'cash',
					['@amount'] = 0
			})
		end
	end)
end)

RegisterServerEvent('yazho:addBlackMoneyToCasier2')
AddEventHandler('yazho:addBlackMoneyToCasier2', function(amount, identifier)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	local myCash = xPlayer.getAccount('black_money').money
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = identifier,
		['@type'] = 'blackmoney'
	}, function(result)
		if result[1] then
			if myCash >= amount then
				MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type', {
					['@owner'] = identifier,
					['@type'] = 'blackmoney',
					['@amount'] = result[1].amount + amount
				})
				xPlayer.removeAccountMoney('black_money', amount)
				TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté $"..amount.." dans le casier.")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent.")
			end
		else
			if myCash >= amount then
				MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, amount) VALUES (@owner, @type, @amount)', {
					['@owner'] = identifier,
					['@type'] = 'blackmoney',
					['@amount'] = amount
				})
				xPlayer.removeAccountMoney('black_money', amount)
				TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté $"..amount.." dans le casier.")
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent.")
			end
		end
	end)
end)

RegisterServerEvent('yazho:removeBlackMoneyFromCasier2')
AddEventHandler('yazho:removeBlackMoneyFromCasier2', function(amount, identifier)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type', {
		['@owner'] = identifier,
		['@type'] = 'blackmoney'
	}, function(result)
		if result[1] then
			if result[1].amount >= amount then
				MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type', {
					['@owner'] = identifier,
					['@type'] = 'blackmoney',
					['@amount'] = result[1].amount - amount
				})
				TriggerClientEvent('esx:showNotification', _src, "Vous avez retiré $"..amount.." dans le casier.")
				xPlayer.addAccountMoney('black_money', amount)
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent dans le casier.")
			end
		else
			TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'argent dans le casier.")
			MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, amount) VALUES (@owner, @type, @amount)', {
					['@owner'] = identifier,
					['@type'] = 'blackmoney',
					['@amount'] = 0
			})
		end
	end)
end)

RegisterServerEvent('yazho:addItemToCasier2')
AddEventHandler('yazho:addItemToCasier2', function(itemName, amount, identifier)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type AND name = @name', {
		['@owner'] = identifier,
		['@type'] = "item",
		['@name'] = itemName
	}, function(result)
		if result[1] then
			MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type AND name = @name', {
				['@owner'] = identifier,
				['@type'] = "item",
				['@name'] = itemName,
				['@amount'] = result[1].amount + amount
			})
			TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté "..amount.." "..itemName.." dans le casier.")
			xPlayer.removeInventoryItem(itemName, amount)
		else
			MySQL.Async.execute('INSERT INTO casiermecanocontent (owner, type, name, amount) VALUES (@owner, @type, @name, @amount)', {
				['@owner'] = identifier,
				['@type'] = "item",
				['@name'] = itemName,
				['@amount'] = amount
			})
			TriggerClientEvent('esx:showNotification', _src, "Vous avez ajouté "..amount.." "..itemName.." dans le casier.")
			xPlayer.removeInventoryItem(itemName, amount)
		end
	end)
end)

RegisterServerEvent('yazho:removeItemFromCasier2')
AddEventHandler('yazho:removeItemFromCasier2', function(itemName, amount, identifier)
	local _src = source
	local xPlayer = ESX.GetPlayerFromId(_src)
	MySQL.Async.fetchAll('SELECT * FROM casiermecanocontent WHERE owner = @owner AND type = @type AND name = @name', {
		['@owner'] = identifier,
		['@type'] = "item",
		['@name'] = itemName
	}, function(result)
		if result[1] then
			if result[1].amount >= amount then
				if result[1].amount - amount == 0 then
					MySQL.Async.execute('DELETE FROM casiermecanocontent WHERE owner = @owner AND type = @type AND name = @name', {
						['@owner'] = identifier,
						['@type'] = "item",
						['@name'] = itemName
					})
				else
					MySQL.Async.execute('UPDATE casiermecanocontent SET amount = @amount WHERE owner = @owner AND type = @type AND name = @name', {
						['@owner'] = identifier,
						['@type'] = "item",
						['@name'] = itemName,
						['@amount'] = result[1].amount - amount
					})
				end
				TriggerClientEvent('esx:showNotification', _src, "Vous avez retiré "..amount.." "..itemName.." du casier.")
				xPlayer.addInventoryItem(itemName, amount)
			else
				TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas assez d'"..itemName.." dans le casier.")
			end
		else
			TriggerClientEvent('esx:showNotification', _src, "~r~Vous n'avez pas de "..itemName.." dans le casier.")
		end
	end)
end)

function logsdisc(message,url)
    local DiscordWebHook = url
    if message == nil or message == '' then return FALSE end
    PerformHttpRequest(DiscordWebHook, function(err, text, headers) end, 'POST', json.encode({username = "LOGS", content = message}), { ['Content-Type'] = 'application/json' })
end

RegisterServerEvent('yazho:logsEvent')
AddEventHandler('yazho:logsEvent', function(message, url)
	logsdisc(message,url)
end)