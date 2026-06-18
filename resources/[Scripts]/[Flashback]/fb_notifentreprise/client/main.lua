local ESX = exports["es_extended"]:getSharedObject()

local jobMessages = {}
local selectedMessage = nil
local actionIndexes = {}

local jobIcons = {}
local selectedIcon = nil
local iconActionIndexes = {}

local InteractionMenu = {
    Menus = {
        Annonces_Entreprises = nil,
        Annonces_Entreprises_Sub = nil,
        openedMenu = false
    }
}

InteractionMenu.Menus.Annonces_Entreprises = RageUI.CreateMenu("Flashback", "ANNONCES D'ENTREPRISE")
InteractionMenu.Menus.Annonces_Entreprises_Sub = RageUI.CreateSubMenu(
    InteractionMenu.Menus.Annonces_Entreprises,
    "Flashback",
    "ANNONCES D'ENTREPRISE"
)

local function modifyJobMessageInDatabase(id, newTitle, newDescription)
    TriggerServerEvent('annonces_entreprises:modifyJobMessageInDatabase', id, newTitle, newDescription)
end

local function refreshMessages()
    Citizen.Wait(100)
    ESX.TriggerServerCallback('annonces_entreprises:getJobMessages', function(messages)
        jobMessages = messages
        selectedMessage = nil
        actionIndexes = {}
        for i = 1, #messages do
            actionIndexes[i] = 1
        end
    end)
end

local function refreshIcons()
    Citizen.Wait(100)
    ESX.TriggerServerCallback('annonces_entreprises:getJobIcons', function(icons)
        jobIcons = icons
        selectedIcon = nil
        iconActionIndexes = {}
        for i = 1, #icons do
            iconActionIndexes[i] = 1
        end
    end)
end

function renderSubmenuAnnonces_Entreprises()
    Citizen.CreateThread(function()
        while InteractionMenu.Menus.openedMenu do
            RageUI.IsVisible(InteractionMenu.Menus.Annonces_Entreprises, function()
                RageUI.Separator('Vos groupes')

                RageUI.Button(string.format('%s', ESX.PlayerData.job.label), nil, { RightLabel = "→→→" }, true, {
                    onSelected = function()
                        refreshMessages()
                        refreshIcons()
                        RageUI.Visible(InteractionMenu.Menus.Annonces_Entreprises_Sub, true)
                    end
                }, InteractionMenu.Menus.Annonces_Entreprises_Sub)
            end)

            RageUI.IsVisible(InteractionMenu.Menus.Annonces_Entreprises_Sub, function()

                RageUI.Separator('Icônes')

                RageUI.Button("Créer un icône", nil, { RightLabel = "→→→" }, true, {
                    onSelected = function()
                        local iconName = exports["input"]:ShowSync("Nom de l'icône", false, 50, "small_text")
                        local iconURL  = exports["input"]:ShowSync("URL de l'icône", false, 255, "text")

                        if iconName and iconURL and iconName ~= "" and iconURL ~= "" then
                            TriggerServerEvent('annonces_entreprises:addJobIcon', iconName, iconURL)
                            refreshIcons()
                        else
                            ESX.ShowNotification("~r~Veuillez remplir le nom et l'URL.")
                        end
                    end
                })

                RageUI.Button("Aucune icône", nil, { RightLabel = (selectedIcon == nil) and "✅" or "→→→" }, true, {
                    onSelected = function()
                        selectedIcon = nil
                        ESX.ShowNotification("~g~Aucune icône sélectionnée.")
                    end
                })

                if #jobIcons > 0 then
                    for i = 1, #jobIcons do
                        local icon = jobIcons[i]

                        RageUI.List(
                            string.format('N° %s | %s', icon.id, icon.name),
                            { selectedIcon and icon.id == selectedIcon.id and "✅" or "Utiliser", "Modifier", "Supprimer" },
                            iconActionIndexes[i],
                            nil,
                            { nil },
                            true,
                            {
                                onListChange = function(Index)
                                    iconActionIndexes[i] = Index
                                end,
                                onSelected = function(Index)
                                    if Index == 1 then
                                        selectedIcon = icon
                                        ESX.ShowNotification("~g~Tu as sélectionné l'icône: ~s~" .. icon.name)
                                    elseif Index == 2 then
                                        local newIconName = exports["input"]:ShowSync(
                                            string.format("Modifier le nom de l'icône (actuel: %s)", icon.name),
                                            false, 50, "small_text"
                                        )
                                        local newIconURL = exports["input"]:ShowSync(
                                            string.format("Modifier l'URL de l'icône (actuel: %s)", icon.url or "N/A"),
                                            false, 255, "text"
                                        )
                                        if newIconName and newIconURL and newIconName ~= "" and newIconURL ~= "" then
                                            TriggerServerEvent('annonces_entreprises:modifyJobIcon', icon.id, newIconName, newIconURL)
                                            refreshIcons()
                                        else
                                            ESX.ShowNotification("~r~Veuillez remplir correctement les champs.")
                                        end
                                    elseif Index == 3 then
                                        TriggerServerEvent('annonces_entreprises:deleteJobIcon', icon.id)
                                        table.remove(jobIcons, i)
                                        ESX.ShowNotification("~g~Icône supprimée avec succès.")
                                    end
                                end
                            }
                        )
                    end
                else
                    RageUI.Separator('~r~Aucun icône prédéfini')
                end

                RageUI.Separator('Messages')

                RageUI.Button("Créer un message prédéfini", nil, { RightLabel = "→→→" }, true, {
                    onSelected = function()
                        local title       = exports["input"]:ShowSync("Titre du message", false, 50, "small_text")
                        local description = exports["input"]:ShowSync("Description du message", false, 255, "text")

                        if title and description and title ~= "" and description ~= "" then
                            TriggerServerEvent('annonces_entreprises:addJobMessage', title, description)
                            refreshMessages()
                        else
                            ESX.ShowNotification("~r~Veuillez remplir le titre et la description.")
                        end
                    end
                })

                if #jobMessages > 0 then
                    for i = 1, #jobMessages do
                        local message = jobMessages[i]
                        local options = { "Utiliser", "Modifier", "Supprimer" }

                        if selectedMessage and selectedMessage.id == message.id then
                            options[1] = "✅"
                        end

                        RageUI.List(
                            string.format('N° %s | %s', message.id, message.title),
                            options,
                            actionIndexes[i],
                            message.description,
                            {},
                            true,
                            {
                                onListChange = function(Index)
                                    actionIndexes[i] = Index
                                end,
                                onSelected = function(Index)
                                    if Index == 1 then
                                        selectedMessage = message
                                        ESX.ShowNotification("~g~Tu as sélectionné le message: ~s~" .. message.title)
                                    elseif Index == 2 then
                                        local newTitle = exports["input"]:ShowSync(
                                            string.format("Modifier le titre (actuel: %s)", message.title),
                                            false, 50, "small_text"
                                        )
                                        local newDescription = exports["input"]:ShowSync(
                                            string.format("Modifier la description (actuel: %s)", message.description),
                                            false, 255, "text"
                                        )
                                        if newTitle and newDescription and newTitle ~= "" and newDescription ~= "" then
                                            modifyJobMessageInDatabase(message.id, newTitle, newDescription)
                                            refreshMessages()
                                        else
                                            ESX.ShowNotification("~r~Veuillez remplir correctement les champs.")
                                        end
                                    elseif Index == 3 then
                                        TriggerServerEvent('annonces_entreprises:deleteJobMessage', message.id)
                                        table.remove(jobMessages, i)
                                        ESX.ShowNotification("~g~Message supprimé avec succès.")
                                        refreshMessages()
                                    end
                                end
                            }
                        )
                    end
                else
                    RageUI.Separator('~r~Aucun message prédéfini')
                end

                -- Actions
                RageUI.Separator('Actions')

                RageUI.Button("Envoyer l'annonce", nil, { RightLabel = "→→→" }, true, {
                    onSelected = function()
                        if not selectedMessage then
                            ESX.ShowNotification("~r~Veuillez sélectionner un message.")
                            return
                        end
                        if not selectedIcon then
                            ESX.ShowNotification("~r~Veuillez sélectionner une icône.")
                            return
                        end

                        exports['fb_ui']:displayPrompt("Annonces", "Envoyer l'annonce ?", false, {
                            {
                                text = 'Envoyer',
                                style = { color = 'green', active = true, icon = 'send' },
                                cb = function()
                                    TriggerServerEvent(
                                        'annonces_entreprises:sendAdvancedNotification',
                                        ESX.PlayerData.job.label,        -- title (gros titre)
                                        selectedMessage.title,           -- subject (petit sous-titre)
                                        selectedMessage.description,     -- msg (corps)
                                        selectedIcon.url                 -- banner (image)
                                    )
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

            Wait(1)
        end
    end)
end

RegisterCommand('notifs', function()
    ESX.PlayerData = ESX.GetPlayerData()
    refreshMessages()
    refreshIcons()

    if not InteractionMenu.Menus.openedMenu then
        InteractionMenu.Menus.openedMenu = true
        RageUI.Visible(InteractionMenu.Menus.Annonces_Entreprises, true)
        renderSubmenuAnnonces_Entreprises()
    end
end, false)

Citizen.CreateThread(function()
    while true do
        if not RageUI.Visible(InteractionMenu.Menus.Annonces_Entreprises)
        and not RageUI.Visible(InteractionMenu.Menus.Annonces_Entreprises_Sub) then
            InteractionMenu.Menus.openedMenu = false
        end
        Wait(500)
    end
end)

RegisterNetEvent('Kyz:ShowAdvancedNotification')
AddEventHandler('Kyz:ShowAdvancedNotification', function(banner, title, subject, msg, timeout, icon)
    ESX.ShowAdvancedNotification(title, subject, msg, banner)
end)
