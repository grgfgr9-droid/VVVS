ESX = exports['es_extended']:getSharedObject()

print("[DEBUG] fb_pacificheist client script loading...")

local vaultOpen = false
local gateOpen = false
local powerDisabled = false
local blackoutActive = false
local looted = {}

RegisterCommand('fixpacific', function()
    gateOpen = false
    vaultOpen = false
    powerDisabled = false
    looted = {}
    print("[DEBUG] States reset manually")
    ESX.ShowNotification('États du braquage réinitialisés (Client)')
end)

RegisterCommand('testblackout', function()
    powerDisabled = not powerDisabled
    if powerDisabled then
        ESX.ShowNotification('~g~Blackout TEST activé')
    else
        ESX.ShowNotification('~r~Blackout TEST désactivé')
    end
end)

Citizen.CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Citizen.Wait(10)
    end
    ESX.PlayerData = ESX.GetPlayerData()
    
    ESX.TriggerServerCallback('fb_pacificheist:getBankState', function(data)
        vaultOpen = data.vaultOpen
        gateOpen = data.gateOpen
        -- powerDisabled = data.powerDisabled or false -- Assuming server tracks this too if needed
    end)
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData.job = job
end)

RegisterNetEvent('fb_pacificheist:updateDoorState')
AddEventHandler('fb_pacificheist:updateDoorState', function(door, state)
    if door == 'gate' then
        gateOpen = state
    elseif door == 'vault' then
        vaultOpen = state
    end
end)

RegisterNetEvent('fb_pacificheist:resetBank')
AddEventHandler('fb_pacificheist:resetBank', function()
    vaultOpen = false
    gateOpen = false
    powerDisabled = false
    looted = {}
end)

RegisterNetEvent('fb_pacificheist:setPoliceBlip')
AddEventHandler('fb_pacificheist:setPoliceBlip', function(coords)
    local blip = AddBlipForCoord(coords)
    SetBlipSprite(blip, 161)
    SetBlipScale(blip, 1.2)
    SetBlipColour(blip, 1)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Braquage de Banque')
    EndTextCommandSetBlipName(blip)
    
    Citizen.SetTimeout(300000, function() -- 5 mins
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end)
end)

-- Blackout Management Thread
Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        
        if powerDisabled then
            local coords = GetEntityCoords(PlayerPedId())
            local dist = #(coords - Config.Bank.Blackout.pos)
            
            if dist < Config.Bank.Blackout.radius then
                sleep = 0
                -- Force blackout every frame to override vSync or other weather scripts
                SetArtificialLightsState(true)
                blackoutActive = true
                
                -- Visual Green Zone for Radius
                DrawMarker(1, Config.Bank.Blackout.pos.x, Config.Bank.Blackout.pos.y, Config.Bank.Blackout.pos.z - 1.0, 
                    0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 
                    Config.Bank.Blackout.radius * 2.0, Config.Bank.Blackout.radius * 2.0, 50.0, 
                    0, 255, 0, 50, false, true, 2, false, false, false, false)
            else
                if blackoutActive then
                    SetArtificialLightsState(false)
                    blackoutActive = false
                    print("[DEBUG] Blackout disabled (Left Bank)")
                end
            end
        else
            if blackoutActive then
                SetArtificialLightsState(false)
                blackoutActive = false
                print("[DEBUG] Blackout reset (Power Restored)")
            end
        end
        
        Citizen.Wait(sleep)
    end
end)

Citizen.CreateThread(function()
    print("[DEBUG] Marker Loop Thread Started")
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        
        -- Hack Spot
        local distHack = #(coords - Config.Bank.HackSpot.pos)
        
        if distHack < 10.0 and not gateOpen then
            sleep = 0
            DrawMarker(20, Config.Bank.HackSpot.pos.x, Config.Bank.HackSpot.pos.y, Config.Bank.HackSpot.pos.z + 0.3, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 255, 0, 100, false, true, 2, false, false, false, false)
            
            if distHack < 2.0 then
                ESX.ShowHelpNotification('Appuyez sur ~INPUT_CONTEXT~ pour pirater le système')
                if IsControlJustPressed(0, 38) then
                    StartHacking()
                end
            end
        end
        
        -- Laptop Spot (formerly Thermite)
        local distLaptop = #(coords - Config.Bank.LaptopSpot.pos)
        if distLaptop < 10.0 then
            sleep = 0
            DrawMarker(20, Config.Bank.LaptopSpot.pos.x, Config.Bank.LaptopSpot.pos.y, Config.Bank.LaptopSpot.pos.z + 0.3, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 100, 255, 100, false, true, 2, false, false, false, false)
            if distLaptop < 2.0 then
                ESX.ShowHelpNotification('Appuyez sur ~INPUT_CONTEXT~ pour pirater l\'ordinateur')
                if IsControlJustPressed(0, 38) then
                    StartComputerHack()
                end
            end
        end

        -- Electricity Spot
        local distElec = #(coords - Config.Bank.ElectricitySpot.pos)
        if distElec < 10.0 and not powerDisabled then
            sleep = 0
            DrawMarker(20, Config.Bank.ElectricitySpot.pos.x, Config.Bank.ElectricitySpot.pos.y, Config.Bank.ElectricitySpot.pos.z + 0.3, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 255, 255, 0, 100, false, true, 2, false, false, false, false)
            if distElec < 2.0 then
                ESX.ShowHelpNotification('Appuyez sur ~INPUT_CONTEXT~ pour couper l\'électricité')
                if IsControlJustPressed(0, 38) then
                    StartPowerCut()
                end
            end
        end
        
        -- Loot Spots
        if vaultOpen then
            for i, spot in ipairs(Config.Bank.LootSpots) do
                if not looted[i] then
                    local distLoot = #(coords - spot.pos)
                    if distLoot < 10.0 then
                        sleep = 0
                        DrawMarker(29, spot.pos.x, spot.pos.y, spot.pos.z + 0.3, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 0, 255, 255, 100, false, true, 2, false, false, false, false)
                        if distLoot < 1.5 then
                            ESX.ShowHelpNotification('Appuyez sur ~INPUT_CONTEXT~ pour voler')
                            if IsControlJustPressed(0, 38) then
                                StartLooting(i, spot.type)
                            end
                        end
                    end
                end
            end
        end
        
        Citizen.Wait(sleep)
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        local door = GetClosestObjectOfType(Config.Bank.VaultDoor.pos, 10.0, GetHashKey(Config.Bank.VaultDoor.model), false, false, false)
        if DoesEntityExist(door) then
            local targetHeading = vaultOpen and Config.Bank.VaultDoor.heading_open or Config.Bank.VaultDoor.heading_closed
            if math.abs(GetEntityHeading(door) - targetHeading) > 1.0 then
                SetEntityHeading(door, targetHeading)
                FreezeEntityPosition(door, true)
            end
        end
    end
end)

function StartHacking()
    print("[DEBUG] StartHacking called")
    ESX.TriggerServerCallback('fb_pacificheist:getBankState', function(data)
        print("[DEBUG] getBankState callback received")
        if data.cops < Config.MinPolice then
            ESX.ShowNotification('Pas assez de policiers !')
            return
        end
        if data.cooldown then
            ESX.ShowNotification('Banque verrouillée temporairement. (Cooldown)')
            return
        end
        
        local hasLaptop = exports.ox_inventory:Search('count', Config.Items.Laptop) > 0
        if not hasLaptop then
            ESX.ShowNotification('Vous avez besoin d\'un ordinateur de piratage !')
            print("[DEBUG] Missing laptop")
            return
        end
        
        local anim = Config.Bank.HackSpot.anim
        RequestAnimDict(anim.dict)
        local timeout = 0
        while not HasAnimDictLoaded(anim.dict) and timeout < 100 do 
            Citizen.Wait(10) 
            timeout = timeout + 1
        end
        
        TaskPlayAnim(PlayerPedId(), anim.dict, anim.clip, 8.0, -8.0, -1, 1, 0, false, false, false)
        
        -- CUSTOM NUI MINIGAME
        print("[DEBUG] Opening NUI")
        SetNuiFocus(true, true)
        SendNUIMessage({
            type = "open",
            difficulty = "hard"
        })
    end)
end

RegisterNUICallback('hackResult', function(data, cb)
    print("[DEBUG] hackResult callback received: " .. tostring(data.success))
    SetNuiFocus(false, false)
    ClearPedTasks(PlayerPedId())
    
    if data.success then
        TriggerServerEvent('fb_pacificheist:setDoorState', 'gate', true)
        TriggerServerEvent('fb_pacificheist:setDoorState', 'vault', true)
        if not powerDisabled then
             TriggerServerEvent('fb_pacificheist:notifyPolice')
        end
        ESX.ShowNotification('Piratage réussi ! La porte du coffre et la grille sont ouvertes.')
    else
        ESX.ShowNotification('~r~Piratage échoué !')
    end
    cb('ok')
end)

function StartComputerHack()
    if exports.mgc then
        exports.mgc:start_game({
            game = 'circuit_trace',
            data = {
                timer = 20000 -- Temps en ms pour tracer le circuit (ici 20 secondes)
            }
        }, function(result)
            if result.success then
                print("Le système a été court-circuité avec succès !")
                TriggerServerEvent('fb_pacificheist:giveLaptop')
            else
                print("Échec du piratage du circuit.")
                ESX.ShowNotification('~r~Piratage échoué ! Accès refusé.')
            end
        end)
    else
        print("MGC resource not found")
        ESX.ShowNotification("Erreur: mini-jeu manquant")
    end
end

function StartLooting(index, type)
    looted[index] = true
    
    local animDict = 'anim@heists@ornate_bank@grab_cash'
    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do Citizen.Wait(10) end
    
    TaskPlayAnim(PlayerPedId(), animDict, 'grab', 8.0, -8.0, -1, 1, 0, false, false, false)
    
    -- Optional small skill check for loot
    local success = lib.skillCheck({'easy'}, {'e'})
    if success then
        if lib.progressCircle({
            duration = 10000,
            position = 'bottom',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, car = true },
            label = 'Récupération du butin...'
        }) then
            ClearPedTasks(PlayerPedId())
            TriggerServerEvent('fb_pacificheist:reward', type)
        else
            ClearPedTasks(PlayerPedId())
            looted[index] = false
        end
    else
        ClearPedTasks(PlayerPedId())
        looted[index] = false
        ESX.ShowNotification('~r~Vous avez glissé !')
    end
end

function StartPowerCut()
    if exports.mgc then
        exports.mgc:start_game({
            game = 'wire_cut',
            data = {
                timer = 30000, -- Temps total en millisecondes (ici 30 secondes)
                chances = 4    -- Nombre d'erreurs autorisées avant l'échec
            }
        }, function(result)
            if result.success then
                print("Le joueur a réussi à couper le bon fil !")
                powerDisabled = true
                ESX.ShowNotification('~g~Électricité coupée ! Les caméras sont désactivées.')
            else
                print("Le joueur a échoué (mauvais fil ou temps écoulé).")
                TriggerServerEvent('fb_pacificheist:notifyPolice')
                ESX.ShowNotification('~r~Échec ! L\'alarme s\'est déclenchée.')
            end
        end)
    else
        print("MGC resource not found")
        ESX.ShowNotification("Erreur: mini-jeu manquant")
    end
end