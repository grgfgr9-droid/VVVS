ESX = exports['es_extended']:getSharedObject()

local WebhookURL = "https://discord.com/api/webhooks/1343700534909206548/iCbBvjdBBvBiV1E4-ZlZfX3WC32lE9O1CH7aATNLrYRZv2mwRFn9PbEhIxEzhdg9akI6" -- Lien du webhook pour les logs


function SendDiscordLog(title, message, color)
    local embed = {
        {
            ["title"] = title,
            ["description"] = message,
            ["color"] = color,
            ["footer"] = {
                ["text"] = 'Exost - ' .. os.date("%d/%m/%Y - %H:%M:%S"),
            },
        }
    }
    PerformHttpRequest(WebhookURL, function(err, text, headers) end, 'POST', json.encode({username = Config.WebhookName, embeds = embed}), { ['Content-Type'] = 'application/json' })
end

exports("SendDiscordLog", SendDiscordLog)