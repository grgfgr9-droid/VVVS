local mainmenu = MainMenu or RageUI.CreateMenu("Menu Principal", "Options générales")

-- ✅ Utilise mainmenu comme parent pour tous les sous-menus
local mainmenu_ambulance = RageUI.CreateSubMenu(mainmenu, "Jobs", "Interactions Ambulance")
local menu_id_details = RageUI.CreateSubMenu(mainmenu_ambulance, "Jobs", "Détails")
local mainmenu_vehicleDetails = RageUI.CreateSubMenu(mainmenu_ambulance, "Jobs", "Détails Véhicule")

local isAmbulanceMenuVisible = false

-- Animation CPR réutilisable côté ambulancier
-- Supprimé: système d’animation CPR custom. Utiliser ExecuteCommand('e cpr').

-- Utilitaires manquants pour éviter les erreurs
function coolcoolmec(ms)
    -- Placeholder non bloquant pour appliquer un léger cooldown visuel/logique
    Citizen.CreateThread(function()
        Citizen.Wait(ms or 0)
    end)
end

function checkArray(arr, val)
    if type(arr) ~= 'table' then return false end
    for _, v in pairs(arr) do
        if v == val then return true end
    end
    return false
end

-- Helper pour arrêter proprement l’emote CPR
local function stopCprEmote()
    if stopCurrentEmote then
        stopCurrentEmote()
    else
        ClearPedTasks(PlayerPedId())
    end
end

local function loadAnimDict(dict, timeoutMs)
    RequestAnimDict(dict)
    local start = GetGameTimer()
    local timeout = timeoutMs or 5000
    while not HasAnimDictLoaded(dict) and (GetGameTimer() - start) < timeout do
        Citizen.Wait(50)
    end
    return HasAnimDictLoaded(dict)
end

local function startImmersiveReviveOnClosest()
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
    if closestPlayer == -1 or closestDistance > 3.0 then
        ESX.ShowNotification("~r~Aucun joueur proche à réanimer.")
        return
    end

    local paramedic = PlayerPedId()
    local targetPed = GetPlayerPed(closestPlayer)
    local targetServerId = GetPlayerServerId(closestPlayer)
    local targetCoords = GetEntityCoords(targetPed)

    ESX.ShowNotification('~b~Début de la réanimation...')

    if IsPedInAnyVehicle(paramedic, false) then
        TaskLeaveVehicle(paramedic, GetVehiclePedIsIn(paramedic, false), 16)
        Citizen.Wait(1200)
    end

    local fwd = GetEntityForwardVector(targetPed)
    local pos = vector3(targetCoords.x + fwd.x * 0.7, targetCoords.y + fwd.y * 0.7, targetCoords.z)
    if #(GetEntityCoords(paramedic) - pos) > 1.5 then
        TaskGoStraightToCoord(paramedic, pos.x, pos.y, pos.z, 1.0, 3000, GetEntityHeading(targetPed), 0.0)
        Citizen.Wait(1200)
    end
    TaskTurnPedToFaceEntity(paramedic, targetPed, 1000)
    Citizen.Wait(850)

    local dict = 'mini@cpr'
    local dictLoaded = loadAnimDict(dict, 4000)
    local rpDuration = 10000
    local started = false
    if pcall(function()
        Citizen.CreateThread(function()
            exports['fb_progressbar']:Progress({
                duration = rpDuration,
                label = 'Réanimation en cours...',
                disable = { mouse = true, move = true, combat = true, car = true }
            })
        end)
    end) then
        started = true
    end
    if dictLoaded then
        TaskPlayAnim(paramedic, dict, 'cpr_intro', 8.0, -8.0, 9000, 49, 0, false, false, false)
        local t = GetGameTimer()
        while GetGameTimer() - t < 9000 do
            Citizen.Wait(0)
        end
        for i = 1, 10 do
            TaskPlayAnim(paramedic, dict, 'cpr_pumpchest', 8.0, -8.0, 1500, 49, 0, false, false, false)
            local t2 = GetGameTimer()
            while GetGameTimer() - t2 < 1500 do
                Citizen.Wait(0)
            end
        end
        TaskPlayAnim(paramedic, dict, 'cpr_exit', 8.0, -8.0, 3000, 49, 0, false, false, false)
        local t3 = GetGameTimer()
        while GetGameTimer() - t3 < 3000 do
            Citizen.Wait(0)
        end
        RequestAnimDict('amb@medic@standing@kneel@base')
        local t4s = GetGameTimer()
        TaskPlayAnim(paramedic, 'amb@medic@standing@kneel@base', 'base', 8.0, -8.0, 2000, 49, 0, false, false, false)
        while GetGameTimer() - t4s < 2000 do
            Citizen.Wait(0)
        end
    else
        TaskStartScenarioInPlace(paramedic, 'CODE_HUMAN_MEDIC_TEND_TO_DEAD', 0, true)
        Citizen.Wait(7500)
        ClearPedTasks(paramedic)
    end

    ClearPedTasks(paramedic)
    if started then
        exports['rprogress']:Stop()
    end
    TriggerServerEvent('yambulance:RevivePlayer', targetServerId)
    ESX.ShowNotification('~g~Réanimation effectuée.')
end

function DrugsEnos()
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
    Wait(100)
    if closestPlayer ~= -1 and (closestDistance or 9999) <= 3.0 then
        ESX.TriggerServerCallback('eAmbulance:getEnosStatus', function(status)
            if status and status.val == 0 then
                ESX.ShowNotification('~r~Votre test multidrogue est négatif')
            elseif status then
                ESX.ShowNotification('~r~Votre test multidrogue est positif')
            else
                ESX.ShowNotification('~r~Impossible de récupérer le statut du patient')
            end
        end, GetPlayerServerId(closestPlayer), 'drug')
    else
        ESX.ShowNotification('~r~Personne à proximité pour effectuer le test')
    end
end
function AlcoolEnos()
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
    Wait(100)
    ESX.TriggerServerCallback('eAmbulance:getEnosStatus', function(status)
        if status.val == 0 then
           -- RageUI.Popup({message = "<C>~b~[~b~Entreprise ~s~: ~r~"..Config.PrefixName.."~b~]\n~g~Votre test d'alcoolémie est négatif"})
            ESX.ShowNotification('~r~Votre test d alcoolémie est négatif')
        else
            ESX.ShowNotification('~r~Votre test d alcoolémie est positif')
--            RageUI.Popup({message = "<C>~b~[~b~Entreprise ~s~: ~r~"..Config.PrefixName.."~b~]\n~r~Votre test d'alcoolémie est positif"})
        end
    end, GetPlayerServerId(closestPlayer), 'drunk')
end

function HasItem(item)
    local inventory = ESX.GetPlayerData().inventory
    for _, v in pairs(inventory) do
        if v.name == item and v.count > 0 then
            return true
        end
    end
    return false
end

function ambulanceMenu()
    -- Garde-fou d’accès: uniquement Ambulance et en service
    local jobName = (ESX and ESX.GetPlayerData and ESX.GetPlayerData().job and ESX.GetPlayerData().job.name) or 'unemployed'
    if jobName ~= 'ambulance' then
        ESX.ShowNotification('~r~Vous devez être ambulancier pour ouvrir ce menu.')
        return
    end
    if type(IsPublicServiceOnDuty) == 'function' and not IsPublicServiceOnDuty() then
        ESX.ShowNotification('~r~Vous devez être ~g~en service~s~ pour ouvrir ce menu.')
        return
    end
    if isAmbulanceMenuVisible then
        isAmbulanceMenuVisible = false
        RageUI.Visible(mainmenu_ambulance, false)
        return
    else
        isAmbulanceMenuVisible = true
        RageUI.Visible(mainmenu_ambulance, true)

        Citizen.CreateThread(function()
            while isAmbulanceMenuVisible do
                Citizen.Wait(0)

                RageUI.IsVisible(mainmenu_ambulance, function()
                    
                    RageUI.Button("📎 Cause de la blessure", nil, {}, true, {
                        onSelected = function()
                            local success, bone = GetPedLastDamageBone(PlayerPedId())
                            if success then
                                local x, y, z = table.unpack(GetPedBoneCoords(PlayerPedId(), bone))
                                Notification(x, y, z)
                                coolcoolmec(3500)
                            else
                                ESX.ShowNotification('~r~Personne à proximité')
                            end
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer == -1 or closestDistance > 3.0 then
                                ESX.ShowNotification('~r~Personne à proximité')
                                return
                            end
                            local targetPed = GetPlayerPed(closestPlayer)
                            local success, bone = GetPedLastDamageBone(targetPed)
                            if success and bone then
                                local x, y, z = table.unpack(GetPedBoneCoords(targetPed, bone))
                                Notification(x, y, z)
                                coolcoolmec(3500)
                            else
                      --          RageUI.Popup({message = "<C>~b~[~b~Entreprise ~s~: ~r~"..Config.PrefixName.."~b~]\n~o~Aucune blessure récente détectée"})
                                ESX.ShowNotification('~r~Aucune blessure récente détectée')
                            end
                         end
                    })

                    RageUI.Button("📎 Cause du décès", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer == -1 or closestDistance > 1.0 then
                                ESX.ShowNotification('~r~Personne à proximité')
                            else
                                deathcause(closestPlayer)
                                coolcoolmec(3500)
                            end
                        end
                    })

                    RageUI.Button("⛔️ Test d'alcoolémie", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer ~= -1 and closestDistance <= 3.0 then
                                AlcoolEnos()
                                RageUI.CloseAll()
                                isAmbulanceMenuVisible = false
                            else
                                ESX.ShowNotification('~r~Personne à proximité')
                            end
                        end
                    })

                    RageUI.Button("⛔️ Test de drogue", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer ~= -1 and closestDistance <= 3.0 then
                                DrugsEnos()
                                RageUI.CloseAll()
                                isAmbulanceMenuVisible = false
                            else
                                ESX.ShowNotification('~r~Personne à proximité')
                            end
                        end
                    })

                    RageUI.Button("💵 Facture", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer ~= -1 and closestDistance <= 3.0 then
                                ExecuteCommand('creerfacture')
                                RageUI.CloseAll()
                                isAmbulanceMenuVisible = false
                            else
                                ESX.ShowNotification('~r~Personne à proximité')
                            end
                        end
                    })

                    RageUI.Button("🌡️ Réanimer", nil, {}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer ~= -1 and closestDistance <= 3.0 then
                                if exports.ox_inventory:Search('count', 'medikit') > 0 then
                                    TriggerServerEvent('eAmbulance:delitem', 'medikit')
                                    startImmersiveReviveOnClosest()
                                else
                                    ESX.ShowNotification("~r~Vous n'avez pas de medikit.")
                                end
                            else
                                ESX.ShowNotification("~r~Aucun joueur proche à réanimer.")
                            end
                        end
                    })


                    RageUI.Button("🔍 Soigner une petite blessure", nil, {}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback("eAmbulance:checkitem", function(haveitem)
                                if haveitem then
                                    Cansmallheal = true
                                    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                                    if closestPlayer == -1 or closestDistance > 1.0 then
                                        ESX.ShowNotification('~r~Personne à proximité')
                                    else
                                        local closestPlayerPed = GetPlayerPed(closestPlayer)
                                        local health = GetEntityHealth(closestPlayerPed)
            
                                        if health > 0 then
                                            local playerPed = PlayerPedId()
                                            TriggerServerEvent("eAmbulance:delitem", "compresse")
                                            ESX.ShowNotification('~r~Vous soignez la personne')
                                      --      RageUI.Popup({message = "<C>~b~[~b~Entreprise ~s~: ~r~"..Config.PrefixName.."~b~]\n~o~Vous soignez la personne..."})
                                            TaskStartScenarioInPlace(playerPed, 'CODE_HUMAN_MEDIC_TEND_TO_DEAD', 0, true)
                                            Citizen.Wait(10000)
                                            ClearPedTasks(playerPed)
            
                                            TriggerServerEvent('eAmbulance:heal', GetPlayerServerId(closestPlayer), 'small')
                                            ESX.ShowNotification('~r~Vous avez soigné la personne')
                                           -- RageUI.Popup({message = "<C>~b~[~b~Entreprise ~s~: ~r~"..Config.PrefixName.."~b~]\n~g~Vous avez soigné la personne."})
                                        else
                                            ESX.ShowNotification('~r~Cette personne est inconsciente')
                                        end
                                    end
                                    coolcoolmec(3500)
                                else
                                    ESX.ShowNotification('~r~Vous avez besoin de compresses')
                                end
                            end, "compresse")
                        end
                    })

                    RageUI.Button("🔍 Soigner une grande blessure", nil, {}, true, {
                        onSelected = function ()
                            ESX.TriggerServerCallback("eAmbulance:checkitem", function(haveitem)
                                if haveitem then
                                    Canheal = true
                                    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                                    if closestPlayer == -1 or closestDistance > 1.0 then
                                        ESX.ShowNotification('~r~Personne à proximité')
                                    else
                                        local closestPlayerPed = GetPlayerPed(closestPlayer)
                                        local health = GetEntityHealth(closestPlayerPed)
            
                                        if health > 0 then
                                            local playerPed = PlayerPedId()
                                            TriggerServerEvent("eAmbulance:delitem", "bandage")
            
                                            ESX.ShowNotification('~r~Vous soignez la personne')
                                            TaskStartScenarioInPlace(playerPed, 'CODE_HUMAN_MEDIC_TEND_TO_DEAD', 0, true)
                                            Citizen.Wait(10000)
                                            ClearPedTasks(playerPed)
            
                                            TriggerServerEvent('eAmbulance:heal', GetPlayerServerId(closestPlayer), 'big')
                                            ESX.ShowNotification('~r~Vous avez soigné la personne')
                                        else
                                            ESX.ShowNotification('~r~Cette personne est inconsciente')
                                        end
                                    end
                                    coolcoolmec(3500)
                                else
                                    ESX.ShowNotification('~r~Vous avez besoin d\'un bandage')
                                end
                            end, "bandage")
                        end
                    })
                    RageUI.Button("📎 Mettre des ATA", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer == -1 or closestDistance > 1.0 then
                                ESX.ShowNotification('~r~Personne à proximité')
                            else
                                local targetServerId = GetPlayerServerId(closestPlayer)
                                ExecuteCommand('giveata ' .. targetServerId)
                            end
                        end
                    })

                    RageUI.Button("📎 Supprimer des ATA", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer == -1 or closestDistance > 1.0 then
                                ESX.ShowNotification('~r~Personne à proximité')
                            else
                                local targetServerId = GetPlayerServerId(closestPlayer)
                                ExecuteCommand('removeata ' .. targetServerId)
                            end
                        end
                    })
                    RageUI.Button("📎 Radio du patient", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            if HasItem('stethoscope') then
                                exports['nz_medic']:OpenMedicOnClosestPlayer()
                                RageUI.CloseAll()
                                isAmbulanceMenuVisible = false
                            else
                                ESX.ShowNotification("~r~Vous n'avez pas de stéthoscope")
                            end
                        end
                    })

                    RageUI.Button("❌ Fermer le menu", nil, {}, true, {
                        onSelected = function()
                            isAmbulanceMenuVisible = false
                            RageUI.Visible(mainmenu_ambulance, false)
                        end
                    })
                end)
            end
        end)
    end
end



function deathcause(targetPlayer)
    local d = GetPedCauseOfDeath(GetPlayerPed(targetPlayer))
    local playerPed = GetPlayerPed(-1)
 
     TaskPlayAnim(GetPlayerPed(-1), "amb@medic@standing@kneel@base" ,"base" ,8.0, -8.0, -1, 1, 0, false, false, false )
     TaskPlayAnim(GetPlayerPed(-1), "anim@gangops@facility@servers@bodysearch@" ,"player_search" ,8.0, -8.0, -1, 48, 0, false, false, false )
 
     Citizen.Wait(5000)
 
     ClearPedTasksImmediately(playerPed)
 
     if checkArray(Melee, d) then
         ESX.ShowNotification('~r~Probablement un ~r~choc violent~s~ a la tête.')
     elseif checkArray(Bullet, d) then
         ESX.ShowNotification('~r~Probablement touché par une ~r~balle~s~, il y a des impact dans le corps.')
     elseif checkArray(Knife, d) then
         ESX.ShowNotification('~r~Probablement touché par un ~r~objet coupant~s~.')
     elseif checkArray(Animal, d) then
         ESX.ShowNotification('~r~Probablement attaqué par un ~r~animal~s~.')
     elseif checkArray(FallDamage, d) then
         ESX.ShowNotification('~r~Il est ~r~tombé de haut~s~, il a les jambes cassé.')
     elseif checkArray(Explosion, d) then
         ESX.ShowNotification('~r~Il est presque completement défiguré par des ~r~explosifs~s~.')
     elseif checkArray(Gas, d) then
         ESX.ShowNotification('~r~Un ~r~gaz mortel~s~ a surement tué cette personne.')
     elseif checkArray(Burn, d) then
         ESX.ShowNotification('~r~Il est complètement ~r~brulé~s~.')
     elseif checkArray(Drown, d) then
         ESX.ShowNotification('~r~Il s\'est ~r~noyé~s~.')
     elseif checkArray(Car, d) then
         ESX.ShowNotification('~r~Il est surement mort du au ~r~choc de l\'accident~s~.')
     else
         ESX.ShowNotification('~r~La cause de la mort n\'est pas identifiable')
     end
 end


function Notification(x,y,z)
    local timestamp = GetGameTimer()

    while (timestamp + 4500) > GetGameTimer() do
        Citizen.Wait(0)
        DrawText3D(x, y, z, 'The damage seems to occure here', '#FF0000')
        checking = false
    end
end


RegisterNetEvent('eAmbulance:heal')
AddEventHandler('eAmbulance:heal', function(healType, quiet)
	local playerPed = PlayerPedId()
	local maxHealth = GetEntityMaxHealth(playerPed)

	if healType == 'small' then
        local lib, anim = 'anim@heists@narcotics@funding@gang_idle', 'gang_chatting_idle01'
        ESX.Streaming.RequestAnimDict(lib, function()
			local duration = 2500
			TaskPlayAnim(playerPed, lib, anim, 8.0, -8.0, duration, 49, 0, false, false, false)
			local t = GetGameTimer()
			while GetGameTimer() - t < duration do
				Citizen.Wait(0)
			end
            ClearPedTasks(playerPed)
            local health = GetEntityHealth(playerPed)
            local newHealth = math.min(maxHealth, math.floor(health + maxHealth / 8))
            SetEntityHealth(playerPed, newHealth)
            ResetPedMovementClipset(playerPed, 0.0)
            ClearPedBloodDamage(playerPed)
            ResetPedVisibleDamage(playerPed)
		end)
	elseif healType == 'big' then
        local lib, anim = 'anim@heists@narcotics@funding@gang_idle', 'gang_chatting_idle01'
        ESX.Streaming.RequestAnimDict(lib, function()
			local duration = 4000
			TaskPlayAnim(playerPed, lib, anim, 8.0, -8.0, duration, 49, 0, false, false, false)
			local t = GetGameTimer()
			while GetGameTimer() - t < duration do
				Citizen.Wait(0)
			end
            ClearPedTasks(playerPed)
			SetEntityHealth(playerPed, maxHealth)
            ResetPedMovementClipset(playerPed, 0.0)
            ClearPedBloodDamage(playerPed)
            ResetPedVisibleDamage(playerPed)
    end)
	end

	if not quiet then
		--RageUI.Popup({message = 'Vous avez été soigné.'})
        ESX.ShowNotification('Vous avez été soigné')
	end
end)


function KeyboardInput(TextEntry, ExampleText, MaxStringLenght)
    AddTextEntry('FMMC_KEY_TIP1', TextEntry)
    blockinput = true
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", ExampleText, "", "", "", MaxStringLenght)
    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do 
        Wait(0)
    end 
        
    if UpdateOnscreenKeyboard() ~= 2 then
        local result = GetOnscreenKeyboardResult()
        Wait(500)
        blockinput = false
        return result
    else
        Wait(500)
        blockinput = false
        return nil
    end
end

RegisterNetEvent("yambulance:HardReviveOnSpot")
AddEventHandler("yambulance:HardReviveOnSpot", function()
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)

    NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, heading, true, false, false)
    ClearPedBloodDamage(playerPed)
    ClearPedTasksImmediately(playerPed)
    ResetPedVisibleDamage(playerPed)
    ClearPedWetness(playerPed)
    SetEntityInvincible(playerPed, false)
    SetEntityHealth(playerPed, GetEntityMaxHealth(playerPed))
    SetPedArmour(playerPed, 0)
    FreezeEntityPosition(playerPed, false)
    TriggerEvent('death:revivePlayer', false)
    RageUI.CloseAll()
    Citizen.Wait(300)

    -- À la fin d’un HardRevive local, s’assurer qu’aucune emote CPR ne reste active
    stopCprEmote()
end)

-- Arrêt de l’emote CPR côté ambulancier, déclenché par le serveur après revive
RegisterNetEvent('eAmbulance:stopParamedicCpr')
AddEventHandler('eAmbulance:stopParamedicCpr', function()
    stopCprEmote()
end)

