ESX = ESX or exports['es_extended']:getSharedObject()

-- Utilitaires
local function getLicenseFromPlayerId(pid)
    pid = tonumber(pid) or -1
    local xTarget = ESX.GetPlayerFromId(pid)
    local identifier = xTarget and xTarget.identifier or nil
    if identifier then
        local extracted = identifier:match("char%d+:(.+)")
        identifier = extracted or identifier
    end
    if (not identifier) or (not tostring(identifier):find('license:')) then
        local ids = GetPlayerIdentifiers(pid)
        for _, id in ipairs(ids) do
            if id and (id:sub(1,8) == "license:" or id:sub(1,9) == "license2:") then
                identifier = id
                break
            end
        end
    end
    return identifier
end

local function getStaffInfo(src)
    local xStaff = ESX.GetPlayerFromId(src)
    local staffLicense = nil
    local staffName = GetPlayerName(src) or "Inconnu"
    if xStaff and xStaff.identifier then
        local extracted = xStaff.identifier:match("char%d+:(.+)")
        staffLicense = extracted or xStaff.identifier
    else
        local ids = GetPlayerIdentifiers(src)
        for _, id in ipairs(ids) do
            if id:sub(1,8) == "license:" or id:sub(1,9) == "license2:" then
                staffLicense = id
                break
            end
        end
    end
    local group = xStaff and xStaff.getGroup and xStaff.getGroup() or nil
    return staffLicense, staffName, group
end

local function parseDateTime_FR(str)
    -- Format attendu: JJ/MM/AAAA HH:MM
    if not str or type(str) ~= 'string' then return nil end
    local day, month, year, hour, min = str:match("(%d%d)/(%d%d)/(%d%d%d%d)%s+(%d%d):(%d%d)")
    day = tonumber(day); month = tonumber(month); year = tonumber(year); hour = tonumber(hour); min = tonumber(min)
    if not (day and month and year and hour and min) then return nil end
    if day < 1 or day > 31 or month < 1 or month > 12 or hour < 0 or hour > 23 or min < 0 or min > 59 then return nil end
    return string.format("%04d-%02d-%02d %02d:%02d:00", year, month, day, hour, min)
end

-- Création des tables
CreateThread(function()
    MySQL.Async.execute([[ 
        CREATE TABLE IF NOT EXISTS Manny_bans (
            id INT AUTO_INCREMENT PRIMARY KEY,
            license VARCHAR(64) NOT NULL,
            reason VARCHAR(255) NOT NULL,
            staff_license VARCHAR(64),
            staff_name VARCHAR(64),
            is_permanent TINYINT(1) NOT NULL DEFAULT 0,
            expires_at DATETIME NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]], {})

    MySQL.Async.execute([[ 
        CREATE TABLE IF NOT EXISTS Manny_bans (
            id INT AUTO_INCREMENT PRIMARY KEY,
            license VARCHAR(64) NOT NULL,
            reason VARCHAR(255) NOT NULL,
            staff_license VARCHAR(64),
            staff_name VARCHAR(64),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]], {})
end)

-- Kick
RegisterNetEvent('MannyAdmin:KickPlayer')
AddEventHandler('MannyAdmin:KickPlayer', function(targetId, reason)
    local src = source
    local _, _, group = getStaffInfo(src)
    if not group or (group ~= "admin" and group ~= "superadmin") then
        print(string.format("[ANTI-CHEAT] %s a tenté de Kick sans permission.", src))
        return
    end
    reason = tostring(reason or ""):sub(1, 255)
    if reason == "" then reason = "Kick par staff" end

    local license = getLicenseFromPlayerId(targetId) or "unknown"
    local staffLicense, staffName = getStaffInfo(src)
    MySQL.Async.execute("INSERT INTO Manny_kicks (license, reason, staff_license, staff_name) VALUES (@license, @reason, @staff_license, @staff_name)", {
        ['@license'] = license,
        ['@reason'] = reason,
        ['@staff_license'] = staffLicense,
        ['@staff_name'] = staffName
    })

    DropPlayer(tonumber(targetId) or -1, ("Vous avez été expulsé du serveur.\nRaison: %s"):format(reason))
end)

-- Ban
RegisterNetEvent('MannyAdmin:BanPlayer')
AddEventHandler('MannyAdmin:BanPlayer', function(targetId, reason, isPermanent, expiresAtStr)
    local src = source
    local _, _, group = getStaffInfo(src)
    if not group or (group ~= "admin" and group ~= "superadmin") then
        print(string.format("[ANTI-CHEAT] %s a tenté de Ban sans permission.", src))
        return
    end

    reason = tostring(reason or ""):sub(1, 255)
    if reason == "" then reason = "Ban par staff" end

    local license = getLicenseFromPlayerId(targetId)
    if not license then
        TriggerClientEvent('esx:showNotification', src, "~r~Impossible de récupérer la licence du joueur.")
        return
    end

    local expiresAt = nil
    if not isPermanent then
        expiresAt = parseDateTime_FR(expiresAtStr)
        if not expiresAt then
            TriggerClientEvent('esx:showNotification', src, "~r~Date de fin invalide. Format attendu: JJ/MM/AAAA HH:MM")
            return
        end
    end

    local staffLicense, staffName = getStaffInfo(src)
    MySQL.Async.execute("INSERT INTO Manny_bans (license, reason, staff_license, staff_name, is_permanent, expires_at) VALUES (@license, @reason, @staff_license, @staff_name, @is_permanent, @expires_at)", {
        ['@license'] = license,
        ['@reason'] = reason,
        ['@staff_license'] = staffLicense,
        ['@staff_name'] = staffName,
        ['@is_permanent'] = isPermanent and 1 or 0,
        ['@expires_at'] = expiresAt
    }, function()
        DropPlayer(tonumber(targetId) or -1, ("Vous avez été banni du serveur.\nRaison: %s\n%s"):format(reason, (isPermanent and "Ban définitif" or ("Jusqu'au: " .. expiresAt))))
    end)
end)

AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
    if deferrals and deferrals.defer then
        deferrals.defer()
        deferrals.update("Vérification du ban en cours...")
    end

    local src = source
    local ids = GetPlayerIdentifiers(src)

    local licenses = {}
    for _, id in ipairs(ids) do
        if id and (id:sub(1,8) == "license:" or id:sub(1,9) == "license2:") then
            table.insert(licenses, id)
        end
    end

    if #licenses == 0 then
        if deferrals and deferrals.done then deferrals.done() end
        return
    end

    local placeholders = {}
    local params = {}
    for i, lic in ipairs(licenses) do
        placeholders[i] = '@lic' .. i
        params['@lic' .. i] = lic
    end
    local inClause = table.concat(placeholders, ',')

    MySQL.Async.execute("DELETE FROM Manny_bans WHERE is_permanent = 0 AND expires_at IS NOT NULL AND expires_at <= NOW() AND license IN (" .. inClause .. ")", params, function()
        local query = "SELECT reason, is_permanent, expires_at FROM Manny_bans WHERE license IN (" .. inClause .. ") AND (is_permanent = 1 OR (expires_at IS NOT NULL AND expires_at > NOW())) ORDER BY created_at DESC LIMIT 1"
        MySQL.Async.fetchAll(query, params, function(result)
            local row = result and result[1]
            if row then
                local msg = ("Vous êtes banni.\nRaison: %s\n%s"):format(row.reason or "Non spécifiée", (tonumber(row.is_permanent) == 1 and "Ban définitif" or ("Jusqu'au: " .. (row.expires_at or ""))))
                if deferrals and deferrals.done then
                    deferrals.done(msg)
                else
                    setKickReason(msg)
                    CancelEvent()
                end
            else
                if deferrals and deferrals.done then deferrals.done() end
            end
        end)
    end)
end)