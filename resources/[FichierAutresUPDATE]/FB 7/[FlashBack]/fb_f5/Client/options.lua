local NAMESPACE = 'options_menu'
-- Helpers d'affichage
local function notifyMsg(msg)
    if notify then notify(msg) -- si une fonction notify() personnalisée existe déjà
    elseif ESX and ESX.ShowNotification then ESX.ShowNotification(msg)
    else print('[OPTIONS] '..tostring(msg)) end
end

-- Gestion du côté d'affichage du menu (mémoire locale + variable globale si existante)
local MENU_SIDE_KVP = 'opt_menuSide'
local function getMenuXForSide(side)
    return (side == 'right') and 1420 or -20 -- aligner avec RageUI.lua (droite=1420, gauche=-20)
end

local CurrentMenuSide = _G.CurrentMenuSide or (GetResourceKvpString(MENU_SIDE_KVP) or 'left')
if CurrentMenuSide ~= 'right' then CurrentMenuSide = 'left' end -- normaliser

local function applyMenuSideToRegisteredMenus()
    local t = RMenu:GetType(NAMESPACE)
    if t then
        for name, entry in pairs(t) do
            local m = entry and entry.Menu
            if m then
                m.X = getMenuXForSide(CurrentMenuSide)
            end
        end
    end
end

local function SaveMenuSide(side)
    CurrentMenuSide = (side == 'right') and 'right' or 'left'
    _G.CurrentMenuSide = CurrentMenuSide
    SetResourceKvp(MENU_SIDE_KVP, CurrentMenuSide)
    -- Synchroniser avec RageUI (qui lit MENU_ALIGNMENT à chaque frame)
    SetResourceKvpInt('MENU_ALIGNMENT', CurrentMenuSide == 'right' and 1 or 0)
    applyMenuSideToRegisteredMenus()
    notifyMsg('Position du menu: ' .. (CurrentMenuSide == 'right' and 'Droite' or 'Gauche'))
end

-- États locaux (session) pour les cases à cocher
local stateCinematic = false
local stateBetterBrakes = false

-- Binds: constantes et états initiaux (portée globale pour menus)
local MAX_BIND_SLOTS = 10
local selectedBindSlot = 1
local selectedFavoriteIndex = 1
local _bindsFavsOnce = false

-- Amélioration de freinage: applique un multiplicateur de force de frein au véhicule du joueur
local _betterBrakeCache = {}
local BETTER_BRAKE_MULT = 1.5 -- facteur d’augmentation (ajusté pour sécurité)
local _lastVeh = 0
local _lastState = false

local function safeGetHandling(veh, field)
    local ok, val = pcall(GetVehicleHandlingFloat, veh, 'CHandlingData', field)
    if ok then return val end
    return nil
end

local function safeSetHandling(veh, field, value)
    local ok = pcall(SetVehicleHandlingFloat, veh, 'CHandlingData', field, value)
    return ok
end

local function applyBetterBrakesIfNeeded()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then
        -- Si le joueur n’est plus en véhicule, restaurer si nécessaire
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 and _betterBrakeCache[veh] then
            local prev = _betterBrakeCache[veh]
            SetVehicleHandlingFloat(veh, 'CHandlingData', 'fBrakeForce', prev.baseBrake)
            SetVehicleHandlingFloat(veh, 'CHandlingData', 'fHandBrakeForce', prev.baseHandBrake)
            _betterBrakeCache[veh] = nil
        end
        return
    end

    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 or not DoesEntityExist(veh) then return end

    if stateBetterBrakes then
        if not _betterBrakeCache[veh] then
            local baseBrake = safeGetHandling(veh, 'fBrakeForce') or 1.0
            local baseHandBrake = safeGetHandling(veh, 'fHandBrakeForce') or baseBrake
            _betterBrakeCache[veh] = { baseBrake = baseBrake, baseHandBrake = baseHandBrake }
        end
        local prev = _betterBrakeCache[veh]
        safeSetHandling(veh, 'fBrakeForce', (prev.baseBrake or 1.0) * BETTER_BRAKE_MULT)
        safeSetHandling(veh, 'fHandBrakeForce', (prev.baseHandBrake or 1.0) * BETTER_BRAKE_MULT)
    else
        -- Si la case est désactivée, restaurer l’original si modifié
        if _betterBrakeCache[veh] then
            local prev = _betterBrakeCache[veh]
            safeSetHandling(veh, 'fBrakeForce', prev.baseBrake)
            safeSetHandling(veh, 'fHandBrakeForce', prev.baseHandBrake)
            _betterBrakeCache[veh] = nil
        end
    end
end

CreateThread(function()
    while true do
        Wait(750)
        -- Nettoyage de cache: retirer les entrées de véhicules supprimés
        for veh, _ in pairs(_betterBrakeCache) do
            if not DoesEntityExist(veh) then _betterBrakeCache[veh] = nil end
        end
        -- N’applique que si changement d’état ou de véhicule
        local ped = PlayerPedId()
        local veh = IsPedInAnyVehicle(ped, false) and GetVehiclePedIsIn(ped, false) or 0
        if veh ~= _lastVeh or stateBetterBrakes ~= _lastState then
            applyBetterBrakesIfNeeded()
            _lastVeh = veh
            _lastState = stateBetterBrakes
        end
    end
end)

-- === Options persistantes (HUD/Carte/Boussole/Rues/Crosshair) ===
local PREF_KEYS = {
    crosshair = 'opt_crosshair',
    hud = 'opt_hud',
    minimap = 'opt_minimap',
    streetNames = 'opt_streetNames',
    compass = 'opt_compass',
}
local prefs = {
    crosshair = true,
    hud = true,
    minimap = true,
    streetNames = true,
    compass = true,
}

local function loadPref(key, default)
    local k = PREF_KEYS[key]
    local v = GetResourceKvpString(k)
    if v == nil or v == '' then
        prefs[key] = default
    else
        prefs[key] = (v == '1' or v == 'true') and true or false
    end
    return prefs[key]
end

local function savePref(key, value)
    prefs[key] = value and true or false
    SetResourceKvp(PREF_KEYS[key], prefs[key] and '1' or '0')
end

local function initPrefs()
    loadPref('crosshair', true)
    loadPref('hud', true)
    loadPref('minimap', true)
    loadPref('streetNames', true)
    loadPref('compass', true)
end

CreateThread(function()
    initPrefs()
    -- Appliquer après un court délai pour laisser les autres ressources s’initialiser
    Wait(3000)
    if prefs.crosshair == false then ExecuteCommand('togglecrosshair') end
    if prefs.hud == false then ExecuteCommand('togglehud') end
    if prefs.minimap == false then ExecuteCommand('togglemap') end
    if prefs.streetNames == false then ExecuteCommand('rue') end
    if prefs.compass == false then ExecuteCommand('boussole') end
end)


RegisterCommand('togglemap', function()
    if prefs.minimap then
        DisplayRadar(true)
    else
        DisplayRadar(false)
    end
end)

CreateThread(function()
    while true do
        local w = 750
        if not prefs.minimap then
            DisplayRadar(false)
            w = 0
        end
        Wait(w)
    end
end)

local function drawCinematicBars()
    DrawRect(0.5, 0.08, 1.0, 0.16, 0, 0, 0, 255)
    DrawRect(0.5, 0.92, 1.0, 0.16, 0, 0, 0, 255)
end

CreateThread(function()
    while true do
        if stateCinematic then
            HideHudAndRadarThisFrame()
            DisplayRadar(false)
            drawCinematicBars()
            Wait(0)
        else
            Wait(200)
        end
    end
end)

if Keys and Keys.Register then
    Keys.Register('F10', 'freecam', 'Activer la freecam', function()
        ExecuteCommand('freecam')
    end)
else
    RegisterKeyMapping('rageui-freecam', 'Activer la freecam', 'keyboard', 'F10')
    RegisterCommand('rageui-freecam', function()
        ExecuteCommand('freecam')
    end, false)
end


-- Menus RageUI (création à la volée + registry RMenu)
local function getOrCreateMenu()
    if not RMenu:Get(NAMESPACE, 'main') then
        local main = RageUI.CreateMenu('Options', 'Options du serveur')
        main.X = getMenuXForSide(CurrentMenuSide)
        main.Closed = function() end
        RMenu.Add(NAMESPACE, 'main', main)
    end
    return RMenu:Get(NAMESPACE, 'main')
end

-- À l'initialisation, si des menus existent déjà (reload), leur appliquer la position enregistrée
CreateThread(function()
    Wait(0)
    -- S'assurer que RageUI prend la bonne valeur dès l'ouverture d'un menu
    SetResourceKvpInt('MENU_ALIGNMENT', CurrentMenuSide == 'right' and 1 or 0)
    applyMenuSideToRegisteredMenus()
end)

-- Forward declarations pour les helpers Emotes afin d'être visibles dans les callbacks
local playEmote, stopCurrentEmote, getOrCreateEmotesMenu, getEmoteCategories, emoteKey, isFavorited, addFavorite, removeFavorite, previewEmote, selectedActionByEmote, ACTIONS, requestFavorites, favoritesList, favoritesSet
-- Initialiser les favoris avant toute utilisation dans les closures
favoritesList = favoritesList or {}
favoritesSet = favoritesSet or {}
-- Index du sous-menu Emotes (déclarés tôt pour la portée des closures)
local emoteCatIndex, emoteIndex = 1, 1

-- ===== Binds helpers (placés tôt pour éviter les références nil dans les menus) =====
local function getBindKvpKey(slot)
    return 'emote_bind_slot_' .. tostring(slot)
end

local function findEmoteByKey(key)
    if not key or not Manny or not Manny.Emotes then return nil end
    for _, list in pairs(Manny.Emotes) do
        for _, v in ipairs(list) do
            if emoteKey(v) == key then return v end
        end
    end
    return nil
end

local function loadBind(slot)
    local k = GetResourceKvpString(getBindKvpKey(slot))
    if not k or k == '' then return nil end
    return findEmoteByKey(k)
end

local function saveBind(slot, entry)
    if not entry then return end
    local k = emoteKey(entry)
    SetResourceKvp(getBindKvpKey(slot), k)
end

local function clearBind(slot)
    SetResourceKvp(getBindKvpKey(slot), '')
end

local function getBindLabel(slot)
    local e = loadBind(slot)
    if not e then return '~c~(aucun)' end
    return e.label or (e.dict .. '/' .. e.anim)
end

local function playBind(slot)
    local e = loadBind(slot)
    if not e then
        notifyMsg('~o~Aucun favori assigné au slot #'..tostring(slot))
        return
    end
    playEmote(e)
end

CreateThread(function()
    for i=1, MAX_BIND_SLOTS do
        local cmd = 'favemote'..i
        RegisterCommand(cmd, function()
            playBind(i)
        end, false)
        RegisterKeyMapping(cmd, 'Jouer favori #'..i, 'keyboard', '')
    end
end)

Kenshi = Kenshi or {}
Kenshi.CancelAnimationKey = "X" -- Touche pour annuler l'animation			


-- Liste des démarches
Kenshi.WalkStyles = {
	{ label = "Alien", style = "move_m@alien" },
	{ label = "Armored", style = "anim_group_move_ballistic" },
	{ label = "Arrogant", style = "move_f@arrogant@a" },
	{ label = "Butch", style = "move_m@hurry_butch@a" },
	{ label = "Butch 2", style = "move_m@hurry_butch@b" },
	{ label = "Buzzed", style = "move_m@buzzed" },
	{ label = "Brave", style = "move_m@brave" },
	{ label = "Brave 2", style = "move_m@brave@a" },
	{ label = "Casey", style = "move_casey" },
	{ label = "Casual", style = "move_m@casual@a" },
	{ label = "Casual 2", style = "move_m@casual@b" },
	{ label = "Casual 3", style = "move_m@casual@c" },
	{ label = "Casual 4", style = "move_m@casual@d" },
	{ label = "Casual 5", style = "move_m@casual@e" },
	{ label = "Casual 6", style = "move_m@casual@f" },
	{ label = "Chichi", style = "move_f@chichi" },
	{ label = "Confident", style = "move_m@confident" },
	{ label = "Cop", style = "move_m@business@a" },
	{ label = "Cop 2", style = "move_m@business@b" },
	{ label = "Cop 3", style = "move_m@business@c" },
	{ label = "Coward", style = "move_m@coward" },
	{ label = "Chubby Male", style = "move_chubby" },
	{ label = "Chubby Female", style = "move_f@chubby@a" },
	{ label = "Dave", style = "move_characters@dave_n" },
	{ label = "Default Female", style = "move_f@multiplayer" },
	{ label = "Default Male", style = "move_m@multiplayer" },
	{ label = "Depressed", style = "move_m@depressed@a" },
	{ label = "Depressed 2", style = "move_m@depressed@b" },
	{ label = "Depressed 3", style = "move_f@depressed@a" },
	{ label = "Depressed 4", style = "move_f@depressed@c" },
	{ label = "Dreyfuss", style = "move_dreyfuss" },
	{ label = "Drunk", style = "move_m@drunk@a" },
	{ label = "Drunk 2 (Buzzed)", style = "move_m@buzzed" },
	{ label = "Drunk 3 (Moderate)", style = "move_m@drunk@moderatedrunk" },
	{ label = "Drunk 4 (Moderate 2)", style = "move_m@drunk@moderatedrunk_head_up" },
	{ label = "Drunk 5 (Slightly Drunk)", style = "move_m@drunk@slightlydrunk" },
	{ label = "Drunk 6 (Very Drunk)", style = "move_m@drunk@verydrunk" },
	{ label = "Fat Male", style = "move_m@fat@a" },
	{ label = "Fat Female", style = "move_f@fat@a" },
	{ label = "Femme", style = "move_f@femme@" },
	{ label = "Fire", style = "move_characters@franklin@fire" },
	{ label = "Fire 2", style = "move_characters@michael@fire" },
	{ label = "Flee", style = "move_f@flee@a" },
	{ label = "Franklin", style = "move_p_m_one" },
	{ label = "Gangster", style = "move_m@gangster@generic" },
	{ label = "Gangster 2", style = "move_m@gangster@ng" },
	{ label = "Gangster 3", style = "move_m@gangster@var_f" },
	{ label = "Gangster 4", style = "move_m@gangster@var_i" },
	{ label = "Generic Female", style = "move_f@generic" },
	{ label = "Grooving", style = "anim@move_m@grooving@" },
	{ label = "Guard", style = "move_m@prison_gaurd" },
	{ label = "Handcuffs", style = "move_m@prisoner_cuffed" },
	{ label = "Heels", style = "move_f@heels@c" },
	{ label = "Heels 2", style = "move_f@heels@d" },
	{ label = "Hipster", style = "move_m@hipster@a" },
	{ label = "Hipster 2", style = "move_f@hipster@a" },
	{ label = "Hobo", style = "move_m@hobo@a" },
	{ label = "Hobo 2", style = "move_m@hobo@b" },
	{ label = "Hurry", style = "move_f@hurry@a" },
	{ label = "Hurry 2", style = "move_f@hurry@b" },
	{ label = "Injured", style = "move_m@injured" },
	{ label = "Intimidation", style = "move_m@intimidation@1h" },
	{ label = "Intimidation 2", style = "move_m@intimidation@cop@unarmed" },
	{ label = "Janitor", style = "move_p_m_zero_janitor" },
	{ label = "Janitor 2", style = "move_p_m_zero_slow" },
	{ label = "Jog", style = "move_m@jog@" },
	{ label = "Leafblower", style = "move_m@leaf_blower" },
	{ label = "Lester", style = "move_heist_lester" },
	{ label = "Lester 2", style = "move_lester_caneup" },
	{ label = "Maneater", style = "move_f@maneater" },
	{ label = "Michael", style = "move_ped_bucket" },
	{ label = "Money", style = "move_m@money" },
	{ label = "Muscle", style = "move_m@muscle@a" },
	{ label = "Nervous", style = "move_m@nervous@" },
	{ label = "Posh", style = "move_m@posh@" },
	{ label = "Posh 2", style = "move_f@posh@" },
	{ label = "Quick", style = "move_m@quick" },
	{ label = "Runner", style = "female_fast_runner" },
	{ label = "Sad", style = "move_m@sad@a" },
	{ label = "Sad 2", style = "move_f@sad@a" },
	{ label = "Sassy", style = "move_m@sassy" },
	{ label = "Sassy 2", style = "move_f@sassy" },
	{ label = "Scared", style = "move_f@scared" },
	{ label = "Sexy", style = "move_f@sexy@a" },
	{ label = "Shady", style = "move_m@shadyped@a" },
	{ label = "Sexy Femme", style = "move_f@femme@" },
	{ label = "Gangster Femme", style = "move_f@gangster@ng" },
	{ label = "Tool Belt", style = "move_m@tool_belt@a" },
	{ label = "Tough", style = "move_m@tough_guy@" },
	{ label = "Tough 2", style = "move_f@tough_guy@" },
	{ label = "Trash", style = "clipset@move@trash_fast_turn" },
	{ label = "Trash 2", style = "missfbi4prepp1_garbageman" },
	{ label = "Trevor", style = "move_p_m_two" },
	{ label = "Wide", style = "move_m@bag" },
	{ label = "Zombie", style = "move_m@zombie" }
}

-- Liste des expressions
Kenshi.Expressions = {
	{ label = "Neutre", expression = "mood_normal_1" },
	{ label = "Furieux", expression = "mood_angry_1" },
	{ label = "Heureux", expression = "mood_happy_1" },
	{ label = "Endormi", expression = "mood_sleeping_1" },
	{ label = "Énervé", expression = "mood_stressed_1" },
	{ label = "Soûl", expression = "mood_drunk_1" },
	{ label = "Confus", expression = "pose_injured_1" },
	{ label = "Smug", expression = "mood_smug_1" },
	{ label = "Endormi", expression = "mood_sulk_1" },
	{ label = "Boudeur", expression = "mood_sulk_1" },
	{ label = "Bizarre", expression = "effort_2" },
	{ label = "Bizarre 2", expression = "effort_3" }
}


-- ====== Animations / Expressions (RageUI) ======
-- Jeux de données (utilise Kenshi.* si disponibles)
local walkStyles = Kenshi.WalkStyles or {
    { label = 'Normal', style = 'move_m@multiplayer' },
    { label = 'Arrogant', style = 'move_f@arrogant@a' },
    { label = 'Hobo', style = 'move_m@hobo@a' },
}

local expressions = Kenshi.Expressions or {
    { label = 'Neutre', expression = 'mood_normal_1' },
    { label = 'Heureux', expression = 'mood_happy_1' },
    { label = 'En colère', expression = 'mood_angry_1' },
}

local emotes = (rawget(_G, 'Manny') and Manny.Emotes) or {}

local currentWalkStyle = nil
local currentExpression = nil
local previewPed = nil

RegisterNetEvent('Kenshi:loadPlayerStyles')
AddEventHandler('Kenshi:loadPlayerStyles', function(walkstyle, facial_expression)
    if walkstyle then
        setWalkStyle(walkstyle)
        currentWalkStyle = walkstyle
    end
    if facial_expression then
        setFacialExpression(facial_expression)
        currentExpression = facial_expression
    end
end)

CreateThread(function()
    TriggerServerEvent('Kenshi:requestPlayerStyles')
end)

AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() == resourceName) then
        TriggerServerEvent('Kenshi:requestPlayerStyles')
    end
end)

function setWalkStyle(style)
    if not style then return end
    local ped = PlayerPedId()
    -- Reset pour éviter les conflits avec une précédente clipset
    ResetPedMovementClipset(ped, 0)
    -- Essai via anim set
    RequestAnimSet(style)
    local timeout = GetGameTimer() + 5000
    while not HasAnimSetLoaded(style) and GetGameTimer() < timeout do
        Wait(10)
    end
    if HasAnimSetLoaded(style) then
        SetPedMovementClipset(ped, style, 0.2)
        if IsPedInAnyVehicle(ped, false) then
            notifyMsg('~o~Note: en véhicule, la démarche est masquée')
        end
        notifyMsg('Démarche appliquée: '..tostring(style))
        return
    end
    -- Fallback: certains styles se chargent en clipset
    if RequestClipSet then
        RequestClipSet(style)
        local timeout2 = GetGameTimer() + 5000
        while not HasClipSetLoaded(style) and GetGameTimer() < timeout2 do
            Wait(10)
        end
        if HasClipSetLoaded and HasClipSetLoaded(style) then
            SetPedMovementClipset(ped, style, 0.2)
            if IsPedInAnyVehicle(ped, false) then
                notifyMsg('~o~Note: en véhicule, la démarche est masquée')
            end
            notifyMsg('Démarche (clipset) appliquée: '..tostring(style))
            return
        end
    end
    notifyMsg("~r~Impossible de charger la démarche: "..tostring(style))
end

function setFacialExpression(expression)
    SetFacialIdleAnimOverride(PlayerPedId(), expression, 0)
end

function resetStyles()
    ResetPedMovementClipset(PlayerPedId(), 0)
    ClearFacialIdleAnimOverride(PlayerPedId())
    currentWalkStyle = nil
    currentExpression = nil
end

local function createPreviewPed()
    local playerPed = PlayerPedId()
    local pedModel = GetEntityModel(playerPed)

    RequestModel(pedModel)
    while not HasModelLoaded(pedModel) do
        Wait(10)
    end

    previewPed = CreatePed(26, pedModel, 0.0, 0.0, 0.0, 0.0, false, true)
    SetEntityVisible(previewPed, true, false)
    SetEntityInvincible(previewPed, true)
    SetEntityCollision(previewPed, false, true)
    FreezeEntityPosition(previewPed, true)
    ClonePedToTarget(playerPed, previewPed)

    -- Réglages d’affichage du ped de prévisualisation
    local PREVIEW_DIST = 2.5      -- distance devant la caméra
    local PREVIEW_Z_OFFSET = -0.9 -- abaisse le ped pour qu’il soit centré à l’écran

    CreateThread(function()
        while DoesEntityExist(previewPed) do
            local camCoord = GetGameplayCamCoord()
            local camRot = GetGameplayCamRot(2)
            local function rotationToDirection(rx, ry, rz)
                local radX = math.rad(rx)
                local radZ = math.rad(rz)
                local cosX = math.cos(radX)
                return { x = -math.sin(radZ) * cosX, y = math.cos(radZ) * cosX, z = math.sin(radX) }
            end
            local dir = rotationToDirection(camRot.x, camRot.y, camRot.z)
            local tx = camCoord.x + dir.x * PREVIEW_DIST
            local ty = camCoord.y + dir.y * PREVIEW_DIST
            local tz = camCoord.z + dir.z * PREVIEW_DIST + PREVIEW_Z_OFFSET

            SetEntityCoords(previewPed, tx, ty, tz, false, false, false, true)
            SetEntityHeading(previewPed, camRot.z + 180.0)
            Wait(0)
        end
    end)
end

local function deletePreviewPed()
    if previewPed and DoesEntityExist(previewPed) then
        DeleteEntity(previewPed)
        previewPed = nil
    end
end

local function previewFacialExpression(expression)
    if not previewPed then
        createPreviewPed()
    end
    ClearPedTasks(previewPed)
    SetFacialIdleAnimOverride(previewPed, expression, 0)
end

-- Prévisualisation de démarche sur le ped de preview
local function previewWalkStyle(style)
    if not previewPed then
        createPreviewPed()
    end
    if not style then return end
    ResetPedMovementClipset(previewPed, 0)
    RequestAnimSet(style)
    local timeout = GetGameTimer() + 5000
    while not HasAnimSetLoaded(style) and GetGameTimer() < timeout do
        Wait(10)
    end
    if HasAnimSetLoaded(style) then
        SetPedMovementClipset(previewPed, style, 0.2)
        return
    end
    if RequestClipSet then
        RequestClipSet(style)
        local timeout2 = GetGameTimer() + 5000
        while not HasClipSetLoaded(style) and GetGameTimer() < timeout2 do
            Wait(10)
        end
        if HasClipSetLoaded and HasClipSetLoaded(style) then
            SetPedMovementClipset(previewPed, style, 0.2)
        end
    end
end

-- Sous-menu Animations
local function getOrCreateAnimsMenu()
    if not RMenu:Get(NAMESPACE, 'anims') then
        -- Parent: MainMenu si dispo, sinon Options pour garantir la création
        local parent = MainMenu or getOrCreateMenu()
        local anims = RageUI.CreateSubMenu(parent, 'Animations', 'Démarches & Expressions')
        anims.Closed = function()
            deletePreviewPed()
        end
        RMenu.Add(NAMESPACE, 'anims', anims)
    end
    return RMenu:Get(NAMESPACE, 'anims')
end

-- Ajout: sous-menus dédiés pour Démarches et Humeurs
local function getOrCreateWalksMenu()
    if not RMenu:Get(NAMESPACE, 'walks') then
        local m = RageUI.CreateSubMenu(getOrCreateAnimsMenu(), 'Démarches', 'Choisir une démarche')
        m.Closed = function() end
        RMenu.Add(NAMESPACE, 'walks', m)
    end
    return RMenu:Get(NAMESPACE, 'walks')
end

local function getOrCreateExprMenu()
    if not RMenu:Get(NAMESPACE, 'expr') then
        local m = RageUI.CreateSubMenu(getOrCreateAnimsMenu(), 'Humeurs', 'Choisir une expression')
        m.Closed = function() end
        RMenu.Add(NAMESPACE, 'expr', m)
    end
    return RMenu:Get(NAMESPACE, 'expr')
end
-- Sous-menu: Binds (raccourcis)
local function getOrCreateBindsMenu()
    if not RMenu:Get(NAMESPACE, 'binds') then
        local m = RageUI.CreateSubMenu(getOrCreateAnimsMenu(), 'Binds', 'Associer des touches à vos favoris')
        m.Closed = function() end
        RMenu.Add(NAMESPACE, 'binds', m)
    end
    return RMenu:Get(NAMESPACE, 'binds')
end

-- Ajout: sous-menus dynamiques par catégorie d'emotes, comme Démarches/Humeurs
local function slugifyCategory(name)
    return tostring(name or ''):gsub('%s+', '_'):gsub('[^%w_]', '')
end

local function getOrCreateEmoteCategoryMenu(cat)
    local key = 'emotes_cat_' .. slugifyCategory(cat)
    if not RMenu:Get(NAMESPACE, key) then
        local m = RageUI.CreateSubMenu(getOrCreateAnimsMenu(), cat, 'Choisir une emote')
        m.Closed = function() end
        RMenu.Add(NAMESPACE, key, m)
    end
    return RMenu:Get(NAMESPACE, key)
end

local function anyEmoteCategoryMenuVisible()
    local cats = getEmoteCategories()
    for _, cat in ipairs(cats) do
        if RageUI.Visible(getOrCreateEmoteCategoryMenu(cat)) then
            return true
        end
    end
    return false
end

-- Helpers pour listes
local walkIndex = 1
local exprIndex = 1
-- Ajout: index par catégorie pour les listes d'emotes affichées dans "Catégories (toutes)"
local emoteIndicesByCat = {}
-- Liste ordonnée des catégories à afficher sous forme de listes (mapping exact avec shared/emotes.lua)
local desiredEmoteCategories = {
    "⚽ Sport",
    "✌️ Geste",
    "❓ Arguments",
    "💑 Couple",
    "💺 Assis",
    "🔨 Activité",
    "🔫 Arme",
    "🕺 Danses",
    "🧍 Position",
    "🧍‍♂️ Gang",
    "🧑‍⚕️ Santé",
}

-- Recherche d'emotes
local emoteSearchTerm = ''
local function openTextInput(title, defaultText)
    AddTextEntry('FMMC_KEY_TIP1', title)
    DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', '', defaultText or '', '', '', '', 64)
    while UpdateOnscreenKeyboard() == 0 do Wait(0) end
    if GetOnscreenKeyboardResult() then
        return GetOnscreenKeyboardResult()
    end
    return nil
end

local function findEmotesBySearch(term)
    term = (term or ''):lower()
    local results = {}
    if term == '' then return results end
    if Manny and Manny.Emotes then
        for _, list in pairs(Manny.Emotes) do
            for _, v in ipairs(list) do
                local lbl = (v.label or (v.dict .. '/' .. v.anim) or ''):lower()
                if lbl:find(term, 1, true) then
                    table.insert(results, v)
                end
            end
        end
    end
    return results
end

-- Gestion d'emotes (lecture/arrêt)
local CANCEL_KEY = 73 -- X
stopCurrentEmote = function()
    ClearPedTasks(PlayerPedId())
end

-- Annulation par touche X (globale)
CreateThread(function()
    while true do
        Wait(0)
        if IsControlJustPressed(0, 73) then -- X
            stopCurrentEmote()
        end
    end
end)
playEmote = function(entry)
    local ped = PlayerPedId()
    if not entry or not entry.dict or not entry.anim then return end

    -- Arrête avant de jouer
    ClearPedTasks(ped)

    if entry.dict == 'Scenario' or entry.dict == 'MaleScenario' or entry.dict == 'FemaleScenario' then
        TaskStartScenarioInPlace(ped, entry.anim, 0, true)
        return
    end

    RequestAnimDict(entry.dict)
    local timeout = GetGameTimer() + 5000
    while not HasAnimDictLoaded(entry.dict) and GetGameTimer() < timeout do
        Wait(10)
    end
    if not HasAnimDictLoaded(entry.dict) then
        notifyMsg("Impossible de charger l'animation: "..tostring(entry.dict).."/"..tostring(entry.anim))
        return
    end

    -- Flags 49: upperbody + loop, ajuste si besoin
    TaskPlayAnim(ped, entry.dict, entry.anim, 8.0, -8.0, -1, 49, 0.0, false, false, false)
end

-- === Partagé & Props: helpers ===
local function getClosestPlayer(radius)
    local plyPed = PlayerPedId()
    local plyCoords = GetEntityCoords(plyPed)
    local closest, closestDist
    for _, pid in ipairs(GetActivePlayers()) do
        if pid ~= PlayerId() then
            local ped = GetPlayerPed(pid)
            if DoesEntityExist(ped) then
                local dist = #(plyCoords - GetEntityCoords(ped))
                if (not closestDist or dist < closestDist) and dist <= (radius or 3.0) then
                    closest, closestDist = pid, dist
                end
            end
        end
    end
    return closest, closestDist
end

local function collectSharedEmotes()
    local list = {}
    if Manny and Manny.Emotes then
        -- 1) Catégorie Couple
        if Manny.Emotes['💑 Couple'] then
            for _, v in ipairs(Manny.Emotes['💑 Couple']) do table.insert(list, v) end
        end
        -- 2) Tout dict contenant "@paired@"
        for cat, entries in pairs(Manny.Emotes) do
            for _, v in ipairs(entries) do
                if type(v.dict) == 'string' and v.dict:find('@paired@', 1, true) then
                    table.insert(list, v)
                end
            end
        end
    end
    return list
end

local function collectPropEmotes()
    local list = {}
    if Manny and Manny.Emotes then
        for cat, entries in pairs(Manny.Emotes) do
            for _, v in ipairs(entries) do
                local d = tostring(v.dict or '')
                local a = tostring(v.anim or '')
                -- Scénarios PROP_ ou dicts orientés props
                if (d == 'Scenario' or d == 'MaleScenario' or d == 'FemaleScenario') and a:find('PROP_', 1, true) then
                    table.insert(list, v)
                elseif d:find('@props@', 1, true) or d:find('beachdanceprop', 1, true) or d:find('crowddance_single_props@', 1, true) then
                    table.insert(list, v)
                end
            end
        end
    end
    return list
end

-- Sous-menus dédiés
local function getOrCreateSharedEmotesMenu()
    if not RMenu:Get(NAMESPACE, 'emotes_shared') then
        local m = RageUI.CreateSubMenu(getOrCreateAnimsMenu(), '🤝 Animations partagées', 'Synchroniser avec un joueur proche')
        m.Closed = function() end
        RMenu.Add(NAMESPACE, 'emotes_shared', m)
    end
    return RMenu:Get(NAMESPACE, 'emotes_shared')
end

local function getOrCreatePropEmotesMenu()
    if not RMenu:Get(NAMESPACE, 'emotes_props') then
        local m = RageUI.CreateSubMenu(getOrCreateAnimsMenu(), '📦 Animations avec props', 'Animations utilisant des accessoires')
        m.Closed = function() end
        RMenu.Add(NAMESPACE, 'emotes_props', m)
    end
    return RMenu:Get(NAMESPACE, 'emotes_props')
end

local function getOrCreateFavoritesMenu()
    if not RMenu:Get(NAMESPACE, 'emotes_favorites') then
        local m = RageUI.CreateSubMenu(getOrCreateAnimsMenu(), 'Favoris', 'Vos animations favorites')
        m.Closed = function() end
        RMenu.Add(NAMESPACE, 'emotes_favorites', m)
    end
    return RMenu:Get(NAMESPACE, 'emotes_favorites')
end

-- Partagé: état et événements
local sharedInviteMode = false

RegisterNetEvent('emotes:sharedRequest', function(fromServerId, entry)
    local emotename = 'inconnue'
    if entry then
        if entry.label and entry.label ~= '' then
            emotename = tostring(entry.label)
        elseif entry.dict and entry.anim then
            emotename = string.format('%s/%s', tostring(entry.dict), tostring(entry.anim))
        end
    end

    local decided = false
    local function onAccept()
        decided = true
        TriggerServerEvent('emotes:acceptShared', fromServerId, entry)
        notifyMsg("Vous avez accepté l'animation partagée.")
    end
    local function onDecline()
        decided = true
        notifyMsg('Invitation refusée.')
    end

    local ok = pcall(function()
        exports['fb_ui']:displayRequest("Emote partagée", ("Voulez-vous faire l'émote %s ?"):format(emotename), onAccept, onDecline)
    end)

    if ok then
        return
    end

    -- Fallback si fb_ui n'est pas dispo: touche E pour accepter, X pour refuser
    notifyMsg("Invitation reçue: animation partagée. Appuyez sur E pour accepter, X pour refuser.")
    local start = GetGameTimer()
    while GetGameTimer() - start < 10000 do
        Wait(0)
        if IsControlJustPressed(0, 38) then -- E
            onAccept()
            break
        elseif IsControlJustPressed(0, 73) then -- X
            onDecline()
            break
        end
    end
    if not decided then
        onDecline()
    end
end)

RegisterNetEvent('emotes:startShared', function(entry)
    playEmote(entry)
end)


-- Sous-menu Emotes (à partir de Manny.Emotes)
getOrCreateEmotesMenu = function()
    if not RMenu:Get(NAMESPACE, 'emotes') then
        local m = RageUI.CreateSubMenu(getOrCreateAnimsMenu(), 'Emotes', 'Animations par catégories')
        m.Closed = function()
            stopCurrentEmote()
            -- À la fermeture, basculer vers le MainMenu et masquer Options
            local opt = RMenu:Get(NAMESPACE, 'main')
            if opt then RageUI.Visible(opt, false) end
            if MainMenu then RageUI.Visible(MainMenu, true) end
        end
        RMenu.Add(NAMESPACE, 'emotes', m)
    end
    return RMenu:Get(NAMESPACE, 'emotes')
end

getEmoteCategories = function()
    local cats = {}
    if Manny and Manny.Emotes then
        for k,_ in pairs(Manny.Emotes) do table.insert(cats, k) end
        table.sort(cats)
    end
    return cats
end

-- Helper: ouvrir une catégorie d'emotes par nom (insensible à la casse)
local function openEmoteCategoryByName(name)
    local cats = getEmoteCategories()
    for i,cat in ipairs(cats) do
        if tostring(cat):lower() == tostring(name):lower() then
            emoteCatIndex = i
            emoteSearchTerm = ''
            RageUI.Visible(getOrCreateEmotesMenu(), true)
            return true
        end
    end
    notifyMsg('Catégorie introuvable: '..tostring(name))
    return false
end



function options()
    local menu = getOrCreateMenu()
    -- Ouvrir directement un sous-menu si une cible est définie
    if _G.OptionsOpenTarget == 'anims' then
        -- Assurer que le parent (Options) reste visible pour le rendu si nécessaire
        RageUI.Visible(menu, true)
        RageUI.Visible(getOrCreateAnimsMenu(), true)
        if MainMenu then RageUI.Visible(MainMenu, true) end
    else
        RageUI.Visible(menu, true)
    end
    
    CreateThread(function()
        local maxIterations = 0
        while RageUI.Visible(menu) or RageUI.Visible(getOrCreateAnimsMenu()) or RageUI.Visible(getOrCreateEmotesMenu()) or RageUI.Visible(getOrCreateWalksMenu()) or RageUI.Visible(getOrCreateExprMenu()) or RageUI.Visible(getOrCreateSharedEmotesMenu()) or RageUI.Visible(getOrCreatePropEmotesMenu()) or RageUI.Visible(getOrCreateFavoritesMenu()) or anyEmoteCategoryMenuVisible() do
            Wait(0)
            
            -- Protection contre les boucles infinies
            maxIterations = maxIterations + 1
            if maxIterations > 10000 then
                print("[Options] Thread protection: breaking potential infinite loop")
                break
            end
 
            RageUI.IsVisible(menu, function()
                -- Sélecteur de côté du menu
                local rightLabel = (CurrentMenuSide == 'right') and 'Droite' or 'Gauche'
                RageUI.Button('Position du menu', 'Choisir où afficher le menu (gauche/droite)', { RightLabel = rightLabel }, true, {
                    onSelected = function()
                        local newSide = (CurrentMenuSide == 'right') and 'left' or 'right'
                        SaveMenuSide(newSide)
                    end
                })
 
                -- Boutons d'options (dépendent d'autres ressources/commandes)
                RageUI.Button('Crosshair', nil, { RightLabel = (prefs.crosshair and '~g~Activé' or '~r~Désactivé') }, true, {
                    onSelected = function()
                        savePref('crosshair', not prefs.crosshair)
                        ExecuteCommand('togglecrosshair')
                        notifyMsg('Crosshair ' .. (prefs.crosshair and 'activé' or 'désactivé'))
                    end
                })
                RageUI.Button('Hud', nil, { RightLabel = (prefs.hud and '~g~Activé' or '~r~Désactivé') }, true, {
                    onSelected = function()
                        savePref('hud', not prefs.hud)
                        ExecuteCommand('togglehud')
                    end
                })
                RageUI.Button('Minimaps', nil, { RightLabel = (prefs.minimap and '~g~Activée' or '~r~Désactivée') }, true, {
                    onSelected = function()
                        savePref('minimap', not prefs.minimap)
                        ExecuteCommand('togglemap')
                        notifyMsg('Minimap ' .. (prefs.minimap and 'affichée' or 'masquée'))
                    end
                })
                RageUI.Button('Nom des rues', nil, { RightLabel = (prefs.streetNames and '~g~Activé' or '~r~Désactivé') }, true, {
                    onSelected = function()
                        savePref('streetNames', not prefs.streetNames)
                        ExecuteCommand('rue')
                        notifyMsg('Nom des rues ' .. (prefs.streetNames and 'affiché' or 'masqué'))
                    end
                })
                RageUI.Button('Boussole', nil, { RightLabel = (prefs.compass and '~g~Activée' or '~r~Désactivée') }, true, {
                    onSelected = function()
                        savePref('compass', not prefs.compass)
                        ExecuteCommand('boussole')
                        notifyMsg('Boussole ' .. (prefs.compass and 'affichée' or 'masquée'))
                    end
                })

                -- (Supprimé) Entrée Animations depuis Options

                -- Cases à cocher (compatibles RageUI)
                RageUI.Checkbox('Cinématique', nil, stateCinematic, {}, {
                    onChecked = function()
                        stateCinematic = true
                        notifyMsg('Mode cinématique: activé')
                    end,
                    onUnChecked = function()
                        stateCinematic = false
                        notifyMsg('Mode cinématique: désactivé')
                    end
                })

                RageUI.Checkbox('Meilleur frein', nil, stateBetterBrakes, {}, {
                    onChecked = function()
                        stateBetterBrakes = true
                        notifyMsg('Meilleur frein: activé')
                    end,
                    onUnChecked = function()
                        stateBetterBrakes = false
                        notifyMsg('Meilleur frein: désactivé')
                    end
                })

                RageUI.Button('Freecam', nil, {}, true, {
                    onSelected = function() ExecuteCommand('freecam') end
                })
                RageUI.Button('Notification aide', nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand('help')
                    end
                })
             end)
 
             -- Rendu du sous-menu Animations
             RageUI.IsVisible(getOrCreateAnimsMenu(), function()
                 -- Section principale (comme sur le screen)
                 RageUI.Button('🚶 Démarches', nil, { RightLabel = '>>>' }, true, {}, getOrCreateWalksMenu())
                 RageUI.Button('😃 Humeurs', nil, { RightLabel = '>>>' }, true, {}, getOrCreateExprMenu())
                 RageUI.Button('🤝 Animations partagées', 'Synchroniser une animation avec le joueur le plus proche, ou la jouer en solo.', { RightLabel = '>>>' }, true, {}, getOrCreateSharedEmotesMenu())
                 RageUI.Button('📦 Animations avec props', 'Animations utilisant des accessoires', { RightLabel = '>>>' }, true, {}, getOrCreatePropEmotesMenu())
                 RageUI.Button('🔫 Armes', nil, {}, true, { onSelected = function() ExecuteCommand('wam') end })
                 RageUI.Button('📻 Radio', nil, {}, true, { onSelected = function() ExecuteCommand('radio') end })
                 RageUI.Button('🖼️ Overlay', 'Afficher/Masquer HUD', { RightLabel = (prefs.hud and '~g~Activé' or '~r~Désactivé') }, true, {
                     onSelected = function()
                         savePref('hud', not prefs.hud)
                         ExecuteCommand('togglehud')
                         notifyMsg('HUD ' .. (prefs.hud and 'activé' or 'désactivé'))
                     end
                 })
                 RageUI.Button('🔢 Binds', 'Associer des touches à vos favoris', { RightLabel = '>>>' }, true, {}, getOrCreateBindsMenu())
                 RageUI.Button('❤️ Favoris', 'Voir et jouer vos animations favorites', { RightLabel = '>>>' }, true, {
                     onSelected = function()
                         requestFavorites()
                     end
                 }, getOrCreateFavoritesMenu())
                 RageUI.Button('🧑‍🤝‍🧑 Vos emotes', nil, { RightLabel = '🔒' }, false, {})
                 -- Catégories d'emotes affichées directement ici
                 RageUI.Separator("Catégories d'emotes")
                 local cats = getEmoteCategories()
                 for i, cat in ipairs(cats) do
                     RageUI.Button(cat, nil, { RightLabel = '>>>' }, true, {
                         onSelected = function()
                             emoteCatIndex = i
                             emoteIndex = 1
                             emoteSearchTerm = ''
                             RageUI.Visible(getOrCreateEmotesMenu(), true)
                         end
                     })
                 end

                 RageUI.Separator('Rechercher')
                 RageUI.Button('🔎 Rechercher', 'Chercher une emote par nom', { RightLabel = (emoteSearchTerm ~= '' and ('"'..emoteSearchTerm..'"') or '') }, true, {
                     onSelected = function()
                         local input = openTextInput('Rechercher une emote', emoteSearchTerm)
                         if input then
                             emoteSearchTerm = input
                             RageUI.Visible(getOrCreateEmotesMenu(), true)
                         end
                     end
                 })

                 -- Navigation par catégories: utilisez le bouton ci-dessus pour ouvrir le sous-menu Emotes

                 RageUI.Button('📛 Debug le ped', nil, {}, true, {
                     onSelected = function()
                         deletePreviewPed()
                     end
                 })
             end)

             -- Rendu du sous-menu Démarches
             RageUI.IsVisible(getOrCreateWalksMenu(), function()
                 local labels = {}
                for i, v in ipairs(walkStyles) do labels[i] = v.label or v.style end
                RageUI.Button('Style actuel', nil, { RightLabel = (currentWalkStyle or '~c~Par défaut') }, true, {})
                RageUI.List('Démarches disponibles', labels, walkIndex, nil, {}, true, {
                     onListChange = function(idx)
                         walkIndex = idx
                     end
                 })
                RageUI.Button('Appliquer', nil, {}, true, {
                    onSelected = function()
                        local chosen = walkStyles[walkIndex]
                        if chosen and chosen.style then
                            setWalkStyle(chosen.style)
                            currentWalkStyle = chosen.style
                        end
                    end
                })
                RageUI.Button('↩️ Réinitialiser', 'Revenir au style par défaut', {}, true, {
                    onSelected = function()
                        ResetPedMovementClipset(PlayerPedId(), 0)
                        currentWalkStyle = nil
                    end
                })
             end)

             -- Rendu du sous-menu Humeurs
             RageUI.IsVisible(getOrCreateExprMenu(), function()
                 local labels = {}
                for i, v in ipairs(expressions) do labels[i] = v.label or v.expression end
                RageUI.Button('Humeur actuelle', nil, { RightLabel = (currentExpression or '~c~Neutre') }, true, {})
                RageUI.List('Expressions disponibles', labels, exprIndex, nil, {}, true, {
                     onListChange = function(idx)
                         exprIndex = idx
                     end
                 })
                 RageUI.Button('Appliquer', nil, {}, true, {
                     onSelected = function()
                         local chosen = expressions[exprIndex]
                         if chosen and chosen.expression then
                             setFacialExpression(chosen.expression)
                             currentExpression = chosen.expression
                         end
                     end
                 })
                 RageUI.Button('👁️ Prévisualiser', nil, {}, true, {
                     onSelected = function()
                         local chosen = expressions[exprIndex]
                         if chosen and chosen.expression then
                             previewFacialExpression(chosen.expression)
                         end
                     end
                 })
                 RageUI.Button('↩️ Réinitialiser', 'Revenir à l’expression par défaut', {}, true, {
                     onSelected = function()
                         ClearFacialIdleAnimOverride(PlayerPedId())
                         currentExpression = nil
                     end
                 })
             end)

             -- Sous-menu: Animations partagées
             RageUI.IsVisible(getOrCreateSharedEmotesMenu(), function()
                 RageUI.Checkbox('Mode invitation', 'Si activé, en sélectionnant une animation vous inviterez le joueur le plus proche à la synchroniser.', sharedInviteMode, {}, {
                     onChecked = function() sharedInviteMode = true end,
                     onUnChecked = function() sharedInviteMode = false end
                 })

                 local sharedList = collectSharedEmotes()
                 for _, entry in ipairs(sharedList) do
                     local lbl = entry.label or (entry.dict .. '/' .. entry.anim)
                     RageUI.Button(lbl, nil, {}, true, {
                         onSelected = function()
                             if sharedInviteMode then
                                 local pid = getClosestPlayer(3.0)
                                 if not pid then
                                     notifyMsg('Aucun joueur proche pour partager cette animation.')
                                     return
                                 end
                                 local targetServerId = GetPlayerServerId(pid)
                                 TriggerServerEvent('emotes:requestShared', targetServerId, entry)
                                 notifyMsg('Invitation envoyée au joueur proche...')
                             else
                                 playEmote(entry)
                             end
                         end
                     })
                 end
             end)

             -- Sous-menu: Binds
             RageUI.IsVisible(getOrCreateBindsMenu(), function()
                 if not _bindsFavsOnce then
                     requestFavorites()
                     _bindsFavsOnce = true
                 end
                 local slotLabels = {}
                 for i=1, MAX_BIND_SLOTS do slotLabels[i] = '#'..i end

                 RageUI.List('Slot', slotLabels, selectedBindSlot, 'Choisissez le slot à configurer', {}, true, {
                     onListChange = function(i)
                         selectedBindSlot = i
                     end
                 })

                 RageUI.Separator('Actuel: '..getBindLabel(selectedBindSlot))

                 if #favoritesList == 0 then
                     RageUI.Separator('~o~Ajoutez des favoris via le menu Favoris')
                 end
                 local favLabels = { 'Aucun (effacer)' }
                 for i, e in ipairs(favoritesList) do
                     favLabels[i+1] = e.label or (e.dict..'/'..e.anim)
                 end

                 RageUI.List('Favori à assigner', favLabels, selectedFavoriteIndex, nil, {}, true, {
                     onListChange = function(i)
                         selectedFavoriteIndex = i
                     end
                 })

                 RageUI.Button('Appliquer', 'Associe le favori au slot sélectionné', { RightLabel = '✔️' }, true, {
                     onSelected = function()
                         if selectedFavoriteIndex == 1 then
                             clearBind(selectedBindSlot)
                             notifyMsg('Slot #'..selectedBindSlot..' effacé')
                         else
                             local entry = favoritesList[selectedFavoriteIndex - 1]
                             if entry then
                                 saveBind(selectedBindSlot, entry)
                                 notifyMsg('Assigné: '..(entry.label or (entry.dict..'/'..entry.anim))..' → slot #'..selectedBindSlot)
                             else
                                 notifyMsg('~r~Favori introuvable')
                             end
                         end
                     end
                 })

                 RageUI.Button('Tester', 'Joue le favori du slot sélectionné', { RightLabel = '▶️' }, true, {
                     onSelected = function()
                         playBind(selectedBindSlot)
                     end
                 })

                 RageUI.Separator('Astuce: liez chaque commande favemote# à une touche')
             end)
             -- Sous-menu: Animations avec props
             RageUI.IsVisible(getOrCreatePropEmotesMenu(), function()
                 local propList = collectPropEmotes()
                 for _, entry in ipairs(propList) do
                     local lbl = entry.label or (entry.dict .. '/' .. entry.anim)
                     RageUI.Button(lbl, nil, {}, true, {
                         onSelected = function()
                             playEmote(entry)
                         end
                     })
                 end
             end)
             -- Sous-menu: Favoris
             RageUI.IsVisible(getOrCreateFavoritesMenu(), function()
                 if #favoritesList == 0 then
                     RageUI.Separator('~o~Aucun favori')
                     RageUI.Button('Actualiser', nil, { RightLabel = '↻' }, true, {
                         onSelected = function()
                             requestFavorites()
                         end
                     })
                 else
                     RageUI.Button('Actualiser', nil, { RightLabel = '↻' }, true, {
                         onSelected = function()
                             requestFavorites()
                         end
                     })
                     for i, entry in ipairs(favoritesList) do
                         local lbl = entry.label or (entry.dict..'/'..entry.anim)
                         local k = emoteKey(entry)
                         selectedActionByEmote[k] = selectedActionByEmote[k] or 1
                         local actions = { '▶️ Jouer', '👁️ Prévisualiser', '💔 Retirer des favoris' }
                         RageUI.List(lbl, actions, selectedActionByEmote[k], nil, {}, true, {
                             onListChange = function(idx)
                                 selectedActionByEmote[k] = idx
                             end,
                             onSelected = function()
                                 local idx = selectedActionByEmote[k]
                                 if idx == 1 then
                                     playEmote(entry)
                                 elseif idx == 2 then
                                     previewEmote(entry)
                                 elseif idx == 3 then
                                     removeFavorite(entry)
                                 end
                             end
                         })
                     end
                 end
             end)
             -- Rendu du sous-menu Emotes
             RageUI.IsVisible(getOrCreateEmotesMenu(), function()
                 local categories = getEmoteCategories()
                 
                 -- Mode recherche: afficher les résultats si un terme est saisi
                 if emoteSearchTerm ~= '' then
                     local results = findEmotesBySearch(emoteSearchTerm)
                     if #results == 0 then
                         RageUI.Separator('~o~Aucun résultat pour "'..emoteSearchTerm..'"')
                     else
                        local labels = {}
                        for i,v in ipairs(results) do labels[i] = v.label or (v.dict..'/'..v.anim) end
                        RageUI.Separator('Résultats: "'..emoteSearchTerm..'"')
                        for i, chosen in ipairs(results) do
                            local lbl = labels[i]
                            local k = emoteKey(chosen)
                           if isFavorited(chosen) then lbl = lbl .. ' ~o~❤️' end
                            local actions = isFavorited(chosen) and { '▶️ Jouer', '👁️ Prévisualiser', '💔 Retirer des favoris' } or ACTIONS
                            selectedActionByEmote[k] = selectedActionByEmote[k] or 1
                            RageUI.List(lbl, actions, selectedActionByEmote[k], nil, {}, true, {
                               onListChange = function(idx)
                                    selectedActionByEmote[k] = idx
                                end,
                                onSelected = function()
                                    local idx = selectedActionByEmote[k]
                                    if idx == 1 then
                                        playEmote(chosen)
                                    elseif idx == 2 then
                                        previewEmote(chosen)
                                    elseif idx == 3 then
                                        if isFavorited(chosen) then
                                            removeFavorite(chosen)
                                        else
                                            addFavorite(chosen)
                                        end
                                    end
                                end
                            })
                        end
                     end

                     RageUI.Button('Effacer la recherche', nil, { RightLabel = '⌫' }, true, {
                         onSelected = function()
                             emoteSearchTerm = ''
                             emoteIndex = 1
                         end
                     })
                 else
                     -- Mode catégories par défaut
                     if #categories == 0 then
                         RageUI.Separator('~r~Aucune catégorie trouvée (shared/emotes.lua)')
                         return
                     end

                     RageUI.List('Catégorie', categories, emoteCatIndex, nil, {}, true, {
                         onListChange = function(i)
                             emoteCatIndex = i
                             emoteIndex = 1
                         end
                     })

                    local currentCat = categories[emoteCatIndex]
                    local entries = (Manny and Manny.Emotes and Manny.Emotes[currentCat]) or {}
                    local labels = {}
                    for i,v in ipairs(entries) do labels[i] = v.label or (v.dict..'/'..v.anim) end
                    if #labels == 0 then
                        RageUI.Separator('~r~Aucune emote dans cette catégorie')
                    else
                        RageUI.List('Emote', labels, emoteIndex, nil, {}, true, {
                            onListChange = function(i)
                                emoteIndex = i
                            end,
                            onSelected = function()
                                local chosen = entries[emoteIndex]
                                playEmote(chosen)
                            end
                        })
                        for i, chosen in ipairs(entries) do
                            local lbl = labels[i]
                            local k = emoteKey(chosen)
                            if isFavorited(chosen) then lbl = lbl .. ' ~o~❤️' end
                            local actions = isFavorited(chosen) and { '▶️ Jouer', '👁️ Prévisualiser', '💔 Retirer des favoris' } or ACTIONS
                            selectedActionByEmote[k] = selectedActionByEmote[k] or 1
                            RageUI.List(lbl, actions, selectedActionByEmote[k], nil, {}, true, {
                                onListChange = function(idx)
                                    selectedActionByEmote[k] = idx
                                end,
                                onSelected = function()
                                    local idx = selectedActionByEmote[k]
                                    if idx == 1 then
                                        playEmote(chosen)
                                    elseif idx == 2 then
                                        previewEmote(chosen)
                                   elseif idx == 3 then
                                        if isFavorited(chosen) then
                                            removeFavorite(chosen)
                                        else
                                            addFavorite(chosen)
                                        end
                                    end
                                end
                            })
                        end
                     end
                 end
             end)


             if IsControlJustPressed(0, 73) then
                 stopCurrentEmote()
             end
         end
     end)

     -- Reset de la cible après ouverture
     _G.OptionsOpenTarget = nil
end

     -- Raccourci global: ouvrir directement la section Animations (anims)
     function openAnimationsMenuDirect()
        _G.OptionsOpenTarget = 'anims'
        if options then
            options()
            -- Assurer explicitement l’ouverture du sous-menu Animations
            RageUI.Visible(getOrCreateAnimsMenu(), true)
        else
            print('[F5] options() introuvable. Assurez-vous que Client/options.lua est chargé.')
        end
    end

-- Favorites: client cache and helpers
favoritesList = favoritesList or {}
favoritesSet = favoritesSet or {}
emoteKey = function(entry)
    if not entry then return '' end
    return tostring(entry.dict)..'|'..tostring(entry.anim)
end
selectedActionByEmote = {}
ACTIONS = { '▶️ Jouer', '👁️ Prévisualiser', '❤️ Mettre en favoris' }

isFavorited = function(entry)
    return favoritesSet[emoteKey(entry)] == true
end

local function setFavorited(entry, favored)
    local k = emoteKey(entry)
    favoritesSet[k] = favored and true or nil
    if favored then
        local existed = false
        for _, e in ipairs(favoritesList) do
            if emoteKey(e) == k then existed = true break end
        end
        if not existed then table.insert(favoritesList, entry) end
    else
        for i=#favoritesList,1,-1 do
            if emoteKey(favoritesList[i]) == k then table.remove(favoritesList, i) end
        end
    end
end

requestFavorites = function()
    TriggerServerEvent('emotes:favorites:list')
end
RegisterNetEvent('emotes:favorites:list:resp', function(rows)
    favoritesList = {}
    favoritesSet = {}
    if type(rows) == 'table' then
        for _, r in ipairs(rows) do
            local entry = { dict = r.dict, anim = r.anim, label = r.label }
            table.insert(favoritesList, entry)
            favoritesSet[emoteKey(entry)] = true
        end
    end
end)

addFavorite = function(entry)
    if not entry or not entry.dict or not entry.anim then return end
    TriggerServerEvent('emotes:favorites:add', entry.dict, entry.anim, entry.label or nil)
    setFavorited(entry, true)
    notifyMsg('Ajouté aux favoris')
end

removeFavorite = function(entry)
    if not entry or not entry.dict or not entry.anim then return end
    TriggerServerEvent('emotes:favorites:remove', entry.dict, entry.anim)
    setFavorited(entry, false)
    notifyMsg('Retiré des favoris')
end

-- Preview an emote on the preview ped
previewEmote = function(entry)
    if not entry or not entry.dict or not entry.anim then return end
    if not previewPed then
        createPreviewPed()
    end
    ClearPedTasks(previewPed)
    if entry.dict == 'Scenario' or entry.dict == 'MaleScenario' or entry.dict == 'FemaleScenario' then
        TaskStartScenarioInPlace(previewPed, entry.anim, 0, true)
        return
    end
    RequestAnimDict(entry.dict)
    local timeout = GetGameTimer() + 5000
    while not HasAnimDictLoaded(entry.dict) and GetGameTimer() < timeout do Wait(10) end
    if not HasAnimDictLoaded(entry.dict) then
        notifyMsg("Impossible de charger l'animation: "..tostring(entry.dict).."/"..tostring(entry.anim))
        return
    end
    TaskPlayAnim(previewPed, entry.dict, entry.anim, 8.0, -8.0, -1, 49, 0.0, false, false, false)
end

-- Ne pas écraser le namespace Manny si déjà défini par des scripts partagés (ex: shared/ipl.lua)
Manny = Manny or Kenshi or {}
Manny.VehicleCategories = Manny.VehicleCategories or {
    ["Compacts"] = {"asbo", "blista", "brioso", "club", "dilettante", "issi2", "issi3", "issi4", "issi5", "issi6", "kanjo", "panto", "prairie", "rhapsody"},
    ["Coupes"] = {"cogcabrio", "exemplar", "f620", "felon", "felon2", "jackal", "oracle", "oracle2", "sentinel", "sentinel2", "windsor", "windsor2", "zion", "zion2"},
    ["Muscle"] = {"blade", "buccaneer", "buccaneer2", "chino", "chino2", "clique", "coquette3", "deviant", "dominator", "dominator2", "dominator3", "dominator4", "dominator5", "dominator6", "dukes", "dukes2", "dukes3", "faction", "faction2", "faction3", "ellie", "gauntlet", "gauntlet2", "gauntlet3", "gauntlet4", "gauntlet5", "hermes", "hotknife", "hustler", "impaler", "impaler2", "impaler3", "impaler4", "imperator", "imperator2", "imperator3", "lurcher", "moonbeam", "moonbeam2", "nightshade", "peyote2", "phoenix", "picador", "ratloader", "ratloader2", "ruiner", "ruiner2", "ruiner3", "sabregt", "sabregt2", "slamvan", "slamvan2", "slamvan3", "slamvan4", "slamvan5", "slamvan6", "stalion", "stalion2", "tampa", "tampa3", "tulip", "vamos", "vigero", "virgo", "virgo2", "virgo3", "voodoo", "voodoo2", "yosemite", "yosemite2", "yosemite3"},
    ["Off-Road"] = {"bifta", "blazer", "blazer2", "blazer3", "blazer4", "blazer5", "bodhi2", "brawler", "caracara", "caracara2", "dloader", "dubsta3", "dune", "dune2", "dune3", "dune4", "dune5", "hellion", "kalahari", "kamacho", "mesa3", "outlaw", "rancherxl", "rancherxl2", "rebel", "rebel2", "riata", "sandking", "sandking2", "trophytruck", "trophytruck2", "vagrant", "verus", "winky"},
    ["Sedans"] = {"asea", "asea2", "asterope", "cog55", "cog552", "cognoscenti", "cognoscenti2", "emperor", "emperor2", "emperor3", "fugitive", "glendale", "glendale2", "ingot", "intruder", "premier", "primo", "primo2", "regina", "romero", "schafter2", "schafter5", "schafter6", "stafford", "stanier", "stratum", "stretch", "superd", "surge", "tailgater", "warrener", "warrener2", "washington"},
    ["Sports"] = {"alpha", "banshee", "bestiagts", "buffalo", "buffalo2", "buffalo3", "carbonizzare", "comet2", "comet3", "comet4", "comet5", "comet6", "coquette", "drafter", "elegy", "elegy2", "feltzer2", "flashgt", "furoregt", "futo", "futo2", "gb200", "hotring", "italigto", "jugular", "jester", "jester2", "jester3", "khamelion", "kuruma", "kuruma2", "locust", "lynx", "massacro", "massacro2", "neo", "neon", "ninef", "ninef2", "omnis", "paragon", "paragon2", "pariah", "penumbra", "penumbra2", "raiden", "rapidgt", "rapidgt2", "raptor", "revolter", "ruston", "schafter3", "schafter4", "schlagen", "schwarzer", "sentinel3", "seven70", "specter", "specter2", "streiter", "sugoi", "sultan", "sultan2", "sultan3", "sultanrs", "surano", "tampa2", "tropos", "verlierer2", "veto", "veto2", "vstr"},
    ["Super"] = {"adder", "autarch", "banshee2", "bullet", "cheetah", "cyclone", "deveste", "emerus", "entity2", "entityxf", "fmj", "furia", "infernus", "italigtb", "italigtb2", "krieger", "le7b", "nero", "nero2", "osiris", "penetrator", "pfister811", "prototipo", "reaper", "s80", "sc1", "scramjet", "sheava", "taipan", "tempesta", "tezeract", "thrax", "tigon", "torero", "turismor", "tyrant", "tyrus", "vacca", "vagner", "visione", "voltic", "voltic2", "xa21", "zentorno", "zorrusso"},
    ["SUVs"] = {"baller", "baller2", "baller3", "baller4", "baller5", "baller6", "bjxl", "cavalcade", "cavalcade2", "contender", "dubsta", "dubsta2", "fq2", "granger", "granger2", "gresley", "habanero", "huntley", "landstalker", "landstalker2", "mesa", "mesa2", "novak", "patriot", "patriot2", "radi", "rebla", "rocoto", "seminole", "seminole2", "serrano", "toros", "xls", "xls2"},
    ["Vans"] = {"bison", "bison2", "bison3", "bobcatxl", "burrito", "burrito2", "burrito3", "burrito4", "burrito5", "camper", "gburrito", "gburrito2", "journey", "minivan", "minivan2", "paradise", "pony", "pony2", "rumpo", "rumpo2", "rumpo3", "speedo", "speedo2", "speedo4", "surfer", "surfer2", "taco", "tourbus", "youga", "youga2", "youga3"},
    ["Emergency"] = {"ambulance", "firetruk", "lguard", "bcpd10", "bufsxtrafpol", "coach2", "command", "gwarden7", "inaugural2", "maverick2", "nscouttrafpol", "polalamop2", "polbikeb", "polbuffalop",  "polbuffalop2",  "polcarap",  "polfugitivep",  "polgauntletp", "policejpheli", "polscoutp", "polspeedop", "polstalkerp", "polstanierp", "poltorencep", "roadrunner3", "swatinsur", "swatstoc", "swatvanr2", "sheriff2"},
    ["Motorcycles"] = {"akuma", "avarus", "bagger", "bati", "bati2", "bf400", "carbonrs", "chimera", "cliffhanger", "daemon", "daemon2", "defiler", "diablous", "diablous2", "double", "enduro", "esskey", "faggio", "faggio2", "faggio3", "fcr", "fcr2", "gargoyle", "hakuchou", "hakuchou2", "hexer", "innovation", "lectro", "manchez", "manchez2", "nemesis", "nightblade", "oppresor", "oppresor2", "pcj", "ratbike", "ruffian", "sanchez", "sanchez2", "sanctus", "shotaro", "sovereign", "stryder", "thrust", "vader", "vindicator", "vortex", "wolfsbane", "zombiea", "zombieb"},
    ["Imports"] = {"scharmann", "spritzer"},
    ["Industrial"] = {"bulldozer", "cutter", "dump", "flatbed", "guardian", "handler", "mixer", "mixer2", "rubble", "tiptruck", "tiptruck2"},
    ["DLC Gabz"] = {"gb811s2", "gbadmiral", "gbargento7f", "gbbanshees", "gbbisonhf", "gbbisonstx", "gbboxboy", "gbboxboyft", "gbbriosof", "tiptruck",  "gbclubxr", "gbcometcl", "gbcomets1t", "gbcomets2r", "gbdominatorgsx", "gbeon", "gbemerussb1", "gbhades", "gbharmann", "gbimpaler", "gbirisz", "gbissimetro", "gbkomodagt", "gbesperta","gbtaxiargento7f", "gbtaxieon", "gbesperta","gbneonct","gbnexusrr","gbprospero","gbraidillon","gbronin","gbsapphire","gbschlagenr","gbschlagensp","gbschrauber","gbschwartzers","gbsentinelgts","gbsidewinder","gbsolace","gbsolacev","gbstanierle","gbtaxistanierle","gbstarlight","gbtaxistarlight","gbsultanrsx","gbtahomagt","gbtenfr","gbterrorizer","gbtr3s","gbturismogt","gbturismogts","gbvivant","gbvivantgrb","gbvoyager","gbvoyager2","gbvoyagerb","gbvoyagerb2","gbvoyagerg"}
}


RegisterNetEvent("client:triggerEarthquake")
AddEventHandler("client:triggerEarthquake", function()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local duration = 10
    local intensity = 1.0

    Citizen.CreateThread(function()
        local endTime = GetGameTimer() + (duration * 1000)
        while GetGameTimer() < endTime do
            local offsetX = math.random(-100, 100) / 100.0 * intensity
            local offsetY = math.random(-100, 100) / 100.0 * intensity
            local offsetZ = math.random(-50, 50) / 100.0 * intensity

            SetEntityCoords(playerPed, playerCoords.x + offsetX, playerCoords.y + offsetY, playerCoords.z + offsetZ)
            ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", intensity)
            Citizen.Wait(50)
        end
        ClearPedTasksImmediately(playerPed)
    end)

    notify("~r~Séisme déclenché !")
end)


local math_random = math.random
local eq = false
local forceValue = 1000.0

-- Valeurs par défaut sûres pour éviter les comparaisons avec nil
-- Caméra
local camShakeType = "SMALL_EXPLOSION_SHAKE"
local camShakeIntensity = 1.0
-- Ragdoll PNJ / Joueur
local pedRagdollChance = 0.02
local pedRagdollTime = 500
local pedRagdollRecoveryTime = 500
local playerRagdollChance = 0.05
local playerRagdollTime = 1000
local playerRagdollRecoveryTime = 1000

function StartEarthquake(force, frequency, direction, seed)
	if (eq) then return end

	eq = true

	-- Paramètres avec valeurs par défaut si absents
	forceValue = tonumber(force) or forceValue

	if type(seed) == 'number' then
		math.randomseed(seed)
	end

	local dir = tonumber(direction) or 0.5
	local freq = tonumber(frequency) or 2
	local inverseDirection = 1.0 - dir

	local ped = PlayerPedId()
	local isInAirOrWater = IsEntityInAir(ped) or IsEntityInWater(ped) or IsEntityInAir(GetVehiclePedIsIn(ped)) or IsEntityInWater(GetVehiclePedIsIn(ped))
	if (not isInAirOrWater) then
		ShakeGameplayCam(camShakeType, camShakeIntensity)
	end

	while (eq) do
		ped = PlayerPedId()

		local isPlayerInAir = IsEntityInAir(ped) or IsEntityInWater(ped) or IsEntityInAir(GetVehiclePedIsIn(ped)) or IsEntityInWater(GetVehiclePedIsIn(ped))
		if (not isInAirOrWater and isPlayerInAir) then
			isInAirOrWater = true
			StopGameplayCamShaking(true)
		elseif (isInAirOrWater and not isPlayerInAir) then
			isInAirOrWater = false
			ShakeGameplayCam(camShakeType, camShakeIntensity)
		end

		if (not isPlayerInAir and not isInAirOrWater and not IsGameplayCamShaking()) then
			ShakeGameplayCam(camShakeType, camShakeIntensity)
		end

		ProcessEntities(ped, dir, inverseDirection)

		Wait(math.max(0, math.floor(1000 / freq)))

		ProcessEntities(ped, dir, inverseDirection)

		Wait(math.max(0, math.floor(1000 / freq)))
	end

	StopGameplayCamShaking(true)

	Wait(1000)

	StopGameplayCamShaking(true)
end

function StopEarthquake()
	eq = false
end

local flip = -1
function ProcessEntities(ped, direction, inverseDirection)
	flip = -flip

	local vehicles = GetVehicles()
	for i = 1, #vehicles do
		local appliedForce = GetRandomForceValue()
		local class = GetVehicleClass(vehicles[i])
		if (class == 8 or class == 13) then
			ApplyForceToEntity(vehicles[i], 3,  flip * 0.2 * appliedForce * direction, flip * 0.2 * appliedForce * inverseDirection, 0.0,  0.0, 0.0, GetEntityHeight(vehicles[i]),  0, false, true, false, false, true)
		else
			ApplyForceToEntity(vehicles[i], 3,  flip * appliedForce * direction, flip * appliedForce * inverseDirection, 0.0,  0.0, 0.0, GetEntityHeight(vehicles[i]),  0, false, true, false, false, true)
		end
	end

	local objects = GetObjects()
	for i = 1, #objects do
		local appliedForce = GetRandomForceValue()
		ApplyForceToEntity(objects[i], 3,  flip * appliedForce * direction * 0.001, flip * appliedForce * inverseDirection * 0.001, 0.0,  0.0, 0.0, GetEntityHeight(objects[i]),  0, false, true, true, false, true)
	end

	local peds = GetPeds()
	for i = 1, #peds do
		if (math_random() < pedRagdollChance) then
			local pos = flip * GetEntityForwardVector(peds[i])
			SetPedToRagdollWithFall(peds[i], pedRagdollTime, pedRagdollRecoveryTime, 1, pos.x, pos.y, pos.z, 1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
		end
	end

	if (math_random() < playerRagdollChance and not IsPedInAnyVehicle(ped)) then
		local pos = flip * GetEntityForwardVector(ped)
		SetPedToRagdollWithFall(ped, playerRagdollTime, playerRagdollRecoveryTime, 1, pos.x, pos.y, pos.z, 1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
	end
end

function GetVehicles()
	local vehicles = {}

	local loadedVehicles = GetGamePool("CVehicle")
	for i = 1, #loadedVehicles do
		if (DoesEntityExist(loadedVehicles[i]) and NetworkHasControlOfEntity(loadedVehicles[i]) and not IsEntityInAir(loadedVehicles[i]) and not IsEntityInWater(loadedVehicles[i])) then
			vehicles[#vehicles + 1] = loadedVehicles[i]
		end
	end

	return vehicles
end

function GetObjects()
	local objects = {}

	local position = GetFinalRenderedCamCoord()

	local loadedObjects = GetGamePool("CObject")
	for i = 1, #loadedObjects do
		if (DoesEntityExist(loadedObjects[i]) and (GetEntityShortestSideLength(loadedObjects[i]) < 1.0 or not IsEntityStatic(loadedObjects[i])) and #(position - GetEntityCoords(loadedObjects[i])) < 50.0 and not NetworkGetEntityIsNetworked(loadedObjects[i]) and not IsEntityInAir(loadedObjects[i])) then
			objects[#objects + 1] = loadedObjects[i]
		end
	end

	return objects
end

function GetPeds()
	local peds = {}

	local position = GetFinalRenderedCamCoord()

	local playerPed = PlayerPedId()

	local loadedPeds = GetGamePool("CPed")
	for i = 1, #loadedPeds do
		if (playerPed ~= loadedPeds[i] and DoesEntityExist(loadedPeds[i]) and NetworkHasControlOfEntity(loadedPeds[i]) and #(position - GetEntityCoords(loadedPeds[i])) < 100.0 and not IsEntityInAir(loadedPeds[i])) then
			peds[#peds + 1] = loadedPeds[i]
		end
	end

	return peds
end

function GetEntityHeight(entity)
	local min, max = GetModelDimensions(GetEntityModel(entity))
	return (max.z - min.z) * 0.5
end

function GetEntityShortestSideLength(entity)
	local min, max = GetModelDimensions(GetEntityModel(entity))
	local sizeX, sizeY, sizeZ = max.x - min.x, max.y - min.y, max.z - min.z
	if (sizeX < sizeY and sizeX < sizeZ) then
		return sizeX
	elseif (sizeY < sizeZ) then
		return sizeY
	end

	return sizeZ
end

function GetRandomForceValue()
	return forceValue * (1.5 - math_random())
end

AddStateBagChangeHandler("earthquake", nil, function(bagName, key, value, _unused, replicated)
	if (value) then
		StartEarthquake(value[1], value[2], value[3], value[4])
	else
		StopEarthquake()
	end
end)

CreateThread(function()
	local earthquake = GlobalState.earthquake
	if (earthquake) then
		StartEarthquake(earthquake[1], earthquake[2], earthquake[3], earthquake[4])
		ShakeGameplayCam("ROAD_VIBRATION_SHAKE", 2.0)
	end
end)

-- Nettoyage sûr lors du restart/stop de la ressource pour éviter les boucles bloquantes
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    -- Fermer les menus RageUI afin d'éviter les threads de rendu persistants
    if RageUI and RageUI.CloseAll then
        RageUI.CloseAll()
    end
    -- Supprimer le ped de prévisualisation si présent
    if deletePreviewPed then
        deletePreviewPed()
    end
    -- Arrêter toute animation en cours
    if stopCurrentEmote then
        stopCurrentEmote()
    end
    -- Désactiver tout effet sismique en cours
    eq = false
    -- Purger le cache de freinage pour éviter des accès à des entités obsolètes
    _betterBrakeCache = {}
end)
