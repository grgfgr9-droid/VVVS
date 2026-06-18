ESX = exports["es_extended"]:getSharedObject()
local ECM = exports["fb_context"]

local function Notification(soustitre, msg, duration)
    if not duration then duration = 3000 end
    exports["fb_ui"]:Notification("Interaction", soustitre, msg, "interaction", duration)
end

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    if not hitSomething or not IsEntityAPed(hitEntity) or not IsPedAPlayer(hitEntity) then
        return
    end

    local targetServerId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(hitEntity))
    local targetPseudo = GetPlayerName(NetworkGetPlayerIndexFromPed(hitEntity))
    local playerJob = ESX.PlayerData.job.name

    -- Menu Police
    if ESX and ESX.PlayerData and (
        (ESX.PlayerData.job and (ESX.PlayerData.job.name == 'police' or ESX.PlayerData.job.name == 'sheriff' or ESX.PlayerData.job.name == 'usss' or ESX.PlayerData.job.name == 'fib')) or
        (ESX.PlayerData.job2 and (ESX.PlayerData.job2.name == 'police' or ESX.PlayerData.job2.name == 'sheriff' or ESX.PlayerData.job2.name == 'usss' or ESX.PlayerData.job2.name == 'fib'))
    ) then
        local policeMenu = ECM:AddSubmenu(0, "~b~(Police)~w~ Interventions")

        local checkIdItem = ECM:AddItem(policeMenu, "Vérifier la carte d'identité")
        ECM:OnActivate(checkIdItem, function()
            TriggerServerEvent('jsfour-idcard:open', targetServerId, GetPlayerServerId(PlayerId()))
        end)

        local checkLicenseItem = ECM:AddItem(policeMenu, "Vérifier les permis")
        ECM:OnActivate(checkLicenseItem, function()
            TriggerServerEvent('jsfour-idcard:open', targetServerId, GetPlayerServerId(PlayerId()), 'driver')
            Citizen.Wait(1500)
            TriggerServerEvent('jsfour-idcard:open', targetServerId, GetPlayerServerId(PlayerId()), 'weapon')
        end)

        local searchItem = ECM:AddItem(policeMenu, "Fouiller")
        ECM:OnActivate(searchItem, function()
            exports['fb_ui']:displayPrompt("Police", "Fouiller l'individu ?", false, {
                {
                    text = 'Fouiller',
                    style = { color = 'green', active = true, icon = 'search' },
                    cb = function()
                        local ok, count = pcall(function()
                            return exports.ox_inventory:Search('count', 'key_menotte')
                        end)
                        if not ok or (count or 0) <= 0 then
                            Notification("Erreur", "Vous n'avez pas de clé de menottes.", 3500)
                            return
                        end

                        -- Ouvre l'inventaire du joueur cible (via ox_inventory)
                        local okOpen, resOpen = pcall(function()
                            return exports.ox_inventory:openInventory('player', targetServerId)
                        end)
                        if not okOpen or not resOpen then
                            -- Fallback si besoin
                            ExecuteCommand("me fouille la personne")
                            TriggerServerEvent('zeno:openPlayerInventoryForce', targetServerId)
                        else
                            ExecuteCommand("me fouille la personne")
                        end
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        local cuffItem = ECM:AddItem(policeMenu, "Menotter")
        ECM:OnActivate(cuffItem, function()
            exports['fb_ui']:displayPrompt("Police", "Menotter l'individu ?", false, {
                {
                    text = 'Menotter',
                    style = { color = 'red', active = true, icon = 'cuff' },
                    cb = function()
                        local ok, count = pcall(function()
                            return exports.ox_inventory:Search('count', 'menotte')
                        end)
                        if not ok or (count or 0) <= 0 then
                            Notification("Erreur", "Vous n'avez pas de menottes.", 3500)
                            return
                        end
                        TriggerServerEvent('context:police:cuff', targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'green', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        local uncuffItem = ECM:AddItem(policeMenu, "Démenotter")
        ECM:OnActivate(uncuffItem, function()
            exports['fb_ui']:displayPrompt("Police", "Démenotter l'individu ?", false, {
                {
                    text = 'Démenotter',
                    style = { color = 'green', active = true, icon = 'uncuff' },
                    cb = function()
                        local ok, count = pcall(function()
                            return exports.ox_inventory:Search('count', 'key_menotte')
                        end)
                        if not ok or (count or 0) <= 0 then
                            Notification("Erreur", "Vous n'avez pas de clé de menottes.", 3500)
                            return
                        end
                        TriggerServerEvent('context:police:uncuff', targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        local escortItem = ECM:AddItem(policeMenu, "Escorter")
        ECM:OnActivate(escortItem, function()
            exports['fb_ui']:displayPrompt("Police", "Escorter l'individu ?", false, {
                {
                    text = 'Escorter',
                    style = { color = 'green', active = true, icon = 'walk' },
                    cb = function()
                        TriggerServerEvent('context:police:escortStart', targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        local releaseEscortItem = ECM:AddItem(policeMenu, "Relâcher (escorte)")
        ECM:OnActivate(releaseEscortItem, function()
            exports['fb_ui']:displayPrompt("Police", "Relâcher l'escorte ?", false, {
                {
                    text = 'Relâcher',
                    style = { color = 'green', active = true, icon = 'stop' },
                    cb = function()
                        TriggerServerEvent('context:police:escortStop', targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
    end

    -- Sous-menu Ambulance: réanimer / soigner (supporte job et job2, alias "ems")
    if ESX and ESX.PlayerData and (
        (ESX.PlayerData.job and (ESX.PlayerData.job.name == 'ambulance' or ESX.PlayerData.job.name == 'ems')) or
        (ESX.PlayerData.job2 and (ESX.PlayerData.job2.name == 'ambulance' or ESX.PlayerData.job2.name == 'ems'))
    ) then
        local emsMenu = ECM:AddSubmenu(0, "~r~(Ambulance)~w~ Interventions")

        local reviveItem = ECM:AddItem(emsMenu, "Réanimer (coma)")
        ECM:OnActivate(reviveItem, function()
            exports['fb_ui']:displayPrompt("Ambulance", "Réanimer le patient ?", false, {
                {
                    text = 'Réanimer',
                    style = { color = 'green', active = true, icon = 'heart' },
                    cb = function()
                        local coords = GetEntityCoords
                        if (#(coords(hitEntity) - coords(cache.ped)) <= 3.0) then
                            -- Intégration directe avec le pipeline Ambulance (ambulanceserver.lua)
                            TriggerServerEvent('eAmbulance:revive', targetServerId)
                            TriggerServerEvent('ox_inventory:RemoveItem', 'medikit', 1)
                            ExecuteCommand('e cpr')
                        else
                            Notification("Erreur", "Trop loin pour réanimer.", 3500)
                        end
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        local healItem = ECM:AddItem(emsMenu, "Soigner")
        ECM:OnActivate(healItem, function()
            exports['fb_ui']:displayPrompt("Ambulance", "Soigner le patient ?", false, {
                {
                    text = 'Soigner',
                    style = { color = 'green', active = true, icon = 'bandage' },
                    cb = function()
                        local coords = GetEntityCoords
                        if (#(coords(hitEntity) - coords(cache.ped)) <= 3.0) then
                            TriggerServerEvent('context:ems:heal', targetServerId)
                            ExecuteCommand('e medic')
                        else
                            Notification("Erreur", "Trop loin pour soigner.", 3500)
                        end
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)

        -- Fin du sous-menu Ambulance
    end

    local GivePlayer = ECM:AddItem(0, "Donner un item")
    ECM:OnActivate(GivePlayer, function()
        if #(GetEntityCoords(cache.ped) - GetEntityCoords(hitEntity)) <= 2.0 then
            local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(hitEntity))
            if not targetId then
                Notification("Erreur", "ID du joueur introuvable.", 3500)
                return
            end
    
            exports['fb_ui']:displayPrompt("Interaction", "Voulez-vous donner un item ?", false, {
                {
                    text = 'Donner',
                    style = { color = 'green', active = true, icon = 'give' },
                    cb = function()
                        TriggerServerEvent('fb_context:askGivePermission', targetId)
                        Notification(nil, "Demande envoyée au joueur...", 3500)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'close' },
                    cb = function() end
                }
            })
        else
            Notification("Erreur", "Trop loin du joueur.", 3500)
        end
    end)
    
    
    
    local InteractCarry = ECM:AddSubmenu(0, "Porter")

    local InteractCarryP = ECM:AddItem(InteractCarry, "Porter sur le dos")
    ECM:OnActivate(InteractCarryP, function()
        exports['fb_ui']:displayPrompt("Interaction", "Porter sur le dos ?", false, {
            {
                text = 'Porter',
                style = { color = 'green', active = true, icon = 'confirm' },
                cb = function()
                    if #(GetEntityCoords(cache.ped) - GetEntityCoords(hitEntity)) <= 2.0 then
                        local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(hitEntity))
                        if not targetId then
                            Notification("Erreur", "ID du joueur introuvable.", 3500)
                            return
                        end
                        ExecuteCommand("carry")
                    else
                        Notification("Erreur", "Trop loin du joueur.", 3500)
                    end
                end
            },
            {
                text = 'Annuler',
                style = { color = 'red', active = true, icon = 'cancel' },
                cb = function() end
            }
        })
    end)
    local InteractCarryB = ECM:AddItem(InteractCarry, "Porter sur les épaules")
    ECM:OnActivate(InteractCarryB, function()
        exports['fb_ui']:displayPrompt("Interaction", "Porter sur les épaules ?", false, {
            {
                text = 'Porter',
                style = { color = 'green', active = true, icon = 'confirm' },
                cb = function()
                    if #(GetEntityCoords(cache.ped) - GetEntityCoords(hitEntity)) <= 2.0 then
                        local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(hitEntity))
                        if not targetId then
                            Notification("Erreur", "ID du joueur introuvable.", 3500)
                            return
                        end
                        ExecuteCommand("piggyback")
                    else
                        Notification("Erreur", "Trop loin du joueur.", 3500)
                    end
                end
            },
            {
                text = 'Annuler',
                style = { color = 'red', active = true, icon = 'cancel' },
                cb = function() end
            }
        })
    end)
    local InteractCarryO = ECM:AddItem(InteractCarry, "Prendre en otage")
    ECM:OnActivate(InteractCarryO, function()
        exports['fb_ui']:displayPrompt("Interaction", "Prendre en otage ?", false, {
            {
                text = 'Prendre',
                style = { color = 'red', active = true, icon = 'confirm' },
                cb = function()
                    if #(GetEntityCoords(cache.ped) - GetEntityCoords(hitEntity)) <= 2.0 then
                        local targetId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(hitEntity))
                        if not targetId then
                            Notification("Erreur", "ID du joueur introuvable.", 3500)
                            return
                        end
                        ExecuteCommand("takehostage")
                    else
                        Notification("Erreur", "Trop loin du joueur.", 3500)
                    end
                end
            },
            {
                text = 'Annuler',
                style = { color = 'green', active = true, icon = 'cancel' },
                cb = function() end
            }
        })
    end)

    if playerJob ~= "unemployed" then
        ECM:AddItem(0, "Faire une facture", function()
            exports['fb_ui']:displayPrompt("Facture", "Faire une facture ?", false, {
                {
                    text = 'Confirmer',
                    style = { color = 'green', active = true, icon = 'bill' },
                    cb = function()
                        ExecuteCommand('creerfacture')
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
    end
    ECM:AddItem(0, "Pierre Feuille Ciseau", function()
        ExecuteCommand('rps') 
    end)

    local Debug = ECM:AddSubmenu(0, "Outils de debug")
    local DebugID = ECM:AddItem(Debug, "ID (temp) : "..targetServerId)
    local DebugPseudo = ECM:AddItem(Debug, targetPseudo)
    local DebugPED = ECM:AddItem(Debug, GetEntityArchetypeName(hitEntity))
    ECM:AddSeparator(Debug)
    local DebugTechnique = ECM:AddItem(Debug, "Fiche Joueur")
    ECM:OnActivate(DebugID, function()
        ExecuteCommand('joueurinfos ' .. targetServerId)
    end)
    ECM:OnActivate(DebugPseudo, function()
        lib.setClipboard(targetPseudo)
        Notification(targetPseudo, "Copié dans le presse papier.", 3500)
    end)
    ECM:OnActivate(DebugPED, function()
        lib.setClipboard(GetEntityArchetypeName(hitEntity))
        Notification(GetEntityArchetypeName(hitEntity), "Copié dans le presse papier.", 3500)
    end)
    ECM:OnActivate(DebugTechnique, function()
        lib.setClipboard("Pseudo du joueur : "..targetPseudo..", ID du joueur (temp) : "..targetServerId..", PED du joueur : "..GetEntityArchetypeName(hitEntity))
        Notification("Pseudo du joueur : "..targetPseudo..", ID du joueur (temp) : "..targetServerId..", PED du joueur : "..GetEntityArchetypeName(hitEntity), "Copié dans le presse papier.", 3500)
    end)

    if ESX.PlayerData and ESX.PlayerData.group and (
        ESX.PlayerData.group == 'superadmin' or
        ESX.PlayerData.group == 'admin' or
        ESX.PlayerData.group == 'moderateur'
    ) then
        local playerAdmin = ECM:AddSubmenu(0, "~p~(Admin)~w~ Joueur")

        local playerAdminHeal = ECM:AddItem(playerAdmin, "Heal")
		ECM:OnActivate(playerAdminHeal, function()
            exports['fb_ui']:displayPrompt("Admin", "Heal le joueur ?", false, {
                {
                    text = 'Heal',
                    style = { color = 'green', active = true, icon = 'heart' },
                    cb = function()
                        TriggerServerEvent('ContextMenu:Player:Command', targetServerId, 'heal ' .. targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
		end)

        local playerAdminRevive = ECM:AddItem(playerAdmin, "Revive")
		ECM:OnActivate(playerAdminRevive, function()
            exports['fb_ui']:displayPrompt("Admin", "Revive le joueur ?", false, {
                {
                    text = 'Revive',
                    style = { color = 'green', active = true, icon = 'heart' },
                    cb = function()
                        TriggerServerEvent('ContextMenu:Player:Command', targetServerId, 'revive ' .. targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
		end)
        
        local playerAdminTpTo = ECM:AddItem(playerAdmin, "Se téléporter sur lui")
		ECM:OnActivate(playerAdminTpTo, function()
            exports['fb_ui']:displayPrompt("Admin", "Se téléporter sur le joueur ?", false, {
                {
                    text = 'Confirmer',
                    style = { color = 'green', active = true, icon = 'confirm' },
                    cb = function()
                        ExecuteCommand("goto "..targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
		end)
        
        local playerAdminTpMe = ECM:AddItem(playerAdmin, "Le téléporter sur moi")
		ECM:OnActivate(playerAdminTpMe, function()
            exports['fb_ui']:displayPrompt("Admin", "Téléporter le joueur sur vous ?", false, {
                {
                    text = 'Confirmer',
                    style = { color = 'green', active = true, icon = 'confirm' },
                    cb = function()
                        ExecuteCommand("bring "..targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
		end)

        local playerAdminSpectate = ECM:AddItem(playerAdmin, "Spectate (ne pas abuser)")
		ECM:OnActivate(playerAdminSpectate, function()
            exports['fb_ui']:displayPrompt("Admin", "Spectate le joueur ?", false, {
                {
                    text = 'Spectate',
                    style = { color = 'green', active = true, icon = 'eye' },
                    cb = function()
                        ExecuteCommand("spectate "..targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
		end)

        local playerAdminWarn = ECM:AddItem(playerAdmin, "Mettre un warn")
		ECM:OnActivate(playerAdminWarn, function()
            Citizen.Wait(500)
            local warnReason = exports["fb_ui"]:ShowInput('"Powergaming" par exemple', false, 320., "small_text")
            if warnReason and warnReason ~= '' then
                exports['fb_ui']:displayPrompt("Admin", "Confirmer le warn pour "..targetPseudo.." ?", false, {
                    {
                        text = 'Warn',
                        style = { color = 'green', active = true, icon = 'alert' },
                        cb = function()
                             ExecuteCommand("warn "..targetServerId.." ".. warnReason)
                        end
                    },
                    {
                         text = 'Annuler',
                         style = { color = 'red', active = true, icon = 'cancel' },
                         cb = function() end
                    }
                })
            else
                Notification(nil, "Vous devez écrire quelque chose.", 3500)
            end
		end)

        local playerAdminKickPlayer = ECM:AddItem(playerAdmin, "Kick")
		ECM:OnActivate(playerAdminKickPlayer, function()
            Citizen.Wait(500)
            local KickRaison = exports["fb_ui"]:ShowInput('"HRP Vocale" par exemple', false, 320., "small_text")
            if KickRaison and KickRaison ~= '' then
                exports['fb_ui']:displayPrompt('Confirmation du kick', 'Êtes-vous sûr de vouloir kick le joueur '..targetPseudo..' pour la raison : "'..KickRaison..'" ?', false, {
                    {
                        text = 'Kicker',
                        style = { color = 'green', active = true, icon = 'kick' },
                        cb = function()
                            ExecuteCommand("kicks "..targetServerId.." ".. KickRaison)
                            Notification(nil, "Kick avec la raison "..KickRaison.." correctement exécuté .", 5000)
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function()
                            Notification(nil, "Kick annulé.", 3500)
                        end
                    }
                })
            else
                Notification(nil, "Vous devez fournir une raison.", 5000)
            end
		end)

        local playerEmote = ECM:AddItem(playerAdmin, "Créer un véhicule sur le joueur")
		ECM:OnActivate(playerEmote, function()
            Citizen.Wait(500)
            local carArgs = exports["fb_ui"]:ShowInput(  '"blista" par exemple', false, 100, "small_text")
            if carArgs and carArgs ~= '' then
                exports['fb_ui']:displayPrompt("Admin", "Créer " .. carArgs .. " sur le joueur ?", false, {
                    {
                        text = 'Créer',
                        style = { color = 'green', active = true, icon = 'car' },
                        cb = function()
                            TriggerServerEvent('ContextMenu:Player:Command', targetServerId, 'car ' .. carArgs)
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
            else
                Notification(nil, "Vous devez fournir un model.", 3500)
            end
		end)

        local playerAdminGiveItem = ECM:AddItem(playerAdmin, "Give un item")
		ECM:OnActivate(playerAdminGiveItem, function()
            Citizen.Wait(500)
            local itemName = exports["fb_ui"]:ShowInput('"water" par exemple', false, 100, "small_text")
            Citizen.Wait(500)
            local itemCount = exports["fb_ui"]:ShowInput('Si vous mettez directement "ENTRE" alors la quantité give sera 1', false, 100, "small_text")
            
            local finalCount = 1
            if itemCount and itemCount ~= '' then
                finalCount = itemCount
            end

            if itemName and itemName ~= '' then
                 exports['fb_ui']:displayPrompt("Admin Give", "Donner "..finalCount.."x "..itemName.." à "..targetPseudo.." ?", false, {
                    {
                        text = 'Donner',
                        style = { color = 'green', active = true, icon = 'give' },
                        cb = function()
                            ExecuteCommand("giveitem "..targetServerId.." "..itemName.." "..finalCount) 
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                 })
            else
                 Notification(nil, "Vous devez écrire quelque chose.", 3500)
            end
		end)

        local playerEmote = ECM:AddItem(playerAdmin, "Annulé l'emote jouer")
		ECM:OnActivate(playerEmote, function()
            exports['fb_ui']:displayPrompt("Admin", "Annuler l'emote du joueur ?", false, {
                {
                    text = 'Confirmer',
                    style = { color = 'green', active = true, icon = 'confirm' },
                    cb = function()
                        TriggerServerEvent('ContextMenu:Player:Command', targetServerId, "e c")
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
		end)

        local playerEmote = ECM:AddItem(playerAdmin, "Faire une commande")
		ECM:OnActivate(playerEmote, function()
            Citizen.Wait(500)
            local commandArgs = exports["fb_ui"]:ShowInput('Commande à faire exécuter exemple : /car sanchez (sa fait la commande chez lui)', false, 100, "small_text")
            if commandArgs and commandArgs ~= '' then
                exports['fb_ui']:displayPrompt("Admin", "Exécuter '"..commandArgs.."' sur le joueur ?", false, {
                    {
                        text = 'Exécuter',
                        style = { color = 'green', active = true, icon = 'terminal' },
                        cb = function()
                            TriggerServerEvent('ContextMenu:Player:Command', targetServerId, commandArgs)
                        end
                    },
                    {
                        text = 'Annuler',
                        style = { color = 'red', active = true, icon = 'cancel' },
                        cb = function() end
                    }
                })
            else
                Notification(nil, "Commande vide.", 3500)
            end
		end)

        local playerExplosion = ECM:AddItem(playerAdmin, "Exploser")
		ECM:OnActivate(playerExplosion, function()
            exports['fb_ui']:displayPrompt("Admin", "Voulez-vous faire exploser ce joueur ?", false, {
                {
                    text = 'Exploser',
                    style = { color = 'green', active = true, icon = 'bomb' },
                    cb = function()
                        TriggerEvent('ContextMenu:Player:CreateExplosion', hitEntity, targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
		end)

        local TrollKill = ECM:AddItem(playerAdmin, "Tuer")
        ECM:OnActivate(TrollKill, function()
            exports['fb_ui']:displayPrompt("Admin", "Voulez-vous tuer ce joueur ?", false, {
                {
                    text = 'Tuer',
                    style = { color = 'green', active = true, icon = 'skull' },
                    cb = function()
                        TriggerServerEvent("zeno_admin:killTarget", targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
        
        local stripPlayer = ECM:AddItem(playerAdmin, "Mettre nu")
        ECM:OnActivate(stripPlayer, function()
            if not targetServerId then
                Notification("Erreur", "Aucun joueur ciblé", 3000)
                return
            end
            exports['fb_ui']:displayPrompt("Admin", "Voulez-vous mettre ce joueur nu ?", false, {
                {
                    text = 'Mettre nu',
                    style = { color = 'green', active = true, icon = 'shirt' },
                    cb = function()
                        TriggerServerEvent("zeno_admin:stripTarget", targetServerId)
                    end
                },
                {
                    text = 'Annuler',
                    style = { color = 'red', active = true, icon = 'cancel' },
                    cb = function() end
                }
            })
        end)
        
        
        local restorePlayer = ECM:AddItem(playerAdmin, "Remettre les vêtements")
        ECM:OnActivate(restorePlayer, function()
            if not targetServerId then
                Notification("Erreur", "Aucun joueur ciblé", 3000)
                return
            end
            TriggerServerEvent("zeno_admin:restoreTarget", targetServerId)
        end)
        
        local RandomOutfit = ECM:AddItem(playerAdmin, "Tenue aléatoire")
        ECM:OnActivate(RandomOutfit, function()
            local targetPlayer = NetworkGetPlayerIndexFromPed(ped)
            local targetId = GetPlayerServerId(targetPlayer)
        
            if not targetId then
                Notification("Erreur", "Aucun joueur ciblé", 3000)
                return
            end
        
            TriggerServerEvent("zeno_admin:randomOutfit", targetId)
        end)
        

        local SuperJump = ECM:AddItem(playerAdmin, "Faire sauter très haut")
        ECM:OnActivate(SuperJump, function()
            if not targetServerId then
                Notification("Erreur", "Aucun joueur ciblé", 3000)
                return
            end
            TriggerServerEvent("zeno_admin:superJumpTarget", targetServerId)
        end)
        
        local playerRagdoll = ECM:AddItem(playerAdmin, "Faire tomber (5 sec)")
        ECM:OnActivate(playerRagdoll, function()
            TriggerServerEvent("zeno_admin:ragdollTarget", targetServerId)
        end)

        local playerAdminInfo = ECM:AddSubmenu(0, "~p~(Admin)~w~ Information")
        TriggerServerEvent('fb_context:RequestPlayerInfo', targetServerId, playerAdminInfo)  
    end
end)

-- Arrêt automatique de l'emote CPR quand la réanimation est confirmée côté serveur
RegisterNetEvent('fb_context:reviveCompleted')
AddEventHandler('fb_context:reviveCompleted', function(targetId)
    -- Coupe l'emote en cours (rpemotes: 'e c')
    ExecuteCommand('e c')
    Notification(nil, "Réanimation terminée, arrêt du massage.", 2500)
end)


RegisterNetEvent('ContextMenu:Player:Command', function(command)
    ExecuteCommand(command)
end)

RegisterNetEvent('ContextMenu:Player:Notify', function(soustitre, msg)
    Notification(soustitre, msg, 5000)
end)

RegisterNetEvent('ContextMenu:Player:CreateExplosion', function(entity, serverId)
    local coords = GetEntityCoords(entity)
    AddExplosion(coords, 0, 10.0, true, false, 2.0)
end)

RegisterNetEvent('fb_context:applyArmour', function(value)
    SetPedArmour(PlayerPedId(), value)
end)

RegisterNetEvent('fb_context:receiveGiveRequest', function(giverId)
    local giverName = GetPlayerName(GetPlayerFromServerId(giverId))
    exports['fb_ui']:displayPrompt("Demande d'échange", "Le joueur "..giverName.." ("..giverId..") veut vous donner des objets.", false, {
        {
            text = 'Accepter',
            style = { color = 'green', active = true, icon = 'confirm' },
            cb = function()
                TriggerServerEvent('fb_context:acceptGiveRequest', giverId)
            end
        },
        {
            text = 'Refuser',
            style = { color = 'red', active = true, icon = 'cancel' },
            cb = function()
                Notification(nil, "Demande refusée.", 3500)
            end
        }
    })
end)

RegisterNetEvent('fb_context:startGive', function(targetId)
    local ok1, res1 = pcall(function()
        return exports.ox_inventory:openInventory('player', targetId)
    end)
    if ok1 and res1 then
        ExecuteCommand("me donne un item")
        return
    end
    local ok2, res2 = pcall(function()
        return exports.ox_inventory:openInventory('other', { id = targetId })
    end)
    if ok2 and res2 then
        ExecuteCommand("me donne un item")
        return
    end
    TriggerServerEvent('zeno:openPlayerInventoryForce', targetId)
end)