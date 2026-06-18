ESX = exports['es_extended']:getSharedObject()

local groups = {}
local GroupRanks = {}


local AdminMenu = RageUI.CreateMenu("Groupes", "Groupes")

local AdminCreateSubmenu = RageUI.CreateSubMenu(AdminMenu, "Créer un groupe", "Créer un groupe")
local AdminManageSubmenu = RageUI.CreateSubMenu(AdminMenu, "Gérer les groupes", "Gérer les groupes")

local AdminCreateZone = RageUI.CreateSubMenu(AdminMenu, "Créer une zone", "Créer une zone")
local AdminManageZone = RageUI.CreateSubMenu(AdminMenu, "Gérer les zones", "Gérer les zones")

local AdminCreateChest = RageUI.CreateSubMenu(AdminMenu, "Créer un coffre", "Créer un coffre")
local AdminManageChest = RageUI.CreateSubMenu(AdminMenu, "Gérer les coffres", "Gérer les coffres")

local AdminCreateChestSubMenu = RageUI.CreateSubMenu(AdminCreateChest, "Coffre", "Coffre")

local AdminManageZoneSubMenu = RageUI.CreateSubMenu(AdminManageZone, "Zone", "Zone")

local AdminGroupSubMenu = RageUI.CreateSubMenu(AdminManageSubmenu, "Groupes", "Gestion du groupe")
local AdminGroupMembersSubMenu = RageUI.CreateSubMenu(AdminGroupSubMenu, "Membres du groupe", "Liste des membres")


-- 

local NameRightLabel = "❌"
local currentGroup = nil
-- Options de type de groupe et index sélectionné
local groupTypeOptions = {"Service public", "Entreprise privée", "Illégal"}
local groupTypeIndex = 1
local createGroupTypeIndex = 1
local groupTypeMemo = {}

-- 

local zones = {}
local tempZone = {pos = nil, radius = 10.0, name = "Nouvelle Zone", showMarker = true}
local isCreatingZone = false
local currentZone = nil 
local PedCoordsRightLabel = "❌"
-- 
local StashList = {}

-- Liste des membres pour le sous-menu Admin
local adminGroupMembers = {}

-- Réception des membres pour un groupe (admin)
RegisterNetEvent('Exost:client:ReceiveGroupPlayersByGroupId')
AddEventHandler('Exost:client:ReceiveGroupPlayersByGroupId', function(members)
    adminGroupMembers = members or {}
end)
local tempChest = {pos = nil, weight = 100.0, slots = 10, group = nil}
local ChestCoordsRightLabel = "❌"
local ChestWeightRightLabel = tostring(tempChest.weight)
local ChestSlotsRightLabel = tostring(tempChest.slots)
local ChestGroupRightLabel = "❌"

--

local function FormatCreationDate(v)
    if v == nil or v == '' then return 'Inconnue' end
    local n = tonumber(v)
    if n then
        if n > 10000000000 then n = math.floor(n / 1000) end
        return os.date('%d/%m/%Y', n)
    end
    if type(v) == 'string' then
        local y, m, d = v:match('(%d%d%d%d)%-(%d%d)%-(%d%d)')
        if y then return string.format('%02d/%02d/%04d', tonumber(d) or 0, tonumber(m) or 0, tonumber(y) or 0) end
        y, m, d = v:match('(%d%d%d%d)%/(%d%d)%/(%d%d)')
        if y then return string.format('%02d/%02d/%04d', tonumber(d) or 0, tonumber(m) or 0, tonumber(y) or 0) end
        local d2, m2, y2 = v:match('(%d%d)%/(%d%d)%/(%d%d%d%d)')
        if d2 then return string.format('%02d/%02d/%04d', tonumber(d2) or 0, tonumber(m2) or 0, tonumber(y2) or 0) end
    end
    return tostring(v)
end

-- ############################################################################################################
-- #                                                                                                          #
-- #                                          Création des Menus                                              #
-- #                                                                                                          #
-- ############################################################################################################

local teleportPrompt = nil

Citizen.CreateThread(function()
    while true do
        local sleep = 500

        if tempZone.showMarker and tempZone.pos then
            DrawMarker(1, tempZone.pos.x, tempZone.pos.y, tempZone.pos.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, tempZone.radius * 2.0, tempZone.radius * 2.0, 1.0, 255, 0, 0, 100, false, false, 2, false, nil, nil, false)
            sleep = 0
        end

        if RageUI.Visible(AdminMenu) or RageUI.Visible(AdminCreateZone) or RageUI.Visible(AdminManageZone) or RageUI.Visible(AdminManageZoneSubMenu) or RageUI.Visible(AdminCreateChest) or RageUI.Visible(AdminManageChest) or RageUI.Visible(AdminCreateSubmenu) or RageUI.Visible(AdminManageSubmenu) or RageUI.Visible(AdminGroupSubMenu) or RageUI.Visible(AdminGroupMembersSubMenu) then
            sleep = 0
        end

        RageUI.IsVisible(AdminCreateZone, function()
            RageUI.Button("Définir les coordonnées", nil, {RightLabel = "→"}, true, {
                onSelected = function()
                    tempZone.pos = GetEntityCoords(PlayerPedId())
                    ESX.ShowNotification("Coordonnées définies !")
                end
            })

            RageUI.Button("Définir le nom", nil, {RightLabel = tempZone.name}, true, {
                onSelected = function()
                    local input = exports["input"]:ShowSync("Entrer le nom de la zone", true, 50, "small_text")
                    if input and input ~= "" then
                        tempZone.name = input
                    else
                        ESX.ShowNotification("Nom invalide.")
                    end
                end
            })

            RageUI.Button("Définir le rayon", nil, {RightLabel = tostring(tempZone.radius)}, true, {
                onSelected = function()
                    local input = exports["input"]:ShowSync("Entrer le rayon", true, 5, "small_text")
                    local newRadius = tonumber(input)
                    if newRadius and newRadius > 0 then
                        tempZone.radius = newRadius
                    else
                        ESX.ShowNotification("Rayon invalide.")
                    end
                end
            })

            RageUI.Checkbox("Afficher la zone", nil, tempZone.showMarker, {}, {
                onChecked = function()
                    tempZone.showMarker = true
                end,
                onUnChecked = function()
                    tempZone.showMarker = false
                end
            })

            RageUI.Button("Définir les coordonnées du ped gestion", nil, {RightLabel = PedCoordsRightLabel}, true, {
                onSelected = function()
                    local pedCoords = GetEntityCoords(PlayerPedId())
                    tempZone.PedCoords = {
                        heading = GetEntityHeading(PlayerPedId()),
                        x = pedCoords.x,
                        y = pedCoords.y,
                        z = pedCoords.z
                    }
                    ESX.ShowNotification("Coordonnées du ped gestion définies !")
                    PedCoordsRightLabel = "✅"
                end
            })

            RageUI.Button("Créer la zone", nil, {}, true, {
                onSelected = function()
                    if tempZone.pos then
                        table.insert(zones, {pos = tempZone.pos, radius = tempZone.radius, name = tempZone.name})
                        TriggerServerEvent("Exost:server:SaveZone", tempZone.pos, tempZone.radius, tempZone.name, tempZone.PedCoords)
                        TriggerServerEvent('ex:log', 'Création de Zone', 'Nom de la zone: ' .. tempZone.name .. ', Rayon: ' .. tempZone.radius .. ', Position: ' .. json.encode(tempZone.pos) .. ', Coordonnées du ped: ' .. json.encode(tempZone.PedCoords))
                        tempZone = {pos = nil, radius = 10.0, name = "Nouvelle Zone", showMarker = true}
                        isCreatingZone = false
                        ReloadZones()
                    else
                        ESX.ShowNotification("Veuillez définir les coordonnées.")
                    end
                end
            })
        end)

        RageUI.IsVisible(AdminManageZone, function()
            if #zones == 0 then
                RageUI.Button("Aucune zone enregistrée", nil, {}, true, {})
            else
                for i, zone in ipairs(zones) do
                    RageUI.Button('[' .. zone.id .. '] ' .. zone.name, "Rayon: " .. zone.radius, {}, true, {
                        onSelected = function()
                            currentZone = zone
                        end
                    }, AdminManageZoneSubMenu)
                end
            end
        end)

        RageUI.IsVisible(AdminManageZoneSubMenu, function()
            if currentZone then
                RageUI.Separator(" Informations de la zone ")
                RageUI.Button("Nom: " .. currentZone.name, nil, {}, true, {})
                RageUI.Button("Rayon: " .. currentZone.radius, nil, {}, true, {})

                RageUI.Button("Position: " .. currentZone.x .. ", " .. currentZone.y .. ", " .. currentZone.z, nil, {}, true, {
                    onSelected = function()
                        ESX.ShowNotification("Voulez-vous vous téléporter à cette zone ? \n~b~[Y] ~w~pour confirmer.")
                        teleportPrompt = { x = currentZone.x, y = currentZone.y, z = currentZone.z, msg = "Téléporté à la zone." }
                    end
                })

                local pedCoords = json.decode(currentZone.pedCoords)
                if pedCoords then
                    pedCoords.x = tonumber(string.format("%.2f", pedCoords.x))
                    pedCoords.y = tonumber(string.format("%.2f", pedCoords.y))
                    pedCoords.z = tonumber(string.format("%.2f", pedCoords.z))
                    RageUI.Button("Position du pnj: " .. pedCoords.x .. ", " .. pedCoords.y .. ", " .. pedCoords.z, nil, {}, true, {
                        onSelected = function()
                            ESX.ShowNotification("Voulez-vous vous téléporter au pnj ? \n~b~[Y] ~w~pour confirmer.")
                            teleportPrompt = { x = pedCoords.x, y = pedCoords.y, z = pedCoords.z, msg = "Téléporté au pnj." }
                        end
                    })
                else
                    RageUI.Button("Position du pnj: Non définie", nil, {}, false, {})
                end

                RageUI.Separator(' Contrôle ')

                RageUI.Button("Contrôleurs: " .. (currentZone.owned or 'Aucun'), nil, {}, true, {})

                RageUI.Button("Changer le groupe contrôleur", nil, {}, true, {
                    onSelected = function()
                        local groupId = exports["input"]:ShowSync("Entrer l'ID du groupe", true, 10, "small_text")
                        if groupId and tonumber(groupId) then
                            TriggerServerEvent('ex:log', 'Changement de groupe contrôleur', 'Zone: ' .. currentZone.name .. ', Nouveau groupe ID: ' .. groupId)
                            TriggerServerEvent("Exost:server:ChangeZoneGroup", currentZone.id, tonumber(groupId))
                        else
                            ESX.ShowNotification("Entrée invalide.")
                        end
                    end
                })

                RageUI.Button("Réinitialiser la zone", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('ex:log', 'Réinitialisation de Zone', 'Zone: ' .. currentZone.name .. ', ID: ' .. currentZone.id)
                        TriggerServerEvent("Exost:server:ResetZone", currentZone.id)
                    end
                })

                RageUI.Separator(" Actions ")

                RageUI.Button("Supprimer la zone", nil, {}, true, {
                    onSelected = function()
                        for i, zone in ipairs(zones) do
                            if zone == currentZone then
                                table.remove(zones, i)
                                TriggerServerEvent("Exost:server:DeleteZone", currentZone.id)
                                TriggerServerEvent('ex:log', 'Suppression de Zone', 'Zone: ' .. currentZone.name .. ', ID: ' .. currentZone.id)
                                currentZone = nil
                                break
                            end
                        end
                    end
                })
            end
        end)

        RageUI.IsVisible(AdminMenu, function()
            RageUI.Separator(" Groupes ")
            RageUI.Button("Créer un groupe", nil, {RightLabel = "→"}, true, {
                onSelected = function()
                    ReloadGroups()
                end
            }, AdminCreateSubmenu)
            RageUI.Button("Gérer les groupes", nil, {RightLabel = "→"}, true, {
                onSelected = function()
                    ReloadGroups()
                end
            }, AdminManageSubmenu)
            RageUI.Separator(" Zones ")
            RageUI.Button("Créer une zone", nil, {RightLabel = "→"}, true, {
                onSelected = function()
                    ReloadZones()
                end
            }, AdminCreateZone)
            RageUI.Button("Gérer les zones", nil, {RightLabel = "→"}, true, {
                onSelected = function()
                    ReloadZones()
                    RageUI.Visible(AdminManageZone, true)
                end
            })
        end)

        RageUI.IsVisible(AdminManageChest, function()
            if #StashList == 0 then
                RageUI.Button("Aucun coffre enregistré", nil, {}, true, {})
            else
                for i, chest in ipairs(StashList) do
                    RageUI.Button('[' .. chest.id .. '] ' .. chest.group, "Poids: " .. chest.weight .. ", Slots: " .. chest.slots .. ", Groupe: " .. chest.group, {}, true, {
                        onSelected = function()
                            chest.pos = json.decode(chest.pos)
                            SetEntityCoords(PlayerPedId(), chest.pos.x, chest.pos.y, chest.pos.z)
                            ESX.ShowNotification("Téléporté au coffre.")
                        end
                    })
                end
            end
        end)

        RageUI.IsVisible(AdminCreateChest, function()
            RageUI.Button("Définir les coordonnées", nil, {RightLabel = ChestCoordsRightLabel}, true, {
                onSelected = function()
                    tempChest.pos = GetEntityCoords(PlayerPedId())
                    ESX.ShowNotification("Coordonnées définies !")
                    ChestCoordsRightLabel = "✅"
                end
            })

            RageUI.Button("Définir le poids", nil, {RightLabel = ChestWeightRightLabel}, true, {
                onSelected = function()
                    local input = exports["input"]:ShowSync("Entrer le poids", true, 10, "small_text")
                    local newWeight = tonumber(input)
                    if newWeight and newWeight > 0 then
                        tempChest.weight = newWeight
                        ChestWeightRightLabel = tostring(newWeight)
                    else
                        ESX.ShowNotification("Poids invalide.")
                    end
                end
            })

            RageUI.Button("Définir le nombre de slots", nil, {RightLabel = ChestSlotsRightLabel}, true, {
                onSelected = function()
                    local input = exports["input"]:ShowSync("Entrer le nombre de slots", true, 5, "small_text")
                    local newSlots = tonumber(input)
                    if newSlots and newSlots > 0 then
                        tempChest.slots = newSlots
                        ChestSlotsRightLabel = tostring(newSlots)
                    else
                        ESX.ShowNotification("Nombre de slots invalide.")
                    end
                end
            })

            RageUI.Button("Définir le groupe", nil, {RightLabel = ChestGroupRightLabel}, true, {
                onSelected = function()
                    local input = exports["input"]:ShowSync("Entrer le groupe", true, 30, "small_text")
                    if input and input ~= "" then
                        tempChest.group = input
                        ChestGroupRightLabel = input
                    else
                        ESX.ShowNotification("Groupe invalide.")
                    end
                end
            })

            RageUI.Button("Créer le coffre", nil, {}, true, {
                onSelected = function()
                    if tempChest.pos then
                        TriggerServerEvent("Exost:server:SaveChest", tempChest.pos, tempChest.weight, tempChest.slots, tempChest.group)
                        TriggerServerEvent('ex:log', 'Création de Coffre', 'Poids: ' .. tempChest.weight .. ', Slots: ' .. tempChest.slots .. ', Position: ' .. json.encode(tempChest.pos) .. ', Groupe: ' .. tempChest.group)
                        tempChest = {pos = nil, weight = 100.0, slots = 10, group = nil}
                        ChestCoordsRightLabel = "❌"
                        ChestWeightRightLabel = tostring(tempChest.weight)
                        ChestSlotsRightLabel = tostring(tempChest.slots)
                        ChestGroupRightLabel = "❌"
                    else
                        ESX.ShowNotification("Veuillez définir les coordonnées.")
                    end
                end
            })
        end)

        RageUI.IsVisible(AdminCreateSubmenu, function()
            RageUI.Button("Définir le nom du groupe", nil, {RightLabel = NameRightLabel}, true, {
                onSelected = function()
                    local Name = exports["input"]:ShowSync("Nom du groupe", true, 30, "small_text")
                    if Name ~= nil then
                        NameRightLabel = Name
                    end
                end
            })

            RageUI.List("Type de Groupe", groupTypeOptions, createGroupTypeIndex, nil, {}, true, {
                onListChange = function(Index, Item)
                    createGroupTypeIndex = Index
                end,
                onSelected = function(Index, Item)
                    ESX.ShowNotification("Type de groupe sélectionné: ~b~" .. Item)
                end
            })

            RageUI.Button("Ajouter un grade", nil, {RightLabel = "→"}, true, {
                onSelected = function()
                    local rankName = exports["input"]:ShowSync("Nom du grade", true, 30, "small_text")
                    if rankName ~= nil then
                        table.insert(GroupRanks, {id = #GroupRanks + 1, name = rankName})
                    end
                end
            })

            if #GroupRanks > 0 then
                RageUI.Separator(" Grades ")
            end

            for i, rank in ipairs(GroupRanks) do
                RageUI.Button(rank.id .. ": " .. rank.name, nil, {}, true, {})
            end

            if #GroupRanks > 0 then
                RageUI.Separator(" Actions ")
            end

            RageUI.Button("Créer le groupe", nil, {}, true, {
                onSelected = function()
                    if NameRightLabel ~= "❌" then
                        local selectedType = groupTypeOptions[createGroupTypeIndex]
                        TriggerServerEvent("Exost:server:CreateGroup", NameRightLabel, GroupRanks, selectedType)
                        currentGroup = currentGroup or {}
                        currentGroup.group_type = selectedType
                        groupTypeMemo[NameRightLabel] = selectedType
                        NameRightLabel = "❌"                        GroupRanks = {}
                    end
                end
            })
        end)

        RageUI.IsVisible(AdminManageSubmenu, function()
            RageUI.Separator(' Liste ')
            if #groups == 0 then
                RageUI.Button("Aucun groupe enregistré", nil, {}, true, {})
            else
                for i, group in ipairs(groups) do
                    RageUI.Button('[' .. group.id .. '] ' .. group.name, nil, {}, true, {
                        onSelected = function()
                            currentGroup = group
                            if type(group.ranks) == "string" then
                                currentGroup.ranks = json.decode(group.ranks) or {}
                            else
                                currentGroup.ranks = group.ranks or {}
                            end
                            local currentType = currentGroup.group_type or currentGroup.type or nil
                            if not currentType and groupTypeMemo[currentGroup.name] then
                                currentType = groupTypeMemo[currentGroup.name]
                            end
                            groupTypeIndex = 1
                            if currentType then
                                for i2, v in ipairs(groupTypeOptions) do
                                    if v == currentType then
                                        groupTypeIndex = i2
                                        break
                                    end
                                end
                            end
                        end
                    }, AdminGroupSubMenu)
                end
            end
        end)

        RageUI.IsVisible(AdminGroupSubMenu, function()
            if currentGroup then
                RageUI.Separator(" Informations du groupe ")
                RageUI.Button("Id du Groupe: " .. tostring(currentGroup.id), nil, {}, true, {})
                RageUI.Button("Nom: " .. (currentGroup.name or "Inconnu"), nil, {}, true, {})
                local creationValue = currentGroup.created_at or currentGroup.createdAt or currentGroup.creation or currentGroup.created or currentGroup.created_on or currentGroup.createdOn or currentGroup.date or currentGroup.createdDate
                local creationLabel = currentGroup.created_formatted or (creationValue and tostring(creationValue) or "Inconnue")
                RageUI.Button("Création: " .. creationLabel, nil, {}, true, {})

                local gt = (currentGroup and (currentGroup.group_type or (groupTypeOptions and groupTypeOptions[groupTypeIndex]))) or nil
                if gt == "Service public" or gt == "Entreprise privée" then
                    RageUI.Button("Comptes Bancaires: " .. currentGroup.name, nil, {}, true, {
                        onSelected = function()
                            local owner = 'society:' .. string.gsub(string.lower(currentGroup.name or ''), '%s+', '')
                            exports['fb_bankv2']:OpenOwnerBank(owner)
                        end
                    })
                end

                if gt == "Service public" or gt == "Entreprise privée" then
                    RageUI.Button("Annonces d'entreprise: " .. currentGroup.name, nil, {}, true, {
                        onSelected = function()
                            ExecuteCommand('notifs')
                        end
                    })
                end

                RageUI.List("Type de Groupe", groupTypeOptions, groupTypeIndex, "Défini lors de la création", {}, false, {})
                RageUI.Button("Modifier le type du groupe", nil, {}, true, {
                    onSelected = function()
                        local label = 'Type actuel: ' .. (currentGroup.group_type or groupTypeOptions[groupTypeIndex] or 'N/A')
                        exports['fb_ui']:displayPrompt('Type de Groupe', label, false, {
                            {
                                text = 'Service public',
                                style = { color = 'blue', active = true, icon = 'confirm' },
                                cb = function()
                                    TriggerServerEvent('Exost:server:UpdateGroupType', currentGroup.id, 'Service public')
                                    currentGroup.group_type = 'Service public'
                                end
                            },
                            {
                                text = 'Entreprise privée',
                                style = { color = 'green', active = true, icon = 'confirm' },
                                cb = function()
                                    TriggerServerEvent('Exost:server:UpdateGroupType', currentGroup.id, 'Entreprise privée')
                                    currentGroup.group_type = 'Entreprise privée'
                                end
                            },
                            {
                                text = 'Illégal',
                                style = { color = 'red', active = true, icon = 'confirm' },
                                cb = function()
                                    TriggerServerEvent('Exost:server:UpdateGroupType', currentGroup.id, 'Illégal')
                                    currentGroup.group_type = 'Illégal'
                                end
                            },
                            {
                                text = 'Annuler',
                                style = { color = 'gray', active = true, icon = 'cancel' },
                                cb = function() end
                            }
                        })
                    end
                })
                RageUI.Button("Membres du groupe", "Voir la liste des membres", {}, true, {
                    onSelected = function()
                        adminGroupMembers = {}
                        if currentGroup and currentGroup.id then
                            TriggerServerEvent('Exost:server:GetGroupPlayersByGroupId', currentGroup.id)
                        end
                    end
                }, AdminGroupMembersSubMenu)

                if currentGroup.ranks and #currentGroup.ranks > 0 then
                    RageUI.Separator(" Grades ")
                    for i, rank in ipairs(currentGroup.ranks) do
                        RageUI.Button(rank.id .. ": " .. rank.name, nil, {}, true, {})
                    end
                else
                    RageUI.Button("Aucun grade défini", nil, {}, true, {})
                end

                RageUI.Separator(" Actions ")

                RageUI.Button("Modifier le nom du groupe", nil, {}, true, {
                    onSelected = function()
                        local newName = exports["input"]:ShowSync("Nouveau nom du groupe", true, 30, "small_text")
                        if newName and newName ~= "" then
                            TriggerServerEvent('Exost:server:UpdateGroupName', currentGroup.id, newName)
                            currentGroup.name = newName
                            ReloadGroups()
                        else
                            ESX.ShowNotification("Nom invalide.")
                        end
                    end
                })

                RageUI.Button("Ajouter un grade", nil, {}, true, {
                    onSelected = function()
                        local rankName = exports["input"]:ShowSync("Nom du grade", true, 30, "small_text")
                        if rankName and rankName ~= "" then
                            TriggerServerEvent('Exost:server:AddGroupRank', currentGroup.id, rankName)
                            local maxId = 0
                            if type(currentGroup.ranks) == 'string' then
                                currentGroup.ranks = json.decode(currentGroup.ranks) or {}
                            end
                            for _, r in ipairs(currentGroup.ranks or {}) do
                                if type(r.id) == 'number' and r.id > maxId then maxId = r.id end
                            end
                            currentGroup.ranks = currentGroup.ranks or {}
                            table.insert(currentGroup.ranks, { id = maxId + 1, name = rankName })
                            ReloadGroups()
                        else
                            ESX.ShowNotification("Nom de grade invalide.")
                        end
                    end
                })

                RageUI.Button("Supprimer un grade", nil, {}, true, {
                    onSelected = function()
                        local rankIdStr = exports["input"]:ShowSync("ID du grade à supprimer", true, 10, "small_text")
                        local rankId = tonumber(rankIdStr)
                        if rankId then
                            TriggerServerEvent('Exost:server:RemoveGroupRank', currentGroup.id, rankId)
                            if type(currentGroup.ranks) == 'string' then
                                currentGroup.ranks = json.decode(currentGroup.ranks) or {}
                            end
                            local newRanks = {}
                            for _, r in ipairs(currentGroup.ranks or {}) do
                                if tonumber(r.id) ~= rankId then table.insert(newRanks, r) end
                            end
                            currentGroup.ranks = newRanks
                            ReloadGroups()
                        else
                            ESX.ShowNotification("ID invalide.")
                        end
                    end
                })

                RageUI.Button("Assigner un joueur par ID", nil, {}, true, {
                    onSelected = function()
                        local sessionId = exports["input"]:ShowSync("Entrer l'ID de session", true, 10, "small_text")
                        local rankId = exports["input"]:ShowSync("Entrer l'ID du grade", true, 10, "small_text")
                        if sessionId and tonumber(sessionId) and rankId and tonumber(rankId) then
                            TriggerServerEvent('ex:log', 'Assignation de joueur', 'ID de session: ' .. sessionId .. ', Groupe: ' .. currentGroup.name .. ', Grade ID: ' .. rankId)
                            TriggerServerEvent("Exost:server:AssignPlayerToGroupID", sessionId, currentGroup.id, tonumber(rankId))
                        else
                            ESX.ShowNotification("Entrée invalide.")
                        end
                    end
                })

                RageUI.Button("Assigner un joueur par license", nil, {}, true, {
                    onSelected = function()
                        local license = exports["input"]:ShowSync("Entrer la license", true, 50, "small_text")
                        local rankId = exports["input"]:ShowSync("Entrer l'ID du grade", true, 10, "small_text")
                        if license and license ~= "" and rankId and tonumber(rankId) then
                            TriggerServerEvent('ex:log', 'Assignation de joueur par license', 'License: ' .. license .. ', Groupe: ' .. currentGroup.name .. ', Grade ID: ' .. rankId)
                            TriggerServerEvent("Exost:server:AssignPlayerToGroupLicense", license, currentGroup.id, tonumber(rankId))
                        else
                            ESX.ShowNotification("Entrée invalide.")
                        end
                    end
                })

                RageUI.Button("⚠️ Wipe tous les joueurs du Groupe ⚠️", "~r~Action irréversible !", {}, true, {
                    onSelected = function()
                        local confirm = exports["input"]:ShowSync("Tapez 'WIPE' pour confirmer", true, 10, "small_text")
                        if confirm and confirm == "WIPE" then
                            TriggerServerEvent("Exost:server:WipeAllPlayers")
                        else
                            ESX.ShowNotification("~y~Action annulée.")
                        end
                    end
                })

                RageUI.Button("Supprimer le Groupe", nil, {}, true, {
                    onSelected = function()
                        local label = ('Supprimer [%s] %s ?'):format(tostring(currentGroup.id), tostring(currentGroup.name or ''))
                        exports['fb_ui']:displayPrompt('Groupe', label, false, {
                            {
                                text = "Supprimer le groupe",
                                style = { color = "green", active = true, icon = "confirm" },
                                cb = function()
                                    TriggerServerEvent("Exost:server:DeleteGroup", currentGroup.id)
                                    ESX.ShowNotification("~g~Groupe supprimé")
                                    currentGroup = nil
                                    ReloadGroups()
                                end
                            },
                            {
                                text = "Annuler",
                                style = { color = "red", active = true, icon = "cancel" },
                                cb = function()
                                    ESX.ShowNotification("~r~Suppression annulée ~w~!")
                                end
                            }
                        })
                    end
                })
            end
        end)

        RageUI.IsVisible(AdminGroupMembersSubMenu, function()
            if #adminGroupMembers == 0 then
                RageUI.Button("Aucun membre trouvé", nil, {}, true, {})
            else
                RageUI.Separator(' Membres ')
                for _, member in ipairs(adminGroupMembers) do
                    RageUI.Button(member.name .. " - Rank: " .. tostring(member.rank), nil, {}, true, {
                        onSelected = function()
                            local label = ('%s\nRank: %s'):format(member.name, tostring(member.rank))
                            exports['fb_ui']:displayPrompt('Membre', label, false, {
                                {
                                    text = "Promouvoir",
                                    style = { color = "green", active = true, icon = "confirm" },
                                    cb = function()
                                        TriggerServerEvent('Exost:server:AdminPromoteMember', currentGroup.id, member.identifier)
                                        TriggerServerEvent('Exost:server:GetGroupPlayersByGroupId', currentGroup.id)
                                    end
                                },
                                {
                                    text = "Rétrograder",
                                    style = { color = "orange", active = true, icon = "confirm" },
                                    cb = function()
                                        TriggerServerEvent('Exost:server:AdminDemoteMember', currentGroup.id, member.identifier)
                                        TriggerServerEvent('Exost:server:GetGroupPlayersByGroupId', currentGroup.id)
                                    end
                                },
                                {
                                    text = "Virer du groupe",
                                    style = { color = "red", active = true, icon = "cancel" },
                                    cb = function()
                                        exports['fb_ui']:displayPrompt('Confirmer le kick', 'Voulez-vous vraiment virer ' .. member.name .. ' ?', false, {
                                            {
                                                text = "Confirmer",
                                                style = { color = "green", active = true, icon = "confirm" },
                                                cb = function()
                                                    TriggerServerEvent('Exost:server:AdminKickMember', currentGroup.id, member.identifier)
                                                    TriggerServerEvent('Exost:server:GetGroupPlayersByGroupId', currentGroup.id)
                                                end
                                            },
                                            {
                                                text = "Annuler",
                                                style = { color = "red", active = true, icon = "cancel" },
                                                cb = function() end
                                            }
                                        })
                                    end
                                },
                                {
                                    text = "Annuler",
                                    style = { color = "gray", active = true, icon = "cancel" },
                                    cb = function() end
                                }
                            })
                        end
                    })
                end
            end
        end)

        if teleportPrompt and IsControlJustReleased(0, 246) then
            SetEntityCoords(PlayerPedId(), teleportPrompt.x, teleportPrompt.y, teleportPrompt.z)
            ESX.ShowNotification(teleportPrompt.msg)
            teleportPrompt = nil
            sleep = 0
        end

        Citizen.Wait(sleep)
    end
end)



-- ############################################################################################################


-- ############################################################################################################


-- ############################################################################################################



-- ############################################################################################################


-- ############################################################################################################


-- ############################################################################################################



-- ############################################################################################################
-- #                                                                                                          #
-- #                                       Récupération des groupes                                           #
-- #                                                                                                          #
-- ############################################################################################################

function ReloadGroups()
    ESX.TriggerServerCallback('Exost:server:GetGroups', function(result)
        groups = result
    end)
end

function ReloadStash()
    ESX.TriggerServerCallback('Exost:server:GetStashes', function(result)
        StashList = result
    end)
end

function ReloadZones()
    ESX.TriggerServerCallback('Exost:server:GetZones', function(result)
        zones = result
    end)
end

-- ############################################################################################################
-- #                                                                                                          #
-- #                                          Commande pour ouvrir le menu                                    #
-- #                                                                                                          #
-- ############################################################################################################

RegisterCommand('grp', function()
    RageUI.Visible(AdminMenu, not RageUI.Visible(AdminMenu))
end, false)
