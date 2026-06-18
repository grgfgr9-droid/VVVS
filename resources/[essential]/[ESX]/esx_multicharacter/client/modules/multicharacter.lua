---@diagnostic disable: duplicate-set-field
Multicharacter = {}
Multicharacter._index = Multicharacter
Multicharacter.canRelog = true
Multicharacter.Characters = {}
Multicharacter.hidePlayers = false

function Multicharacter:SetupCamera()
    self.cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    RenderScriptCams(false, false, 0, true, true)
    SetCamActive(self.cam, true)
    RenderScriptCams(true, false, 1, true, true)
    self.enforceCamera = true

    if self.playerPed and self.playerPed ~= 0 then
        local attachX, attachY, attachZ = 0.7, 1.7, 0.6
        AttachCamToEntity(self.cam, self.playerPed, attachX, attachY, attachZ, true)
        PointCamAtEntity(self.cam, self.playerPed)
    else
        local offset = GetOffsetFromEntityInWorldCoords(self.playerPed, 0, 1.7, 0.4)
        SetCamCoord(self.cam, offset.x + 0.7, offset.y , offset.z)
        PointCamAtCoord(self.cam, self.spawnCoords.x + 0.4, self.spawnCoords.y, self.spawnCoords.z + 1.3)
    end
end

function Multicharacter:AwaitFadeIn()
    while IsScreenFadingIn() do
        Wait(200)
    end
end

function Multicharacter:AwaitFadeOut()
    while IsScreenFadingOut() do
        Wait(200)
    end
end

function Multicharacter:DestoryCamera()
    if self.cam then
        SetCamActive(self.cam, false)
        RenderScriptCams(false, false, 0, true, true)
        self.cam = nil
        self.enforceCamera = false
    end
end

local HiddenCompents = {}

local function HideComponents(hide)
    local components = {11, 12, 21}
    for i = 1, #components do
        if hide then
            local size = GetHudComponentSize(components[i])
            if size.x > 0 or size.y > 0 then
                HiddenCompents[components[i]] = size
                SetHudComponentSize(components[i], 0.0, 0.0)
            end
        else
            if HiddenCompents[components[i]] then
                local size = HiddenCompents[components[i]]
                SetHudComponentSize(components[i], size.x, size.z)
                HiddenCompents[components[i]] = nil
            end
        end
    end
    DisplayRadar(not hide)
end

function Multicharacter:HideHud(hide)
    self.hidePlayers = true

    MumbleSetVolumeOverride(PlayerId(), 0.0)
    HideComponents(hide)
end

function Multicharacter:EnsureGroundAt(coords)
    local ped = self.playerPed or PlayerPedId()
    FreezeEntityPosition(ped, true)
    
    -- Request collision initially
    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    
    local found = false
    local groundZ = coords.z
    
    -- Attempt 1: Check at exact coordinates with timeout
    local tries = 0
    while not HasCollisionLoadedAroundEntity(ped) and tries < 100 do
        Wait(10)
        RequestCollisionAtCoord(coords.x, coords.y, coords.z)
        tries = tries + 1
    end
    
    local found1, z1 = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z, false)
    if found1 then
        groundZ = z1
        found = true
    end
    
    -- Attempt 2: If not found, scan from above (Sky check)
    if not found then
        -- Start high and check downwards
        local checkHeights = {100.0, 500.0, 1000.0}
        for _, height in ipairs(checkHeights) do
            local testZ = coords.z + height
            RequestCollisionAtCoord(coords.x, coords.y, testZ)
            
            -- Brief wait for collision to register at new height
            local subTries = 0
            while not HasCollisionLoadedAroundEntity(ped) and subTries < 20 do
                Wait(10)
                subTries = subTries + 1
            end
            
            local found2, z2 = GetGroundZFor_3dCoord(coords.x, coords.y, testZ, false)
            if found2 then
                groundZ = z2
                found = true
                break
            end
        end
    end

    -- Attempt 3: Deep fallback if user is under map
    if not found and coords.z < -50.0 then
         -- Try to find surface at a reasonable height
         local found3, z3 = GetGroundZFor_3dCoord(coords.x, coords.y, 100.0, false)
         if found3 then
             groundZ = z3
             found = true
         end
    end

    if found then
        SetEntityCoordsNoOffset(ped, coords.x, coords.y, groundZ, false, false, false)
    else
        -- Absolute fallback: If z is extremely low, teleport to a safe z (e.g. 50.0) and hope for the best
        -- or keep original if it seems legit.
        if coords.z < -90.0 then
             SetEntityCoordsNoOffset(ped, coords.x, coords.y, 50.0, false, false, false)
        else
             SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z, false, false, false)
        end
    end
end

function Multicharacter:SetupCharacters()
    ESX.PlayerLoaded = false
    ESX.PlayerData = {}

    self.spawned = false

    self.playerPed = PlayerPedId()
    self.spawnCoords = Config.Spawn[ESX.Math.Random(1,#Config.Spawn)]

    FreezeEntityPosition(self.playerPed, true)
    local defaultModel = `mp_m_freemode_01`
    local modelLoaded = ESX.Streaming.RequestModel(defaultModel)
    if modelLoaded then
        SetPlayerModel(PlayerId(), defaultModel)
        SetModelAsNoLongerNeeded(defaultModel)
        self.playerPed = PlayerPedId()
        FreezeEntityPosition(self.playerPed, true)
    end
    SetEntityCoordsNoOffset(self.playerPed, self.spawnCoords.x, self.spawnCoords.y, self.spawnCoords.z + 0.5, false, false, false)
    SetEntityHeading(self.playerPed, self.spawnCoords.w)
    self:EnsureGroundAt(self.spawnCoords)

    SetPlayerControl(PlayerId(), false, 0)
    self:SetupCamera()
    self:HideHud(true)

    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
    TriggerEvent("esx:loadingScreenOff")

    SetTimeout(200, function()
        TriggerServerEvent("esx_multicharacter:SetupCharacters")
    end)
end

function Multicharacter:GetSkin()
    local character = self.Characters[self.tempIndex]
    local skin = character and character.skin or Config.Default
    if not character.model then
        if character.sex == TranslateCap("female") then
            skin.sex = 1
        else
            skin.sex = 0
        end
    end
    return skin
end

function Multicharacter:SpawnTempPed()
    self.canRelog = false
    local skin = self:GetSkin()
    ESX.SpawnPlayer(skin, self.spawnCoords, function()
        DoScreenFadeIn(600)
        self.playerPed = PlayerPedId()
    end)
end

function Multicharacter:ChangeExistingPed()
    local newCharacter = self.Characters[self.tempIndex]
    local spawnedCharacter = self.Characters[self.spawned]

    if not newCharacter.model then
        newCharacter.model = newCharacter.sex == TranslateCap("male") and `mp_m_freemode_01` or `mp_f_freemode_01`
    end

    if spawnedCharacter and spawnedCharacter.model then
        local model = ESX.Streaming.RequestModel(newCharacter.model)
        if model then
            SetPlayerModel(PlayerId(), newCharacter.model)
            SetModelAsNoLongerNeeded(newCharacter.model)
        end
    end
    TriggerEvent("skinchanger:loadSkin", newCharacter.skin)
end

function Multicharacter:PrepForUI()
    FreezeEntityPosition(self.playerPed, true)
    SetPedAoBlobRendering(self.playerPed, true)
    SetEntityAlpha(self.playerPed, 255, false)
end

function Multicharacter:CloseUI()
    SendNUIMessage({
        action = "ToggleMulticharacter",
        data = {
            show = false
        }
    })
    SetNuiFocus(false, false)
end

function Multicharacter:SetupCharacter(index)
    local character = self.Characters[index]
    self.tempIndex = index

    if not self.spawned then
        self:SpawnTempPed()
    elseif character and character.skin then
        self:ChangeExistingPed()
    end

    self.spawned = (character and character.id) or index
    self.playerPed = PlayerPedId()
    self:PrepForUI()
end

function Multicharacter:SetupUI(characters, slots)
    self.Characters = characters or {}
    self.slots = slots

    local fbState = (GetResourceState and GetResourceState('fb_multichar')) or 'missing'
    if fbState == 'started' then
        TriggerEvent('benewww:setupui')
        SetTimeout(300, function()
            TriggerServerEvent("esx_multicharacter:requestCharacters")
        end)
    else
        if Menu and Menu.InitCharacter then
            Menu:InitCharacter()
        else
            SendNUIMessage({
                action = "ToggleMulticharacter",
                data = {
                    show = true,
                    Characters = self.Characters,
                    CanDelete = Config.CanDelete,
                    AllowedSlot = self.slots,
                    Locale = Locales[Config.Locale].UI,
                }
            })
            SetNuiFocus(true, true)
        end
    end

    DoScreenFadeIn(600)
    self:AwaitFadeIn()
end

function Multicharacter:LoadSkinCreator(skin)
    TriggerEvent("skinchanger:loadSkin", skin, function()
        DoScreenFadeIn(600)
        SetPedAoBlobRendering(self.playerPed, true)
        ResetEntityAlpha(self.playerPed)

        TriggerEvent("esx_skin:openSaveableMenu", function()
            Multicharacter.finishedCreation = true
        end, function()
            Multicharacter.finishedCreation = true
        end)
    end)
end

function Multicharacter:SetDefaultSkin(playerData)

    local skin = Config.Default[playerData.sex]
    skin.sex = playerData.sex == "m" and 0 or 1

    local model = skin.sex == 0 and `mp_m_freemode_01` or `mp_f_freemode_01`
    ---@diagnostic disable-next-line: cast-local-type
    model = ESX.Streaming.RequestModel(model)

    if not model then
        return
    end

    SetPlayerModel(PlayerId(), model)
    SetModelAsNoLongerNeeded(model)
    self.playerPed = PlayerPedId()

    self:LoadSkinCreator(skin)
end

function Multicharacter:Reset()
    self.Characters = {}
    self.tempIndex = nil
    self.playerPed = PlayerPedId()
    self.hidePlayers = false
    self.slots = nil

    SetTimeout(10000, function()
        self.canRelog = true
    end)
end

function Multicharacter:PlayerLoaded(playerData, isNew, skin)
    DoScreenFadeOut(750)
    self:AwaitFadeOut()

    -- 🎯 SPAWN PERSONNALISÉ (à modifier selon ton choix)
    local customSpawn = vector4(-737.46, -2276.43, 13.43, 129.22) -- <-- Mets ton spawn ici

    -- On set le spawn final par défaut
    local spawn = customSpawn

    -- Flag de création de perso (fb_multichar)
    if self.justCreated then
        isNew = true
        self.justCreated = nil
    end

    -- Si ce n’est PAS un nouveau perso → on spawn à la dernière position sauvegardée
    -- Si tu veux forcer le spawn custom pour TOUS les joueurs, supprime ce 'if'
    if not isNew and playerData.coords then
        spawn = playerData.coords
    end


    if isNew or not skin or #skin == 1 then
        -- Route initial creation to fb-creator instead of esx_skin
        -- Prevent esx_skin from opening its own first-spawn menu
        TriggerEvent('esx_skin:resetFirstSpawn')
        -- fb-creator UI is opened when identity is completed (server -> fb-creator:openCreator)
        -- We simply wait until fb-creator signals completion

        -- Fallback: si l'événement serveur n'arrive pas rapidement, ouvrir le créator côté client
        SetTimeout(1500, function()
            if not Multicharacter.finishedCreation then
                -- Lever l'écran noir et tenter l'ouverture locale du créator
                DoScreenFadeIn(600)
                TriggerEvent('fb-creator:openCreator')
            end
        end)

        while not self.finishedCreation do
            Wait(200)
        end

        skin = exports["skinchanger"]:GetSkin()
        DoScreenFadeOut(500)
        self:AwaitFadeOut()

        -- Forcer le TP à l'aéroport pour les nouveaux personnages
        local airportSpawns = Config.Spawn
        if airportSpawns and #airportSpawns > 0 then
            spawn = airportSpawns[ESX.Math and ESX.Math.Random(1, #airportSpawns) or math.random(1, #airportSpawns)]
        end

    elseif not isNew then
        local applied = false
        local iaState = GetResourceState and GetResourceState('illenium-appearance') or 'missing'
        if iaState == 'started' and type(skin) == 'table' then
            local ok = pcall(function()
                if exports['illenium-appearance'] and exports['illenium-appearance'].setPedAppearance then
                    exports['illenium-appearance']:setPedAppearance(PlayerPedId(), skin)
                else
                    exports['illenium-appearance']:SetPedAppearance(PlayerPedId(), skin)
                end
            end)
            applied = ok
        end
        if not applied then
            if not skin or type(skin) ~= 'table' then
                local done = false
                ESX.TriggerServerCallback('esx_multicharacter:getSelectedSkin', function(s)
                    if s and type(s) == 'table' then
                        local ok = false
                        if iaState == 'started' then
                            ok = pcall(function()
                                if exports['illenium-appearance'] and exports['illenium-appearance'].setPedAppearance then
                                    exports['illenium-appearance']:setPedAppearance(PlayerPedId(), s)
                                else
                                    exports['illenium-appearance']:SetPedAppearance(PlayerPedId(), s)
                                end
                            end)
                        end
                        if not ok then
                            local scState = GetResourceState and GetResourceState('skinchanger') or 'missing'
                            if scState == 'started' then
                                TriggerEvent('skinchanger:loadSkin', s)
                            end
                        end
                        done = true
                    end
                end)
                if done then applied = true end
            else
                local scState = GetResourceState and GetResourceState('skinchanger') or 'missing'
                if scState == 'started' then
                    TriggerEvent('skinchanger:loadSkin', skin)
                end
            end
        end
    end

    self:DestoryCamera()
    ESX.SpawnPlayer(skin, spawn, function()
        self.playerPed = PlayerPedId()
        self:EnsureGroundAt(spawn)
        self:HideHud(false)
        SetPlayerControl(PlayerId(), true, 0)

        FreezeEntityPosition(self.playerPed, false)
        SetEntityCollision(self.playerPed, true, true)

        DoScreenFadeIn(750)

        self:AwaitFadeIn()

        TriggerServerEvent("esx:onPlayerSpawn")
        TriggerEvent("esx:onPlayerSpawn")
        TriggerEvent("esx:restoreLoadout")
        
        self:Reset()
    end)
end

-- Mark creation finished when fb-creator closes validation
RegisterNetEvent('fb-creator:finished')
AddEventHandler('fb-creator:finished', function()
    Multicharacter.finishedCreation = true
end)

-- Mark creation started when fb-creator opens, to sync waiting state
RegisterNetEvent('fb-creator:opened')
AddEventHandler('fb-creator:opened', function()
    Multicharacter.finishedCreation = false
    -- Lever l’écran noir si encore actif quand le créateur s’ouvre
    DoScreenFadeIn(600)
    Multicharacter:AwaitFadeIn()
end)

-- Quand le créator s'ouvre, couper la caméra multichar pour éviter les vues lointaines
RegisterNetEvent('fb-creator:openCreator')
AddEventHandler('fb-creator:openCreator', function()
    Multicharacter:DestoryCamera()
end)

-- Watchdog pour maintenir la caméra Multichar active pendant l’UI
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(250)
        if Multicharacter.enforceCamera and Multicharacter.cam then
            if not IsCamActive(Multicharacter.cam) then
                SetCamActive(Multicharacter.cam, true)
                RenderScriptCams(true, false, 1, true, true)
            end
        else
            Citizen.Wait(500)
        end
    end
end)
