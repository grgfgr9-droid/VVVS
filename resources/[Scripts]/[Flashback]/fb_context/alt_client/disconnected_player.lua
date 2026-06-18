local ECM = exports["fb_context"]

-- Fonction pour vérifier si un ped est un joueur déconnecté
local function isDisconnectedPlayer(ped)
    if not DoesEntityExist(ped) or not IsEntityAPed(ped) then
        return false
    end
    
    local success, result = pcall(function()
        local isSleeper = exports['fb_pedoffline']:isSleeperPed(ped)
        -- Debug print
        -- print('Checking ped:', ped, 'NetID:', NetworkGetNetworkIdFromEntity(ped), 'Result:', isSleeper)
        return isSleeper
    end)
    
    return success and result or false
end

-- Fonction pour porter un joueur déconnecté
local function carryDisconnectedPlayer(ped)
    exports['fb_pedoffline']:ToggleCarry(ped)
end

-- Fonction pour fouiller un joueur déconnecté
local function searchDisconnectedPlayer(ped)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local pedCoords = GetEntityCoords(ped)
    local distance = #(playerCoords - pedCoords)
    
    if distance > 3.0 then
        -- Notification("Erreur", "Trop loin du joueur déconnecté.", 3500)
        return
    end
    
    RequestAnimDict("mini@repair")
    while not HasAnimDictLoaded("mini@repair") do
        Wait(0)
    end
    
    TaskPlayAnim(playerPed, "mini@repair", "fixing_a_ped", 8.0, -8.0, 3000, 1, 0, false, false, false)
    Wait(3000)
    
    TriggerServerEvent("s4na_pedoffline:searchDisconnectedPlayer", NetworkGetNetworkIdFromEntity(ped))
end

-- Enregistrement du menu contextuel pour les joueurs déconnectés
ECM.Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    if not hitSomething or not DoesEntityExist(hitEntity) or not IsEntityAPed(hitEntity) then
        return
    end
    
    if not isDisconnectedPlayer(hitEntity) then
        return
    end
    
    local playerPed = PlayerPedId()
    
    -- Menu principal pour joueur déconnecté
    local mainMenu = ECM.AddItem(0, "Joueur Déconnecté")
    
    -- Option pour fouiller
    local searchItem = ECM.AddItem(0, "Fouiller")
    ECM.OnActivate(searchItem, function()
        searchDisconnectedPlayer(hitEntity)
    end)
    
    -- Sous-menu pour porter
    local carrySubmenu = ECM.AddSubmenu(0, "Porter")
    
    local carryItem = ECM.AddItem(carrySubmenu, "Porter sur le dos")
    ECM.OnActivate(carryItem, function()
        exports['fb_ui']:displayPrompt("Interaction", "Porter le corps ?", false, {
            {
                text = 'Porter',
                style = { color = 'green', active = true, icon = 'confirm' },
                cb = function()
                    carryDisconnectedPlayer(hitEntity)
                end
            },
            {
                text = 'Annuler',
                style = { color = 'red', active = true, icon = 'cancel' },
                cb = function() end
            }
        })
    end)
    
    local dropItem = ECM.AddItem(carrySubmenu, "Lâcher")
    ECM.OnActivate(dropItem, function()
        exports['fb_ui']:displayPrompt("Interaction", "Lâcher le corps ?", false, {
            {
                text = 'Lâcher',
                style = { color = 'red', active = true, icon = 'confirm' },
                cb = function()
                    carryDisconnectedPlayer(hitEntity)
                end
            },
            {
                text = 'Annuler',
                style = { color = 'green', active = true, icon = 'cancel' },
                cb = function() end
            }
        })
    end)
    
    -- Informations sur le joueur
    local infoItem = ECM.AddItem(0, "Informations")
    ECM.OnActivate(infoItem, function()
        local netId = NetworkGetNetworkIdFromEntity(hitEntity)
        if lib and lib.notify then
            lib.notify({
                title = 'Joueur Déconnecté',
                description = 'ID Réseau: ' .. netId,
                type = 'inform',
                duration = 5000
            })
        end
    end)

    -- Admin Info
    if hasPermission() then
        local adminItem = ECM.AddItem(0, "Admin Info")
        ECM.OnActivate(adminItem, function()
            local netId = NetworkGetNetworkIdFromEntity(hitEntity)
            TriggerServerEvent('s4na_pedoffline:getOfflineInfo', netId)
        end)
    end
end)

RegisterNetEvent('s4na_pedoffline:receiveOfflineInfo', function(data)
    local accounts = {}
    if data.accounts then
        local success, acc = pcall(json.decode, data.accounts)
        if success then accounts = acc end
    end
    
    local options = {
        {
            title = 'Identifiant',
            description = data.identifier,
            icon = 'id-card'
        },
        {
            title = 'Nom',
            description = data.name,
            icon = 'user'
        },
        {
            title = 'Job',
            description = data.job,
            icon = 'briefcase'
        },
        {
            title = 'Argent Liquide',
            description = tostring(data.money or 0) .. '$',
            icon = 'money-bill'
        }
    }
    
    if accounts.bank then
        table.insert(options, {
            title = 'Banque',
            description = tostring(accounts.bank) .. '$',
            icon = 'university'
        })
    end
    
    if accounts.black_money then
        table.insert(options, {
            title = 'Argent Sale',
            description = tostring(accounts.black_money) .. '$',
            icon = 'skull'
        })
    end
    
    if lib and lib.registerContext then
        lib.registerContext({
            id = 'offline_player_info',
            title = 'Infos Joueur Offline (Admin)',
            options = options
        })
        lib.showContext('offline_player_info')
    end
end)