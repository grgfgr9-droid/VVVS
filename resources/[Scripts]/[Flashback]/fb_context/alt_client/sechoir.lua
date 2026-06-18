local ECM = exports["fb_context"]
local sechoirsWithWeed = {}

-- Charger la configuration depuis le fichier partagé
local Config = Config.WeedDrying or {}

-- Variables globales pour le séchage
local dryingTimers = {}
local playerPlants = {}

-- Système DUI
local DUIs = {}
local scaleformHandle = nil
local scaleformName = "dui_texture"

local function EnsureScaleform()
    if not scaleformHandle or not HasScaleformMovieLoaded(scaleformHandle) then
        scaleformHandle = RequestScaleformMovie(scaleformName)
        while not HasScaleformMovieLoaded(scaleformHandle) do Wait(10) end
    end
    return scaleformHandle
end

local function GetOrCreateDUI(netId)
    if DUIs[netId] then return DUIs[netId] end

    local txdName = "dui_txd_" .. netId
    local texName = "dui_tex_" .. netId
    
    local duiUrl = ("https://cfx-nui-%s/web/index.html"):format(GetCurrentResourceName())
    local duiHandle = CreateDui(duiUrl, 512, 512)
    
    -- Attendre que le handle soit prêt
    local timeout = GetGameTimer() + 1000
    while not GetDuiHandle(duiHandle) and GetGameTimer() < timeout do Wait(0) end
    
    local txd = CreateRuntimeTxd(txdName)
    local duiTexHandle = GetDuiHandle(duiHandle)
    CreateRuntimeTextureFromDuiHandle(txd, texName, duiTexHandle)
    
    DUIs[netId] = {
        handle = duiHandle,
        txd = txdName,
        tex = texName,
        lastProgress = -1
    }
    return DUIs[netId]
end

local function DestroyDUI(netId)
    if DUIs[netId] then
        DestroyDui(DUIs[netId].handle)
        DUIs[netId] = nil
    end
end

-- Thread pour afficher le DUI de progression
Citizen.CreateThread(function()
    while true do
        local wait = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local nearbyDryers = {}
        
        for netId, data in pairs(sechoirsWithWeed) do
            local dist = #(playerCoords - vector3(data.coords.x, data.coords.y, data.coords.z))
            
            if dist < 10.0 then -- Augmenté légèrement pour précharger
                wait = 0
                nearbyDryers[netId] = true
                
                if dist < 5.0 and data.dryingProgress <= 100 then
                    local dui = GetOrCreateDUI(netId)
                    local sf = EnsureScaleform()
                    
                    local currentProgress = 0
                    if data.startTime then
                        local elapsed = GetGameTimer() - data.startTime
                        local duration = (data.duration or Config.dryingTime or 3000) * 1000
                        currentProgress = math.min(100, (elapsed / duration) * 100)
                    else
                        currentProgress = data.dryingProgress
                    end

                    -- Mettre à jour seulement si la différence est significative pour éviter le spam, mais assez fluide
                    if math.abs(currentProgress - dui.lastProgress) > 0.01 then
                        SendDuiMessage(dui.handle, json.encode({
                            action = "setProgress",
                            percent = currentProgress
                        }))
                        dui.lastProgress = currentProgress
                    end
                    
                    -- Configurer la texture pour ce séchoir
                    PushScaleformMovieFunction(sf, "SET_TEXTURE")
                    PushScaleformMovieMethodParameterString(dui.txd)
                    PushScaleformMovieMethodParameterString(dui.tex)
                    PushScaleformMovieFunctionParameterInt(0)
                    PushScaleformMovieFunctionParameterInt(0)
                    PushScaleformMovieFunctionParameterInt(512)
                    PushScaleformMovieFunctionParameterInt(512)
                    PopScaleformMovieFunctionVoid()
                    
                    -- Calculer l'orientation face au joueur
                    local dx = playerCoords.x - data.coords.x
                    local dy = playerCoords.y - data.coords.y
                    local rotationZ = math.deg(math.atan2(dy, dx)) - 90.0
                    
                    -- Dessiner le scaleform
                    DrawScaleformMovie_3d(
                        sf,
                        data.coords.x, data.coords.y, data.coords.z + 1.0, -- Hauteur ajustée
                        0.0, 0.0, rotationZ,
                        0.5, 0.5, 0.5,
                        0.02, 0.02, -- Échelle réduite pour correspondre à la taille attendue
                        1.0
                    )
                end
            end
        end
        
        -- Nettoyer les DUIs hors de portée
        for netId, _ in pairs(DUIs) do
            if not nearbyDryers[netId] then
                DestroyDUI(netId)
            end
        end
        
        Citizen.Wait(wait)
    end
end)

-- Fonction pour mettre à jour les visuals pendant le séchage
local function updateDryingVisuals(sechoirNetId, progress)
    -- Cette fonction serait appelée pour modifier l'apparence des plantes
    -- selon leur progression de séchage
end

-- Fonction pour vérifier si une entité est un séchoir
local function isWeedDryer(entity)
    return GetEntityModel(entity) == GetHashKey(Config.dryerModel)
end

-- Fonction pour démarrer le séchage d'une plante
local function startDryingProcess(sechoirNetId, plantCount, sechoirData)
    if not sechoirsWithWeed[sechoirNetId] then
        sechoirsWithWeed[sechoirNetId] = {
            plantCount = plantCount,
            startTime = GetGameTimer(),
            dryingProgress = 0,
            coords = sechoirData.coords,
            heading = sechoirData.heading,
            config = sechoirData.config,
            duration = sechoirData.duration -- Peut être nil au début
        }
        
        -- Démarrer le timer de séchage
        local timer
        timer = SetInterval(function()
            if sechoirsWithWeed[sechoirNetId] then
                local elapsed = GetGameTimer() - sechoirsWithWeed[sechoirNetId].startTime
                local duration = (sechoirsWithWeed[sechoirNetId].duration or Config.dryingTime or 3000) * 1000
                local progress = math.min(100, (elapsed / duration) * 100)
                sechoirsWithWeed[sechoirNetId].dryingProgress = progress
                
                -- Mettre à jour les plantes visuelles
                updateDryingVisuals(sechoirNetId, progress)
                
                if progress >= 100 then
                    if timer then ClearInterval(timer) end
                    dryingTimers[sechoirNetId] = nil
                end
            else
                if timer then ClearInterval(timer) end
                dryingTimers[sechoirNetId] = nil
            end
        end, 1000)
        
        dryingTimers[sechoirNetId] = timer
    end
end

-- Fonction pour supprimer les plantes visuelles
local function removeDryingPlants(sechoirNetId)
    -- Implémentation pour supprimer les objets de plantes créés visuellement
    if _G.SechoirPlants and _G.SechoirPlants[sechoirNetId] then
        for _, plant in ipairs(_G.SechoirPlants[sechoirNetId]) do
            if DoesEntityExist(plant) then
                DeleteEntity(plant)
            end
        end
        _G.SechoirPlants[sechoirNetId] = nil
    end
end

-- Fonction pour récolter les plantes séchées
local function harvestDriedWeed(sechoirNetId)
    if sechoirsWithWeed[sechoirNetId] then -- Supprimé la condition dryingProgress >= 100 car c'est géré côté serveur ou appel direct
        local plantCount = sechoirsWithWeed[sechoirNetId].plantCount
        
        -- Nettoyer les timers
        if dryingTimers[sechoirNetId] then
            ClearInterval(dryingTimers[sechoirNetId])
            dryingTimers[sechoirNetId] = nil
        end
        
        -- Supprimer les plantes visuelles
        removeDryingPlants(sechoirNetId)
        
        -- Réinitialiser le séchoir
        sechoirsWithWeed[sechoirNetId] = nil
        
        -- Les items sont donnés par le serveur, on affiche juste la notif ici si besoin, ou on laisse le serveur gérer
        -- ESX.ShowNotification(string.format(Config.notifications.harvestSuccess, plantCount))
    end
end

-- Écouter les événements serveur
RegisterNetEvent('fb_drugs:placeWeedOnSechoir', function(sechoirNetId, plantCount, sechoirData)
    startDryingProcess(sechoirNetId, plantCount, sechoirData)
end)

RegisterNetEvent('fb_drugs:harvestDriedWeed', function(sechoirNetId)
    harvestDriedWeed(sechoirNetId)
end)

RegisterNetEvent('fb_drugs:useFan', function()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local closestSechoir = nil
    local minDist = 3.0

    -- Chercher le séchoir le plus proche parmi ceux synchronisés
    for netId, data in pairs(sechoirsWithWeed) do
        local dist = #(playerCoords - vector3(data.coords.x, data.coords.y, data.coords.z))
        if dist < minDist then
            minDist = dist
            closestSechoir = netId
        end
    end

    if closestSechoir then
        TriggerServerEvent('fb_drugs:applyFanToSechoir', closestSechoir)
    else
        -- Fallback: chercher l'entité physique si non synchronisée (cas rare mais possible)
        local entity = GetClosestObjectOfType(playerCoords.x, playerCoords.y, playerCoords.z, 2.0, GetHashKey(Config.dryerModel), false, false, false)
        if DoesEntityExist(entity) and NetworkGetEntityIsNetworked(entity) then
            local netId = NetworkGetNetworkIdFromEntity(entity)
            TriggerServerEvent('fb_drugs:applyFanToSechoir', netId)
        else
            ESX.ShowNotification("~r~Aucun séchoir à proximité.")
        end
    end
end)

RegisterNetEvent('fb_drugs:updateSechoirData', function(sechoirNetId, updates)
    if sechoirsWithWeed[sechoirNetId] then
        for k, v in pairs(updates) do
            sechoirsWithWeed[sechoirNetId][k] = v
        end
    end
end)

-- Fonction pour vérifier si un séchoir a des plantes prêtes
local function isSechoirReady(sechoirEntity)
    if not NetworkGetEntityIsNetworked(sechoirEntity) then return false end
    local sechoirNetId = NetworkGetNetworkIdFromEntity(sechoirEntity)
    return sechoirsWithWeed[sechoirNetId] and sechoirsWithWeed[sechoirNetId].dryingProgress >= 100
end

-- Fonction pour vérifier si un séchoir a des plantes en cours
local function isSechoirBusy(sechoirEntity)
    if not NetworkGetEntityIsNetworked(sechoirEntity) then return false end
    local sechoirNetId = NetworkGetNetworkIdFromEntity(sechoirEntity)
    return sechoirsWithWeed[sechoirNetId] and sechoirsWithWeed[sechoirNetId].dryingProgress < 100
end

-- Exporter les fonctions pour utilisation dans object.lua
exports('isWeedDryer', isWeedDryer)
exports('isSechoirReady', isSechoirReady)
exports('isSechoirBusy', isSechoirBusy)
exports('getSechoirData', function(sechoirEntity)
    if not NetworkGetEntityIsNetworked(sechoirEntity) then return nil end
    local sechoirNetId = NetworkGetNetworkIdFromEntity(sechoirEntity)
    return sechoirsWithWeed[sechoirNetId]
end)

-- Créer un module exportable
local SechoirModule = {
    isWeedDryer = isWeedDryer,
    isSechoirReady = isSechoirReady,
    isSechoirBusy = isSechoirBusy,
    getSechoirData = function(sechoirEntity)
        if not NetworkGetEntityIsNetworked(sechoirEntity) then return nil end
        local sechoirNetId = NetworkGetNetworkIdFromEntity(sechoirEntity)
        return sechoirsWithWeed[sechoirNetId]
    end,
    getConfig = function()
        return Config
    end
}

-- Export global
_G.Sechoir = SechoirModule
