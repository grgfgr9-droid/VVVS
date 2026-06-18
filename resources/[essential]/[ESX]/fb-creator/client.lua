visible = false
local pedCheckActive = false
local customCam = nil
local isCameraActive = false
local cameraDistance = 1.0
local minDistance = 1.0
local maxDistance = 2.5

local cameraPosition = nil
local cameraTarget = nil
local isOpening = false
local UserGroup = 'user'

RegisterNetEvent(GetCurrentResourceName() .. ':setPermissions')
AddEventHandler(GetCurrentResourceName() .. ':setPermissions', function(group)
    UserGroup = group
    print('[fb-creator] Permissions received: ' .. tostring(group))
end)


function CreateCustomCam()
    if customCam and DoesCamExist(customCam) then
        DestroyCam(customCam, true)
    end

    customCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)

    SetCamActive(customCam, true)
    RenderScriptCams(true, true, 500, true, true)

    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local forward = GetEntityForwardVector(playerPed)

    local headIndex = GetPedBoneIndex(playerPed, 31086)
    local base = playerCoords
    local zOffset = 0.6
    if headIndex ~= -1 then
        base = GetPedBoneCoords(playerPed, headIndex, 0.0, 0.0, 0.0)
        zOffset = 0.4
    end

    cameraPosition = vector3(base.x + forward.x * cameraDistance, base.y + forward.y * cameraDistance, base.z + zOffset)
    cameraTarget = vector3(base.x, base.y, base.z + zOffset)

    SetCamCoord(customCam, cameraPosition.x, cameraPosition.y, cameraPosition.z)
    PointCamAtCoord(customCam, cameraTarget.x, cameraTarget.y, cameraTarget.z)

    return customCam
end

function UpdateCameraZoom(zoomDirection)
    if not customCam or not DoesCamExist(customCam) or not cameraPosition or not cameraTarget then
        return
    end

    local direction = vector3(
        cameraTarget.x - cameraPosition.x,
        cameraTarget.y - cameraPosition.y,
        cameraTarget.z - cameraPosition.z
    )

    local length = math.sqrt(direction.x ^ 2 + direction.y ^ 2 + direction.z ^ 2)
    direction = vector3(direction.x / length, direction.y / length, direction.z / length)

    cameraDistance = cameraDistance + (zoomDirection * 0.5)

    if cameraDistance < minDistance then
        cameraDistance = minDistance
    elseif cameraDistance > maxDistance then
        cameraDistance = maxDistance
    end

    cameraPosition = vector3(
        cameraTarget.x - direction.x * cameraDistance,
        cameraTarget.y - direction.y * cameraDistance,
        cameraTarget.z - direction.z * cameraDistance
    )

    SetCamCoord(customCam, cameraPosition.x, cameraPosition.y, cameraPosition.z)
end

function DestroyCustomCam()
    if customCam and DoesCamExist(customCam) then
        RenderScriptCams(false, true, 500, true, true)
        DestroyCam(customCam, true)
        customCam = nil
    end

    cameraPosition = nil
    cameraTarget = nil
end

function RefreshCameraToHead()
    if not visible then return end
    EnsureCameraExists()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local forward = GetEntityForwardVector(playerPed)
    local headIndex = GetPedBoneIndex(playerPed, 31086)
    local base = playerCoords
    local zOffset = 0.4
    if headIndex ~= -1 then
        base = GetPedBoneCoords(playerPed, headIndex, 0.0, 0.0, 0.0)
    end
    cameraPosition = vector3(base.x + forward.x * cameraDistance, base.y + forward.y * cameraDistance, base.z + zOffset)
    cameraTarget = vector3(base.x, base.y, base.z + zOffset)
    SetCamCoord(customCam, cameraPosition.x, cameraPosition.y, cameraPosition.z)
    PointCamAtCoord(customCam, cameraTarget.x, cameraTarget.y, cameraTarget.z)
end

CreateThread(function()
    while true do
        if isCameraActive and customCam then
            if Config.PlayerPed.Animation.PlayAnimation then
                RequestAnimDict(Config.PlayerPed.Animation.dict)
                while not HasAnimDictLoaded(Config.PlayerPed.Animation.dict) do
                    Wait(100)
                end
            end
            Wait(0)
        else
            Wait(500)
        end
    end
    TriggerEvent('fb-creator:characterLoaded')
end)

RegisterNetEvent('fb-creator:characterLoaded')
AddEventHandler('fb-creator:characterLoaded', function()
    print('[fb-creator] Event fb-creator:characterLoaded received')
    if visible then
        local hairCount = GetNumberOfPedDrawableVariations(PlayerPedId(), 2)
        print('[fb-creator] Processing characterLoaded. Hair count: ' .. tostring(hairCount) .. ' isOpening: ' .. tostring(isOpening))
        
        if isOpening then
                     SendNUIMessage({
                        type = 'showMenu',
                        visible = visible,
                        permission = UserGroup,
                        group = UserGroup,
                        parents = {
                            fathers = Config.UI.Fathers,
                    mothers = Config.UI.Mothers,
                },
                apparence = {
                    hairs = hairCount,
                    beards = GetNumHeadOverlayValues(1),
                    eyeColor = 32,
                    eyeBrows = GetNumHeadOverlayValues(2),
                    poilsTorse = GetNumHeadOverlayValues(10),
                    imperfections = GetNumHeadOverlayValues(11),
                    rougealevremax = GetNumHeadOverlayValues(8)
                },
                Cloths = Config.UI.Cloths
            })
            SetNuiFocus(visible, visible)
            TriggerEvent('fb-creator:opened')
            isOpening = false
        else
            SendNUIMessage({
                type = 'updateDatas',
                apparence = {
                    hairs = hairCount,
                    beards = GetNumHeadOverlayValues(1),
                    eyeColor = 32,
                    eyeBrows = GetNumHeadOverlayValues(2),
                    poilsTorse = GetNumHeadOverlayValues(10),
                    imperfections = GetNumHeadOverlayValues(11),
                    rougealevremax = GetNumHeadOverlayValues(8)
                }
            })
        end
        PlayPlayerAnimation()
    end
end)

CreateThread(function()
    while true do
        if visible then
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 30, true)
            DisableControlAction(0, 31, true)
            DisableControlAction(0, 32, true)
            DisableControlAction(0, 33, true)
            DisableControlAction(0, 34, true)
            DisableControlAction(0, 35, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 47, true)
            DisableControlAction(0, 58, true)
            Wait(0)
        else
            Wait(250)
        end
    end
end)

function PlayPlayerAnimation()
    local playerPed = PlayerPedId()
    if Config.PlayerPed.Animation.PlayAnimation then
        RequestAnimDict(Config.PlayerPed.Animation.dict)
        while not HasAnimDictLoaded(Config.PlayerPed.Animation.dict) do
            Wait(100)
        end
        TaskPlayAnim(playerPed, Config.PlayerPed.Animation.dict, Config.PlayerPed.Animation.anim, 8.0, -8, -1, 1, 0,
            false, false, false)
    end
end

function ForceAnimation()
    local playerPed = PlayerPedId()
    if IsEntityPlayingAnim(playerPed, Config.PlayerPed.Animation.dict, Config.PlayerPed.Animation.anim, 3) then
        TaskPlayAnim(playerPed, Config.PlayerPed.Animation.dict, Config.PlayerPed.Animation.anim, 8.0, -8, -1, 1, 0,
            false, false, false)
    end
end

local CurrentIdentity = nil

local function IlleniumAvailable()
    local s = GetResourceState and GetResourceState('illenium-appearance') or 'missing'
    return s == 'started'
end

local function GetPedAppearanceIA(ped)
    local ok, res = pcall(function()
        return exports['illenium-appearance'] and exports['illenium-appearance'].getPedAppearance and exports['illenium-appearance']:getPedAppearance(ped)
    end)
    if not ok or type(res) ~= 'table' then
        ok, res = pcall(function()
            return exports['illenium-appearance'] and exports['illenium-appearance'].GetPedAppearance and exports['illenium-appearance']:GetPedAppearance(ped)
        end)
    end
    return (ok and type(res) == 'table') and res or nil
end

local function SetPedAppearanceIA(ped, appearance)
    if type(appearance) ~= 'table' then return false end
    local ok = pcall(function()
        if exports['illenium-appearance'] and exports['illenium-appearance'].setPedAppearance then
            exports['illenium-appearance']:setPedAppearance(ped, appearance)
        else
            exports['illenium-appearance']:SetPedAppearance(ped, appearance)
        end
    end)
    return ok
end

local function OpenCreator()
    visible = true
    isOpening = true
    TriggerServerEvent(GetCurrentResourceName() .. ':getPermissions')
    hasSelectedSex = false
    _G.hasValidatedCharacter = false
    CreateThread(function()
        while visible and not hasSelectedSex do
            SetNotificationTextEntry("STRING")
            AddTextComponentString("Sélectionné bien le sexe pour avoir accés à toutes les catégories.")
            DrawNotification(false, false)
            Wait(5000)
        end
    end)
    -- Désactiver toute caméra script en cours pour laisser le créator prendre la main
    RenderScriptCams(false, false, 0, true, true)
    -- Forcer la suppression des caméras de menus multichar pour éviter les décalages
    TriggerEvent('destroycam')
    TriggerEvent('player:loadCharacter', { sex = 0, skin = { pedModel = "mp_m_freemode_01" }, teleport = { x = Config.Utils.Coords.x, y = Config.Utils.Coords.y, z = Config.Utils.Coords.z, h = Config.Utils.Coords.w } })

    local ped = PlayerPedId()
    SetEntityCoords(ped, Config.Utils.Coords.x, Config.Utils.Coords.y, Config.Utils.Coords.z, false, false, false, false)
    SetEntityHeading(ped, Config.Utils.Coords.w)

    local playerPed = ped
    local playerCoords = GetEntityCoords(playerPed)
    local creationZone = vector3(Config.Utils.Coords.x, Config.Utils.Coords.y, Config.Utils.Coords.z)
    local distance = #(playerCoords - creationZone)
    if distance > 3 then
        SetEntityCoords(playerPed, creationZone.x, creationZone.y, creationZone.z, false, false, false, false)
        -- Utiliser le heading configuré, car vector3 n’a pas de 'w'
        SetEntityHeading(playerPed, Config.Utils.Coords.w)
    end

    -- Charger les collisions de la zone pour éviter que le ped soit "dans le vide"
    RequestCollisionAtCoord(Config.Utils.Coords.x, Config.Utils.Coords.y, Config.Utils.Coords.z)
    local attempts = 0
    while not HasCollisionLoadedAroundEntity(playerPed) and attempts < 50 do
        Wait(100)
        attempts = attempts + 1
        RequestCollisionAtCoord(Config.Utils.Coords.x, Config.Utils.Coords.y, Config.Utils.Coords.z)
    end

    -- Forcer la visibilité et l’ancrage au sol
    ResetEntityAlpha(playerPed)
    SetEntityVisible(playerPed, true, false)
    -- Défiger temporairement pour bien poser le ped, puis refiger
    FreezeEntityPosition(playerPed, false)
    SetEntityCollision(playerPed, true, true)
    SetEntityHasGravity(playerPed, true)
    PlaceObjectOnGroundProperly(playerPed)
    FreezeEntityPosition(playerPed, true)

    visible = true

    CreateCustomCam()
    RefreshCameraToHead()

    -- S'assurer que l'écran n'est pas noir à l'ouverture du créateur
    DoScreenFadeIn(600)


    DisableControlAction(0, 30, true) -- Mouvement
    DisableControlAction(0, 31, true) -- Mouvement
    DisableControlAction(0, 32, true) -- W
    DisableControlAction(0, 33, true) -- S
    DisableControlAction(0, 34, true) -- A
    DisableControlAction(0, 35, true) -- D

    PlayPlayerAnimation()

    if Config.Utils.Scaleforms.UseScaleForm then
        ShowCameraInstructions()
    end

    print('[fb-creator] OpenCreator - Waiting for characterLoaded to show menu')
end

RegisterNetEvent('fb-creator:openCreator')
AddEventHandler('fb-creator:openCreator', function()
    OpenCreator()
end)

RegisterNetEvent('fb-creator:openIdentity')
AddEventHandler('fb-creator:openIdentity', function()
    OpenIdentityForm()
end)

RegisterCommand('open-creator', function()
    OpenCreator()
end, false)


RegisterCommand('save-identity', function()
    if CurrentIdentity then
        print('[fb-creator] Commande save-identity: envoi CurrentIdentity')
        TriggerServerEvent(GetCurrentResourceName() .. ':saveIdentity', CurrentIdentity)
    else
        print('[fb-creator] Commande save-identity: aucune identité en mémoire')
    end
end, false)

local function CloseCreator()
    if not _G.hasValidatedCharacter then
        SetTimeout(400, function()
            TriggerServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
        end)
    end
    visible = false
    SendNUIMessage({ type = 'hideMenu' })
    SendNUIMessage({ action = 'hideMenu', data = { visible = false } })
    SetNuiFocus(false, false)
    SetTimeout(200, function()
        SetNuiFocus(false, false)
    end)
    DestroyCustomCam()
    HideCameraInstructions()
    local playerPed = PlayerPedId()
    ClearPedTasksImmediately(playerPed)
    FreezeEntityPosition(playerPed, false)
end

RegisterNUICallback('close', function(data, cb)
    CloseCreator()
    TriggerEvent('fb-creator:finished')
    cb('ok')
end)

RegisterNUICallback('closeMenu', function(data, cb)
    CloseCreator()
    TriggerEvent('fb-creator:finished')
    cb('ok')
end)

RegisterNUICallback('hide', function(data, cb)
    CloseCreator()
    TriggerEvent('fb-creator:finished')
    cb('ok')
end)

RegisterNUICallback('closeCreator', function(data, cb)
    CloseCreator()
    TriggerEvent('fb-creator:finished')
    cb('ok')
end)

local function HandleIdentityNUI(data, cb)
    print('[fb-creator] NUI Identity reçu: ' .. json.encode(data))
    -- Normalisation des clés envoyées par l'UI
    local fn = tostring(data.firstname or data.firstName or data.prenom or '')
    local ln = tostring(data.lastname or data.lastName or data.nom or '')
    local dobRaw = tostring(data.dateofbirth or data.dateOfBirth or data.birthdate or data.dob or '')
    local sexInput = data.sex or data.gender or data.sexe
    local heightRaw = data.height or data.size or data.taille

    -- Mettre à jour le modèle si le sexe change (accepte sex/gender)
    if sexInput ~= nil then
        local sexStr = tostring(sexInput):lower()
        local isMale = (sexStr == 'homme' or sexStr == 'male' or sexStr == 'm' or sexStr == '0')
        local pedModel = isMale and 'mp_m_freemode_01' or 'mp_f_freemode_01'
        local sexNum = isMale and 0 or 1
        print('[fb-creator] HandleIdentityNUI - Changing sex to: ' .. sexStr .. ' (Model: ' .. pedModel .. ')')
        TriggerEvent('player:loadCharacter', { sex = sexNum, skin = { pedModel = pedModel } })
    end

    -- Normalisation de la date (accepte YYYY-MM-DD ou DD/MM/YYYY)
    local dob = dobRaw
    if dob ~= '' and not dob:match('^%d%d%d%d%-%d%d%-%d%d$') then
        local d, m, y = dob:match('^(%d%d)/(%d%d)/(%d%d%d%d)$')
        if d and m and y then
            dob = ("%s-%s-%s"):format(y, m, d)
        end
    end

    -- Normalisation du sexe en 'm'/'f'
    local sexNorm = nil
    if sexInput ~= nil then
        local s = tostring(sexInput):lower()
        if s == 'femme' or s == 'female' or s == 'f' or s == '1' then
            sexNorm = 'f'
        else
            sexNorm = 'm'
        end
    elseif CurrentIdentity and CurrentIdentity.sex then
        sexNorm = CurrentIdentity.sex
    else
        -- Si pas de sexe dans l'input ni dans l'identité, on regarde le ped actuel
        -- C'est la source de vérité visuelle
        local model = GetEntityModel(PlayerPedId())
        if model == GetHashKey('mp_f_freemode_01') then
            sexNorm = 'f'
        else
            sexNorm = 'm'
        end
    end
    print('[fb-creator] HandleIdentityNUI - Sex resolved to: ' .. tostring(sexNorm))

    -- Conversion de la taille
    local h = tonumber(heightRaw or 170) or 170

    -- Stocker les informations d'identité si présentes
    if fn ~= '' or ln ~= '' or dob ~= '' or sexInput ~= nil or heightRaw ~= nil then
        CurrentIdentity = {
            firstname = (fn ~= '') and fn or (CurrentIdentity and CurrentIdentity.firstname or ''),
            lastname = (ln ~= '') and ln or (CurrentIdentity and CurrentIdentity.lastname or ''),
            dateofbirth = (dob ~= '') and dob or (CurrentIdentity and CurrentIdentity.dateofbirth or ''),
            sex = sexNorm,
            height = h,
        }
        TriggerServerEvent(GetCurrentResourceName() .. ':saveIdentity', CurrentIdentity)
    end
    cb('ok')
end

RegisterNUICallback('Identity', HandleIdentityNUI)
RegisterNUICallback('identity', HandleIdentityNUI)
RegisterNUICallback('saveIdentity', HandleIdentityNUI)
RegisterNUICallback('submitIdentity', HandleIdentityNUI)
RegisterNUICallback('validateIdentity', HandleIdentityNUI)
RegisterNUICallback('IdentityData', HandleIdentityNUI)
RegisterNUICallback('UpdateIdentity', HandleIdentityNUI)
RegisterNUICallback('identity:update', HandleIdentityNUI)

RegisterNUICallback('Clothes', function(data, cb)
    if data.cloth then
        local playerPed = PlayerPedId()
        for i, v in pairs(data.cloth) do
            if i == "pants" then
                if type(v) == 'number' and v >= 0 then
                    SetPedComponentVariation(playerPed, 4, v, 0, 0)
                end
            elseif i == "shoes" then
                if type(v) == 'number' and v >= 0 then
                    SetPedComponentVariation(playerPed, 6, v, 0, 0)
                end
            elseif i == "top" then
                if type(v) == 'number' and v >= 0 then
                    SetPedComponentVariation(playerPed, 8, v, 0, 0)
                end
            elseif i == "arms" then
                if type(v) == 'number' and v >= 0 then
                    SetPedComponentVariation(playerPed, 3, v, 0, 0)
                end
            elseif i == "torso" or i == "torse" then
                if type(v) == 'number' and v >= 0 then
                    SetPedComponentVariation(playerPed, 11, v, 0, 0)
                end
            end
        end
    end
    cb('ok')
end)

RegisterNUICallback('startCameraControl', function(data, cb)
    isCameraActive = true
    cb({})
end)

RegisterNUICallback('stopCameraControl', function(data, cb)
    isCameraActive = false
    cb({})
end)

RegisterNUICallback('updateCameraPosition', function(data, cb)
    if isCameraActive then
        local deltaX = data.deltaX
        local playerPed = PlayerPedId()

        if playerPed ~= 0 then
            local heading = GetEntityHeading(playerPed)
            SetEntityHeading(playerPed, heading + deltaX * 0.1)
        end
    end
    cb({})
end)

RegisterNUICallback('mouseWheel', function(data, cb)
    if isCameraActive then
        local zoomDirection = data.deltaY > 0 and 1 or -1

        UpdateCameraZoom(zoomDirection)
    end
    cb({})
end)

RegisterNetEvent('player:loadCharacter')
AddEventHandler('player:loadCharacter', function(characterData)
    local playerId = PlayerId()
    local model = GetHashKey(characterData.skin.pedModel)

    if not IsModelInCdimage(model) then
        print("Erreur: Modèle invalide - " .. characterData.skin.pedModel)
        return
    end

    FreezeEntityPosition(PlayerPedId(), true)

    local health = GetEntityHealth(PlayerPedId())
    local armor = GetPedArmour(PlayerPedId())
    local coords = GetEntityCoords(PlayerPedId())
    local heading = GetEntityHeading(PlayerPedId())
    if characterData.teleport then
        coords = vector3(characterData.teleport.x or coords.x, characterData.teleport.y or coords.y, characterData.teleport.z or coords.z)
        heading = characterData.teleport.h or heading
    end

    local cameraPosBackup = nil
    local cameraTargetBackup = nil
    if customCam and DoesCamExist(customCam) and cameraPosition and cameraTarget then
        cameraPosBackup = vector3(cameraPosition.x, cameraPosition.y, cameraPosition.z)
        cameraTargetBackup = vector3(cameraTarget.x, cameraTarget.y, cameraTarget.z)
    end

    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 5000 do
        Wait(100)
        timeout = timeout + 100
    end

    if not HasModelLoaded(model) then
        print("Erreur: Impossible de charger le modèle - " .. characterData.skin.pedModel)
        FreezeEntityPosition(PlayerPedId(), false)
        return
    end

    SetPlayerInvincible(playerId, true)

    SetPlayerModel(playerId, model)
    SetModelAsNoLongerNeeded(model)

    local playerPed = PlayerPedId()

    FreezeEntityPosition(playerPed, true)

    SetEntityCollision(playerPed, false, false)
    SetEntityHasGravity(playerPed, false)

    SetEntityCoordsNoOffset(playerPed, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(playerPed, heading)
    SetEntityHealth(playerPed, health)
    SetPedArmour(playerPed, armor)

    SetPedDefaultComponentVariation(playerPed)
    ClearPedDecorations(playerPed)
    ClearAllPedProps(playerPed)

    local sex = GetEntityArchetypeName(PlayerPedId()) == "mp_m_freemode_01" and "male" or "female"
    SetPedComponentVariation(playerPed, 3, Config.PlayerPed.ClothsSpawn[sex].arms, 0, 0)
    SetPedComponentVariation(playerPed, 11, Config.PlayerPed.ClothsSpawn[sex].torse, 0, 0)
    SetPedComponentVariation(playerPed, 4, Config.PlayerPed.ClothsSpawn[sex].pants, 0, 0)
    SetPedComponentVariation(playerPed, 5, Config.PlayerPed.ClothsSpawn[sex].hands, 0, 0)
    SetPedComponentVariation(playerPed, 6, Config.PlayerPed.ClothsSpawn[sex].shoes, 0, 0)
    SetPedComponentVariation(playerPed, 8, Config.PlayerPed.ClothsSpawn[sex].accessories, 0, 0)
    
    local hairVal = Config.PlayerPed.ClothsSpawn[sex].hair
    if hairVal == -1 then hairVal = 0 end
    SetPedComponentVariation(playerPed, 2, hairVal, 0, 0)

    NetworkSetEntityInvisibleToNetwork(playerPed, false)
    SetEntityVisible(playerPed, true)
    SetEntityAlpha(playerPed, 255, false)

    Wait(500)

    SetEntityCollision(playerPed, true, true)
    TriggerEvent('fb-creator:characterLoaded')
    SetEntityHasGravity(playerPed, true)
    SetPlayerInvincible(playerId, false)

    if visible then
        if cameraPosBackup and cameraTargetBackup then
            cameraPosition = cameraPosBackup
            cameraTarget = cameraTargetBackup
            if not customCam or not DoesCamExist(customCam) then
                customCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
                SetCamActive(customCam, true)
                RenderScriptCams(true, true, 500, true, true)
            end
            SetCamCoord(customCam, cameraPosition.x, cameraPosition.y, cameraPosition.z)
            PointCamAtCoord(customCam, cameraTarget.x, cameraTarget.y, cameraTarget.z)
        else
            CreateCustomCam()
        end
    end
end)

function EnsureCameraExists()
    if not DoesCamExist(customCam) then
        customCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
        SetCamActive(customCam, true)
        RenderScriptCams(true, false, 1, true, true)
    end
end

local heritage = {
    faces = {
        sliderValue = 50,
        fatherIndex = 0,
        motherIndex = 0
    },
    skin = {
        sliderValue = 50,
        fatherIndex = 0,
        motherIndex = 0
    },
    currentOption = "faces"
}

local lastAppliedFaces = nil
local lastAppliedSkin = nil
local playerPed = nil

local function areTablesEqual(t1, t2)
    if t1 == nil or t2 == nil then return false end
    for k, v in pairs(t1) do
        if t2[k] ~= v then return false end
    end
    for k, v in pairs(t2) do
        if t1[k] ~= v then return false end
    end
    return true
end

local function GetPlayerPed()
    if not playerPed or not DoesEntityExist(playerPed) then
        playerPed = PlayerPedId()
    end
    return playerPed
end

RegisterNUICallback("updateHeritageData", function(data, cb)
    if data.type == "faces" then
        if data.action == "reset" then
            heritage.faces.sliderValue = 50
            heritage.faces.fatherIndex = 0
            heritage.faces.motherIndex = 0
        else
            heritage.faces.sliderValue = data.sliderValue or heritage.faces.sliderValue
            if data.updatedParent == "father" then
                heritage.faces.fatherIndex = data.updatedIndex or heritage.faces.fatherIndex
            elseif data.updatedParent == "mother" then
                heritage.faces.motherIndex = data.updatedIndex or heritage.faces.motherIndex
            else
                heritage.faces.fatherIndex = data.fatherIndex or heritage.faces.fatherIndex
                heritage.faces.motherIndex = data.motherIndex or heritage.faces.motherIndex
            end
        end
        ApplyHeritageToPed()
    elseif data.type == "skin" then
        if data.action == "reset" then
            heritage.skin.sliderValue = 50
            heritage.skin.fatherIndex = 0
            heritage.skin.motherIndex = 0
        else
            heritage.skin.sliderValue = data.sliderValue or heritage.skin.sliderValue
            if data.updatedParent == "father" then
                heritage.skin.fatherIndex = data.updatedIndex or heritage.skin.fatherIndex
            elseif data.updatedParent == "mother" then
                heritage.skin.motherIndex = data.updatedIndex or heritage.skin.motherIndex
            else
                heritage.skin.fatherIndex = data.fatherIndex or heritage.skin.fatherIndex
                heritage.skin.motherIndex = data.motherIndex or heritage.skin.motherIndex
            end
        end
        ApplyHeritageToPed()
    elseif data.type == "optionChange" then
        heritage.currentOption = data.selectedOption
    end
    cb({ status = "success" })
end)

local function RefreshPedHeadBlend(ped)
    if not DoesEntityExist(ped) then return end

    local faceMixValue = heritage.faces.sliderValue / 100
    local skinMixValue = heritage.skin.sliderValue / 100

    if IsPedHuman(ped) then
        if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") or GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
            local isFemale = GetEntityModel(ped) == GetHashKey("mp_f_freemode_01")
            
            -- Father face: male faces (0-20) for male ped, female faces (21-45) for female ped
            local fatherFaceIndex = heritage.faces.fatherIndex
            if isFemale and fatherFaceIndex >= 0 and fatherFaceIndex <= 20 then
                fatherFaceIndex = fatherFaceIndex + 21  -- Use female faces for female character
            end
            
            -- Mother face: ALWAYS use female faces (21-45) for both male and female peds
            local motherFaceIndex = heritage.faces.motherIndex
            if motherFaceIndex >= 0 and motherFaceIndex <= 20 then
                motherFaceIndex = motherFaceIndex + 21  -- Mother always uses female face range
            end
            
            -- Father skin: male skin (0-20) for male ped, female skin (21-45) for female ped
            local fatherSkinIndex = heritage.skin.fatherIndex
            if isFemale and fatherSkinIndex >= 0 and fatherSkinIndex <= 20 then
                fatherSkinIndex = fatherSkinIndex + 21  -- Use female skin for female character
            end
            
            -- Mother skin: ALWAYS use female skin (21-45) for both male and female peds
            local motherSkinIndex = heritage.skin.motherIndex
            if motherSkinIndex >= 0 and motherSkinIndex <= 20 then
                motherSkinIndex = motherSkinIndex + 21  -- Mother always uses female skin range
            end
            
            SetPedHeadBlendData(
                ped,
                fatherFaceIndex,
                motherFaceIndex,
                0,
                fatherSkinIndex,
                motherSkinIndex,
                0,
                faceMixValue,
                skinMixValue,
                0.0,
                true
            )
            UpdatePedHeadBlendData(ped, faceMixValue, skinMixValue, 0.0)
        else
            Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x84D6, heritage.faces.fatherIndex / 100.0)
            Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x3303, heritage.faces.motherIndex / 100.0)
            Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x2FF9, faceMixValue)
            Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0xED30, heritage.skin.fatherIndex / 100.0)
            Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x3304, heritage.skin.motherIndex / 100.0)
            Citizen.InvokeNative(0x5653AB26C82938CF, ped, 0x2FFa, skinMixValue)
            Citizen.InvokeNative(0xCC8CA3E88256E58F, ped, 0, 1, 1, 1, false)
        end
    end
end

function ApplyHeritageToPed()
    local ped = GetPlayerPed()
    if not areTablesEqual(heritage.faces, lastAppliedFaces) or not areTablesEqual(heritage.skin, lastAppliedSkin) then
        lastAppliedFaces = table.clone(heritage.faces)
        lastAppliedSkin = table.clone(heritage.skin)
        
        RefreshPedHeadBlend(ped)

        TriggerEvent("heritage:appearanceUpdated", {
            faces = heritage.faces,
            skin = heritage.skin
        })
    end
end

function table.clone(org)
    local copy
    if type(org) == 'table' then
        copy = {}
        for k, v in pairs(org) do
            copy[k] = table.clone(v)
        end
    else
        copy = org
    end
    return copy
end

exports("GetHeritageData", GetHeritageData)
exports("SetHeritageData", SetHeritageData)
exports("ApplyHeritageToPed", ApplyHeritageToPed)

RegisterNetEvent("heritage:saveCharacter")
AddEventHandler("heritage:saveCharacter", function()
    TriggerServerEvent("heritage:saveCharacterData", heritage)
end)

RegisterCommand("saveheritage", function()
    TriggerEvent("heritage:saveCharacter")
end, false)

RegisterCommand("resetheritage", function()
    heritage.faces = {
        sliderValue = 50,
        fatherIndex = 0,
        motherIndex = 0
    }
    heritage.skin = {
        sliderValue = 50,
        fatherIndex = 0,
        motherIndex = 0
    }
    ApplyHeritageToPed()
end, false)


local eyeData = {
    height = 0,
    openness = 0,
    eyeBrowsOpacity = 1.0
}

function ApplyEyeDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        RefreshPedHeadBlend(ped)

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 11, eyeData.openness / 100)

        -- SetPedComponentVariation(ped, 2, 0, 0, 0)
        -- Wait(100)
        -- SetPedComponentVariation(ped, 2, GetPedDrawableVariation(ped, 2), GetPedTextureVariation(ped, 2),
        --     GetPedPaletteVariation(ped, 2))

        UpdatePedHeadBlendData(ped, heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0)
    end
end

function UpdateEyeData(data)
    if data.height ~= nil then
        eyeData.height = data.height
    end
    if data.openness ~= nil then
        eyeData.openness = data.openness
    end
    ApplyEyeDataToPed()
end

function ResetEyeData()
    eyeData = {
        height = 0,
        openness = 0,
        eyeBrowsOpacity = 1.0
    }
    ApplyEyeDataToPed()
end

local function HandleUpdateEyeData(data, cb)
    if data.height ~= nil then eyeData.height = data.height end
    if data.openness ~= nil then eyeData.openness = data.openness end
    ApplyEyeDataToPed()
    local eyeColorVal = data.eyeColor or data.eye_color or data.colorIndex or data.color
    if eyeColorVal ~= nil then
        local c = tonumber(eyeColorVal) or 0
        if c < 0 then c = 0 end
        if c > 31 then c = 31 end
        SetPedEyeColor(PlayerPedId(), c)
    end
    local opacityVal = data.eyeBrowsOpacity or data.opacity
    if opacityVal ~= nil then
        eyeData.eyeBrowsOpacity = (tonumber(opacityVal) or 100) / 100
        SetPedHeadOverlay(PlayerPedId(), 2, GetPedHeadOverlayValue(PlayerPedId(), 2), eyeData.eyeBrowsOpacity)
    end
    local eyeBrowsVal = data.eyeBrows or data.eyebrows or data.brows
    if eyeBrowsVal ~= nil then
        local max = GetNumHeadOverlayValues(2) - 1
        local idx = tonumber(eyeBrowsVal) or 0
        if idx < 0 then idx = 0 end
        if max >= 0 and idx > max then idx = max end
        SetPedHeadOverlay(PlayerPedId(), 2, idx, eyeData.eyeBrowsOpacity)
    end
    local colorVal = data.eyeBrowsColor or data.eyebrowsColor or data.color
    if colorVal ~= nil then
        local col = tonumber(colorVal) or 0
        if col < 0 then col = 0 end
        if col > 63 then col = 63 end
        RefreshPedHeadBlend(PlayerPedId())
        SetPedHeadOverlayColor(PlayerPedId(), 2, 1, col, col)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
        eyebrowsColorIndex = col
    end
    cb({ status = "success" })
end

RegisterNUICallback('updateEyeData', HandleUpdateEyeData)
RegisterNUICallback('UpdateEyeData', HandleUpdateEyeData)
RegisterNUICallback('updateEyeColor', HandleUpdateEyeData)
RegisterNUICallback('updateEyesData', HandleUpdateEyeData)

RegisterNUICallback('resetEyeData', function(data, cb)
    ResetEyeData()
    cb({ status = "success" })
end)

local noseData = {
    noseWidth = 0,
    noseLength = 0,
    noseRotation = 0,
    noseHeight = 0,
    noseBase = 0,
    noseBridge = 0
}

function ApplyNoseDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        RefreshPedHeadBlend(ped)

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 0, noseData.noseWidth / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 2, noseData.noseLength / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 3, noseData.noseRotation / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 1, noseData.noseHeight / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 4, noseData.noseBase / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 5, noseData.noseBridge / 100)


        -- SetPedComponentVariation(ped, 2, 0, 0, 0)
        -- Wait(100)
        -- SetPedComponentVariation(ped, 2, GetPedDrawableVariation(ped, 2), GetPedTextureVariation(ped, 2),
        --     GetPedPaletteVariation(ped, 2))

        UpdatePedHeadBlendData(ped, heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0)
    end
end

function UpdateNoseData(data)
    if data.noseWidth ~= nil then
        noseData.noseWidth = data.noseWidth
    end
    if data.noseLength ~= nil then
        noseData.noseLength = data.noseLength
    end
    if data.noseRotation ~= nil then
        noseData.noseRotation = data.noseRotation
    end
    if data.noseHeight ~= nil then
        noseData.noseHeight = data.noseHeight
    end
    if data.noseBase ~= nil then
        noseData.noseBase = data.noseBase
    end
    if data.noseBridge ~= nil then
        noseData.noseBridge = data.noseBridge
    end
    ApplyNoseDataToPed()
end

function ResetNoseData()
    noseData = {
        noseWidth = 0,
        noseLength = 0,
        noseRotation = 0,
        noseHeight = 0,
        noseBase = 0,
        noseBridge = 0
    }
    ApplyNoseDataToPed()
end

RegisterNUICallback('updateNoseData', function(data, cb)
    UpdateNoseData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetNoseData', function(data, cb)
    ResetNoseData()
    cb({ status = "success" })
end)


local cheekData = {
    cheekBones = 0
}

function ApplyCheekDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        RefreshPedHeadBlend(ped)

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 9, cheekData.cheekBones / 100)
        -- SetPedComponentVariation(ped, 2, 0, 0, 0)
        -- Wait(100)
        -- SetPedComponentVariation(ped, 2, GetPedDrawableVariation(ped, 2), GetPedTextureVariation(ped, 2),
        --     GetPedPaletteVariation(ped, 2))
        UpdatePedHeadBlendData(ped, heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0)
    end
end

function UpdateCheekData(data)
    if data.cheekBones ~= nil then
        cheekData.cheekBones = data.cheekBones
    end
    ApplyCheekDataToPed()
end

function ResetCheekData()
    cheekData = {
        cheekBones = 0
    }
    ApplyCheekDataToPed()
end

RegisterNUICallback('updateCheekData', function(data, cb)
    UpdateCheekData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetCheekData', function(data, cb)
    ResetCheekData()
    cb({ status = "success" })
end)



local mouthData = {
    lipThickness = 0,
    lipWidth = 0,
    lipHeight = 0
}

function ApplyMouthDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        RefreshPedHeadBlend(ped)

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 12, mouthData.lipThickness / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 13, mouthData.lipWidth / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 14, mouthData.lipHeight / 100)

        UpdatePedHeadBlendData(ped, heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0)
    end
end

function UpdateMouthData(data)
    if data.lipThickness ~= nil then
        mouthData.lipThickness = data.lipThickness
    end
    if data.lipWidth ~= nil then
        mouthData.lipWidth = data.lipWidth
    end
    if data.lipHeight ~= nil then
        mouthData.lipHeight = data.lipHeight
    end
    ApplyMouthDataToPed()
end

function ResetMouthData()
    mouthData = {
        lipThickness = 0,
        lipWidth = 0,
        lipHeight = 0
    }
    ApplyMouthDataToPed()
end

RegisterNUICallback('updateMouthData', function(data, cb)
    UpdateMouthData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetMouthData', function(data, cb)
    ResetMouthData()
    cb({ status = "success" })
end)


local chinData = {
    chinLength = 0,
    chinWidth = 0,
    chinHeight = 0,
    chinDepth = 0
}

function ApplyChinDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        RefreshPedHeadBlend(ped)

        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 15, chinData.chinLength / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 16, chinData.chinWidth / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 17, chinData.chinHeight / 100)
        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 18, chinData.chinDepth / 100)


        UpdatePedHeadBlendData(ped, heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0)
    end
end

function UpdateChinData(data)
    if data.chinLength ~= nil then
        chinData.chinLength = data.chinLength
    end
    if data.chinWidth ~= nil then
        chinData.chinWidth = data.chinWidth
    end
    if data.chinHeight ~= nil then
        chinData.chinHeight = data.chinHeight
    end
    if data.chinDepth ~= nil then
        chinData.chinDepth = data.chinDepth
    end
    ApplyChinDataToPed()
end

function ResetChinData()
    chinData = {
        chinLength = 0,
        chinWidth = 0,
        chinHeight = 0,
        chinDepth = 0
    }
    ApplyChinDataToPed()
end

RegisterNUICallback('updateChinData', function(data, cb)
    UpdateChinData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetChinData', function(data, cb)
    ResetChinData()
    cb({ status = "success" })
end)


local neckData = {
    neckThickness = 0
}

function ApplyNeckDataToPed()
    local ped = PlayerPedId()
    if DoesEntityExist(ped) then
        RefreshPedHeadBlend(ped)


        Citizen.InvokeNative(0x71A5C1DBA060049E, ped, 19, neckData.neckThickness / 100)

        UpdatePedHeadBlendData(ped, heritage.faces.sliderValue / 100, heritage.skin.sliderValue / 100, 0.0)
    end
end

function UpdateNeckData(data)
    if data.neckThickness ~= nil then
        neckData.neckThickness = data.neckThickness
    end
    ApplyNeckDataToPed()
end

function ResetNeckData()
    neckData = {
        neckThickness = 0
    }
    ApplyNeckDataToPed()
end

RegisterNUICallback('updateNeckData', function(data, cb)
    UpdateNeckData(data)
    cb({ status = "success" })
end)

RegisterNUICallback('resetNeckData', function(data, cb)
    ResetNeckData()
    cb({ status = "success" })
end)

RegisterNUICallback("updateHairData", function(data, cb)
    if data.hair then
        SetPedComponentVariation(PlayerPedId(), 2, data.hair, 0, 0)
    end

    SetPedHairColor(PlayerPedId(), data.primaryColor, data.secondaryColor or 0)

    -- if data.secondaryColor then

    -- end

    cb({ status = "success" })
end)

local opacityData = {
    opacity = 1.0
}

local beardColorIndex = nil
local eyebrowsColorIndex = nil

RegisterNUICallback("updateBeardData", function(data, cb)
    RefreshPedHeadBlend(PlayerPedId())

    if data.opacity then
        opacityData.opacity = data.opacity / 100

        print("Opacity: " .. opacityData.opacity)

        SetPedHeadOverlay(PlayerPedId(), 1, GetPedHeadOverlayValue(PlayerPedId(), 1), opacityData.opacity)
    end

    if data.beard then
        SetPedHeadOverlay(PlayerPedId(), 1, data.beard, opacityData.opacity)
    end

    -- SetPedHairColor(PlayerPedId(), data.primaryColor, data.secondaryColor or 0)

    if data.color then
        SetPedHeadOverlayColor(PlayerPedId(), 1, 1, data.color, data.color)
        beardColorIndex = data.color
    end

    cb({ status = "success" })
end)

 

local poilsTorseData = {
    Torseopacity = 1.0,
    ImperfectionsOpacity = 1.0,
    RougeALevreOpacity = 1.0
}

RegisterNUICallback("updatePilosite", function(data, cb)
    if data.pilosite then
        RefreshPedHeadBlend(PlayerPedId())
        SetPedHeadOverlay(PlayerPedId(), 10, data.pilosite, poilsTorseData.Torseopacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.pilositeOpacity then
        RefreshPedHeadBlend(PlayerPedId())
        poilsTorseData.Torseopacity = data.pilositeOpacity / 100
        SetPedHeadOverlay(PlayerPedId(), 10, GetPedHeadOverlayValue(PlayerPedId(), 10), poilsTorseData.Torseopacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.pilositeColorIndex then
        RefreshPedHeadBlend(PlayerPedId())
        SetPedHeadOverlayColor(PlayerPedId(), 10, 1, data.pilositeColorIndex, data.pilositeColorIndex)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.imperfection then
        RefreshPedHeadBlend(PlayerPedId())
        SetPedHeadOverlay(PlayerPedId(), 11, data.imperfection, poilsTorseData.ImperfectionsOpacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.imperfectionOpacity then
        RefreshPedHeadBlend(PlayerPedId())
        poilsTorseData.ImperfectionsOpacity = data.imperfectionOpacity / 100
        SetPedHeadOverlay(PlayerPedId(), 11, GetPedHeadOverlayValue(PlayerPedId(), 11),
            poilsTorseData.ImperfectionsOpacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    cb({ status = "success" })
end)

RegisterNuiCallback("updateMaquillage", function(data, cb)
    if data.rougealevre then
        RefreshPedHeadBlend(PlayerPedId())
        SetPedHeadOverlay(PlayerPedId(), 8, data.rougealevre, poilsTorseData.RougeALevreOpacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.rougealevreOpacity then
        RefreshPedHeadBlend(PlayerPedId())
        poilsTorseData.RougeALevreOpacity = data.rougealevreOpacity / 100
        SetPedHeadOverlay(PlayerPedId(), 8, GetPedHeadOverlayValue(PlayerPedId(), 8), poilsTorseData.RougeALevreOpacity)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    if data.rougealevreColorPrimary then
        RefreshPedHeadBlend(PlayerPedId())
        SetPedHeadOverlayColor(PlayerPedId(), 8, 1, data.rougealevreColorPrimary, data.rougealevreColorPrimary)
        UpdatePedHeadBlendData(
            PlayerPedId(),
            heritage.faces.sliderValue / 100,
            heritage.skin.sliderValue / 100,
            0.0
        )
    end

    cb({ status = "success" })
end)


-- Fonction utilitaire pour valider et enregistrer le personnage
local function HandleCharacterValidation(data, cb)
    print('[fb-creator] ValidateCharacter reçu: ' .. json.encode(data))
    local playerPed = PlayerPedId()
    local skin = {}

    local model = GetEntityModel(playerPed)
    skin.sex = (model == GetHashKey('mp_m_freemode_01')) and 0 or 1

    skin.mom_skin = heritage.skin.motherIndex or 0
    skin.dad_skin = heritage.skin.fatherIndex or 0

    skin.mom_face = heritage.faces.motherIndex or 0
    skin.dad_face = heritage.faces.fatherIndex or 0

    skin.face_md_weight = heritage.faces.sliderValue or 0.0
    skin.skin_md_weight = heritage.skin.sliderValue or 0.0

    skin.eye_color = GetPedEyeColor(playerPed)

    for i = 0, 19 do
        skin['face_' .. i] = GetPedFaceFeature(playerPed, i)
    end

    skin.hair_1 = GetPedDrawableVariation(playerPed, 2)
    skin.hair_2 = GetPedTextureVariation(playerPed, 2)
    local hairColor1, hairColor2 = GetPedHairColor(playerPed)
    skin.hair_color_1 = hairColor1
    skin.hair_color_2 = hairColor2
    skin.eyebrows_1 = GetPedHeadOverlayValue(playerPed, 2)
    skin.eyebrows_2 = math.floor(((eyeData and eyeData.eyeBrowsOpacity) or 1.0) * 10 + 0.5)
    skin.eyebrows_3 = eyebrowsColorIndex ~= nil and eyebrowsColorIndex or hairColor1
    skin.eyebrows_4 = eyebrowsColorIndex ~= nil and eyebrowsColorIndex or hairColor2

    skin.beard_1 = GetPedHeadOverlayValue(playerPed, 1)
    skin.beard_2 = math.floor(((opacityData and opacityData.opacity) or 1.0) * 10 + 0.5)
    skin.beard_3 = beardColorIndex ~= nil and beardColorIndex or hairColor1
    skin.beard_4 = beardColorIndex ~= nil and beardColorIndex or hairColor2

    skin.tshirt_1 = GetPedDrawableVariation(playerPed, 8)
    skin.tshirt_2 = GetPedTextureVariation(playerPed, 8)
    skin.torso_1  = GetPedDrawableVariation(playerPed, 11)
    skin.torso_2  = GetPedTextureVariation(playerPed, 11)
    skin.decals_1 = GetPedDrawableVariation(playerPed, 10)
    skin.decals_2 = GetPedTextureVariation(playerPed, 10)
    skin.arms     = GetPedDrawableVariation(playerPed, 3)
    skin.pants_1  = GetPedDrawableVariation(playerPed, 4)
    skin.pants_2  = GetPedTextureVariation(playerPed, 4)
    skin.shoes_1  = GetPedDrawableVariation(playerPed, 6)
    skin.shoes_2  = GetPedTextureVariation(playerPed, 6)
    skin.mask_1   = GetPedDrawableVariation(playerPed, 1)
    skin.mask_2   = GetPedTextureVariation(playerPed, 1)
    skin.bproof_1 = GetPedDrawableVariation(playerPed, 9)
    skin.bproof_2 = GetPedTextureVariation(playerPed, 9)
    skin.chain_1  = GetPedDrawableVariation(playerPed, 7)
    skin.chain_2  = GetPedTextureVariation(playerPed, 7)

    skin.helmet_1 = GetPedPropIndex(playerPed, 0)
    skin.helmet_2 = GetPedPropTextureIndex(playerPed, 0)
    skin.glasses_1 = GetPedPropIndex(playerPed, 1)
    skin.glasses_2 = GetPedPropTextureIndex(playerPed, 1)
    skin.watches_1 = GetPedPropIndex(playerPed, 6)
    skin.watches_2 = GetPedPropTextureIndex(playerPed, 6)
    skin.bracelets_1 = GetPedPropIndex(playerPed, 7)
    skin.bracelets_2 = GetPedPropTextureIndex(playerPed, 7)

    local function saveIdentityIfProvided()
        print('[fb-creator] Tentative sauvegarde identité depuis ValidateCharacter')
        local identityPayload = nil
        if type(data) == 'table' then
            local fn = tostring(data.firstname or data.firstName or data.prenom or '')
            local ln = tostring(data.lastname or data.lastName or data.nom or '')
            local dobRaw = tostring(data.dateofbirth or data.dateOfBirth or data.birthdate or data.dob or '')
            local sexInput = data.sex or data.gender or data.sexe
            local heightRaw = data.height or data.size or data.taille
            local dob = dobRaw
            if dob ~= '' and not dob:match('^%d%d%d%d%-%d%d%-%d%d$') then
                local d, m, y = dob:match('^(%d%d)/(%d%d)/(%d%d%d%d)$')
                if d and m and y then dob = ("%s-%s-%s"):format(y, m, d) end
            end
            local sexNorm = nil
            if sexInput ~= nil then
                local s = tostring(sexInput):lower()
                sexNorm = (s == 'femme' or s == 'female' or s == 'f' or s == '1') and 'f' or 'm'
            end
            print('[fb-creator] saveIdentityIfProvided - Resolved sex input: ' .. tostring(sexNorm))
            local h = tonumber(heightRaw)
            
            -- Ne créer le payload que si des données explicites sont fournies
            -- (On évite de créer un payload vide qui écraserait les données existantes)
            if (fn ~= '' or ln ~= '' or dob ~= '' or sexNorm ~= nil or h) then
                if sexNorm == nil then
                    -- Fallback au sexe du skin seulement si on a d'autres données d'identité à sauvegarder
                    sexNorm = (skin.sex == 1) and 'f' or 'm'
                end
                
                identityPayload = {
                    firstname = fn,
                    lastname = ln,
                    dateofbirth = dob,
                    sex = sexNorm,
                    height = h or 170,
                }
            end
        end
        if identityPayload then
            print('[fb-creator] Envoi identité depuis payload ValidateCharacter')
            TriggerServerEvent(GetCurrentResourceName() .. ':saveIdentity', identityPayload)
        elseif CurrentIdentity then
            print('[fb-creator] Envoi identité depuis CurrentIdentity')
            TriggerServerEvent(GetCurrentResourceName() .. ':saveIdentity', CurrentIdentity)
        end
    end

    saveIdentityIfProvided()

    local saved = false
    local function doSave(toSave)
        if saved then return end
        saved = true
        _G.hasValidatedCharacter = true
        TriggerServerEvent(GetCurrentResourceName() .. ':saveCharacterData', toSave)
        TriggerEvent("Kazuya:client:BuyClothes")
        
        CloseCreator()
        TriggerEvent('fb-creator:finished')
        CurrentIdentity = nil
    end

    local function mergePedIntoSkin(base)
        local s = base or {}
        s.sex = skin.sex
        s.mom_skin = skin.mom_skin
        s.dad_skin = skin.dad_skin
        s.mom_face = skin.mom_face
        s.dad_face = skin.dad_face
        s.face_md_weight = skin.face_md_weight
        s.skin_md_weight = skin.skin_md_weight
        s.eye_color = skin.eye_color
        s.hair_1 = skin.hair_1
        s.hair_2 = skin.hair_2
        s.hair_color_1 = skin.hair_color_1
        s.hair_color_2 = skin.hair_color_2
        s.tshirt_1 = skin.tshirt_1
        s.tshirt_2 = skin.tshirt_2
        s.torso_1 = skin.torso_1
        s.torso_2 = skin.torso_2
        s.decals_1 = skin.decals_1
        s.decals_2 = skin.decals_2
        s.arms = skin.arms
        s.pants_1 = skin.pants_1
        s.pants_2 = skin.pants_2
        s.shoes_1 = skin.shoes_1
        s.shoes_2 = skin.shoes_2
        s.mask_1 = skin.mask_1
        s.mask_2 = skin.mask_2
        s.bproof_1 = skin.bproof_1
        s.bproof_2 = skin.bproof_2
        s.chain_1 = skin.chain_1
        s.chain_2 = skin.chain_2
        s.helmet_1 = skin.helmet_1
        s.helmet_2 = skin.helmet_2
        s.glasses_1 = skin.glasses_1
        s.glasses_2 = skin.glasses_2
        s.watches_1 = skin.watches_1
        s.watches_2 = skin.watches_2
        s.bracelets_1 = skin.bracelets_1
        s.bracelets_2 = skin.bracelets_2
        return s
    end

    local iaState = GetResourceState and GetResourceState('illenium-appearance') or 'missing'
    if iaState == 'started' then
        local appearance = GetPedAppearanceIA(playerPed)
        if type(appearance) == 'table' then
            local model = GetEntityModel(playerPed)
            if model == GetHashKey('mp_m_freemode_01') then
                appearance.model = 'mp_m_freemode_01'
            elseif model == GetHashKey('mp_f_freemode_01') then
                appearance.model = 'mp_f_freemode_01'
            end
            doSave(appearance)
        else
            local merged = mergePedIntoSkin({})
            doSave(merged)
        end
    else
        local scState = GetResourceState and GetResourceState('skinchanger') or 'missing'
        if scState == 'started' then
            TriggerEvent('skinchanger:getSkin', function(currentSkin)
                local merged = mergePedIntoSkin(type(currentSkin) == 'table' and currentSkin or {})
                doSave(merged)
            end)
            SetTimeout(1000, function()
                if not saved then
                    local merged = mergePedIntoSkin({})
                    doSave(merged)
                end
            end)
        else
            local merged = mergePedIntoSkin({})
            doSave(merged)
        end
    end

    if cb then cb({ status = "success" }) end
end

RegisterNUICallback("ValidateCharacter", HandleCharacterValidation)
-- Alias supplémentaires pour robustesse côté UI
RegisterNUICallback("Validate", HandleCharacterValidation)
RegisterNUICallback("validateCharacter", HandleCharacterValidation)
RegisterNUICallback("validate", HandleCharacterValidation)
RegisterNUICallback("submit", HandleCharacterValidation)
RegisterNUICallback("save", HandleCharacterValidation)
RegisterNUICallback("finish", HandleCharacterValidation)
RegisterNUICallback("Finish", HandleCharacterValidation)
RegisterNUICallback("confirm", HandleCharacterValidation)
RegisterNUICallback("Confirm", HandleCharacterValidation)

function GetCurrentSkin()
    return _G.characterSkinData or {}
end

RegisterCommand("getSkinData", function()
    local skinData = GetCurrentSkin()
    print(json.encode(skinData))
end, false)

RegisterCommand("refresh-ped", function()
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    RequestCollisionAtCoord(pos.x, pos.y, pos.z)
    local tries = 0
    while not HasCollisionLoadedAroundEntity(ped) and tries < 40 do
        Wait(50)
        tries = tries + 1
        RequestCollisionAtCoord(pos.x, pos.y, pos.z)
    end
    NetworkResurrectLocalPlayer(pos.x, pos.y, pos.z, heading, true, true)
    ResetEntityAlpha(ped)
    SetEntityVisible(ped, true, false)
    SetEntityAlpha(ped, 255, false)
    SetEntityCollision(ped, true, true)
    SetEntityHasGravity(ped, true)
    PlaceObjectOnGroundProperly(ped)
    PlayPlayerAnimation()
end, false)

RegisterCommand("fixped", function()
    ExecuteCommand('refresh-ped')
end, false)

RegisterCommand("refresh-camera", function()
    RefreshCameraToHead()
end, false)

RegisterCommand("fixcam", function()
    ExecuteCommand('refresh-camera')
end, false)

AddEventHandler('fb-creator:opened', function()
    if pedCheckActive then return end
    pedCheckActive = true
    RefreshCameraToHead()
    SetTimeout(200, function()
        RefreshCameraToHead()
    end)
    Citizen.CreateThread(function()
        while visible do
            local ped = PlayerPedId()
            local pos = GetEntityCoords(ped)
            local missing = (not DoesEntityExist(ped)) or IsEntityDead(ped) or not IsEntityVisible(ped) or (GetEntityAlpha(ped) < 255)
            RequestCollisionAtCoord(pos.x, pos.y, pos.z)
            if not HasCollisionLoadedAroundEntity(ped) then
                missing = true
            end
            if missing then
                ExecuteCommand('refresh-ped')
                SetTimeout(150, function()
                    RefreshCameraToHead()
                end)
            end
            RefreshCameraToHead()
            Wait(2000)
        end
        pedCheckActive = false
    end)
end)

AddEventHandler('fb-creator:finished', function()
    pedCheckActive = false
end)

-- AddEventHandler('playerSpawned', function()
--     TriggerServerEvent(GetCurrentResourceName() .. ":loadCharacter")
-- end)

RegisterNetEvent(GetCurrentResourceName() .. ':loadCharacter')
AddEventHandler(GetCurrentResourceName() .. ':loadCharacter', function(characterData)
    -- Charger directement le skin sauvegardé via skinchanger
    -- Évite le fallback Trevor (player_zero) qui apparaissait côté client
    if type(characterData) ~= 'table' then
        print('[fb-creator] loadCharacter appelé sans données de skin valides')
        return
    end

    ApplySkinToPed(PlayerPedId(), characterData)

    -- Mémorise localement le skin courant
    _G.characterSkinData = characterData
end)

RegisterCommand("loadcharacter", function()
    TriggerEvent(GetCurrentResourceName() .. ':loadCharacter')
end, false)

-- AddEventHandler("playerSpawned", function()
--     local playerPed = PlayerPedId()
--     if DoesEntityExist(playerPed) then
--         DeleteEntity(playerPed)
--     end

--     local tempModel = `player_zero`
--     RequestModel(tempModel)
--     while not HasModelLoaded(tempModel) do
--         Citizen.Wait(50)
--     end
--     SetPlayerModel(PlayerId(), tempModel)
--     SetModelAsNoLongerNeeded(tempModel)
-- end)


local ESXReady = false

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(playerData, isNew)
    ESXReady = true
    if not isNew then
        TriggerServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
    end
end)

AddEventHandler('playerSpawned', function()
    Citizen.Wait(1000)
    if ESXReady then
        TriggerServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
        print("Demande de chargement du skin au spawn")
    end
end)

-- Chargement au premier lancement de la ressource
Citizen.CreateThread(function()
    Citizen.Wait(2000)
    if ESXReady then
        TriggerServerEvent(GetCurrentResourceName() .. ":requestCharacterSkin")
        print("Demande initiale de chargement du skin")
    end
end)

function ApplySkinToPed(ped, skinData)
    if not skinData or type(skinData) ~= 'table' then
        print("Erreur: Données de skin invalides")
        TriggerEvent('skinchanger:loadDefaultModel', true)
        return true
    end

    -- Valider d'abord que le ped existe
    if not DoesEntityExist(ped) then
        print("Erreur: Ped invalide")
        return false
    end

    -- -- Application du modèle du personnage si fourni
    -- if skinData.model then
    --     local currentModel = GetEntityModel(ped)
    --     if currentModel ~= skinData.model then
    --         local modelHash = skinData.model
            
    --         -- Si c'est une chaîne de caractères, convertir en hash
    --         if type(modelHash) == "string" then
    --             modelHash = GetHashKey(modelHash)
    --         end
            
    --         if IsModelInCdimage(modelHash) then
    --             -- Sauvegarder la position et la direction avant tout
    --             local pos = GetEntityCoords(ped)
    --             local heading = GetEntityHeading(ped)
                
    --             -- Précharger le modèle proprement
    --             while not HasModelLoaded(modelHash) do
    --                 RequestModel(modelHash)
    --                 Citizen.Wait(50)
    --             end

    --             -- À ce point, le modèle est chargé
    --             SetPlayerModel(PlayerId(), modelHash)
                
    --             -- Attendre que le jeu ait bien changé le modèle
    --             Citizen.Wait(200)
                
    --             -- Obtenir la nouvelle instance du ped
    --             ped = PlayerPedId()
                
    --             -- Restaurer la position avec plus de précision
    --             NetworkResurrectLocalPlayer(pos.x, pos.y, pos.z, heading, true, true)
    --             Citizen.Wait(100)
                
    --             -- Libérer le modèle
    --             SetModelAsNoLongerNeeded(modelHash)
                
    --             -- S'assurer que le ped est visible
    --             SetEntityVisible(ped, true, false)
    --             SetEntityAlpha(ped, 255, false)
                
    --             -- Désactiver la ragdoll temporairement pour stabiliser le personnage
    --             SetPedCanRagdoll(ped, false)
    --             Citizen.Wait(100)
    --             SetPedCanRagdoll(ped, true)
    --         else
    --             print("Modèle non valide: " .. tostring(modelHash))
    --             return false
    --         end
    --     end
    -- end

    -- -- S'assurer que le ped existe toujours après le changement de modèle
    -- if not DoesEntityExist(ped) then
    --     print("Erreur: Ped perdu après changement de modèle")
    --     return false
    -- end

    -- -- Application des composants du visage (head blend) avec vérification d'erreurs
    -- if skinData.face then
    --     local shape = skinData.face.shape or {}
    --     local skin = skinData.face.skin or {}
        
    --     -- Vérifier que toutes les valeurs nécessaires sont disponibles
    --     if shape.first and shape.second and shape.third and
    --        skin.first and skin.second and skin.third and 
    --        shape.mix and skin.mix and skinData.face.mix_third then
            
    --         -- S'assurer que les valeurs sont dans une plage valide
    --         local function clamp(val, min, max)
    --             return math.max(min, math.min(max, val or 0))
    --         end
            
    --         -- Appliquer avec des valeurs sécurisées
    --         SetPedHeadBlendData(
    --             ped,
    --             clamp(shape.first, 0, 45), 
    --             clamp(shape.second, 0, 45), 
    --             clamp(shape.third, 0, 45),
    --             clamp(skin.first, 0, 45), 
    --             clamp(skin.second, 0, 45), 
    --             clamp(skin.third, 0, 45),
    --             clamp(shape.mix, 0, 1.0), 
    --             clamp(skin.mix, 0, 1.0), 
    --             clamp(skinData.face.mix_third, 0, 1.0),
    --             false
    --         )
            
    --         -- Forcer la mise à jour après un court délai
    --         Citizen.Wait(50)
    --         SetPedHeadBlendData(
    --             ped,
    --             clamp(shape.first, 0, 45), 
    --             clamp(shape.second, 0, 45), 
    --             clamp(shape.third, 0, 45),
    --             clamp(skin.first, 0, 45), 
    --             clamp(skin.second, 0, 45), 
    --             clamp(skin.third, 0, 45),
    --             clamp(shape.mix, 0, 1.0), 
    --             clamp(skin.mix, 0, 1.0), 
    --             clamp(skinData.face.mix_third, 0, 1.0),
    --             true -- Mise à jour immédiate
    --         )
    --     end

    --     -- Application des traits du visage
    --     if skinData.face.features then
    --         for i = 0, 19 do
    --             if skinData.face.features[i] ~= nil then
    --                 -- Limiter les valeurs à une plage valide (-1.0 à 1.0)
    --                 local value = skinData.face.features[i]
    --                 value = math.max(-1.0, math.min(1.0, value))
    --                 SetPedFaceFeature(ped, i, value)
    --             end
    --         end
    --     end

    --     -- Application de la couleur des yeux
    --     if skinData.face.eye_color then
    --         SetPedEyeColor(ped, math.max(0, math.min(31, skinData.face.eye_color)))
    --     end
    -- end

    -- -- Attendre que le visage soit appliqué
    -- Citizen.Wait(50)

    -- -- Application des overlays (tatouages, maquillage, etc.)
    -- if skinData.overlay then
    --     for i = 0, 12 do
    --         if skinData.overlay[i] then
    --             local overlay = skinData.overlay[i]
    --             if overlay.value ~= nil then
    --                 -- Déterminer la plage maximale pour ce type d'overlay
    --                 local maxValue = GetNumHeadOverlayValues(i) - 1
    --                 maxValue = maxValue >= 0 and maxValue or 0
                    
    --                 local value = math.max(0, math.min(maxValue, overlay.value))
    --                 local opacity = math.max(0.0, math.min(1.0, overlay.opacity or 1.0))
                    
    --                 SetPedHeadOverlay(ped, i, value, opacity)
                    
    --                 -- Application des couleurs si disponibles
    --                 if overlay.firstColor ~= nil or overlay.secondColor ~= nil then
    --                     local colorType = 0 -- Par défaut
    --                     if i == 1 or i == 2 or i == 10 then 
    --                         colorType = 1 -- Couleur de cheveux pour certains overlays
    --                     elseif i == 5 or i == 8 then
    --                         colorType = 2 -- Couleur de maquillage pour d'autres
    --                     end
                        
    --                     SetPedHeadOverlayColor(
    --                         ped,
    --                         i,
    --                         colorType,
    --                         math.max(0, math.min(63, overlay.firstColor or 0)),
    --                         math.max(0, math.min(63, overlay.secondColor or 0))
    --                     )
    --                 end
    --             end
    --         end
    --     end
    -- end

    -- -- Attendre que les overlays soient appliqués
    -- Citizen.Wait(50)

    -- -- Application des cheveux et couleurs
    -- if skinData.hair then
    --     local maxHairStyle = GetNumberOfPedDrawableVariations(ped, 2) - 1
    --     local style = math.max(0, math.min(maxHairStyle, skinData.hair.style or 0))
        
    --     SetPedComponentVariation(ped, 2, style, 0, 0)
    --     SetPedHairColor(ped, 
    --         math.max(0, math.min(63, skinData.hair.color or 0)), 
    --         math.max(0, math.min(63, skinData.hair.highlight or 0))
    --     )
    -- end

    -- -- Application des composants drawable (vêtements) avec des pauses pour éviter les conflits
    -- if skinData.drawable then
    --     for i = 0, 11 do
    --         if skinData.drawable[i] and type(skinData.drawable[i]) == "table" then
    --             local component = skinData.drawable[i]
    --             local maxDraw = GetNumberOfPedDrawableVariations(ped, i) - 1
    --             local maxTex = GetNumberOfPedTextureVariations(ped, i, component.drawable or 0) - 1
                
    --             SetPedComponentVariation(
    --                 ped, 
    --                 i, 
    --                 math.max(0, math.min(maxDraw, component.drawable or 0)), 
    --                 math.max(0, math.min(maxTex, component.texture or 0)), 
    --                 math.max(0, math.min(3, component.palette or 0))
    --             )
                
    --             -- Petite pause tous les 3 composants pour laisser le jeu gérer les changements
    --             if i % 3 == 0 then
    --                 Citizen.Wait(10)
    --             end
    --         end
    --     end
    -- end

    -- -- Petite pause avant les props
    -- Citizen.Wait(50)

    -- -- Application des props (accessoires)
    -- if skinData.prop then
    --     for i = 0, 8 do
    --         if skinData.prop[i] and type(skinData.prop[i]) == "table" then
    --             local prop = skinData.prop[i]
                
    --             if prop.drawable and prop.drawable ~= -1 then
    --                 local maxProp = GetNumberOfPedPropDrawableVariations(ped, i) - 1
    --                 local maxTex = GetNumberOfPedPropTextureVariations(ped, i, prop.drawable or 0) - 1
                    
    --                 -- Effacer d'abord pour éviter des bugs de superposition
    --                 ClearPedProp(ped, i)
    --                 Citizen.Wait(10)
                    
    --                 SetPedPropIndex(
    --                     ped, 
    --                     i, 
    --                     math.max(0, math.min(maxProp, prop.drawable)), 
    --                     math.max(0, math.min(maxTex, prop.texture or 0)), 
    --                     true
    --                 )
    --             else
    --                 ClearPedProp(ped, i)
    --             end
                
    --             -- Pause pour les props tous les 2 éléments
    --             if i % 2 == 0 then
    --                 Citizen.Wait(10)
    --             end
    --         end
    --     end
    -- end

    local iaState = GetResourceState and GetResourceState('illenium-appearance') or 'missing'
    if iaState == 'started' then
        local ok = SetPedAppearanceIA(ped, skinData)
        if not ok then
            local scState = GetResourceState and GetResourceState('skinchanger') or 'missing'
            if scState == 'started' then
                TriggerEvent('skinchanger:loadSkin', skinData)
            else
                local function clamp(v, min, max)
                    if v == nil then return min end
                    if v < min then return min end
                    if v > max then return max end
                    return v
                end
                local sex = tonumber(skinData.sex) or 0
                local model = (sex == 0) and GetHashKey('mp_m_freemode_01') or GetHashKey('mp_f_freemode_01')
                if IsModelInCdimage(model) then
                    local pos = GetEntityCoords(ped)
                    local heading = GetEntityHeading(ped)
                    RequestModel(model)
                    while not HasModelLoaded(model) do Citizen.Wait(50) end
                    SetPlayerModel(PlayerId(), model)
                    Citizen.Wait(200)
                    ped = PlayerPedId()
                    NetworkResurrectLocalPlayer(pos.x, pos.y, pos.z, heading, true, true)
                    SetModelAsNoLongerNeeded(model)
                end
                local function setComp(idx, drawable, texture)
                    local maxDraw = GetNumberOfPedDrawableVariations(ped, idx) - 1
                    local d = clamp(tonumber(drawable) or 0, 0, math.max(0, maxDraw))
                    local maxTex = GetNumberOfPedTextureVariations(ped, idx, d) - 1
                    local t = clamp(tonumber(texture) or 0, 0, math.max(0, maxTex))
                    SetPedComponentVariation(ped, idx, d, t, 0)
                end
                setComp(8, skinData.tshirt_1, skinData.tshirt_2)
                setComp(11, skinData.torso_1, skinData.torso_2)
                setComp(10, skinData.decals_1, skinData.decals_2)
                setComp(3, skinData.arms, 0)
                setComp(4, skinData.pants_1, skinData.pants_2)
                setComp(6, skinData.shoes_1, skinData.shoes_2)
                setComp(1, skinData.mask_1, skinData.mask_2)
                setComp(9, skinData.bproof_1, skinData.bproof_2)
                setComp(7, skinData.chain_1, skinData.chain_2)
                local function setProp(idx, drawable, texture)
                    ClearPedProp(ped, idx)
                    local d = tonumber(drawable)
                    if d and d >= 0 then
                        local maxDraw = GetNumberOfPedPropDrawableVariations(ped, idx) - 1
                        d = clamp(d, 0, math.max(0, maxDraw))
                        local maxTex = GetNumberOfPedPropTextureVariations(ped, idx, d) - 1
                        local t = clamp(tonumber(texture) or 0, 0, math.max(0, maxTex))
                        SetPedPropIndex(ped, idx, d, t, true)
                    end
                end
                setProp(0, skinData.helmet_1, skinData.helmet_2)
                setProp(1, skinData.glasses_1, skinData.glasses_2)
                setProp(6, skinData.watches_1, skinData.watches_2)
                setProp(7, skinData.bracelets_1, skinData.bracelets_2)
            end
        end
    else
        local scState = GetResourceState and GetResourceState('skinchanger') or 'missing'
        if scState == 'started' then
            TriggerEvent('skinchanger:loadSkin', skinData)
        else
        local function clamp(v, min, max)
            if v == nil then return min end
            if v < min then return min end
            if v > max then return max end
            return v
        end
        local sex = tonumber(skinData.sex) or 0
        local model = (sex == 0) and GetHashKey('mp_m_freemode_01') or GetHashKey('mp_f_freemode_01')
        if IsModelInCdimage(model) then
            local pos = GetEntityCoords(ped)
            local heading = GetEntityHeading(ped)
            RequestModel(model)
            while not HasModelLoaded(model) do Citizen.Wait(50) end
            SetPlayerModel(PlayerId(), model)
            Citizen.Wait(200)
            ped = PlayerPedId()
            NetworkResurrectLocalPlayer(pos.x, pos.y, pos.z, heading, true, true)
            SetModelAsNoLongerNeeded(model)
        end
        local function setComp(idx, drawable, texture)
            local maxDraw = GetNumberOfPedDrawableVariations(ped, idx) - 1
            local d = clamp(tonumber(drawable) or 0, 0, math.max(0, maxDraw))
            local maxTex = GetNumberOfPedTextureVariations(ped, idx, d) - 1
            local t = clamp(tonumber(texture) or 0, 0, math.max(0, maxTex))
            SetPedComponentVariation(ped, idx, d, t, 0)
        end
        setComp(8, skinData.tshirt_1, skinData.tshirt_2)
        setComp(11, skinData.torso_1, skinData.torso_2)
        setComp(10, skinData.decals_1, skinData.decals_2)
        setComp(3, skinData.arms, 0)
        setComp(4, skinData.pants_1, skinData.pants_2)
        setComp(6, skinData.shoes_1, skinData.shoes_2)
        setComp(1, skinData.mask_1, skinData.mask_2)
        setComp(9, skinData.bproof_1, skinData.bproof_2)
        setComp(7, skinData.chain_1, skinData.chain_2)
        local function setProp(idx, drawable, texture)
            ClearPedProp(ped, idx)
            local d = tonumber(drawable)
            if d and d >= 0 then
                local maxDraw = GetNumberOfPedPropDrawableVariations(ped, idx) - 1
                d = clamp(d, 0, math.max(0, maxDraw))
                local maxTex = GetNumberOfPedPropTextureVariations(ped, idx, d) - 1
                local t = clamp(tonumber(texture) or 0, 0, math.max(0, maxTex))
                SetPedPropIndex(ped, idx, d, t, true)
            end
        end
        setProp(0, skinData.helmet_1, skinData.helmet_2)
        setProp(1, skinData.glasses_1, skinData.glasses_2)
        setProp(6, skinData.watches_1, skinData.watches_2)
        setProp(7, skinData.bracelets_1, skinData.bracelets_2)
        end
    end

    return true
end

RegisterNetEvent(GetCurrentResourceName() .. ":loadCharacterSkin")
AddEventHandler(GetCurrentResourceName() .. ":loadCharacterSkin", function(skinData)
    local playerPed = PlayerPedId()
    local success = ApplySkinToPed(playerPed, skinData)
    
    if success then
        print("Skin chargé avec succès")
        _G.characterSkinData = skinData -- Mettre à jour le skin local
    else
        print("Échec du chargement du skin")
    end
end)

RegisterNetEvent(GetCurrentResourceName() .. ':identitySaved')
AddEventHandler(GetCurrentResourceName() .. ':identitySaved', function()
    print('Identité enregistrée')
end)

RegisterNetEvent(GetCurrentResourceName() .. ':identitySaveFailed')
AddEventHandler(GetCurrentResourceName() .. ':identitySaveFailed', function(reason)
    print('Échec enregistrement identité: ' .. tostring(reason))
end)

AddEventHandler('esx:playerLoaded', function(xPlayer, isNew)
    local ped = PlayerPedId()
    if not ped or ped == -1 then return end

    local coords = vector4(-1037.6, -2738.9, 20.1, 330.0)
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(ped, coords.w)
    FreezeEntityPosition(ped, false)

    -- Charge l�apparence du perso
    TriggerEvent('illenium-appearance:client:loadPlayerAppearance')

    -- Ouvre le cr�ateur seulement si nouveau perso
    if isNew then
        TriggerEvent('fb-creator:openCreator')
    end
end)

