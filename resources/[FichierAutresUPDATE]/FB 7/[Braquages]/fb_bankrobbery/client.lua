local ESX
if GetResourceState('es_extended') == 'started' then ESX = exports['es_extended']:getSharedObject() end
local hasOxDoorlock = GetResourceState('ox_doorlock') == 'started'

local function dbg(...)
    if Config.Debug then
        print('[fb_bankrobbery]', ...)
    end
end

local function notify(msg, type)
    if ESX then
        ESX.ShowNotification(msg)
    else
        BeginTextCommandThefeedPost('STRING'); AddTextComponentSubstringPlayerName(msg); EndTextCommandThefeedPostTicker(false, false)
    end
end



local findNearestLocker, promptLockerCode
local openedLockers = {}
local oxTargetZones = {}
local SelectedBankId

local function setupVoltScaleform(scaleform, config)
    local function Button(icon)
        PushScaleformMovieFunctionParameterString(icon)
    end
    local function ButtonMessage(text)
        BeginTextCommandScaleformString('STRING')
        AddTextComponentSubstringPlayerName(text)
        EndTextCommandScaleformString()
    end

    PushScaleformMovieFunction(scaleform, 'CLEAR_ALL'); PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, 'SET_CLEAR_SPACE'); PushScaleformMovieFunctionParameterInt(200); PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, 'SET_DATA_SLOT')
    PushScaleformMovieFunctionParameterInt(4)
    Button(GetControlInstructionalButton(2, config.controls.goUp, true))
    ButtonMessage('Monter')
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, 'SET_DATA_SLOT')
    PushScaleformMovieFunctionParameterInt(3)
    Button(GetControlInstructionalButton(2, config.controls.goDown, true))
    ButtonMessage('Descendre')
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, 'SET_DATA_SLOT')
    PushScaleformMovieFunctionParameterInt(2)
    Button(GetControlInstructionalButton(1, config.controls.turnRight, true))
    Button(GetControlInstructionalButton(1, config.controls.turnLeft, true))
    ButtonMessage('Tourner')
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, 'SET_DATA_SLOT')
    PushScaleformMovieFunctionParameterInt(1)
    Button(GetControlInstructionalButton(1, config.controls.goBackward, true))
    Button(GetControlInstructionalButton(1, config.controls.goForward, true))
    ButtonMessage('En avant/En arrière')
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, 'DRAW_INSTRUCTIONAL_BUTTONS'); PopScaleformMovieFunctionVoid()
    PushScaleformMovieFunction(scaleform, 'SET_BACKGROUND_COLOUR')
    PushScaleformMovieFunctionParameterInt(config.bgR)
    PushScaleformMovieFunctionParameterInt(config.bgG)
    PushScaleformMovieFunctionParameterInt(config.bgB)
    PushScaleformMovieFunctionParameterInt(config.bgA)
    PopScaleformMovieFunctionVoid()
end

local function runDecryptionMinigame(cb)
    local timeSec = Config.VoltTimeSec or 120
    if timeSec < 10 then timeSec = 10 end
    if timeSec > 60 then timeSec = 60 end

    local sf = RequestScaleformMovie('instructional_buttons')
    while not HasScaleformMovieLoaded(sf) do Wait(0) end
    local voltCfg = {
        controls = {
            goUp = 172,
            goDown = 173,
            turnRight = 175,
            turnLeft = 174,
            goBackward = 33,
            goForward = 32,
        },
        bgR = 0,
        bgG = 0,
        bgB = 0,
        bgA = 110,
    }
    setupVoltScaleform(sf, voltCfg)

    local drawing = true
    CreateThread(function()
        while drawing do
            SetScriptGfxDrawOrder(100)
            DrawScaleformMovieFullscreen(sf, 255, 255, 255, 255, 0)
            Wait(0)
        end
    end)

    local ok, err = pcall(function()
        TriggerEvent('ultra-voltlab', timeSec, function(result, reason)
            dbg('voltlab result', result, reason)
            drawing = false
            SetScaleformMovieAsNoLongerNeeded(sf)
            cb(result == 1)
        end)
    end)
    if not ok then
        drawing = false
        SetScaleformMovieAsNoLongerNeeded(sf)
        notify('Erreur ultra-voltlab: '..tostring(err), 'error')
        cb(false)
    end
end

local function loadAnim(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do Wait(0) end
end

local function openBankSelection()
    local opts = {}
    for id, bank in pairs(Config.Banks) do
        opts[#opts+1] = { id = id, label = bank.label }
    end
    if GetResourceState('ox_lib') == 'started' and lib and lib.registerContext and lib.showContext then
        local ctxId = 'fb_bank_select'
        local options = {}
        for _, o in ipairs(opts) do
            options[#options+1] = { title = o.label, onSelect = function()
                SelectedBankId = o.id
                local pos = Config.Banks[o.id].doorPos or Config.Banks[o.id].vaultPos or Config.Banks[o.id].drillPos
                if pos then
                    notify(('Objectif: %s'):format(o.label), 'inform')
                    SetNewWaypoint(pos.x, pos.y)
                end
            end }
        end
        lib.registerContext({ id = ctxId, title = 'Choisir une banque', options = options })
        lib.showContext(ctxId)
    else
        AddTextEntry('FMMC_KEY_TIP1', 'Entrer ID banque (ex: fleeca_delperro)')
        DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', '', '', '', '', '', 24)
        while UpdateOnscreenKeyboard() == 0 do Wait(0) end
        local v = GetOnscreenKeyboardResult()
        if v and v ~= '' and Config.Banks[v] then
            SelectedBankId = v
            local pos = Config.Banks[v].doorPos or Config.Banks[v].vaultPos or Config.Banks[v].drillPos
            if pos then
                notify(('Objectif: %s'):format(Config.Banks[v].label), 'inform')
                SetNewWaypoint(pos.x, pos.y)
            end
        else
            notify('Banque inconnue', 'error')
        end
    end
end

local function attachDrill(ped)
    local hash = GetHashKey('hei_prop_heist_drill')
    RequestModel(hash)
    while not HasModelLoaded(hash) do Wait(0) end
    local obj = CreateObject(hash, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, 57005), 0.18, 0.04, -0.02, 90.0, 180.0, 0.0, true, true, false, true, 1, true)
    return obj
end

-- Helper pour aligner le joueur
local function alignPlayerToDrill(bankId)
    local bank = Config.Banks[bankId]
    if not bank or not bank.drillPos then return end
    
    local ped = PlayerPedId()
    local targetPos = bank.drillPos
    local lookAt = bank.vaultPos
    
    -- Si on n'a pas de vaultPos pour l'orientation, on garde l'orientation actuelle ou on cherche la porte
    if not lookAt then
        lookAt = GetEntityCoords(ped) + GetEntityForwardVector(ped)
    end
    
    -- Teleportation douce vers la position ideale
    -- On utilise la position Z exacte définie dans la config (supposée au sol)
    SetEntityCoords(ped, targetPos.x, targetPos.y, targetPos.z, false, false, false, false)
    
    -- Calcul de l'orientation vers la porte
    local dx = lookAt.x - targetPos.x
    local dy = lookAt.y - targetPos.y
    local heading = GetHeadingFromVector_2d(dx, dy)
    
    SetEntityHeading(ped, heading)
    FreezeEntityPosition(ped, true) -- On fige le joueur pendant l'anim
    return heading
end

-- Wrapper autour du module Brutal Drilling
local function startBrutalDrilling(bankId, callback)
    local ped = PlayerPedId()
    
    -- Alignement du joueur
    alignPlayerToDrill(bankId)
    
    local animDict = 'anim@heists@fleeca_bank@drilling'
    loadAnim(animDict)

    -- Séquence d'intro : sortir la perceuse du sac
    local bagModel = GetHashKey('hei_p_m_bag_var22_arm_s')
    local drillModel = GetHashKey('hei_prop_heist_drill')

    RequestModel(bagModel); while not HasModelLoaded(bagModel) do Wait(0) end
    RequestModel(drillModel); while not HasModelLoaded(drillModel) do Wait(0) end

    local bag = CreateObject(bagModel, 0, 0, 0, true, true, false)
    local drill = CreateObject(drillModel, 0, 0, 0, true, true, false)
    SetEntityVisible(drill, false, false)

    -- Attacher le sac (main gauche) et lancer l'anim
    AttachEntityToEntity(bag, ped, GetPedBoneIndex(ped, 60309), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    
    local introDuration = GetAnimDuration(animDict, 'intro')
    if introDuration <= 0.0 then introDuration = 4.5 end -- Fallback si échec
    local introMs = math.floor(introDuration * 1000)

    -- Jouer l'intro une seule fois (duration spécifiée pour éviter le loop)
    TaskPlayAnim(ped, animDict, 'intro', 8.0, -8.0, introMs, 0, 0, false, false, false)

    -- Attendre le moment où il sort la perceuse (approx 2.5s ou moitié si court)
    local showDrillMs = 2500
    if introMs < 2500 then showDrillMs = math.floor(introMs / 2) end

    Wait(showDrillMs)
    SetEntityVisible(drill, true, 0)
    
    -- Nouveaux offsets corrigés pour la perceuse (Standard GTA V)
    local att = Config.DrillAttachment or { pos = vector3(0.15, 0.05, -0.05), rot = vector3(90.0, -90.0, 180.0), bone = 57005 }
    AttachEntityToEntity(drill, ped, GetPedBoneIndex(ped, att.bone), att.pos.x, att.pos.y, att.pos.z, att.rot.x, att.rot.y, att.rot.z, true, true, false, true, 1, true)
    
    -- Fin de l'intro
    local remaining = introMs - showDrillMs
    if remaining > 0 then Wait(remaining) end

    DeleteEntity(bag) -- On supprime le sac pour éviter les bugs de physique/collision
    
    -- Boucle de perçage
    TaskPlayAnim(ped, animDict, 'drill_straight_idle', 8.0, -8.0, -1, 1, 0, false, false, false)

    local attachedDrill = drill -- On réutilise l'objet drill créé

    RequestAmbientAudioBank('DLC_HEIST_FLEECA_SOUNDSET', 0)
    RequestAmbientAudioBank('DLC_MPHEIST\\HEIST_FLEECA_DRILL', 0)
    RequestAmbientAudioBank('DLC_MPHEIST\\HEIST_FLEECA_DRILL_2', 0)
    local drillSound = GetSoundId()
    PlaySoundFromEntity(drillSound, 'Drill', attachedDrill, 'DLC_HEIST_FLEECA_SOUNDSET', 1, 0)

    -- Synchronisation du son avec la vitesse de perçage
    CreateThread(function()
        -- Attendre que le minijeu commence
        while not Drilling.Active do Wait(100) end
        
        while Drilling.Active do
            local speed = Drilling.DrillSpeed or 0.0
            SetVariableOnSound(drillSound, "DrillSpeed", speed)
            Wait(0)
        end
    end)

    local particleDictionary = 'scr_fbi5a'
    local particleName = 'scr_bio_cutter_flame'
    RequestNamedPtfxAsset(particleDictionary)
    while not HasNamedPtfxAssetLoaded(particleDictionary) do Wait(0) end
    SetPtfxAssetNextCall(particleDictionary)
    local fx = Config.DrillFx or { pos = vector3(-0.01, -0.65, 0.00), rot = vector3(0.0, 0.0, 0.0), scale = 1.2 }
    local effect = StartParticleFxLoopedOnEntity(particleName, attachedDrill, fx.pos.x, fx.pos.y, fx.pos.z, fx.rot.x, fx.rot.y, fx.rot.z, fx.scale, 0, 0, 0)

    Drilling.Start(function(status)
        StopParticleFxLooped(effect, 0)
        ClearPedTasksImmediately(ped)
        FreezeEntityPosition(ped, false) -- On libère le joueur
        StopSound(drillSound)
        ReleaseSoundId(drillSound)
        if DoesEntityExist(attachedDrill) then DeleteEntity(attachedDrill) end
        StopGameplayCamShaking(true)
        callback(status)
    end)
end

local function startDrillProgress()
    local ped = PlayerPedId()
    loadAnim('anim@heists@fleeca_bank@drilling')
    local drill = attachDrill(ped)
    TaskPlayAnim(ped, 'anim@heists@fleeca_bank@drilling', 'drill_right', 8.0, -8.0, Config.DrillTimeMs/1000.0, 1, 0.0, false, false, false)
    local ok = true
    if GetResourceState('rprogress') == 'started' then
        exports.rprogress:Custom({
            Duration = Config.DrillTimeMs,
            Label = 'Pereage en cours...'
        })
    else
        Wait(Config.DrillTimeMs)
    end
    ClearPedTasks(ped)
    if DoesEntityExist(drill) then DeleteEntity(drill) end
    return ok
end

local function near(pos, radius)
    local p = GetEntityCoords(PlayerPedId())
    return #(p - pos) <= (radius or 1.5)
end

-- Helpers debug: raycast camera et copie snippet Lockers
local function rotationToDirection(rot)
    local radX = rot.x * math.pi / 180.0
    local radZ = rot.z * math.pi / 180.0
    local num = math.abs(math.cos(radX))
    return vector3(-math.sin(radZ) * num, math.cos(radZ) * num, math.sin(radX))
end

local function getAimCoords(maxDistance)
    local camPos = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(2)
    local dir = rotationToDirection(camRot)
    local dst = maxDistance or 10.0
    local target = camPos + dir * dst
    local handle = StartShapeTestRay(camPos.x, camPos.y, camPos.z, target.x, target.y, target.z, -1, PlayerPedId(), 7)
    local _, hit, endCoords = GetShapeTestResult(handle)
    if hit == 1 then
        return endCoords
    end
    return target
end

local function copyLockerSnippetFromAim(bankId)
    local pos = getAimCoords(8.0)
    local reward = Config.LockerDefaultReward or 8000
    local snippet = string.format("{ pos = vector3(%.3f, %.3f, %.3f), code = '0000', reward = %d },", pos.x, pos.y, pos.z, reward)
    if GetResourceState('ox_lib') == 'started' and lib and lib.setClipboard then
        lib.setClipboard(snippet)
        notify('Snippet copié dans le presse-papier', 'success')
    else
        notify('Snippet: '..snippet, 'inform')
        print(snippet)
    end
end

local openedVaults = {}
local openedDoors = {}
local doorSystemIdByBank = {}

local candidateDoorHashes = {
    GetHashKey('v_ilev_cbank_vaulgate'),
    GetHashKey('hei_v_ilev_cbank_vaulgate'),
    GetHashKey('fm_fleeca_vault_door'),
    GetHashKey('hei_v_ilev_fh_vaultdoor'),
    GetHashKey('v_ilev_bk_vaultdoor'),
    GetHashKey('v_ilev_gb_vauldr'),
    GetHashKey('v__ilev__gb__vauldr'),
    GetHashKey('v__ilev__gb_vauldr'),
}

local function resolveVaultDoorHash(bankId)
    local bank = Config.Banks[bankId]
    if not bank or not bank.vaultPos then return nil end
    
    -- Utilisation du modèle configuré si disponible
    if bank.vaultDoorModel then
        return GetHashKey(bank.vaultDoorModel)
    end

    for _, hash in ipairs(candidateDoorHashes) do
        if GetClosestObjectOfType(bank.vaultPos.x, bank.vaultPos.y, bank.vaultPos.z, 20.0, hash, false, false, false) ~= 0 then
            return hash
        end
    end
    return nil
end

local function resolveNearestDoorModelFromPool(bankId)
    local bank = Config.Banks[bankId]
    if not bank or not bank.vaultPos then return nil end
    local pos = bank.vaultPos
    local pool = GetGamePool('CObject')
    local closestObj = 0
    local minDst = 5.0
    for _, obj in ipairs(pool) do
        local d = #(GetEntityCoords(obj) - pos)
        if d < minDst then
            minDst = d
            closestObj = obj
        end
    end
    if closestObj ~= 0 then
        local model = GetEntityModel(closestObj)
        dbg('Nearest door model from pool', bankId, model)
        return model
    end
    return nil
end

local function setVaultDoorState(bankId, locked, heading)
    local bank = Config.Banks[bankId]; if not bank then return end
    local hash = resolveVaultDoorHash(bankId) or GetHashKey('fm_fleeca_vault_door')
    SetStateOfClosestDoorOfType(hash, bank.vaultPos.x, bank.vaultPos.y, bank.vaultPos.z, locked, heading, true)
end

local function getVaultOpenHeading(bankId)
    local bank = Config.Banks[bankId]
    if not bank then return 1.0 end
    return bank.vaultOpenHeading or 1.0
end

local function getVaultDoorSystemId(bankId)
    if doorSystemIdByBank[bankId] then return doorSystemIdByBank[bankId] end
    local bank = Config.Banks[bankId]; if not bank then return nil end
    local model = resolveVaultDoorHash(bankId) or resolveNearestDoorModelFromPool(bankId) or GetHashKey('fm_fleeca_vault_door')
    local id = GetHashKey(('fb_vault_%s'):format(bankId))
    AddDoorToSystem(id, model, bank.vaultPos.x, bank.vaultPos.y, bank.vaultPos.z, false, false, false)
    doorSystemIdByBank[bankId] = id
    return id
end

local function forceOpenVaultDoorByEntity(bankId)
    local bank = Config.Banks[bankId]; if not bank or not bank.vaultPos then return end
    local pos = bank.vaultPos
    local model = resolveVaultDoorHash(bankId) or resolveNearestDoorModelFromPool(bankId) or GetHashKey('fm_fleeca_vault_door')
    local ent = GetClosestObjectOfType(pos.x, pos.y, pos.z, 10.0, model, false, false, false)
    if ent ~= 0 and DoesEntityExist(ent) then
        FreezeEntityPosition(ent, false)
        local h = getVaultOpenHeading(bankId)
        local safeH = (h > 2.0 or h < -2.0) and 1.0 or h
        SetStateOfClosestDoorOfType(model, pos.x, pos.y, pos.z, false, safeH, true)
        for i=1,25 do
            Wait(0)
            SetStateOfClosestDoorOfType(model, pos.x, pos.y, pos.z, false, safeH, true)
        end
        FreezeEntityPosition(ent, true)
    end
end

local function setEntityVaultHeading(bankId)
    local bank = Config.Banks[bankId]; if not bank or not bank.vaultPos then return end
    local pos = bank.vaultPos
    local model = resolveVaultDoorHash(bankId) or resolveNearestDoorModelFromPool(bankId) or GetHashKey('fm_fleeca_vault_door')
    local ent = GetClosestObjectOfType(pos.x, pos.y, pos.z, 10.0, model, false, false, false)
    if ent ~= 0 and DoesEntityExist(ent) then
        FreezeEntityPosition(ent, false)
        local h = getVaultOpenHeading(bankId)
        -- Si h est une valeur absolue (ex: > 2.0 ou < -2.0), on l'utilise directement
        if h > 2.0 or h < -2.0 then
            SetEntityHeading(ent, h + 0.0)
        else
            local base = GetEntityHeading(ent)
            local delta = h == -1.0 and -90.0 or 90.0
            SetEntityHeading(ent, base + delta)
        end
        FreezeEntityPosition(ent, true)
    end
end

local function closeVaultDoor(bankId)
    setVaultDoorState(bankId, true, 0.0)
    -- Certaines cartes ont -1.0 ou 1.0 comme orientation fermee
    setVaultDoorState(bankId, true, -1.0)
    setVaultDoorState(bankId, true, 1.0)

    -- Force brute pour props custom (Freeze)
    local bank = Config.Banks[bankId]
    if bank then
        local model = resolveVaultDoorHash(bankId)
        if model then
            local pos = bank.vaultPos
            local ent = GetClosestObjectOfType(pos.x, pos.y, pos.z, 5.0, model, false, false, false)
            if ent ~= 0 and DoesEntityExist(ent) then
                -- Si une rotation fermée spécifique est définie, on l'applique
                if bank.vaultClosedHeading then
                    FreezeEntityPosition(ent, false)
                    SetEntityHeading(ent, bank.vaultClosedHeading + 0.0)
                end
                
                -- On gèle la porte pour qu'elle soit immobile (physiquement fermée)
                FreezeEntityPosition(ent, true)
            end
        end
    end
end

local function closeEntranceDoor(bankId)
    local bank = Config.Banks[bankId]
    if not bank or not bank.doorPos then return end
    
    local pos = bank.doorPos
    local model = nil

    if bank.doorModel then
        model = GetHashKey(bank.doorModel)
    else
        -- Fallback: on essaie de trouver un objet proche
        local pool = GetGamePool('CObject')
        local closestObj = 0
        local minDst = 2.0
        for _, obj in ipairs(pool) do
            local d = #(GetEntityCoords(obj) - pos)
            if d < minDst then
                minDst = d
                closestObj = obj
            end
        end
        if closestObj ~= 0 then
            model = GetEntityModel(closestObj)
        end
    end

    if model then
        SetStateOfClosestDoorOfType(model, pos.x, pos.y, pos.z, true, 0.0, true)
    end
end

local function openVaultDoor(bankId)
    openedVaults[bankId] = true
    forceOpenVaultDoorByEntity(bankId)
    local h = getVaultOpenHeading(bankId)
    local safeH = (h > 2.0 or h < -2.0) and 1.0 or h
    setVaultDoorState(bankId, false, safeH)
    local doorId = getVaultDoorSystemId(bankId)
    if doorId then
        for i=1,40 do
            DoorSystemSetDoorState(doorId, 0, false, true)
            DoorSystemSetOpenRatio(doorId, 1.0, true)
            Wait(0)
        end
    end
    setEntityVaultHeading(bankId)
    
    local bank = Config.Banks[bankId]
    if bank then
        local model = resolveVaultDoorHash(bankId)
        if model then
            local ent = GetClosestObjectOfType(bank.vaultPos.x, bank.vaultPos.y, bank.vaultPos.z, 5.0, model, false, false, false)
            if ent ~= 0 and DoesEntityExist(ent) then
                FreezeEntityPosition(ent, false)
                if model == GetHashKey('fm_fleeca_vault_door') then
                    local animDict = 'anim@heists@fleeca_bank@bank_vault_door'
                    RequestAnimDict(animDict)
                    local t = 0
                    while not HasAnimDictLoaded(animDict) and t < 10 do Wait(10); t=t+1 end
                    if HasAnimDictLoaded(animDict) then
                        PlayEntityAnim(ent, 'bank_vault_door_opens', animDict, 1000.0, false, true, false, 0.0, 131072)
                        SetEntityAnimCurrentTime(ent, animDict, 'bank_vault_door_opens', 1.0)
                        SetEntityAnimSpeed(ent, animDict, 'bank_vault_door_opens', 0.0)
                    end
                end
                FreezeEntityPosition(ent, true)
            end
        end
    end
end

-- Ferme la porte par defaut quand on est proche, tant qu'elle n'a pas ete ouverte
CreateThread(function()
    while true do
        local p = GetEntityCoords(PlayerPedId())
        for id, bank in pairs(Config.Banks) do
            if #(p - bank.vaultPos) <= 30.0 or (bank.doorPos and #(p - bank.doorPos) <= 30.0) then
                -- Gestion porte coffre
                if not openedVaults[id] then
                    -- Si on a un modèle spécifique défini, on force la fermeture physique (Freeze) par sécurité
                    -- même si ox_doorlock est là (double sécurité pour les props custom)
                    if bank.vaultDoorModel or not (hasOxDoorlock and bank.vaultDoorLockId) then
                        closeVaultDoor(id)
                    end
                end
                
                -- Gestion porte entree
                if not openedDoors[id] then
                    -- Si ox_doorlock est present et configure pour cette porte, on le laisse gerer
                    -- Sinon, on force la fermeture nous-meme
                    if not (hasOxDoorlock and bank.doorLockId) then
                        closeEntranceDoor(id)
                    end
                end
            end
        end
        Wait(1000)
    end
end)

exports('GetNearestLockerAtPosition', function(pos)
    local p = pos or GetEntityCoords(PlayerPedId())
    local best = nil
    local bestBank = nil
    local bestDist = 9999.0
    local radius = Config.LockerRadius or 1.2
    for bankId, bank in pairs(Config.Banks) do
        if bank.Lockers then
            for lockerId, locker in pairs(bank.Lockers) do
                local d = #(p - locker.pos)
                if d < radius and d < bestDist then
                    best = lockerId
                    bestBank = bankId
                    bestDist = d
                end
            end
        end
    end
    return bestBank, best, bestDist
end)

exports('OpenLockerCodePrompt', function(bankId, lockerId)
    if bankId and lockerId then
        promptLockerCode(bankId, lockerId)
        return true
    end
    local b, l = findNearestLocker()
    if l then
        promptLockerCode(b, l)
        return true
    end
    return false
end)

 
local function useDecryptKey()
    for bankId, bank in pairs(Config.Banks) do
        if near(bank.doorPos, Config.DoorRadius) then
            dbg('useDecryptKey near', bankId)
            notify('Decryptage en cours...')
    runDecryptionMinigame(function(success)
        if success then
            notify('Decryptage reussi, porte deverrouillee', 'success')
            TriggerServerEvent('fb_bankrobbery:unlockDoor', bankId)
        else
            notify('echec du decryptage', 'error')
        end
    end)
            return
        end
    end
    notify('Approchez-vous de la porte pour utiliser la cle', 'inform')
end

local function useDrill()
    for bankId, bank in pairs(Config.Banks) do
        if near(bank.drillPos, Config.DrillRadius) then
            dbg('useDrill near', bankId)
            notify('Pereage du coffre en cours...')
            startBrutalDrilling(bankId, function(drillOk)
                if drillOk then
                    notify('Pereage reussi, acces au coffre', 'success')
                    openVaultDoor(bankId)
                    TriggerServerEvent('fb_bankrobbery:openVaultDoor', bankId)
                else
                    notify('Le foret a surchauffe. Reessayez plus prudemment.', 'error')
                end
            end)
            return
        end
    end
    notify('Placez-vous pres de la porte du coffre pour percer', 'inform')
end

-- Thread pour les points de hack (obtention de contrats)
CreateThread(function()
    while true do
        local wait = 1000
        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)
        
        if Config.HackPoints then
            for i, point in ipairs(Config.HackPoints) do
                local dist = #(pCoords - point.pos)
                if dist < 5.0 then
                    wait = 0
                    DrawMarker(2, point.pos.x, point.pos.y, point.pos.z, 0,0,0, 0,0,0, 0.3, 0.3, 0.3, 0, 255, 0, 150, false, true, 2, nil, nil, false)
                    
                    if dist < 1.5 then
                        BeginTextCommandDisplayHelp('STRING')
                        AddTextComponentSubstringPlayerName(point.label .. ' ~INPUT_CONTEXT~')
                        EndTextCommandDisplayHelp(0, false, false, -1)
                        if IsControlJustPressed(0, 38) then
                            -- Lancer le minijeu de hack (mhacking)
                            TriggerEvent('mhacking:show')
                            
                            local solutionLength = 5
                            local duration = 30
                            
                            if point.minigameDifficulty == 'easy' then
                                solutionLength = 4
                                duration = 30
                            elseif point.minigameDifficulty == 'medium' then
                                solutionLength = 6
                                duration = 20
                            else -- hard
                                solutionLength = 8
                                duration = 15
                            end
                            
                            TriggerEvent('mhacking:start', solutionLength, duration, function(success)
                                TriggerEvent('mhacking:hide')
                                if success then
                                    notify('Piratage réussi, téléchargement des données...', 'success')
                                    Wait(2000) -- Simulation de téléchargement
                                    TriggerServerEvent('fb_bankrobbery:giveContract', point.bankId)
                                else
                                    notify('Echec du piratage', 'error')
                                end
                            end)
                        end
                    end
                end
            end
        end
        
        Wait(wait)
    end
end)

local function showContractCodes(label, codes)
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = 'open',
        label = label,
        codes = codes
    })
end

RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'close' })
    cb('ok')
end)

local function useContract(data)
    if not data then return end
    if data.metadata and data.metadata.codes then
        showContractCodes(data.metadata.label or 'Banque', data.metadata.codes)
    else
        TriggerServerEvent('fb_bankrobbery:getContractCodes')
    end
end

RegisterNetEvent('ox_inventory:itemUsed')
AddEventHandler('ox_inventory:itemUsed', function(data)
    if data.name == 'decrypt_key' then
        useDecryptKey(); return
    end
    if data.name == 'drill2' then
        useDrill(); return
    end
    local contractNames = { Config.ContractItemName or 'fb_contract', 'fb_contrart', 'contract', 'contrat' }
    for _, nm in ipairs(contractNames) do
        if data.name == nm then
            useContract(data)
            return
        end
    end
    if data.name == (Config.BlankContractItemName or 'contrat_vierge') then
        TriggerServerEvent('fb_bankrobbery:giveSignedContractFromActive')
        return
    end
end)

-- Ce handler est appelé par ox_inventory si on ajoute client = { event = 'fb_bankrobbery:useContractItem' } dans l'item
RegisterNetEvent('fb_bankrobbery:useContractItem')
AddEventHandler('fb_bankrobbery:useContractItem', function(data)
    useContract(data)
end)


exports('decrypt_key', function(_)
    useDecryptKey()
    return true
end)

exports('drill2', function(_)
    useDrill()
    return true
end)

exports('fb_contract', function(event, item, inventory, slot, data)
    if event == 'using' then
        useContract(item)
        return false
    end
    return true
end)

CreateThread(function()
    -- Compatibilité si l'ancienne config est encore utilisée
    local positions = Config.ContractSelectionPositions or {}
    if Config.ContractSelectionPos then
        table.insert(positions, Config.ContractSelectionPos)
    end
    while true do
        Wait(0)
        if #positions > 0 then
            local p = GetEntityCoords(PlayerPedId())
            for _, pos in ipairs(positions) do
                if #(p - pos) <= (Config.ContractSelectionRadius or 2.0) then
                    BeginTextCommandDisplayHelp('STRING')
                    AddTextComponentSubstringPlayerName('Appuyer sur ~INPUT_CONTEXT~ pour choisir une banque')
                    EndTextCommandDisplayHelp(0, false, false, -1)
                    if IsControlJustPressed(0, 38) then
                        openBankSelection()
                    end
                end
                if #(p - pos) < 30.0 then
                    DrawMarker(1, pos.x, pos.y, pos.z-1.0, 0.0,0.0,0.0, 0.0,0.0,0.0, 1.2,1.2,0.8, 0,180,80,120, false,true,2,false,nil,nil,false)
                end
            end
        end
    end
end)

CreateThread(function()
    while true do
        Wait(0)
        if SelectedBankId then
            local bank = Config.Banks[SelectedBankId]
            local target
            if bank then
                if bank.hackPos then
                    target = bank.hackPos
                else
                    target = bank.doorPos or bank.vaultPos or bank.drillPos
                end
            end
            if target then
                local p = GetEntityCoords(PlayerPedId())
                if #(p - target) <= 2.5 then
                    BeginTextCommandDisplayHelp('STRING')
                    AddTextComponentSubstringPlayerName('Appuyer sur ~INPUT_CONTEXT~ pour lancer le minijeu')
                    EndTextCommandDisplayHelp(0, false, false, -1)
                    if IsControlJustPressed(0, 38) then
                        runDecryptionMinigame(function(success)
                            if success then
                                notify('Contrat obtenu', 'success')
                                TriggerServerEvent('fb_bankrobbery:giveContract', SelectedBankId)
                                SelectedBankId = nil
                            else
                                notify('Echec du minijeu', 'error')
                            end
                        end)
                    end
                end
                DrawMarker(1, target.x, target.y, target.z-1.0, 0.0,0.0,0.0, 0.0,0.0,0.0, 1.0,1.0,0.6, 80,80,255,120, false,true,2,false,nil,nil,false)
            end
        else
            Wait(250)
        end
    end
end)

RegisterNetEvent('fb_bankrobbery:codeResult')
AddEventHandler('fb_bankrobbery:codeResult', function(bankId, ok)
    if ok then
        notify('Code correct, coffre ouvert', 'success')
        TriggerServerEvent('fb_bankrobbery:reward', bankId)
    else
        notify('Mauvais code', 'error')
        exports['u_dispatch']:SendNotification('police', 'Braquage', 'Braquage de fleeca', 'fas fa-bell', 'FFFF0000', coords)
    end
end)

RegisterNetEvent('fb_bankrobbery:clientOpenVaultDoor')
AddEventHandler('fb_bankrobbery:clientOpenVaultDoor', function(bankId)
    openVaultDoor(bankId)
    for i=1,5 do
        local h = getVaultOpenHeading(bankId)
        local safeH = (h > 2.0 or h < -2.0) and 1.0 or h
        setVaultDoorState(bankId, false, safeH)
        Wait(0)
    end
end)

RegisterNetEvent('fb_bankrobbery:clientUnlockDoor')
AddEventHandler('fb_bankrobbery:clientUnlockDoor', function(bankId)
    openedDoors[bankId] = true
    local bank = Config.Banks[bankId]
    if not bank or not bank.doorPos then return end
    
    local pos = bank.doorPos
    local closestObj = 0
    local model = nil

    if bank.doorModel then
        -- Si un modèle est configuré, on cherche spécifiquement ce modèle
        local hash = GetHashKey(bank.doorModel)
        closestObj = GetClosestObjectOfType(pos.x, pos.y, pos.z, 5.0, hash, false, false, false)
        if closestObj ~= 0 then
            model = hash
        end
    else
        -- Sinon on cherche l'objet le plus proche
        local pool = GetGamePool('CObject')
        local minDst = 2.0
        
        for _, obj in ipairs(pool) do
            local d = #(GetEntityCoords(obj) - pos)
            if d < minDst then
                minDst = d
                closestObj = obj
            end
        end
        if closestObj ~= 0 then
            model = GetEntityModel(closestObj)
        end
    end
    
    if closestObj ~= 0 and model then
        FreezeEntityPosition(closestObj, false)
        -- Tente de déverrouiller via native (nécessite le modèle)
        SetStateOfClosestDoorOfType(model, pos.x, pos.y, pos.z, false, 0.0, true)
    end
end)

RegisterNetEvent('fb_bankrobbery:lockerOpened')
AddEventHandler('fb_bankrobbery:lockerOpened', function(bankId, lockerId)
    local key = ('%s:%s'):format(bankId, lockerId)
    openedLockers[key] = true
end)

findNearestLocker = function()
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local best = nil
    local bestBank = nil
    local bestDist = 9999.0
    local radius = Config.LockerRadius or 1.2
    for bankId, bank in pairs(Config.Banks) do
        if bank.Lockers then
            for lockerId, locker in pairs(bank.Lockers) do
                local d = #(pos - locker.pos)
                if d < radius and d < bestDist then
                    best = lockerId
                    bestBank = bankId
                    bestDist = d
                end
            end
        end
    end
    return bestBank, best, bestDist
end

promptLockerCode = function(bankId, lockerId)
    if GetResourceState('fb_ui') == 'started' then
        exports['fb_ui']:OpenKeypad(function(code)
            if code and code ~= '' then
                TriggerServerEvent('fb_bankrobbery:tryLockerCode', bankId, lockerId, code)
            else
                exports['fb_ui']:CloseKeypad()
            end
        end, ('Coffre %s'):format(lockerId))
        return
    end

    local code
    if GetResourceState('ox_lib') == 'started' and lib and lib.inputDialog then
        local input = lib.inputDialog(('Coffre %s'):format(lockerId), {
            { type = 'input', label = 'Entrer le code', placeholder = '0000', password = true }
        })
        if input and input[1] then code = input[1] end
    else
        AddTextEntry('FMMC_KEY_TIP1', 'Entrer le code du coffre')
        DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', '', '', '', '', '', 8)
        while UpdateOnscreenKeyboard() == 0 do
            Wait(0)
        end
        if GetOnscreenKeyboardResult() then
            code = GetOnscreenKeyboardResult()
        end
    end
    if code and code ~= '' then
        TriggerServerEvent('fb_bankrobbery:tryLockerCode', bankId, lockerId, code)
    end
end

RegisterNetEvent('fb_bankrobbery:lockerResult')
AddEventHandler('fb_bankrobbery:lockerResult', function(bankId, lockerId, success, message)
    notify(message, success and 'success' or 'error')
    
    if GetResourceState('fb_ui') == 'started' then
        TriggerEvent('zUI:ValidationResult', success)
        if success then
            SetTimeout(1500, function()
                exports['fb_ui']:CloseKeypad()
            end)
        end
    end
end)

-- Alt + Clic droit pour afficher leoption "Entrer le code" et saisir
CreateThread(function()
    while true do
        Wait(0)
        if not Config.LockerIndicators then
            Wait(500)
        else
            local ped = PlayerPedId()
            local p = GetEntityCoords(ped)
            local nb, nl = findNearestLocker()
            local size = Config.LockerIndicatorSize or 0.04
            local alpha = Config.LockerIndicatorAlpha or 180
            for bankId, bank in pairs(Config.Banks) do
                if #(p - bank.vaultPos) <= 30.0 then
                    if not Config.LockerIndicatorsRequireVaultOpen or openedVaults[bankId] then
                        if bank.Lockers then
                            for lockerId, locker in pairs(bank.Lockers) do
                                local key = ('%s:%s'):format(bankId, lockerId)
                                local r, g, b = table.unpack(Config.IndicatorColorAvailable or {255, 168, 0})
                                if openedLockers[key] then
                                    r, g, b = table.unpack(Config.IndicatorColorOpened or {220, 40, 40})
                                elseif nb == bankId and nl == lockerId then
                                    r, g, b = table.unpack(Config.IndicatorColorNearest or {30, 144, 255})
                                end
                                DrawMarker(2, locker.pos.x, locker.pos.y, locker.pos.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size, size, size, r, g, b, alpha, false, true, 2, false, nil, nil, false)
                            end
                        end
                    end
                end
            end
        end
    end
end)
RegisterNetEvent('fb_bankrobbery:contractResult')
AddEventHandler('fb_bankrobbery:contractResult', function(success, message)
    notify(message or (success and 'Contrat reçu' or 'Erreur contrat'), success and 'success' or 'error')
end)



RegisterNetEvent('fb_bankrobbery:contractCodes')
AddEventHandler('fb_bankrobbery:contractCodes', function(label, codes)
    showContractCodes(label, codes)
end)

RegisterCommand('contractcodes', function()
    TriggerServerEvent('fb_bankrobbery:getContractCodes')
end, false)

CreateThread(function()
    while true do
        local sleep = 1000
        local p = GetEntityCoords(PlayerPedId())
        
        for bankId, bank in pairs(Config.Banks) do
            if bank.drillPos then
                local dist = #(p - bank.drillPos)
                
                if dist <= 10.0 then
                    sleep = 0
                    DrawMarker(1, bank.drillPos.x, bank.drillPos.y, bank.drillPos.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.3, 255, 0, 0, 100, false, true, 2, false, nil, nil, false)
                    
                    if dist <= 1.5 then
                        if ESX then
                            ESX.ShowHelpNotification('Percer la porte avec une perceuse pour braquer')
                        else
                            BeginTextCommandDisplayHelp('STRING')
                            AddTextComponentSubstringPlayerName('Percer la porte avec une perceuse pour braquer')
                            EndTextCommandDisplayHelp(0, false, false, -1)
                        end
                    end
                end
            end
        end
        
        Wait(sleep)
    end
end)
