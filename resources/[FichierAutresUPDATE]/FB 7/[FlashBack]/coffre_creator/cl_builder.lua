local RMenu = RMenu
local RageUI = RageUI

RMenu.Add('builder', 'main', RageUI.CreateMenu("Coffre Builder", "Gestion des coffres"))
RMenu.Add('builder', 'form', RageUI.CreateSubMenu(RMenu:Get('builder', 'main'), "Éditeur", "Création / Modification"))
RMenu.Add('builder', 'settings', RageUI.CreateSubMenu(RMenu:Get('builder', 'form'), "Paramètres", "Configuration du coffre"))
RMenu.Add('builder', 'manage', RageUI.CreateSubMenu(RMenu:Get('builder', 'main'), "Liste des coffres", "Sélectionnez un coffre à modifier"))

local AllChests = {}
RegisterNetEvent('coffre_creator:syncAllChests', function(chests)
    AllChests = chests
end)

local Builder = {
    IsEditing = false,
    Name = nil,
    Label = nil,
    Slots = 50,
    Weight = 10000,
    ItemRequis = false,
    ItemName = "",
    JobRequis = false,
    JobName = "",
    Coords = nil,
    Personnel = false
}

local function ResetBuilder()
    Builder.IsEditing = false
    Builder.Name = nil
    Builder.Label = nil
    Builder.Slots = 50
    Builder.Weight = 10000
    Builder.ItemRequis = false
    Builder.ItemName = ""
    Builder.JobRequis = false
    Builder.JobName = ""
    Builder.Coords = nil
    Builder.Personnel = false
end

local function LoadBuilderFromChest(chest)
    Builder.IsEditing = true
    Builder.Name = chest.Name
    Builder.Label = chest.Label
    Builder.Slots = chest.Slots
    Builder.Weight = chest.Poid
    Builder.Personnel = chest.Personnel
    Builder.Coords = chest.Coords
    
    if chest.Item then
        Builder.ItemRequis = chest.Item.ItemRequis
        Builder.ItemName = chest.Item.ItemName or ""
    else
        Builder.ItemRequis = false
        Builder.ItemName = ""
    end

    if chest.Job then
        Builder.JobRequis = chest.Job.JobRequis
        Builder.JobName = chest.Job.JobName or ""
    else
        Builder.JobRequis = false
        Builder.JobName = ""
    end
end

local function KeyboardInput(entryTitle, textEntry, maxLength)
    AddTextEntry('FMMC_KEY_TIP1', entryTitle)
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", textEntry or "", "", "", "", maxLength or 30)
    while UpdateOnscreenKeyboard() == 0 do DisableAllControlActions(0) Wait(0) end
    if GetOnscreenKeyboardResult() then return GetOnscreenKeyboardResult() end
    return nil
end

RegisterNetEvent('coffre_creator:openMenu', function()
    TriggerServerEvent('coffre_creator:requestSync') -- Demander la dernière liste des coffres
    ResetBuilder() -- Reset par défaut quand on ouvre le menu principal
    RageUI.Visible(RMenu:Get('builder', 'main'), not RageUI.Visible(RMenu:Get('builder', 'main')))
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        RageUI.IsVisible(RMenu:Get('builder', 'main'), function()
            
            RageUI.Button("📂 Créer un coffre", "Configurer un nouveau coffre", { RightLabel = "→" }, true, {
                onSelected = function()
                    ResetBuilder()
                end
            }, RMenu:Get('builder', 'form'))

            RageUI.Button("📂 Gérer les coffres existants", "Modifier ou supprimer des coffres", { RightLabel = "→" }, true, {}, RMenu:Get('builder', 'manage'))

        end)

        RageUI.IsVisible(RMenu:Get('builder', 'form'), function()

            if Builder.IsEditing then
                RageUI.Separator("Modification du coffre : " .. (Builder.Name or "?"))
            else
                RageUI.Separator("Nouveau coffre")
            end

            RageUI.Button("Nom du coffre (ID)", Builder.IsEditing and "L'ID ne peut pas être modifié" or "Identifiant unique (ex: stash_police)", { RightLabel = Builder.Name or "..." }, not Builder.IsEditing, {
                onSelected = function()
                    local result = KeyboardInput("Nom du coffre (ID)", "", 20)
                    if result then Builder.Name = result end
                end
            })

            RageUI.Button("Label du coffre", "Nom affiché (ex: Coffre Police)", { RightLabel = Builder.Label or "..." }, true, {
                onSelected = function()
                    local result = KeyboardInput("Label du coffre", Builder.Label, 50)
                    if result then Builder.Label = result end
                end
            })

            RageUI.Button("Définir la position", "Prend votre position actuelle", { RightLabel = Builder.Coords and "✅ Défini" or "❌ Non défini" }, true, {
                onSelected = function()
                    local pCoords = GetEntityCoords(PlayerPedId())
                    Builder.Coords = pCoords
                    exports['fb_ui']:addNotification(nil, nil, nil, "Succès", "Position enregistrée", 3000)
                end
            })

            RageUI.Button("Configuration Avancée", "Slots, Poids, Jobs, Items...", { RightLabel = ">>>" }, true, {}, RMenu:Get('builder', 'settings'))

            RageUI.Separator("Validation")

            local canValidate = Builder.Name and Builder.Label and Builder.Coords
            local validateLabel = Builder.IsEditing and "Mettre à jour le coffre" or "Valider et Créer"
            
            RageUI.Button("~g~" .. validateLabel, canValidate and "Sauvegarder" or "Remplissez les champs obligatoires", { RightLabel = "✅" }, canValidate, {
                onSelected = function()
                    local eventName = Builder.IsEditing and 'coffre_creator:updateChest' or 'coffre_creator:saveChest'
                    
                    TriggerServerEvent(eventName, {
                        Name = Builder.Name,
                        Label = Builder.Label,
                        Coords = Builder.Coords,
                        Slots = tonumber(Builder.Slots),
                        Poid = tonumber(Builder.Weight),
                        Personnel = Builder.Personnel,
                        MarkerColor = {R=255, G=255, B=255},
                        Item = {
                            ItemRequis = Builder.ItemRequis,
                            ItemName = Builder.ItemName
                        },
                        Job = {
                            JobRequis = Builder.JobRequis,
                            JobName = Builder.JobName
                        }
                    })
                    RageUI.CloseAll()
                    ResetBuilder()
                end
            })

            if Builder.IsEditing then
                RageUI.Button("Se téléporter au coffre", "Vous téléporte à la position du coffre", { RightLabel = "📍" }, true, {
                    onSelected = function()
                        if Builder.Coords then
                            SetEntityCoords(PlayerPedId(), Builder.Coords.x, Builder.Coords.y, Builder.Coords.z, false, false, false, false)
                            exports['fb_ui']:addNotification(nil, nil, nil, "Succès", "Téléportation effectuée", 3000)
                        end
                    end
                })

                RageUI.Button("~r~Supprimer ce coffre", "Attention, action irréversible !", { RightLabel = "🗑️" }, true, {
                    onSelected = function()
                        TriggerServerEvent('coffre_creator:deleteChest', Builder.Name)
                        RageUI.CloseAll()
                        ResetBuilder()
                    end
                })
            end
        end)

        RageUI.IsVisible(RMenu:Get('builder', 'manage'), function()
            if #AllChests == 0 then
                RageUI.Separator("Aucun coffre créé.")
            else
                for i, chest in ipairs(AllChests) do
                    RageUI.Button(chest.Label .. " (" .. chest.Name .. ")", "Appuyez pour modifier", { RightLabel = "→" }, true, {
                        onSelected = function()
                            LoadBuilderFromChest(chest)
                        end
                    }, RMenu:Get('builder', 'form'))
                end
            end
        end)

        RageUI.IsVisible(RMenu:Get('builder', 'settings'), function()
            
            RageUI.Button("Poids (en grammes)", "Ex: 10000 = 10kg", { RightLabel = tostring(Builder.Weight) }, true, {
                onSelected = function()
                    local result = KeyboardInput("Poids (g)", tostring(Builder.Weight), 10)
                    if result and tonumber(result) then Builder.Weight = tonumber(result) end
                end
            })

            RageUI.Button("Slots", "Nombre d'emplacements", { RightLabel = tostring(Builder.Slots) }, true, {
                onSelected = function()
                    local result = KeyboardInput("Slots", tostring(Builder.Slots), 5)
                    if result and tonumber(result) then Builder.Slots = tonumber(result) end
                end
            })

            RageUI.Checkbox("Coffre Personnel", "Chaque joueur a son propre inventaire unique ici", Builder.Personnel, {}, {
                onChecked = function()
                    Builder.Personnel = true
                end,
                onUnChecked = function()
                    Builder.Personnel = false
                end
            })

            RageUI.Separator("Restrictions")

            RageUI.Checkbox("Item Requis", "Nécessite un item pour ouvrir ?", Builder.ItemRequis, {}, {
                onChecked = function()
                    Builder.ItemRequis = true
                end,
                onUnChecked = function()
                    Builder.ItemRequis = false
                end
            })

            if Builder.ItemRequis then
                RageUI.Button("Nom de l'item", "Ex: key_police", { RightLabel = Builder.ItemName ~= "" and Builder.ItemName or "..." }, true, {
                    onSelected = function()
                        local result = KeyboardInput("Nom de l'item", Builder.ItemName, 30)
                        if result then Builder.ItemName = result end
                    end
                })
            end

            RageUI.Checkbox("Job Requis", "Nécessite un métier pour ouvrir ?", Builder.JobRequis, {}, {
                onChecked = function()
                    Builder.JobRequis = true
                end,
                onUnChecked = function()
                    Builder.JobRequis = false
                end
            })

            if Builder.JobRequis then
                RageUI.Button("Nom du job", "Ex: police", { RightLabel = Builder.JobName ~= "" and Builder.JobName or "..." }, true, {
                    onSelected = function()
                        local result = KeyboardInput("Nom du job", Builder.JobName, 30)
                        if result then Builder.JobName = result end
                    end
                })
            end

        end)

    end
end)
