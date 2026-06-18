ESX = exports['es_extended']:getSharedObject()

local GroupMenu = RageUI.CreateMenu("Mon Groupe", "Informations")
local MemberListMenu = RageUI.CreateSubMenu(GroupMenu, "Membres du Groupe", "Liste des membres")
local MemberActionMenu = RageUI.CreateSubMenu(MemberListMenu, "Actions", "Actions sur le membre")

local playerGroup = nil
local playerRank = nil
local playerGroupType = nil
local showZones = false
local zoneBlips = {}
local drugSellingMode = false
local publicServiceOnDuty = false
local groupRanks = {} -- Ajout de la variable groupRanks
local groupMembers = {} -- Ajout de la variable groupMembers
local selectedMember = nil -- Ajout de la variable selectedMember

function IsPlayerGroupLeader()
    if not playerGroup or not playerRank then 
        return false 
    end

    local highestRank = 0
    for _, rank in ipairs(groupRanks) do
        if rank.id > highestRank then
            highestRank = rank.id
        end
    end

    return playerRank.id == highestRank
end

RegisterNetEvent('Exost:client:UpdateGroupInfo')
AddEventHandler('Exost:client:UpdateGroupInfo', function(groupName, rankName, ranks, groupType)
    if not groupName then
        TriggerServerEvent('Exost:server:GetPlayerGroupInfo')
        return
    end
    playerGroup = groupName
    playerRank = rankName
    groupRanks = ranks -- Mise à jour des ranks du groupe
    if groupType then
        playerGroupType = groupType
    end
end)

RegisterNetEvent('Exost:client:PublicService:DutyState')
AddEventHandler('Exost:client:PublicService:DutyState', function(state)
    publicServiceOnDuty = state and true or false
end)

RegisterNetEvent('Exost:client:RecruitInvite')
AddEventHandler('Exost:client:RecruitInvite', function(groupName, inviterName)
    local title = 'Recrutement'
    local label = inviterName .. ' veut vous recruter dans ' .. tostring(groupName)
    exports['fb_ui']:displayPrompt(title, label, false, {
        {
            text = 'Accepter',
            style = { color = 'green', active = true, icon = 'confirm' },
            cb = function()
                TriggerServerEvent('Exost:server:RecruitMemberRespond', true)
            end
        },
        {
            text = 'Refuser',
            style = { color = 'red', active = true, icon = 'cancel' },
            cb = function()
                TriggerServerEvent('Exost:server:RecruitMemberRespond', false)
            end
        }
    })
end)

RegisterNetEvent('Exost:client:ReceiveGroupPlayers')
AddEventHandler('Exost:client:ReceiveGroupPlayers', function(members)
    groupMembers = members -- Mise à jour des membres du groupe
end)

RegisterNetEvent('Exost:client:ReceiveZones')
AddEventHandler('Exost:client:ReceiveZones', function(zones)
    for _, blip in pairs(zoneBlips) do
        RemoveBlip(blip)
    end
    zoneBlips = {}
    if showZones then
        for _, zone in ipairs(zones) do
            local blip = AddBlipForCoord(zone.x, zone.y, zone.z)
            SetBlipSprite(blip, 161) -- Icône de zone
            SetBlipScale(blip, math.max(0.5, zone.radius / 50.0))
            SetBlipColour(blip, 1)
            SetBlipAsShortRange(blip, true)
            SetBlipAlpha(blip, 128) -- Opacité faible
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("." .. zone.name)
            EndTextCommandSetBlipName(blip)
            table.insert(zoneBlips, blip)
        end
    end
end)

Citizen.CreateThread(function()
    TriggerServerEvent('Exost:server:GetPlayerGroupInfo')
    ESX.TriggerServerCallback('Exost:server:GetPlayerGroupType', function(gtype)
        playerGroupType = gtype
    end)
end)

RegisterCommand("groupmenu", function()
    -- Récupère infos du groupe
    TriggerServerEvent('Exost:server:GetPlayerGroupInfo')
    ESX.TriggerServerCallback('Exost:server:GetPlayerGroupType', function(gtype)
        playerGroupType = gtype
    end)
    Citizen.Wait(500) -- laisse le temps à la synchro (tu peux ajuster si besoin)

    if not playerGroup or playerGroup == "Aucun" then
        ESX.ShowNotification("~r~Vous n'avez pas accès à ce menu.")
    else
        RageUI.Visible(GroupMenu, not RageUI.Visible(GroupMenu))
    end
end, false)

Citizen.CreateThread(function()
    local savedMode = GetResourceKvpInt("DrugSellingMode") -- Récupère la valeur sauvegardée
    if savedMode == 1 then
        drugSellingMode = true
    else
        drugSellingMode = false
    end
end)

Citizen.CreateThread(function()
    while true do
        local sleep = 500

        if RageUI.Visible(GroupMenu) or RageUI.Visible(MemberListMenu) or RageUI.Visible(MemberActionMenu) then
            sleep = 0
        end

        RageUI.IsVisible(GroupMenu, function()
            RageUI.Separator(' Informations ')
            RageUI.Button("Nom du Groupe : " .. (playerGroup or "Aucun"), nil, {}, true, {})
            RageUI.Button("Nom du Rank : " .. (playerRank and playerRank.name or "Aucun"), nil, {}, true, {})

            if playerGroupType == 'Illégal' or playerGroupType == 'Groupe illégal' then
                RageUI.Checkbox("Afficher les zones", nil, showZones, {}, {
                    onChecked = function()
                        showZones = true
                        TriggerServerEvent('Exost:server:GetZones')
                        TriggerServerEvent('ex:log', 'Affichage des zones activé', 'L\'utilisateur a activé l\'affichage des zones.')
                    end,
                    onUnChecked = function()
                        showZones = false
                        TriggerServerEvent('ex:log', 'Affichage des zones désactivé', 'L\'utilisateur a désactivé l\'affichage des zones.')
                        for _, blip in pairs(zoneBlips) do
                            RemoveBlip(blip)
                        end
                        zoneBlips = {}
                    end
                })

                RageUI.Checkbox("Mode Vente de Drogues", "Active ou désactive la vente de drogues", drugSellingMode, {}, {
                    onChecked = function()
                        drugSellingMode = true
                        SetResourceKvpInt("DrugSellingMode", 1)
                        ESX.ShowNotification("~g~Mode vente de drogues activé")
                        TriggerServerEvent('ex:log', 'Mode Vente de Drogues Activé', 'L\'utilisateur a activé le mode vente de drogues.')
                    end,
                    onUnChecked = function()
                        drugSellingMode = false
                        SetResourceKvpInt("DrugSellingMode", 0)
                        ESX.ShowNotification("~r~Mode vente de drogues désactivé")
                        TriggerServerEvent('ex:log', 'Mode Vente de Drogues Désactivé', 'L\'utilisateur a désactivé le mode vente de drogues.')
                    end
                })
            end

            if playerGroupType == 'Service public' or (playerGroupType and string.lower(playerGroupType) == 'service public') then
                if not publicServiceOnDuty then
                    RageUI.Button("Prendre son service", "Activer vos fonctions de service public", {}, true, {
                        onSelected = function()
                            TriggerServerEvent('Exost:server:PublicService:TakeDuty')
                        end
                    })
                else
                    RageUI.Button("Quitter son service", "Désactiver vos fonctions de service public", {}, true, {
                        onSelected = function()
                            TriggerServerEvent('Exost:server:PublicService:LeaveDuty')
                        end
                    })
                end
            end

            if IsPlayerGroupLeader() then
                RageUI.Button("Liste des Membres", "Voir la liste des membres du groupe", {}, true, {
                    onSelected = function()
                        TriggerServerEvent('Exost:server:GetGroupPlayers')
                    end
                }, MemberListMenu)
            end
        end)

        RageUI.IsVisible(MemberListMenu, function()
                RageUI.Button("Recruter", "Recruter un nouveau membre", {}, true, {
                onSelected = function()
                    local playerPed = PlayerPedId()
                    local playerCoords = GetEntityCoords(playerPed)
                    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                    if closestPlayer ~= -1 and closestDistance <= 5.0 then
                        exports['fb_ui']:displayPrompt("Groupe", "Voulez-vous recruter ce joueur ?", false, {
                            {
                                text = 'Recruter',
                                style = { color = 'green', active = true, icon = 'confirm' },
                                cb = function()
                                    TriggerServerEvent('Exost:server:RecruitMember', GetPlayerServerId(closestPlayer))
                                end
                            },
                            {
                                text = 'Annuler',
                                style = { color = 'red', active = true, icon = 'cancel' },
                                cb = function() end
                            }
                        })
                    else
                        ESX.ShowNotification("~r~Aucun joueur à proximité")
                    end
                end
            })
            RageUI.Separator(' Membres ')
            for _, member in ipairs(groupMembers) do
                RageUI.Button(member.name .. " - Rank: " .. member.rank, nil, {}, true, {
                    onSelected = function()
                        selectedMember = member
                    end
                }, MemberActionMenu)
            end
        end)

        RageUI.IsVisible(MemberActionMenu, function()
            RageUI.Separator(' Actions sur ' .. (selectedMember and selectedMember.name or ""))
            RageUI.Button("Promouvoir", nil, {}, true, {
                onSelected = function()
                    exports['fb_ui']:displayPrompt("Groupe", "Promouvoir "..(selectedMember and selectedMember.name or "membre").." ?", false, {
                        {
                            text = 'Promouvoir',
                            style = { color = 'green', active = true, icon = 'arrow-up' },
                            cb = function()
                                TriggerServerEvent('Exost:server:PromoteMember', selectedMember.identifier)
                            end
                        },
                        {
                            text = 'Annuler',
                            style = { color = 'red', active = true, icon = 'cancel' },
                            cb = function() end
                        }
                    })
                end
            })
            RageUI.Button("Rétrograder", nil, {}, true, {
                onSelected = function()
                    exports['fb_ui']:displayPrompt("Groupe", "Rétrograder "..(selectedMember and selectedMember.name or "membre").." ?", false, {
                        {
                            text = 'Rétrograder',
                            style = { color = 'green', active = true, icon = 'arrow-down' },
                            cb = function()
                                TriggerServerEvent('Exost:server:DemoteMember', selectedMember.identifier)
                            end
                        },
                        {
                            text = 'Annuler',
                            style = { color = 'red', active = true, icon = 'cancel' },
                            cb = function() end
                        }
                    })
                end
            })
            RageUI.Button("Virer", nil, {}, true, {
                onSelected = function()
                    exports['fb_ui']:displayPrompt("Groupe", "Virer "..(selectedMember and selectedMember.name or "membre").." ?", false, {
                        {
                            text = 'Virer',
                            style = { color = 'green', active = true, icon = 'kick' },
                            cb = function()
                                TriggerServerEvent('Exost:server:KickMember', selectedMember.identifier)
                            end
                        },
                        {
                            text = 'Annuler',
                            style = { color = 'red', active = true, icon = 'cancel' },
                            cb = function() end
                        }
                    })
                end
            })
        end)

        Citizen.Wait(sleep)
    end
end)
