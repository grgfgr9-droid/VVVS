ESX = exports['es_extended']:getSharedObject()

-- local webhookURL = 'https://discord.com/api/webhooks/1348370012758474893/ocmooeSAslOHmuTrinlEDiImzVkOnGYQ_Fx05PCuBxpq9ev4NnlDNdlOuYmXhXF8IF6R'

RegisterServerEvent('ex:log')
AddEventHandler('ex:log', function(title, message)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local discordId = "Non trouvé"
    for _, identifier in ipairs(GetPlayerIdentifiers(src)) do
        if string.find(identifier, "discord:") then
            discordId = string.sub(identifier, 9)
            break
        end
    end

    local steamName = GetPlayerName(src) or "Inconnu"

    local embedData = {
        {
            ["color"] = 16711680, 
            ["title"] = title,
            ["description"] = message,
            ["fields"] = {
                {["name"] = "🆔 Discord", ["value"] = "(" .. discordId .. ") - <@" .. discordId .. ">", ["inline"] = true},
                {["name"] = "👤 Nom Steam", ["value"] = steamName, ["inline"] = true},
                {["name"] = "🔑 License", ["value"] = xPlayer.identifier, ["inline"] = true},
            },
            ["footer"] = {
                ["text"] = "Script Custom - Exost",
                ["icon_url"] = "https://files.catbox.moe/eneyzz.png"
            },
            ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
    }

    -- Envoi du message au webhook Discord
    PerformHttpRequest(webhookURL, function(err, text, headers) end, 'POST', json.encode({username = "Logs Script Custom Exost", embeds = embedData}), { ['Content-Type'] = 'application/json' })
end)
