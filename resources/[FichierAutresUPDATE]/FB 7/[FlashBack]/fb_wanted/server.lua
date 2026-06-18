-- fb_wanted - logique serveur: permissions (police), audit et diffusion

-- Détection/initialisation des frameworks (si présents)
local ESX = nil
local QBCore = nil

local function tryInitFrameworks()
    -- ESX (export moderne)
    if ESX == nil and GetResourceState and GetResourceState('es_extended') == 'started' then
        pcall(function()
            ESX = exports['es_extended'] and exports['es_extended']:getSharedObject() or nil
        end)
    end
    -- ESX (ancien event legacy)
    if ESX == nil then
        pcall(function()
            TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        end)
    end
    -- QBCore
    if QBCore == nil and GetResourceState and GetResourceState('qb-core') == 'started' then
        pcall(function()
            QBCore = exports['qb-core'] and exports['qb-core']:GetCoreObject() or nil
        end)
    end
end

tryInitFrameworks()

-- Utils
local function split(str, sep)
    local t = {}
    if type(str) ~= 'string' or str == '' then return t end
    for token in string.gmatch(str, "[^" .. (sep or ',') .. "]+") do
        t[#t+1] = token
    end
    return t
end

local function trim(s)
    return (s:gsub('^%s+', ''):gsub('%s+$', ''))
end

local function getConvarBool(name, default)
    local v = GetConvar and GetConvar(name, tostring(default)) or tostring(default)
    v = tostring(v):lower()
    return v == '1' or v == 'true' or v == 'yes' or v == 'on'
end

local DEBUG = getConvarBool('fb_wanted_debug', false)
local PERM_MODE = (GetConvar and GetConvar('fb_wanted_permission', 'any') or 'any'):lower() -- ace | esx | qb | any | none
local JOBS_STR = GetConvar and GetConvar('fb_wanted_jobs', 'police') or 'police'
local JOBS = {}
for _, j in ipairs(split(JOBS_STR, ',')) do
    local name = trim(j):lower()
    if name ~= '' then JOBS[name] = true end
end

local function dbg(msg)
    if DEBUG then print('[fb_wanted][DEBUG] ' .. msg) end
end

local function isJobAllowed(name)
    if type(name) ~= 'string' then return false end
    return JOBS[name:lower()] == true
end

local function isPlayerPolice(src)
    tryInitFrameworks()

    local aceAllowed = false
    if IsPlayerAceAllowed ~= nil then
        aceAllowed = IsPlayerAceAllowed(src, 'fb_wanted.police')
    end

    local esxAllowed = false
    local qbAllowed = false

    if ESX ~= nil and ESX.GetPlayerFromId then
        local xPlayer = ESX.GetPlayerFromId(src)
        local jobName = xPlayer and xPlayer.job and xPlayer.job.name
        esxAllowed = isJobAllowed(jobName)
        dbg(('ESX job=%s allowed=%s'):format(tostring(jobName), tostring(esxAllowed)))
    end

    if QBCore ~= nil and QBCore.Functions and QBCore.Functions.GetPlayer then
        local Player = QBCore.Functions.GetPlayer(src)
        local jobName = Player and Player.PlayerData and Player.PlayerData.job and Player.PlayerData.job.name
        qbAllowed = isJobAllowed(jobName)
        dbg(('QB job=%s allowed=%s'):format(tostring(jobName), tostring(qbAllowed)))
    end

    dbg(('PERM_MODE=%s ace=%s esx=%s qb=%s'):format(PERM_MODE, tostring(aceAllowed), tostring(esxAllowed), tostring(qbAllowed)))

    if PERM_MODE == 'none' then return true end
    if PERM_MODE == 'ace' then return aceAllowed end
    if PERM_MODE == 'esx' then return esxAllowed end
    if PERM_MODE == 'qb' then return qbAllowed end
    -- any (par défaut): si un des systèmes valide, c'est bon
    return aceAllowed or esxAllowed or qbAllowed
end

local function getName(src)
    return GetPlayerName(src) or ('src:' .. tostring(src))
end

local function getIdentifier(src)
    local ids = GetPlayerIdentifiers(src)
    return (ids and ids[1]) or 'unknown'
end

RegisterNetEvent('fb_wanted:validate')
AddEventHandler('fb_wanted:validate', function(data)
    local src = source
    if not src then return end

    -- Nettoyage/normalisation du payload
    local payload = {
        postName = type(data.postName) == 'string' and data.postName or '',
        reason = type(data.reason) == 'string' and data.reason or '',
        photo = type(data.photo) == 'string' and data.photo or '',
        description = type(data.description) == 'string' and data.description or '',
        height = tonumber(data.height) or 400,
        width = tonumber(data.width) or 300,
        showBadge = data.showBadge == true,
        timestamp = data.timestamp or os.date('!%Y-%m-%dT%H:%M:%SZ')
    }

    -- Permissions
    if not isPlayerPolice(src) then
        print(('[fb_wanted] REFUS validation par %s (%s) - Permission manquante'):format(getName(src), getIdentifier(src)))
        TriggerClientEvent('fb_wanted:notify', src, "Vous n'avez pas la permission de valider.")
        return
    end

    -- Audit console
    print(('[fb_wanted] VALIDATION par %s (%s) - Nom: %s | Raison: %s'):format(getName(src), getIdentifier(src), payload.postName, payload.reason))

    -- Diffusion à tous les clients
    TriggerClientEvent('fb_wanted:showPoster', -1, payload)

    -- Confirmation au validateur
    TriggerClientEvent('fb_wanted:notify', src, 'Affiche wanted validée et diffusée à tous.')
end)