if not Framework.ESX() then
    return
end

local ESX = exports["es_extended"]:getSharedObject()

function Framework.GetPlayerID(src)
    local Player = ESX.GetPlayerFromId(src)
    if Player then
        return Player.identifier
    end
end

function Framework.HasMoney(src, type, money)
    if type == "cash" then
        type = "money"
    end
    local Player = ESX.GetPlayerFromId(src)
    return Player.getAccount(type).money >= money
end

function Framework.RemoveMoney(src, type, money)
    if type == "cash" then
        type = "money"
    end
    local Player = ESX.GetPlayerFromId(src)
    if Player.getAccount(type).money >= money then
        Player.removeAccountMoney(type, money)
        return true
    end
    return false
end

function normalizeGrade(job)
    job.grade = {
        level = job.grade,
    }
    return job
end

function Framework.GetJob(src)
    local Player = ESX.GetPlayerFromId(src)
    return normalizeGrade(Player.getJob())
end

function Framework.GetGang(src)
    local Player = ESX.GetPlayerFromId(src)
    return normalizeGrade(Player.getJob())
end

function Framework.SaveAppearance(appearance, citizenID)
    if type(appearance) ~= "table" then return end
    local sexNum
    if type(appearance.model) == "string" then
        sexNum = appearance.model == "mp_m_freemode_01" and 0 or 1
    elseif type(appearance.sex) == "number" then
        sexNum = appearance.sex
    else
        sexNum = 0
    end
    local desiredModel = sexNum == 0 and "mp_m_freemode_01" or "mp_f_freemode_01"
    if appearance.model ~= desiredModel then appearance.model = desiredModel end
    appearance.sex = sexNum
    local sexChar = sexNum == 0 and "m" or "f"
    MySQL.update.await("UPDATE users SET skin = ?, sex = ? WHERE identifier = ?", { json.encode(appearance), sexChar, citizenID })
end

function Framework.GetAppearance(citizenID)
    local user = MySQL.single.await("SELECT skin, sex FROM users WHERE identifier = ?", { citizenID })
    if not user then return nil end
    local skin = user.skin and json.decode(user.skin) or nil
    if not skin then return nil end
    local dbSex = user.sex == "f" and 1 or 0
    local desiredModel = dbSex == 0 and "mp_m_freemode_01" or "mp_f_freemode_01"
    if type(skin.model) ~= "string" or (skin.model ~= "mp_m_freemode_01" and skin.model ~= "mp_f_freemode_01") then
        skin.model = desiredModel
    elseif skin.model ~= desiredModel then
        skin.model = desiredModel
    end
    skin.sex = dbSex
    MySQL.update.await("UPDATE users SET skin = ?, sex = ? WHERE identifier = ?", { json.encode(skin), (dbSex == 0 and "m" or "f"), citizenID })
    return skin
end
