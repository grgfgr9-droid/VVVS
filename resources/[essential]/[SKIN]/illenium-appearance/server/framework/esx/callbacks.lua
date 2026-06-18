if not Framework.ESX() then
    return
end

local ESX = exports["es_extended"]:getSharedObject()

ESX.RegisterServerCallback("esx_skin:getPlayerSkin", function(source, cb)
    local Player = ESX.GetPlayerFromId(source)

    -- Résoudre un identifiant même si Player est nil (au login par ex.)
    local identifier
    if Player and Player.identifier then
        identifier = Player.identifier
    else
        local ids = GetPlayerIdentifiers(source) or {}
        -- Prioriser 'license:' si présent, sinon prendre le premier
        for _, id in ipairs(ids) do
            if id:sub(1, 8) == "license:" then
                identifier = id
                break
            end
        end
        if not identifier and #ids > 0 then
            identifier = ids[1]
        end
    end

    if not identifier then
        cb(nil, { skin_male = nil, skin_female = nil })
        return
    end

    local appearance = Framework.GetAppearance(identifier)

    local jobSkinMale = Player and Player.job and Player.job.skin_male or nil
    local jobSkinFemale = Player and Player.job and Player.job.skin_female or nil

    cb(appearance, {
        skin_male = jobSkinMale,
        skin_female = jobSkinFemale,
    })
end)

lib.callback.register("illenium-appearance:server:esx:getGradesForJob", function(_, jobName)
    return Database.JobGrades.GetByJobName(jobName)
end)