ESX = exports['es_extended']:getSharedObject()

RegisterNetEvent('mailbox:getCount')
AddEventHandler('mailbox:getCount', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src) -- Adaptable selon ton framework
    local license
    if xPlayer and xPlayer.identifier then
        license = xPlayer.identifier
    else
        -- Fallback si xPlayer n'est pas encore prêt (ex: appel trop tôt)
        for _, id in ipairs(GetPlayerIdentifiers(src)) do
            if id and (id:sub(1,8) == "license:" or id:sub(1,9) == "license2:") then
                license = id
                break
            end
        end
        if not license then
            print(("[mailbox:getCount] xPlayer est nil et aucune license trouvée pour src %s"):format(tostring(src)))
            return
        end
    end

    MySQL.Async.fetchScalar("SELECT COUNT(*) FROM fb_MailBox WHERE owner = @owner", {
        ['@owner'] = license
    }, function(count)
        TriggerClientEvent('mailbox:receiveCount', src, count)
    end)
end)

RegisterNetEvent('mailbox:addMailBox')
AddEventHandler('mailbox:addMailBox', function(x, y, z, heading)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local license = xPlayer.identifier

    MySQL.Async.insert("INSERT INTO fb_MailBox (owner, property_id, coordsX, coordsY, coordsZ, heading, spawned) VALUES (@owner, @property_id, @coordsX, @coordsY, @coordsZ, @heading, @spawned)", {
        ['@owner'] = license,
        ['@property_id'] = 0,
        ['@coordsX'] = x,
        ['@coordsY'] = y,
        ['@coordsZ'] = z,
        ['@heading'] = heading,
        ['@spawned'] = 0
    }, function(insertedId)
        if insertedId then
            local stashName = "Mailbox-" .. tostring(insertedId)

            exports.ox_inventory:RegisterStash(stashName, "Boîte aux lettres", 20, 100000)

            TriggerClientEvent('esx:showNotification', src, "📬 Boîte aux lettres ajoutée avec succès ! (ID: " .. insertedId .. ")")
        else
            TriggerClientEvent('esx:showNotification', src, "❌ Erreur lors de l'ajout de la boîte aux lettres.")
        end
    end)
end)

RegisterNetEvent('mailbox:RegisterStash')
AddEventHandler('mailbox:RegisterStash', function(NameStash)
    exports.ox_inventory:RegisterStash(NameStash, "Boîte aux lettres", 20, 100000)
end)


RegisterNetEvent('mailbox:loadMailboxes')
AddEventHandler('mailbox:loadMailboxes', function(source)
    local src = source

    MySQL.Async.fetchAll("SELECT * FROM fb_MailBox WHERE spawned = 0", {}, function(results)
        if results and #results > 0 then
            for _, mailbox in pairs(results) do
                TriggerClientEvent('mailbox:spawnMailBox', -1, mailbox.coordsX, mailbox.coordsY, mailbox.coordsZ, mailbox.heading)

                MySQL.Async.execute("UPDATE fb_MailBox SET spawned = 1 WHERE id = @id", {
                    ['@id'] = mailbox.id
                })
            end
            if src then 
                TriggerClientEvent('esx:showNotification', src, "📬 Chargement des nouvelles boîtes aux lettres terminé !")
            end
        else
            if src then 
                TriggerClientEvent('esx:showNotification', src, "❌ Aucune nouvelle boîte aux lettres à charger.")
            end
        end
    end)
end)

RegisterNetEvent('mailbox:forceRefresh')
AddEventHandler('mailbox:forceRefresh', function(targetId)

    MySQL.Async.fetchAll("SELECT * FROM fb_MailBox", {}, function(results)
        if results and #results > 0 then
            for _, mailbox in pairs(results) do
                TriggerClientEvent('mailbox:spawnMailBox', -1, mailbox.coordsX, mailbox.coordsY, mailbox.coordsZ, mailbox.heading)
            end
            TriggerClientEvent('esx:showNotification', targetId, "🔄 Toutes les boîtes aux lettres ont été rafraîchies ! (Valeur: " .. #results .. ")")
        else
            TriggerClientEvent('esx:showNotification', targetId, "❌ Aucune boîte aux lettres trouvée en BDD.")
        end
    end)
end)


RegisterNetEvent('mailbox:getMailboxes')
AddEventHandler('mailbox:getMailboxes', function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local license = xPlayer.identifier

    MySQL.Async.fetchAll("SELECT id, coordsX, coordsY, coordsZ, created_at FROM fb_MailBox WHERE owner = @owner", {
        ['@owner'] = license
    }, function(results)
        TriggerClientEvent('mailbox:receiveMailboxes', src, results)
    end)
end)


RegisterNetEvent('mailbox:getAllMailboxes')
AddEventHandler('mailbox:getAllMailboxes', function()
    local src = source

    -- Récupérer uniquement la liste des boîtes sans jointure
    MySQL.Async.fetchAll("SELECT id, coordsX, coordsY, coordsZ, heading, owner, created_at FROM fb_MailBox", {}, function(results)
        TriggerClientEvent('mailbox:receiveAllMailboxes', src, results)
    end)
end)


RegisterNetEvent('mailbox:moveMailbox')
AddEventHandler('mailbox:moveMailbox', function(mailboxID, newX, newY, newZ)
    local src = source

    MySQL.Async.execute("UPDATE fb_MailBox SET coordsX = @x, coordsY = @y, coordsZ = @z WHERE id = @id", {
        ['@id'] = mailboxID,
        ['@x'] = newX,
        ['@y'] = newY,
        ['@z'] = newZ
    }, function(rowsChanged)
        if rowsChanged > 0 then
            TriggerClientEvent('esx:showNotification', src, "📬 La boîte "..mailboxID.." a été déplacée avec succès.")
            TriggerClientEvent('mailbox:forceRefresh', -1) -- Rafraîchir pour tout le monde
        else
            TriggerClientEvent('esx:showNotification', src, "❌ Erreur lors du déplacement de la boîte.")
        end
    end)
end)

ESX.RegisterServerCallback('mailbox:getOwnerInfos', function(source, cb, license)
    print("[DEBUG] Récupération des infos BDD pour la license : " .. license)

    MySQL.Async.fetchAll("SELECT firstname, lastname, dateofbirth, sex, job, job_grade, last_seen FROM users WHERE identifier = @identifier", {
        ['@identifier'] = license
    }, function(result)
        if result and #result > 0 then
            local data = result[1]

            -- Convertir le timestamp UNIX en format lisible
            local lastSeenTimestamp = tonumber(data.last_seen) or 0
            local formattedLastSeen = "Inconnu"
            if lastSeenTimestamp > 0 then
                formattedLastSeen = os.date("%d/%m/%Y - %H:%M", lastSeenTimestamp / 1000) -- Diviser par 1000 pour passer en secondes
            end

            local playerData = {
                firstname = data.firstname or "Inconnu",
                lastname = data.lastname or "Inconnu",
                dateofbirth = data.dateofbirth or "Inconnu",
                sex = (data.sex == "m" and "Homme" or "Femme"),
                job = data.job or "Inconnu",
                job_grade = data.job_grade or "Inconnu",
                last_seen = formattedLastSeen
            }

            cb(playerData)
        else
            cb({
                firstname = "Inconnu",
                lastname = "Inconnu",
                dateofbirth = "Inconnu",
                sex = "Inconnu",
                job = "Inconnu",
                job_grade = "Inconnu",
                last_seen = "Inconnu"
            })
        end
    end)
end)

ESX.RegisterServerCallback('mailbox:deleteMailbox', function(source, cb, mailboxID)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    MySQL.Async.execute("DELETE FROM fb_MailBox WHERE id = @id", {
        ['@id'] = mailboxID
    }, function(rowsChanged)
        if rowsChanged > 0 then
            cb(true)
        else
            cb(false)
        end
    end)
end)






RegisterCommand("mailbox", function(source, args, rawCommand)
    TriggerEvent('mailbox:loadMailboxes', source)
end, true) 

RegisterCommand("resetmailbox", function(source, args, rawCommand)
    MySQL.Async.execute("UPDATE fb_MailBox SET spawned = 0", {}, function()
        TriggerClientEvent('esx:showNotification', source, "🔄 Toutes les boîtes aux lettres seront respawn au prochain ~b~/mailbox~w~.")
    end)
end, true)
