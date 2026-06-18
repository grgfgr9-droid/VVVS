ESX = exports['es_extended']:getSharedObject()

ESX.RegisterServerCallback('sn_Property:getProperties', function(source, cb)
    MySQL.Async.fetchAll('SELECT name, posX, posY, posZ FROM ex_Properties', {}, function(properties)
        cb(properties)
    end)
end)

ESX.RegisterServerCallback("sn_Property:getJobEmployees", function(source, cb, jobName)
    local xPlayers = ESX.GetExtendedPlayers("job", jobName)
    local employees = {}

    MySQL.Async.fetchAll("SELECT identifier, last_seen FROM users WHERE job = @job", {
        ['@job'] = jobName
    }, function(results)
        local lastSeenData = {}
        for _, row in pairs(results) do
            lastSeenData[row.identifier] = tonumber(row.last_seen)
        end

        for _, xPlayer in pairs(xPlayers) do
            table.insert(employees, {
                name = xPlayer.getName(),
                identifier = xPlayer.identifier,
                grade = xPlayer.job.grade,
                gradeLabel = xPlayer.job.grade_label,
                lastSeen = os.date('%d/%m/%Y - %H:%M:%S', lastSeenData[xPlayer.identifier] / 1000) or "Inconnu"
            })
        end
        cb(employees)
    end)
end)

RegisterServerEvent("sn_Property:promote")
AddEventHandler("sn_Property:promote", function(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    if xPlayer and xPlayer.job.grade then
        xPlayer.setJob(xPlayer.job.name, xPlayer.job.grade + 1)
    end
end)

RegisterServerEvent("sn_Property:demote")
AddEventHandler("sn_Property:demote", function(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    if xPlayer and xPlayer.job.grade > 0 then
        xPlayer.setJob(xPlayer.job.name, xPlayer.job.grade - 1)
    end
end)

RegisterServerEvent("sn_Property:fire")
AddEventHandler("sn_Property:fire", function(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    if xPlayer then
        xPlayer.setJob("unemployed", 0)
    end
end)
