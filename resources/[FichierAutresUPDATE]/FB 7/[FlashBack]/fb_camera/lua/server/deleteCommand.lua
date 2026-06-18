
RegisterCommand('deleteallrecordings', function(source, args, rawCommand)
    local src = source
    local allowed = false

    if src == 0 then
        allowed = true
    else
        if Config.Framework == 'ESX' then
            local xPlayer = ESX and ESX.GetPlayerFromId(src)
            if xPlayer then
                local group = xPlayer.getGroup()
                if group == 'admin' or group == 'superadmin' or group == '_dev' then
                    allowed = true
                end
            end
        elseif Config.Framework == 'QB' then
            if QBCore and (QBCore.Functions.HasPermission(src, 'admin') or QBCore.Functions.HasPermission(src, 'god')) then
                allowed = true
            end
        else
            if IsPlayerAceAllowed(src, "command.deleteallrecordings") then
                allowed = true
            end
        end
    end

    if allowed then
        local resourceName = GetCurrentResourceName()
        local filesJson = LoadResourceFile(resourceName, "cache/videoPaths.json")
        if filesJson then
            local files = json.decode(filesJson)
            if files then
                local count = 0
                for _, cam in ipairs(files) do
                    if cam.videos then
                        for _, videoFile in ipairs(cam.videos) do
                            SaveResourceFile(resourceName, "cache/videos/" .. videoFile, "", -1)
                            count = count + 1
                        end
                        cam.videos = {}
                    end
                    if cam.skins then
                        cam.skins = {}
                    end
                end
                SaveResourceFile(resourceName, "cache/videoPaths.json", json.encode(files), -1)
                
                local msg = 'All ' .. count .. ' recordings have been deleted.'
                if src ~= 0 then
                    TriggerClientEvent('chat:addMessage', src, { args = { '^1SYSTEM', msg } })
                else
                    print(msg)
                end
            end
        end
    else
        if src ~= 0 then
            TriggerClientEvent('chat:addMessage', src, { args = { '^1SYSTEM', 'Insufficient permissions.' } })
        else
            print('Insufficient permissions.')
        end
    end
end)
