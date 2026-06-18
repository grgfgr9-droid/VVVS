ESX = exports['es_extended']:getSharedObject()

local radioOpen = false
local micClicksEnabled = true
local radioVolume = 0.05
local VOLUME_STEP = 0.01

CreateThread(function()
    Wait(1000)
    if GetResourceState('pma-voice') == 'started' then
        local vol = exports['pma-voice']:getRadioVolume()
        if vol then
            radioVolume = vol
        end
    end
end)

local VOLUME_MIN = 0.0
local VOLUME_MAX = 0.1
local jobFrequencies = {
    police = {min = 1, max = 10},
    ambulance = {min = 5, max = 15},
}

-- Touches configurables
local increaseVolumeKey = 'radio_volume_up'
local decreaseVolumeKey = 'radio_volume_down'

-- Commands pour keymapping
RegisterCommand(increaseVolumeKey, function()
    if radioOpen then
        radioVolume = math.min(radioVolume + VOLUME_STEP, VOLUME_MAX)
        exports['pma-voice']:setRadioVolume(radioVolume)
        ESX.ShowNotification('Volume radio : ~g~' .. math.floor(radioVolume*1000) .. '%')
    end
end, false)

RegisterCommand(decreaseVolumeKey, function()
    if radioOpen then
        radioVolume = math.max(radioVolume - VOLUME_STEP, VOLUME_MIN)
        exports['pma-voice']:setRadioVolume(radioVolume)
        ESX.ShowNotification('Volume radio : ~r~' .. math.floor(radioVolume*1000) .. '%')
    end
end, false)

-- RegisterKeyMapping
RegisterKeyMapping(increaseVolumeKey, 'Augmenter le volume radio', 'keyboard', 'UP')
RegisterKeyMapping(decreaseVolumeKey, 'Baisser le volume radio', 'keyboard', 'DOWN')

-- Fonction pour vérifier si le joueur a une radio
function PlayerHasRadio()
    local playerData = ESX.GetPlayerData()
    if not playerData or not playerData.inventory then return false end
    for _, item in pairs(playerData.inventory) do
        if item.name == 'radio' and item.count > 0 then
            return true
        end
    end
    return false
end

-- Toggle radio
RegisterNetEvent('Radio:Toggle')
AddEventHandler('Radio:Toggle', function()
    if not PlayerHasRadio() then
        ESX.ShowNotification('~r~Tu n’as pas de radio sur toi.')
        return
    end
    radioOpen = not radioOpen
    TriggerEvent('Radio:SetOpened', radioOpen)
end)

-- Ouvrir / fermer le menu radio
RegisterNetEvent('Radio:SetOpened')
AddEventHandler('Radio:SetOpened', function(toggle)
    if toggle then
        AddNuiFocus('radio')  -- pour ouvrir
        PlayRadioAnimation()
        if LocalPlayer.state.inventoryOpened then
            ExecuteCommand('OPEN_INVENTORY')
        end
    else
        RemoveNuiFocus('radio') -- pour fermer
        StopRadioAnimation()
    end
    SendReactMessage('Radio:SetOpened', toggle)
end)

-- Utiliser la radio
exports('useRadio', function()
    if not PlayerHasRadio() then
        ESX.ShowNotification('~r~Tu n’as pas de radio sur toi.')
        return
    end
    radioOpen = not radioOpen
    TriggerEvent('Radio:SetOpened', radioOpen)
end)

-- Commande pour ouvrir la radio
RegisterCommand('radio', function()
    if not PlayerHasRadio() then
        ESX.ShowNotification('~r~Tu n’as pas de radio sur toi.')
        return
    end
    radioOpen = not radioOpen
    TriggerEvent('Radio:SetOpened', radioOpen)
end, false)

-- Jouer l’animation de radio
function PlayRadioAnimation()
    local dict = 'random@arrests'
    local anim = 'generic_radio_chatter'
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end
    TaskPlayAnim(PlayerPedId(), dict, anim, 8.0, -8.0, -1, 49, 0, false, false, false)
end

function StopRadioAnimation()
    ClearPedTasks(PlayerPedId())
end

function CanJoinFrequency(freq)
    local playerData = ESX.GetPlayerData()
    if not playerData or not playerData.job then return false end
    local playerJob = playerData.job.name
    freq = tonumber(freq)
    if jobFrequencies[playerJob] then
        local limits = jobFrequencies[playerJob]
        return freq >= limits.min and freq <= limits.max
    end
    return freq >= 100
end

-- NUI callbacks pour volume
RegisterNUICallback('Radio:VolUp', function(_, cb)
    radioVolume = math.min(radioVolume + VOLUME_STEP, VOLUME_MAX)
    exports['pma-voice']:setRadioVolume(radioVolume)
    ESX.ShowNotification('Volume radio : ~g~' .. math.floor(radioVolume*1000) .. '%')
    cb('ok')
end)

RegisterNUICallback('Radio:VolDown', function(_, cb)
    radioVolume = math.max(radioVolume - VOLUME_STEP, VOLUME_MIN)
    exports['pma-voice']:setRadioVolume(radioVolume)
    ESX.ShowNotification('Volume radio : ~r~' .. math.floor(radioVolume*1000) .. '%')
    cb('ok')
end)

-- NUI callback pour activer / désactiver les bip radio
RegisterNUICallback('Radio:Clicks', function(_, cb)
    micClicksEnabled = not micClicksEnabled
    exports['pma-voice']:setVoiceProperty('micClicks', micClicksEnabled)
    if micClicksEnabled then
        ESX.ShowNotification('Les bip radio sont ~g~activés')
    else
        ESX.ShowNotification('Les bip radio sont ~r~désactivés')
    end
    cb('ok')
end)

-- NUI callback pour quitter la radio
RegisterNUICallback('Radio:Exit', function(_, cb)
    radioOpen = false
    RemoveNuiFocus('radio')
    StopRadioAnimation()
    cb('ok')
end)

-- NUI callback pour rejoindre une fréquence
RegisterNUICallback('Radio:Join', function(data, cb)
    local freq = tonumber(data.radio)
    if not freq then cb(false); return end
    exports['pma-voice']:SetRadioChannel(freq)
    ESX.ShowNotification('~g~Fréquence changée : ' .. freq)
    cb(true)
end)
