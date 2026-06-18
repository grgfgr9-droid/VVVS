ESX = exports['es_extended']:getSharedObject()

local playerRank = 'user'

function HasAdminPerm(perm)
    -- Debug print (a retirer plus tard si trop spammy)
    -- print("Checking perm: " .. tostring(perm) .. " for rank: " .. tostring(playerRank))
    
    if playerRank == 'superadmin' or playerRank == '_dev' then return true end
    
    if Config.AdminPerms and Config.AdminPerms[playerRank] then
        return Config.AdminPerms[playerRank][perm] == true
    end
    
    return false
end


MainMenu = RageUI.CreateMenu("Menu Principal", "Options générales")

AdminMenu = RageUI.CreateSubMenu(MainMenu, "Administration", "Menu d'administration")

PersonnelSubMenu = RageUI.CreateSubMenu(AdminMenu, "Personnel", "Gestion du personnel")
JoueursSubMenu = RageUI.CreateSubMenu(AdminMenu, "Joueurs", "Gestion des joueurs")
JoueursInteractSubMenu = RageUI.CreateSubMenu(JoueursSubMenu, "Interactions", "Interactions avec le joueur")
JoueursOfflineInteractSubMenu = RageUI.CreateSubMenu(JoueursSubMenu, "Interactions", "Interactions avec le joueur")
JoueursVehiclesSubMenu = RageUI.CreateSubMenu(JoueursSubMenu, "Véhicules", "Gestion des véhicules")
JoueursVehicleActionsSubMenu = RageUI.CreateSubMenu(JoueursVehiclesSubMenu, "Actions Véhicule", "Options du véhicule")
VehicleInteractSubMenu = RageUI.CreateSubMenu(JoueursSubMenu, "Interactions", "Interactions avec le joueur")
JoueursTrollSubMenu = RageUI.CreateSubMenu(JoueursSubMenu, "Menu Troll", "Actions Troll")
JoueursInfosSubMenu = RageUI.CreateSubMenu(JoueursSubMenu, "Informations joueur", "Détails du personnage")
ServeurSubMenu = RageUI.CreateSubMenu(AdminMenu, "Serveur", "Gestion du serveur")
ActionsSubMenu = RageUI.CreateSubMenu(AdminMenu, "Actions", "ActionGestion s")
TenueJobInteractionsSubMenu = RageUI.CreateSubMenu(ActionsSubMenu, "Interactions Tenue", "Gestion des intéractions")
TenueJobMarkersListSubMenu = RageUI.CreateSubMenu(TenueJobInteractionsSubMenu, "Liste des markers", "Liste des markers")
TenueJobMarkerDetailSubMenu = RageUI.CreateSubMenu(TenueJobMarkersListSubMenu, "Détails marker", "Modifier le marker")
TenueJobMarkerCreateSubMenu = RageUI.CreateSubMenu(TenueJobInteractionsSubMenu, "Créer un marker", "Création d'un marker")

local lastOutfitSaveTick = 0
local forcedCharacterSlot = nil
local forcedCharacterIdentifier = nil
local targetServerId = GetPlayerServerId(targetPlayer)
local fuelStations = {}
local selectedStation = nil
local phoneListFetched = false
local SelectedTenueMarker = nil

InventairesSubMenu = RageUI.CreateSubMenu(AdminMenu, "Inventaires", "Gestion des inventaires")
InventairesSubMenuCreerItem = RageUI.CreateSubMenu(InventairesSubMenu, "Inventaires", "Créer un item")
InventairesSubMenuContextItem = RageUI.CreateSubMenu(InventairesSubMenu, "Items", "Utilisation d'items")

ConsommablesMenu = RageUI.CreateSubMenu(InventairesSubMenu, "Consommables", "Consommables")
ConsommablesMenuGestion = RageUI.CreateSubMenu(ConsommablesMenu, "Consommables", "Consommables")
ConsommablesMenuCreate = RageUI.CreateSubMenu(ConsommablesMenu, "Consommables", "Consommables")
ConsommablesEditMenu = RageUI.CreateSubMenu(ConsommablesMenuGestion, "Consommables", "Consommables")

InventairesSubMenuCraftsList = RageUI.CreateSubMenu(InventairesSubMenuCreateCraftingTableManage, "List des markers", "Associer des crafts aux markers")
InventairesSubMenuAddCraftToMarker = RageUI.CreateSubMenu(InventairesSubMenuCraftsList, "Ajouter un craft", "Liste des crafts disponibles")


PropertyMenu = RageUI.CreateSubMenu(MainMenu, "Propriétés", "Propriétés")
MailboxDetailsMenu = RageUI.CreateSubMenu(PropertyMenu, "Détails", "Informations détaillées")

OtherAdminSubMenu = RageUI.CreateSubMenu(AdminMenu, "Autres", "Autres paramètres admin")
OpenInventoryMenu = RageUI.CreateSubMenu(InventairesSubMenu, "Inventaires", "Ouverture D'inventaires")

StationManagementSubMenu = RageUI.CreateSubMenu(AdminMenu, "Station Essence", "Gestion des stations")
StationListSubMenu = RageUI.CreateSubMenu(StationManagementSubMenu, "Liste des stations", "Stations existantes")
StationDetailSubMenu = RageUI.CreateSubMenu(StationListSubMenu, "Détails de la station", "Modifier la station")

mainmenu_chests = RageUI.CreateSubMenu(AdminMenu, "Coffres", "Gestion des coffres")
mainmenu_manageChest = RageUI.CreateSubMenu(mainmenu_chests, "Coffre", "Gestion du coffre")

PropertyAdminMenu = RageUI.CreateSubMenu(AdminMenu, "Propriétés", "Gestion des propriétés")
MailboxAdminMenu = RageUI.CreateSubMenu(PropertyAdminMenu, "Liste des boîtes", "Gestion des boîtes aux lettres")
MailboxAdminMenuInfos = RageUI.CreateSubMenu(MailboxAdminMenu, "Détails boîte", "Gestion de la boîte")
MailboxAdminMenuInfosPlayer = RageUI.CreateSubMenu(MailboxAdminMenuInfos, "Détails joueur", "Détails Joueurs")

IplMainMenu = RageUI.CreateSubMenu(MainMenu, "IPL Menu", "Catégories d'IPLs")
IplCategoryMenu = RageUI.CreateSubMenu(IplMainMenu, "IPL", "Sélection IPL")

DevToolsSubMenu = RageUI.CreateSubMenu(AdminMenu, "Dev", "Dev")
DevToolsSubMenuInfos = RageUI.CreateSubMenu(DevToolsSubMenu, "Dev", "Dev")

RMenu.Add('reports', 'main', RageUI.CreateSubMenu(AdminMenu, "Reports", "Liste des reports"))
mainmenu_jobsgestion = RageUI.CreateSubMenu(AdminMenu, "Jobs", "Gestion des jobs")
mainmenu_jobsgestion1 = RageUI.CreateSubMenu(mainmenu_jobsgestion, "Job", "Gestion du job")
mainmenu_jobsgestion2 = RageUI.CreateSubMenu(mainmenu_jobsgestion, "Créer un job", "Créer un job")
mainmenu_jobsgestion4 = RageUI.CreateSubMenu(mainmenu_jobsgestion1, "Grades", "Grades du job")
RMenu.Add('reports', 'details', RageUI.CreateSubMenu(RMenu:Get('reports', 'main'), "Report", "Détails du report"))


-- Vetement Menu Variables
VetementSubMenu = RageUI.CreateSubMenu(AdminMenu, "Vêtements", "Gestion des tenues")
VetementActionsSubMenu = RageUI.CreateSubMenu(VetementSubMenu, "Actions", "Options de la tenue")
VetementComponentPricesSubMenu = RageUI.CreateSubMenu(VetementSubMenu, "Prix Composants", "Modifier les prix des composants")
VetementAccessoryPricesSubMenu = RageUI.CreateSubMenu(VetementSubMenu, "Prix Accessoires", "Modifier les prix des accessoires")

TelephoneSubMenu = RageUI.CreateSubMenu(AdminMenu, "Téléphone", "Gestion des numéros")
local phoneNumbersList = {}
local phoneFilteredList = {}
local phoneSearchInput = ""

local clotheshopOutfits = {}
local clotheshopFilteredOutfits = {}
local clotheshopSearchIndex = 1
local clotheshopSearchList = {"License", "Nom (joueur)", "Nom de la tenue"}
local clotheshopSearchInput = ""
local selectedOutfit = nil

local componentPrices = {}
local accessoryPrices = {}
local chests = {}
local markers = {}
local previousPosition = nil
local selectedChest = nil


local function KeyboardInput(entryTitle, textEntry, maxLength)
    AddTextEntry(entryTitle, textEntry)
    DisplayOnscreenKeyboard(1, entryTitle, "", "", "", "", "", maxLength)
    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
        Citizen.Wait(0)
    end
    if UpdateOnscreenKeyboard() ~= 2 then
        local result = GetOnscreenKeyboardResult()
        Citizen.Wait(500)
        return result
    else
        Citizen.Wait(500)
        return nil
    end
end

local function filterOutfits()
    clotheshopFilteredOutfits = {}
    local query = string.lower(clotheshopSearchInput)
    for _, outfit in ipairs(clotheshopOutfits) do
        local match = false
        if query == "" then
            match = true
        else
            if clotheshopSearchIndex == 1 then -- License
                if string.find(string.lower(outfit.identifier), query) then match = true end
            elseif clotheshopSearchIndex == 2 then -- Player Name
                if string.find(string.lower(outfit.playerName), query) then match = true end
            elseif clotheshopSearchIndex == 3 then -- Outfit Name
                if string.find(string.lower(outfit.name), query) then match = true end
            end
        end
        if match then
            table.insert(clotheshopFilteredOutfits, outfit)
        end
    end
end

local function filterPhones()
    phoneFilteredList = {}
    local query = string.lower(phoneSearchInput)
    for _, phone in ipairs(phoneNumbersList) do
        local match = false
        if query == "" then
            match = true
        else
            local ownerName = (phone.firstname or "") .. " " .. (phone.lastname or "")
            if string.find(string.lower(phone.phone_number), query) then match = true end
            if string.find(string.lower(ownerName), query) then match = true end
            if phone.phone_name and string.find(string.lower(phone.phone_name), query) then match = true end
        end
        if match then
            table.insert(phoneFilteredList, phone)
        end
    end
end

ReportSubMenu = RMenu:Get('reports', 'main')

function copyToClipboard(text)
    SendNUIMessage({
        type = 'clipboard',
        data = text
    })
end

function showReportDetails(report)
    local detailsMenu = RMenu:Get('reports', 'details')

    if not detailsMenu then
        return
    end

    currentMenu = "reportDetailsMenu"
    RageUI.Visible(detailsMenu, true)

    Citizen.CreateThread(function()
        while currentMenu == "reportDetailsMenu" and RageUI.Visible(detailsMenu) do
            Citizen.Wait(0)
            RageUI.IsVisible(detailsMenu, function()
                RageUI.Button("🗓️ Date", nil, { RightLabel = tostring(report.date or 'Inconnue') }, true, {})
                RageUI.Button("👤 Joueur", nil, { RightLabel = tostring(report.playerName or 'Inconnu') }, true, {})
                RageUI.Button("🔑 ID Joueur", nil, { RightLabel = tostring(report.playerId or 'N/A') }, true, {})
                RageUI.Button("📜 Raison", nil, { RightLabel = tostring(report.reason or 'Aucune') }, true, {})
                local status = report.taken and "~g~Pris en charge" or "~r~Non pris en charge"
                RageUI.Button("⚙️ Statut", nil, { RightLabel = status }, true, {})

                if report.taken then
                    RageUI.Button("🔄 Réouvrir le report", nil, {}, true, {
                        onSelected = function()
                            TriggerServerEvent("server:updateReportStatus", report.id, false)
                            if ESX.ShowNotification then ESX.ShowNotification("~r~Report réouvert.") end
                            Citizen.Wait(500)
                            TriggerServerEvent("server:getReports", "client:displayReportsMenu")
                        end
                    })
                else
                    RageUI.Button("✅ Prendre en charge", nil, {}, true, {
                        onSelected = function()
                            TriggerServerEvent("server:updateReportStatus", report.id, true)
                            if ESX.ShowNotification then ESX.ShowNotification("~g~Report pris en charge.") end
                            Citizen.Wait(500)
                            TriggerServerEvent("server:getReports", "client:displayReportsMenu")
                        end
                    })
                end

                -- Suppression
                RageUI.Button("🗑️ Supprimer le Report", nil, {}, true, {
                    onSelected = function()
                        exports['fb_ui']:displayPrompt("Report", "Voulez-vous supprimer ce report ?", false, {
                            {
                                text = 'Supprimer',
                                style = { color = 'green', active = true, icon = 'trash' },
                                cb = function()
                                    TriggerServerEvent("server:deleteReport", report.id)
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

                -- Téléportations
                RageUI.Button("➡️ Goto (Téléporter vers le joueur)", nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand('goto ' .. tostring(report.playerId))
                        if ESX.ShowNotification then ESX.ShowNotification("~g~Téléportation vers le joueur...") end
                    end
                })

                RageUI.Button("➡️ GoBack (Revenir à ma position)", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:returnToLastPosition', player.id)
                        if ESX.ShowNotification then ESX.ShowNotification("~g~Retour à la position précédente...") end
                    end
                })

                RageUI.Button("⬅️ Bring (Téléporter le joueur vers vous)", nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand('bring ' .. tostring(report.playerId))
                        if ESX.ShowNotification then ESX.ShowNotification("~g~Le joueur a été téléporté vers vous.") end
                    end
                })

                RageUI.Button("↩️ BringBack (Renvoyer le joueur à son emplacement)", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:returnToLastPosition', player.id)
                        if ESX.ShowNotification then ESX.ShowNotification("~g~Le joueur a été renvoyé à son emplacement d\'origine.") end
                    end
                })
            end)
        end
    end)

    Citizen.CreateThread(function()
        while currentMenu == "reportDetailsMenu" do
            Citizen.Wait(10)
            if IsControlJustReleased(0, returnKey) then
                TriggerServerEvent("server:getReports", "client:displayReportsMenu")
            end
        end
    end)
end

function spawnVehiclePreview(vehicleName)
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local forwardOffset = 5.0
    local forwardVec = GetEntityForwardVector(playerPed)
    local spawnCoords = vector3(coords.x + forwardVec.x * forwardOffset, coords.y + forwardVec.y * forwardOffset, coords.z)

    local model = GetHashKey(vehicleName)
    RequestModel(model)
    local startTime = GetGameTimer()
    while not HasModelLoaded(model) do
        Citizen.Wait(10)
        if GetGameTimer() - startTime > 10000 then
            ESX.ShowNotification('~r~Chargement du modèle trop long. Annulé.')
            return
        end
    end

    if currentHologram and DoesEntityExist(currentHologram) then
        DeleteEntity(currentHologram)
        currentHologram = nil
    end

    currentHologram = CreateVehicle(model, coords.x, coords.y, coords.z, GetEntityHeading(playerPed), false, true)
    if DoesEntityExist(currentHologram) then
        SetEntityCoords(currentHologram, spawnCoords)
    else
        ESX.ShowNotification("~r~Impossible de créer l'aperçu du véhicule.")
        return
    end

    currentVehicleModel = model
    previewActive = true
    lastSelectedVehicle = vehicleName
    lastSelectedVehicleHash = model

    SetEntityAlpha(currentHologram, 150, false)
    FreezeEntityPosition(currentHologram, true)
    SetEntityCollision(currentHologram, false, false)
    SetModelAsNoLongerNeeded(model)
end

function confirmVehicleSpawn()
    if currentHologram and currentVehicleModel then
        local playerPed = PlayerPedId()
        local coords = GetEntityCoords(playerPed)
        local forwardOffset = 5.0
        local forwardVec = GetEntityForwardVector(playerPed)
        local spawnCoords = vector3(coords.x + forwardVec.x * forwardOffset, coords.y + forwardVec.y * forwardOffset, coords.z)
        deleteHologram()
        previewActive = false

        RequestModel(currentVehicleModel)
        local startTime = GetGameTimer()
        while not HasModelLoaded(currentVehicleModel) do
            Citizen.Wait(10)
            if GetGameTimer() - startTime > 10000 then
                ESX.ShowNotification('~r~Chargement du modèle trop long. Annulé.')
                return
            end
        end

        local spawnedVehicle = CreateVehicle(currentVehicleModel, spawnCoords.x, spawnCoords.y, spawnCoords.z, GetEntityHeading(playerPed), true, false)
        if DoesEntityExist(spawnedVehicle) then
            ESX.ShowNotification('~g~Véhicule ' .. (lastSelectedVehicle or 'inconnu') .. ' apparu avec succès.')
            SetVehicleOnGroundProperly(spawnedVehicle)
            SetPedIntoVehicle(playerPed, spawnedVehicle, -1)
            SetEntityAlpha(spawnedVehicle, 255, false)
            SetEntityCollision(spawnedVehicle, true, true)
            FreezeEntityPosition(spawnedVehicle, false)
            SetModelAsNoLongerNeeded(currentVehicleModel)
        else
            ESX.ShowNotification("~r~Échec de l'apparition du véhicule.")
        end
        lastSelectedVehicle = nil
        lastSelectedVehicleHash = currentVehicleModel
    else
        ESX.ShowNotification('~r~Aucun véhicule sélectionné.')
    end
end

function deleteHologram()
    if currentHologram then
        if DoesEntityExist(currentHologram) then
            SetEntityCollision(currentHologram, false, false)
            SetEntityAlpha(currentHologram, 0, false)
            SetEntityAsMissionEntity(currentHologram, true, true)
            DeleteVehicle(currentHologram)
            if DoesEntityExist(currentHologram) then
                DeleteEntity(currentHologram)
            end
        end
        currentHologram = nil
        previewActive = false
        lastSelectedVehicleHash = nil
    end
end

-- Prompt de confirmation pour valider l'apparition du véhicule
function showVehicleConfirmPrompt()
    local label = "Voulez-vous valider l'apparition de ce véhicule ?"
    exports['fb_ui']:displayPrompt('Véhicule', label, false, {
        {
            text = "Valider le véhicule",
            style = { color = "green", active = true, icon = "confirm" },
            cb = function()
                confirmVehicleSpawn()
            end
        },
        {
            text = "Annuler",
            style = { color = "red", active = true, icon = "cancel" },
            cb = function()
                ESX.ShowNotification("~r~Apparition annulée ~w~!")
            end
        },
    })
end
----------------------------------

local cardTypes = {
    { Name = "Carte d'identité", Item = 'id_card' },
    { Name = "Permis de Conduire", Item = 'driver_license' },
    { Name = "Carte SASP", Item = 'card_sasp' }
}

local selectedItem = nil 

local typeMenu = RageUI.CreateSubMenu(IdentityCardGive, "Choix du Type de Carte", "Sélectionnez le type de carte")
local driftMode = false
local turboMode = false
local vehicleFrozen = false

local vehicleInvincible = false
local noEngineDamage = false
local noVisualDamage = false
local strongWheels = false
local rampGodmode = false
local autoRepair = false
local keepVehicleClean = false
local noTurbulence = false

local torqueIndex, powerIndex = 1, 1
local multOptions = {"x1","x2","x4","x8","x16","x32","x64","x128","x256","x512","x1024"}
local multValues  = {1,2,4,8,16,32,64,128,256,512,1024}

local function applyVehicleCustomizationToggles()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then return end
    local veh = GetVehiclePedIsIn(ped, false)
    if not NetworkHasControlOfEntity(veh) then
        NetworkRequestControlOfEntity(veh)
        local start = GetGameTimer()
        while not NetworkHasControlOfEntity(veh) and (GetGameTimer() - start) < 250 do
            Citizen.Wait(0)
            NetworkRequestControlOfEntity(veh)
        end
    end
    if GetPedInVehicleSeat(veh, -1) ~= ped then
        return
    end
    SetVehicleEngineOn(veh, true, true, false)

    SetEntityInvincible(veh, vehicleInvincible)
    SetVehicleEngineCanDegrade(veh, not noEngineDamage)
    if noEngineDamage and GetVehicleEngineHealth(veh) < 1000.0 then
        SetVehicleEngineHealth(veh, 1000.0)
    end
    SetVehicleCanBeVisiblyDamaged(veh, not noVisualDamage)
    SetVehicleTyresCanBurst(veh, not strongWheels)
    SetVehicleStrong(veh, rampGodmode)
    local model = GetEntityModel(veh)
    if IsThisModelAPlane(model) then
        SetPlaneTurbulenceMultiplier(veh, noTurbulence and 0.0 or 1.0)
    end

    local tMult = multValues[torqueIndex] or 1.0
    local pMult = multValues[powerIndex] or 1.0
    tMult = math.min(tMult, 200.0)
    pMult = math.min(pMult, 200.0)
    SetVehicleEngineTorqueMultiplier(veh, tMult)
    SetVehicleEnginePowerMultiplier(veh, pMult)

    if autoRepair then
        SetVehicleFixed(veh)
        SetVehicleDeformationFixed(veh)
    end
    if keepVehicleClean then
        SetVehicleDirtLevel(veh, 0.0)
    end
end

Citizen.CreateThread(function()
    while true do
        local active = vehicleInvincible or noEngineDamage or noVisualDamage or strongWheels or rampGodmode or autoRepair or keepVehicleClean or noTurbulence or (torqueIndex and torqueIndex > 1) or (powerIndex and powerIndex > 1)
        local ped = PlayerPedId()
        local inVeh = IsPedInAnyVehicle(ped, false)
        if active and inVeh then
            applyVehicleCustomizationToggles()
            Citizen.Wait(200)
        else
            Citizen.Wait(1000)
        end
    end
end)

local MarkersSubMenu = RageUI.CreateSubMenu(ActionsSubMenu, "Markers", "Gestion des markers")
local MarkersSubMenuCreate = RageUI.CreateSubMenu(MarkersSubMenu, "Markers", "Créer un marker")
local MarkersSubMenuGerer = RageUI.CreateSubMenu(MarkersSubMenu, "Markers", "Gérer les markers")
local MarkersSubMenuGererSubMenu = RageUI.CreateSubMenu(MarkersSubMenuGerer, "Markers", "Gérer les markers")


VehicleSubMenu = RageUI.CreateSubMenu(AdminMenu, "Véhicules", "Gestion des véhicules")
VehicleCategorySubMenu = RageUI.CreateSubMenu(VehicleSubMenu, "Catégorie", "Sélection du modèle")

CharactersSubMenu = RageUI.CreateSubMenu(AdminMenu, "Personnages", "Gestion des personnages")
CharactersSubMenuInfos = RageUI.CreateSubMenu(CharactersSubMenu, "Infos Personnage", "Détails du personnage")
MyCharactersSubMenu = RageUI.CreateSubMenu(MainMenu, "Mes personnages", "Personnages de mon compte")
MyCharactersSubMenuInfos = RageUI.CreateSubMenu(MyCharactersSubMenu, "Infos Personnage", "Détails du personnage")
CharacterSelectMenu = RageUI.CreateSubMenu(MainMenu, "Sélection", "Sélection du personnage")
CharacterSelectInfo = RageUI.CreateSubMenu(MainMenu, "Infos Personnage", "Détails")

TrichesSubMenu = RageUI.CreateSubMenu(AdminMenu, "Option de triches", "Outils de triche")
PersonalOptionsSubMenu = RageUI.CreateSubMenu(TrichesSubMenu, "Personnage", "Options personnelles")
VehicleOptionsSubMenu = RageUI.CreateSubMenu(TrichesSubMenu, "Véhicule", "Options de véhicule")
VehicleCustomizationSubMenu = RageUI.CreateSubMenu(VehicleOptionsSubMenu, "Customisation du véhicule", "Etat et utilitaires")



PortesSubMenu = RageUI.CreateSubMenu(AdminMenu, "Portes", "Gestion des portes")


onlinePlayers = {}
sortBy = "id"
TargetVehicle = nil
isAdminMenuOpen = false
currentVehicle = nil
fastRun = false 
fastSwim = false 
 godMod = false
noStamina = false 
superJump = false
antiBunnyHop = true
showBlips = false
isPlayerInvisible = false
playerBlips = {}
buttonAdded = false
playerRank = nil
JoueurDansVoitureAdmin = nil
SelectedCharacter = nil
DisponibilitePerso = nil
nomrp, prenomrp, datenais, sexIndex, sexrp = nil, nil, nil, 1, nil
mcCharacters, mcSlots, mcSelected = {}, 0, nil



Ingredients = {}
TableName = nil
OutputItem = nil
OutputQuantity = 1
craftingRecipes = {}
Manny = Manny or {}
IPL_CATEGORIES = Manny.IPL_CATEGORIES or {}

function getPlayerJobName()
    return jobData and jobData.name and jobData.name ~= "unemployed" and jobData.name or "Unemployed"
end

-- Ouvre la RageUI de sélection de personnage depuis esx_multicharacter
RegisterNetEvent('fb_f5menu:openCharacterRageUI')
AddEventHandler('fb_f5menu:openCharacterRageUI', function(charactersData, slots)
    mcCharacters = {}
    if charactersData then
        for _, v in pairs(charactersData) do
            if type(v) == 'table' then
                table.insert(mcCharacters, v)
            end
        end
        table.sort(mcCharacters, function(a, b)
            return (a.id or 0) < (b.id or 0)
        end)
    end
    mcSlots = tonumber(slots) or 0
    mcSelected = nil
    RageUI.CloseAll()
    RageUI.Visible(CharacterSelectMenu, true)
end)

craftingMarkers = {}
shopMarkers = {}
selectedMarker = nil
selectedShop = nil 
itemName, itemLabel, itemPrice = nil, nil, nil
markerCrafts = {}
selectedCraft = nil

selectedCraftIndex = 1

markerType = nil
markerColor = {255, 0, 255, 150} 
markerCoords = nil
markerUseType = nil
selectedColorIndex = 1
selectedTypeIndex = 1

colors = {
    { Name = "Violet", Color = {255, 0, 255, 255} },
    { Name = "Bleu", Color = {0, 0, 255, 255} },
    { Name = "Rouge", Color = {255, 0, 0, 255} },
    { Name = "Blanc", Color = {255, 255, 255, 255} },
    { Name = "Jaune", Color = {255, 255, 0, 255} }
}

selectedColorIndex = 1
markerColor = colors[selectedColorIndex].Color  -- Assure que markerColor est toujours initialisé correctement

QuantityFaim = nil
QuantitySoif = nil
ItemName = nil
isFaimChecked = false
isSoifChecked = false


RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    CachedPlayerJob = job and job.name or CachedPlayerJob
end)



markers = {}

RegisterNetEvent("markers:addMarkers")
AddEventHandler("markers:addMarkers", function(newMarkers)
    for _, marker in ipairs(newMarkers) do
        markers[marker.id] = marker
    end
end)

RegisterNetEvent("markers:updateMarkers")
AddEventHandler("markers:updateMarkers", function(updatedMarkers)
    for _, marker in ipairs(updatedMarkers) do
        markers[marker.id] = marker
    end
end)

RegisterNetEvent("markers:removeMarkers")
AddEventHandler("markers:removeMarkers", function(removedMarkers)
    for _, marker in ipairs(removedMarkers) do
        markers[marker.id] = nil
    end
end)




local MarkersList = {}
local SelectedMarker = nil
local selectedColorIndex = 1
local availableCrafts = {}


function OpenAddCraftMenu(markerId)
    ESX.TriggerServerCallback('crafting:getAllCrafts', function(allCrafts)
        availableCrafts = allCrafts or {}
        RageUI.Visible(InventairesSubMenuAddCraftToMarker, true)
    end)
end

local MarkersList = {}

function RefreshMarkersList()
    ESX.TriggerServerCallback('markers:getMarkersList', function(markers)
        if markers and #markers > 0 then
            MarkersList = markers
        else
            MarkersList = {}
        end
    end)
end

craftingList = {}
reportsList = {}
reportsLastFetch = 0

function RefreshReportsList(force)
    local now = GetGameTimer()
    if not force and now - (reportsLastFetch or 0) < 2000 then
        return
    end
    reportsLastFetch = now
    TriggerServerEvent('server:getReports', 'client:displayReportsMenu')
end

RegisterNetEvent('client:displayReportsMenu')
AddEventHandler('client:displayReportsMenu', function(list)
    if type(list) == 'table' then
        reportsList = list
        reportsLastFetch = GetGameTimer()
    else
        reportsList = {} 
        reportsLastFetch = GetGameTimer() -- Update fetch time to prevent infinite loop
    end
    if ReportSubMenu then
        RageUI.Visible(ReportSubMenu, true)
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(3000)
        if ReportSubMenu and RageUI.Visible(ReportSubMenu) then
            RefreshReportsList(false)
        end
    end
end)


function RefreshCraftList()
    ESX.TriggerServerCallback('crafting:getCraftList', function(crafts)
        if crafts and #crafts > 0 then
            craftingList = crafts
        else
            craftingList = {}
        end
    end)
end


-- Rafraîchir la liste dès l'ouverture
RegisterNetEvent('crafting:requestCraftList')
AddEventHandler('crafting:requestCraftList', function()
    RefreshCraftList()
end)

Citizen.CreateThread(function()
    RefreshCraftList()
end)



RegisterNetEvent('MannyAdmin:ReceivePlayerLicense')
AddEventHandler('MannyAdmin:ReceivePlayerLicense', function(playerLicense)
    LicenseJoueurGroupeAjouter = playerLicense
end)

RegisterNetEvent('MannyAdmin:ReceivePlayerLicense2')
AddEventHandler('MannyAdmin:ReceivePlayerLicense2', function(playerLicense32)
    LicenseJoueurListesGroupe = playerLicense32
end)


-- Recevoir les markers du serveur
RegisterNetEvent("markers:updateMarkers")
AddEventHandler("markers:updateMarkers", function(newMarkers)
    markers = newMarkers
end)

RegisterNetEvent("markers:updateMarkers")
AddEventHandler("markers:updateMarkers", function(loadedMarkers)
    markers = loadedMarkers
end)


-- Afficher les markers
CreateThread(function()
    while true do
        local w = 500
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        for _, marker in pairs(markers) do
            local distance = #(playerCoords - vector3(marker.position.x, marker.position.y, marker.position.z))
            if distance <= 10.0 then
                DrawMarker(
                    23,
                    marker.position.x, marker.position.y, marker.position.z - 1.98,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    1.0, 1.0, 1.0,
                    marker.color.r, marker.color.g, marker.color.b, 50,
                    false, false, 2,
                    nil, nil, false
                )
                w = 0
            elseif distance <= 75.0 then
                if w > 10 then w = 10 end
            end
        end
        Wait(w)
    end
end)

showMarkers = false

function showHelpNotification(text)
    SetTextComponentFormat("STRING")
    AddTextComponentString(text)
    DisplayHelpTextFromStringLabel(0, 0, 1, -1)
end

function isNearMarker(marker)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local dist = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, marker.position.x, marker.position.y, marker.position.z)
    return dist < 1.2 -- Proximité de 1.2 unités
end


CreateThread(function()
    local inMarker = false
    local currentMarker = nil

    while true do
        Wait(250)
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local foundMarker = false

        for _, marker in pairs(markers) do
            if isNearMarker(marker) then
                foundMarker = true
                currentMarker = marker

                if not inMarker then
                    if currentMarker.useType == 'Craftingtable' then
                        if showMarkers then
                            showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir la Table de Craft\n~INPUT_VEH_HEADLIGHT~ - ~r~Infos Staff")
                        else
                            showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir la Table de Craft")
                        end
                    elseif currentMarker.useType == 'Stash' then
                        if showMarkers then
                            showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le coffre\n~INPUT_VEH_HEADLIGHT~ - ~r~Infos Staff")
                        else
                            showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le coffre.")
                        end
                    elseif currentMarker.useType == 'Tenue' then
                        if showMarkers then
                            showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour acheter votre tenue\n~INPUT_VEH_HEADLIGHT~ - ~r~Infos Staff")
                        else
                            showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour acheter votre tenue.")
                        end
                    elseif currentMarker.useType == 'Shop' then
                        if showMarkers then
                            showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder au shop.\n~INPUT_VEH_HEADLIGHT~ - ~r~Infos Staff")
                        else
                            showHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder au shop.")
                        end
                    end
                    inMarker = true
                end
                break
            end
        end

        if not foundMarker then
            inMarker = false
            currentMarker = nil
        end

        if inMarker and IsControlJustPressed(0, 38) then -- Touche E
            if currentMarker.useType == 'Craftingtable' then
                ESX.TriggerServerCallback('crafting:getMarkerCraftsDetails', function(crafts)
                    if #crafts > 0 then
                        TriggerEvent('crafting:openCraftingTableUI', crafts)
                    else
                        ESX.ShowNotification("~r~Aucun craft attribué à cette table.")
                    end
                end, currentMarker.id)
            end
            if currentMarker.useType == 'Shop' then
                ESX.TriggerServerCallback('shop:getShopItems', function(items)
                    local buyItems = items.achat
                    local sellItems = items.vente
                    ESX.TriggerServerCallback('ShopBuilder:getBankAccounts', function(accounts)
                        TriggerEvent('shop:openUI', buyItems, sellItems, accounts)
                    end)
                end, currentMarker.id)
            end
            if currentMarker.useType == 'Stash' then
                TriggerServerEvent('stash:reloadStashes')
                local stashId = 'stash_' .. currentMarker.id
                if exports.ox_inventory:openInventory('stash', { id = stashId, owner = false }) then
                else
                    ESX.ShowNotification("~r~Aucun coffre trouvé pour ce marker.")
                end
            end
            if currentMarker.useType == 'Tenue' then
                exports['fb_ui']:displayPrompt('Tenue', 'Voulez-vous acheter cette tenue ? (100$)' , false, {
                    {
                        text = "Acheter la tenue",
                        style = { color = "green", active = true, icon = "confirm" },
                        cb = function()
                            local money = exports.ox_inventory:Search('count', 'money')
                            if money >= 100 then
                                TriggerEvent('Kazuya:client:BuyClothes') 
                                ESX.ShowNotification("Achat ~g~effectué ~w~!")
                                TriggerServerEvent('manny:removeItemInventory', 'money', 100)
                                local markerIdForSave = (currentMarker and currentMarker.id) or 0
                                CreateThread(function()
                                    Wait(800)
                                    if (GetGameTimer() - lastOutfitSaveTick) <= 500 then return end
                                    lastOutfitSaveTick = GetGameTimer()

                                    local ped = PlayerPedId()
                                    local saved = false

                                    -- Essayer avec illenium-appearance si disponible
                                    if GetResourceState and GetResourceState('illenium-appearance') == 'started' then
                                        local ok, appearance = pcall(function()
                                            return exports['illenium-appearance']:getPedAppearance(ped)
                                        end)
                                        if ok and appearance then
                                            TriggerServerEvent('fb_f5menu:savePurchasedOutfit', markerIdForSave, 'Tenue achetée', appearance, 'illenium', 100)
                                            TriggerServerEvent('esx_multicharacter:SaveAppearance', appearance)
                                            saved = true
                                        end
                                    end

                                    if saved then
                                        ESX.ShowNotification('~g~Tenue enregistrée en base')
                                    else
                                        ESX.ShowNotification('~r~Échec de l\'enregistrement de la tenue')
                                    end
                                end)
                            else
                                ESX.ShowNotification("~r~Vous n'avez pas les fonds ! ~w~(100$)")
                            end
                        end
                    },
                    {
                        text = "Ne pas acheter",
                        style = { color = "red", active = true, icon = "cancel" },
                        cb = function()
                            ESX.ShowNotification("Achat ~r~annulé ~w~!")
                        end
                    },
                })
            end
        end
    end
end)




GroupList = {"Service Public", "Entreprise", "Illégal"}
selectedGroupeList = 1

playerType = {"ID", "License"}
selectedPlayerType = 1
characters = {}

-- Normalise une entrée de license utilisateur (gère espaces, majuscules, préfixes et formats charX:license:...)
function NormalizeLicenseInput(s)
    if not s or type(s) ~= 'string' then return nil end
    local str = s:gsub('%s+', ''):lower()
    if str == '' then return nil end
    local afterChar = str:match('char%d+:(.+)')
    if afterChar then str = afterChar end
    if not str:find('^license:') then
        str = 'license:' .. str
    end
    return str
end

ranks = {}

groups = {}

function LoadGroups()
    ESX.TriggerServerCallback('MannyAdmin:GetGroups', function(result)
        groups = result
    end)
end


RegisterNetEvent('spawnVehicleForPlayer')
AddEventHandler('spawnVehicleForPlayer', function(vehicleModel)
    local playerPed = PlayerPedId()
    local pos = GetEntityCoords(playerPed)

    RequestModel(vehicleModel)
    while not HasModelLoaded(vehicleModel) do
        Wait(1)
    end

    local vehicle = CreateVehicle(GetHashKey(vehicleModel), pos.x, pos.y, pos.z, GetEntityHeading(playerPed), true, false)

    TaskWarpPedIntoVehicle(playerPed, vehicle, -1)
end)



RegisterNetEvent('spawnVehicleClient')
AddEventHandler('spawnVehicleClient', function(vehicleModel)
    local playerPed = PlayerPedId()
    local pos = GetEntityCoords(playerPed)

    RequestModel(vehicleModel)
    while not HasModelLoaded(vehicleModel) do
        Wait(1)
    end

    local vehicle = CreateVehicle(GetHashKey(vehicleModel), pos.x, pos.y, pos.z, GetEntityHeading(playerPed), true, false)

    TaskWarpPedIntoVehicle(playerPed, vehicle, -1)
end)


ConsumablesList = {}

function LoadConsumables()
    ESX.TriggerServerCallback('getConsumables', function(consumables)
        ConsumablesList = consumables
    end)
end


groups2 = {}

RegisterNetEvent('MannyAdmin:SendGroupsToClient')
AddEventHandler('MannyAdmin:SendGroupsToClient', function(receivedGroups)
    groups2 = receivedGroups  -- Met à jour la variable globale avec les groupes reçus
end)

RegisterNetEvent('admin:refreshRanks')
AddEventHandler('admin:refreshRanks', function()
    refreshRanks()
end)

function refreshRanks()
    ESX.TriggerServerCallback('admin:getRanks', function(data)
        ranks = data
    end)
end

RegisterNetEvent('MannyAdmin:TeleportPlayer')
AddEventHandler('MannyAdmin:TeleportPlayer', function(coords)
    local playerPed = PlayerPedId()
    
    if DoesEntityExist(playerPed) then
        SetEntityCoords(playerPed, coords.x, coords.y, coords.z, false, false, false, true)
        ESX.ShowNotification("Vous avez été téléporté.")
    end
end)

CreateThread(function()
    while true do
        refreshRanks()
        LoadGroups()
        RefreshMarkersList()
        Citizen.Wait(3000) 
    end
end)

groupsCache = nil

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)  
        
        -- Rafraîchir les groupes
        local playerLicense = LicenseJoueurListesGroupe  

        TriggerServerEvent('MannyAdmin:GetGroupsForPlayer', playerLicense)
    end
end)

RegisterNetEvent('admin:receivePlayerRank')
AddEventHandler('admin:receivePlayerRank', function(rank)
    if rank then
        playerRank = rank
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)
        ESX.TriggerServerCallback('admin:getPlayerRank', function(rank)
            TriggerEvent('admin:receivePlayerRank', rank)
        end)
    end
end)

playerBlips = playerBlips or {}

RegisterNetEvent('admin:updatePlayerBlip')
AddEventHandler('admin:updatePlayerBlip', function(playerId, coords, playerName, characterName)
    if playerId == GetPlayerServerId(PlayerId()) then return end
    if not showBlips then return end

    if not playerBlips[playerId] then
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, 1)
        ShowHeadingIndicatorOnBlip(blip, true)
        SetBlipScale(blip, 0.85)
        SetBlipColour(blip, 0)
        SetBlipAsShortRange(blip, false)
        SetBlipDisplay(blip, 4)
        
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(characterName .. " | " .. playerName)  
        EndTextCommandSetBlipName(blip)

        playerBlips[playerId] = blip
    else
        SetBlipCoords(playerBlips[playerId], coords.x, coords.y, coords.z)
    end
end)

RegisterNetEvent('admin:removePlayerBlip')
AddEventHandler('admin:removePlayerBlip', function(playerId)
    if playerBlips[playerId] then
        RemoveBlip(playerBlips[playerId])
        playerBlips[playerId] = nil
    end
end)

RegisterNetEvent('admin:togglePlayerBlips')
AddEventHandler('admin:togglePlayerBlips', function(state)
    showBlips = state
    if not state then
        for id, blip in pairs(playerBlips) do
            if blip then RemoveBlip(blip) end
            playerBlips[id] = nil
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(3000) 
        if showBlips then
            TriggerServerEvent('admin:requestPlayerCoords')
        end
        TriggerServerEvent('mailbox:loadMailboxes')
    end
end)



showPlayerNames = false
playerColors = {}
playerTextCache = {}
playerCharacterNames = {}
playerUsernames = {}

RegisterNetEvent('admin:togglePlayerNames')
AddEventHandler('admin:togglePlayerNames', function(state)
    showPlayerNames = state
end)

RegisterNetEvent('admin:updateCharacterName')
AddEventHandler('admin:updateCharacterName', function(playerId, characterName, playerName)
    playerCharacterNames[playerId] = characterName
    playerUsernames[playerId] = playerName
end)

Citizen.CreateThread(function()
    while true do
        local w = 750
        if showPlayerNames then
            w = 0
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)

            for _, player in ipairs(GetActivePlayers()) do
                local ped = GetPlayerPed(player)
                if ped and DoesEntityExist(ped) then
                    local otherPlayerCoords = GetEntityCoords(ped)
                    local distance = GetDistanceBetweenCoords(playerCoords, otherPlayerCoords, true)

                    if distance < 70 then -- modif la distance ou on peut voir les playername
                        local playerId = GetPlayerServerId(player)
                        local characterName = playerCharacterNames[playerId] or "Inconnu"
                        local playerName = playerUsernames[playerId] or "Joueur"
                        local color = playerColors[playerId] or "#FFFFFF"

                        -- Format : [ID] | Nom du personnage | Pseudo
                        local text = string.format("[%d] | %s | %s", playerId, characterName, playerName)
                        DrawText3D(otherPlayerCoords.x, otherPlayerCoords.y, otherPlayerCoords.z + 0.90, text, color)
                    end
                end
            end
        end
        Citizen.Wait(w)
    end
end)

function refreshPlayerRanks()
    local players = ESX.Game.GetPlayers()

    for _, player in ipairs(players) do
        local playerId = GetPlayerServerId(player)
        ESX.TriggerServerCallback('admin:getPlayerRankAndColor', function(rank, color)
            playerColors[playerId] = color  -- Stocker la couleur pour chaque joueur
        end, playerId)
    end
end

function DrawText3D(x, y, z, text, color)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())

    SetTextScale(0.4, 0.4)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextEntry("STRING")
    SetTextCentre(1)
    SetTextOutline()
    AddTextComponentString(text)

    local r, g, b = HexToRGB(color)
    SetTextColour(r, g, b, 215)
    
    DrawText(_x, _y)
end

function StashDrawText3D(x, y, z, text, r,g,b)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if onScreen then
        local camCoords = GetGameplayCamCoord()
        local dist = Vdist(camCoords.x, camCoords.y, camCoords.z, x, y, z)
        local scale = (1 / dist) * 3
        SetTextScale(0.0 * scale, 0.55 * scale)
        SetTextColour(r,g,b, 215)
        SetTextEntry("STRING")
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

function HexToRGB(hex)
    hex = hex:gsub("#", "")
    return tonumber("0x" .. hex:sub(1, 2)), tonumber("0x" .. hex:sub(3, 4)), tonumber("0x" .. hex:sub(5, 6))
end


playerStatus = {"Joueur en ligne", "Joueur hors ligne"} 
selectedStatus = 1 

playerJob = nil
playerId = PlayerId()
GetGroup = nil
showCoords = false

function decodeName(asciiTable)
    local name = ""
    for i = 1, #asciiTable do
        name = name .. string.char(asciiTable[i])
    end
    return name
end

CreateThread(function()
    while true do
        local w = 750
        if showCoords then
            w = 0
            local playerPed = PlayerPedId()
            local coords = GetEntityCoords(playerPed)
            DrawTextOnScreen(string.format("~p~Coordonnées :~n~~p~X: %0.2f~n~~p~Y: %0.2f~n~~p~Z: %0.2f", coords.x, coords.y, coords.z), 0.90, 0.75)
        end
        Wait(w)
    end
end)

CreateThread(function()
    while true do
        local w = 750
        if fastRun or fastSwim or noStamina or superJump then
            w = 0
            if fastRun then
                SetRunSprintMultiplierForPlayer(PlayerId(), 15)
            end
            if fastSwim then
                SetSwimMultiplierForPlayer(PlayerId(), 3)
            end
            if noStamina then
                ResetPlayerStamina(PlayerId())
            end
            if superJump then
                SetSuperJumpThisFrame(PlayerId())
            end
        end
        Wait(w)
    end
end)

function DrawTextOnScreen(text, x, y)
    SetTextFont(0)
    SetTextProportional(1)
    SetTextScale(0.4, 0.4)
    SetTextColour(255, 0, 255, 255) -- Couleur violette
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextCentre(0) -- Alignement à droite
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x, y)
end

RegisterNetEvent('admin:updateWeather')
AddEventHandler('admin:updateWeather', function(weatherType)
    TriggerServerEvent('ExecuteServerCommand', 'weather ' .. weatherType)
end)

RegisterNetEvent('admin:updateTime')
AddEventHandler('admin:updateTime', function(hours, minutes, seconds)
    TriggerServerEvent('ExecuteServerCommand', 'time ' .. hours .. " " .. minutes)
end)


RegisterNetEvent('MannyAdmin:FlipVehicle')
AddEventHandler('MannyAdmin:FlipVehicle', function(vehicleNetId)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)

    if DoesEntityExist(vehicle) then
        local rotation = GetEntityRotation(vehicle, 2)
        
        SetEntityRotation(vehicle, rotation.x + 180.0, rotation.y, rotation.z, 2, true)
        
        ESX.ShowNotification("~w~Le véhicule a été retourné ~g~avec succès ~w~!")
    else
        ESX.ShowNotification("~r~Impossible de trouver le véhicule.")
    end
end)

RegisterNetEvent('MannyAdmin:ReceiveCharacters')
AddEventHandler('MannyAdmin:ReceiveCharacters', function(receivedCharacters)
    characters = {}
    for _, c in ipairs(receivedCharacters or {}) do
        local normalized = c
        local d = c.disabled
        if d == nil then
            normalized.disabled = false
        elseif type(d) == 'number' then
            normalized.disabled = (d == 1)
        elseif type(d) == 'string' then
            normalized.disabled = (d == '1' or d == 'true' or d == 'TRUE')
        else
            normalized.disabled = (d == true)
        end
        -- Normaliser/compléter le slot si possible
        if normalized.slot == nil then
            local slotFromId = type(normalized.identifier) == 'string' and normalized.identifier:match('char(%d+):') or nil
            normalized.slot = slotFromId and tonumber(slotFromId) or nil
        else
            normalized.slot = tonumber(normalized.slot) or normalized.slot
        end
        table.insert(characters, normalized)
    end
    if SelectedCharacter and SelectedCharacter.identifier then
        for _, c in ipairs(characters) do
            if c.identifier == SelectedCharacter.identifier then
                SelectedCharacter = c
                break
            end
        end
    end
end)

RegisterNetEvent('esx_multicharacter:sendCharacters')
AddEventHandler('esx_multicharacter:sendCharacters', function(data)
    TriggerEvent('MannyAdmin:ReceiveCharacters', data)

    if forcedCharacterIdentifier then
        Citizen.Wait(100)
        
        local slot = tonumber(forcedCharacterIdentifier:match('char(%d+):'))
        if slot then
             TriggerServerEvent("esx_multicharacter:CharacterChosen", slot, false, forcedCharacterIdentifier)
             
             Citizen.CreateThread(function()
                  for i=1, 50 do
                      RageUI.CloseAll()
                      Citizen.Wait(100)
                  end
             end)
             
             ESX.ShowNotification("~g~Prise de contrôle du personnage...")
        else
             ESX.ShowNotification("~r~Erreur: Impossible d'extraire le slot de l'identifiant " .. tostring(forcedCharacterIdentifier))
        end
        forcedCharacterIdentifier = nil
        forcedCharacterSlot = nil
    elseif forcedCharacterSlot then
        Citizen.Wait(100)
        local foundChar = nil
        for _, c in ipairs(characters or {}) do
             if c.slot == forcedCharacterSlot then
                 foundChar = c
                 break
             end
        end
        
        if foundChar then
            local isNew = false
            if foundChar.disabled == 1 or foundChar.disabled == true then
                isNew = true
            elseif not foundChar.firstname or foundChar.firstname == '' then
                isNew = true
            elseif not foundChar.sex or foundChar.sex == '' then
                isNew = true
            elseif foundChar.skin == nil then
                isNew = true
            end
            
            TriggerServerEvent("esx_multicharacter:CharacterChosen", forcedCharacterSlot, isNew, foundChar.identifier)
            
            Citizen.CreateThread(function()
                 for i=1, 50 do
                     RageUI.CloseAll()
                     Citizen.Wait(100)
                 end
            end)
            
            ESX.ShowNotification("~g~Chargement automatique du personnage...")
        else
            ESX.ShowNotification("~r~Erreur: Personnage introuvable pour le slot " .. forcedCharacterSlot)
        end
        forcedCharacterSlot = nil
    end
end)


RegisterNetEvent('MannyAdmin:TeleportVehicle')
AddEventHandler('MannyAdmin:TeleportVehicle', function(vehicleNetId, coords)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if DoesEntityExist(vehicle) then
        SetEntityCoords(vehicle, coords.x, coords.y, coords.z, false, false, false, true)
    end
end)

RegisterNetEvent('MannyAdmin:GiveArmorClient')
AddEventHandler('MannyAdmin:GiveArmorClient', function()
    local playerPed = PlayerPedId()
    SetPedArmour(playerPed, 100)  -- Donne 100% d'armure
end)

RegisterNetEvent('MannyAdmin:RemoveArmorClient')
AddEventHandler('MannyAdmin:RemoveArmorClient', function()
    local playerPed = PlayerPedId()
    SetPedArmour(playerPed, 0)  -- Retire toute l'armure
end)

RegisterNetEvent('MannyAdmin:setWaypointToCoords')
AddEventHandler('MannyAdmin:setWaypointToCoords', function(coords)
    if coords and coords.x and coords.y then
        SetNewWaypoint(coords.x + 0.0, coords.y + 0.0)
        ESX.ShowNotification("~g~Point GPS défini sur la position du joueur.")
    end
end)

CreateThread(function()
    while true do
        Wait(50)
        if IsControlJustPressed(0, 73) then
            if NetworkIsInSpectatorMode() then
                NetworkSetInSpectatorMode(false, PlayerPedId())
                ESX.ShowNotification("~r~Spectate désactivé.")
            end
        end
    end
end)

RegisterNetEvent('MannyAdmin:ChangeVehiclePlateClient')
AddEventHandler('MannyAdmin:ChangeVehiclePlateClient', function(vehicleNetId, newPlate)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if DoesEntityExist(vehicle) then
        SetVehicleNumberPlateText(vehicle, newPlate)
    end
end)


RegisterNetEvent('MannyAdmin:ExplodePlayerClient')
AddEventHandler('MannyAdmin:ExplodePlayerClient', function()
    local playerPed = PlayerPedId()
    AddExplosion(GetEntityCoords(playerPed), 1, 1.0, true, false, 1.0)
end)

RegisterNetEvent('MannyAdmin:SetPlayerOnFireClient')
AddEventHandler('MannyAdmin:SetPlayerOnFireClient', function()
    local playerPed = PlayerPedId()
    StartEntityFire(playerPed)
end)

RegisterNetEvent('MannyAdmin:StopPlayerFireClient')
AddEventHandler('MannyAdmin:StopPlayerFireClient', function()
    local playerPed = PlayerPedId()
    StopEntityFire(playerPed)
end)

RegisterNetEvent('MannyAdmin:LaunchPlayerClient')
AddEventHandler('MannyAdmin:LaunchPlayerClient', function()
    local playerPed = PlayerPedId()
    local pos = GetEntityCoords(playerPed)
    SetEntityCoords(playerPed, pos.x, pos.y, pos.z + 50.0)
end)

RegisterNetEvent('admin:repairVehicleClient')
AddEventHandler('admin:repairVehicleClient', function(vehicleNetId, source)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if DoesEntityExist(vehicle) then
        SetVehicleFixed(vehicle) -- Répare le véhicule
        SetVehicleDeformationFixed(vehicle)
    end
end)

RegisterNetEvent('admin:cleanVehicleClient')
AddEventHandler('admin:cleanVehicleClient', function(vehicleNetId, source)
    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
    if DoesEntityExist(vehicle) then
        SetVehicleDirtLevel(vehicle, 0.0)
    end
end)


RegisterCommand("adminveh", function()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    TriggerEvent('MannyAdmin:OpenVehicleMenu', veh)
end, false) 

-- Ton event existant
RegisterNetEvent('MannyAdmin:OpenVehicleMenu')
AddEventHandler('MannyAdmin:OpenVehicleMenu', function(vehicle)
    currentVehicle = vehicle
    isAdminMenuOpen = true
    OpenAdminVehicleMenu()
end)

RegisterNetEvent('MannyAdmin:sendDMToPlayerClient')
AddEventHandler('MannyAdmin:sendDMToPlayerClient', function(imageurl, imageURL, title, subtitle, description)
    exports['fb_ui']:addNotification(
        imageurl, -- icône spécifique du job
        imageURL, -- bannière spécifique du job
        title, -- titre spécifique du job
        subtitle, -- sous-titre
        description, -- message personnalisé
        10000 -- durée
    )
end)

RegisterNetEvent('MannyAdmin:AdminVehicleMenuClient')
AddEventHandler('MannyAdmin:AdminVehicleMenuClient', function(vehicleTargetID)
    AdminVehicleMenuClient(vehicleTargetID)
end)

RegisterNetEvent('admin:sendOnlinePlayers')
AddEventHandler('admin:sendOnlinePlayers', function(players)
    onlinePlayers = players
end)

RegisterNetEvent('admin:sendOfflinePlayers')
AddEventHandler('admin:sendOfflinePlayers', function(players)
    for _, player in ipairs(players) do
        -- Décoder le nom du joueur depuis ASCII
        if type(player.name) == "table" then
            player.name = decodeName(player.name)
        end
    end
    onlinePlayers = players
end)

local function updatePlayerGroup()
    ESX.TriggerServerCallback('Hdev:getPlayerGroup', function(group)
        GetGroup = group
    end)
end

function sendWebhookEmbedClient(title, description, color, footerText)
    TriggerServerEvent('sendWebhookEmbed', title, description, color, footerText)
end

function sendWebhookEmbedClientAdmin(title, description, color, footerText)
    TriggerServerEvent('sendWebhookEmbedAdmin', title, description, color, footerText)
end


function ButtonMessage(text)
    BeginTextCommandScaleformString("STRING")
    AddTextComponentScaleform(text)
    EndTextCommandScaleformString()
end

function Button(ControlButton)
    N_0xe83a3e3557a56640(ControlButton)
end

function setupScaleform(scaleform)
    local scaleform = RequestScaleformMovie(scaleform)

    while not HasScaleformMovieLoaded(scaleform) do
        Citizen.Wait(1)
    end

    PushScaleformMovieFunction(scaleform, "CLEAR_ALL")
    PopScaleformMovieFunctionVoid()
    
    PushScaleformMovieFunction(scaleform, "SET_CLEAR_SPACE")
    PushScaleformMovieFunctionParameterInt(200)
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(6)
    Button(GetControlInstructionalButton(2, config.controls.togglePlayerNames, true))
    ButtonMessage("Afficher/Masquer noms joueurs")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(5)
    Button(GetControlInstructionalButton(2, config.controls.openKey, true))
    ButtonMessage("Désactiver NoClip")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(4)
    Button(GetControlInstructionalButton(2, config.controls.goUp, true))
    ButtonMessage("Monter")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(3)
    Button(GetControlInstructionalButton(2, config.controls.goDown, true))
    ButtonMessage("Descendre")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(2)
    Button(GetControlInstructionalButton(1, config.controls.turnRight, true))
    Button(GetControlInstructionalButton(1, config.controls.turnLeft, true))
    ButtonMessage("Tourner")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(1)
    Button(GetControlInstructionalButton(1, config.controls.goBackward, true))
    Button(GetControlInstructionalButton(1, config.controls.goForward, true))
    ButtonMessage("En avant/En arrière")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_DATA_SLOT")
    PushScaleformMovieFunctionParameterInt(0)
    Button(GetControlInstructionalButton(2, config.controls.changeSpeedUp, true))
    ButtonMessage("Vitesse : ("..config.speeds[index].label..")")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
    PopScaleformMovieFunctionVoid()

    PushScaleformMovieFunction(scaleform, "SET_BACKGROUND_COLOUR")
    PushScaleformMovieFunctionParameterInt(config.bgR)
    PushScaleformMovieFunctionParameterInt(config.bgG)
    PushScaleformMovieFunctionParameterInt(config.bgB)
    PushScaleformMovieFunctionParameterInt(config.bgA)
    PopScaleformMovieFunctionVoid()

    return scaleform
end

function DisableControls()
    DisableControlAction(0, 30, true)
    DisableControlAction(0, 31, true)
    DisableControlAction(0, 32, true)
    DisableControlAction(0, 33, true)
    DisableControlAction(0, 34, true)
    DisableControlAction(0, 35, true)
    DisableControlAction(0, 266, true)
    DisableControlAction(0, 267, true)
    DisableControlAction(0, 268, true)
    DisableControlAction(0, 269, true)
    DisableControlAction(0, 44, true)
    DisableControlAction(0, 20, true)
    DisableControlAction(0, 74, true)
end

--==--==--==--
-- Config
--==--==--==--

config = {
    controls = {
        -- [[Controls, list can be found here : https://docs.fivem.net/game-references/controls/]]
        openKey = 289,
        goUp = 172, -- Flèche Haut
        goDown = 173, -- Flèche Bas
        turnLeft = 174, -- Flèche Gauche
        turnRight = 175, -- Flèche Droite
        goForward = 32, 
        goBackward = 33,
        changeSpeedUp = 15, 
        changeSpeedDown = 14,
        togglePlayerNames = 121, -- F10 key
    },

    speeds = {
        -- [[If you wish to change the speeds or labels there are associated with then here is the place.]]
        { label = "Très lent", speed = 0.1},
        { label = "Lent", speed = 0.5},
        { label = "Normal", speed = 2},
        { label = "Rapide", speed = 4},
        { label = "Très rapide", speed = 6},
        { label = "Vraiment très rapide", speed = 10},
        { label = "Vraiment très rapide v2", speed = 20},
        { label = "Mega Rapide", speed = 25}
    },

    offsets = {
        y = 0.5, -- [[How much distance you move forward and backward while the respective button is pressed]]
        z = 0.2, -- [[How much distance you move upward and downward while the respective button is pressed]]
        h = 3, -- [[How much you rotate. ]]
    },

    -- [[Background colour of the buttons. (It may be the standard black on first opening, just re-opening.)]]
    bgR = 0, -- [[Red]]
    bgG = 0, -- [[Green]]
    bgB = 0, -- [[Blue]]
    bgA = 80, -- [[Alpha]]
}


noclipActive = false -- [[Wouldn't touch this.]]
playerNamesVisible = false -- [[Variable pour l'affichage des noms des joueurs]]

index = 1 -- [[Used to determine the index of the speeds table.]]

Citizen.CreateThread(function()

    buttons = setupScaleform("instructional_buttons")

    currentSpeed = config.speeds[index].speed

    RegisterCommand(config.controls.openKey, function()
    
        local function doToggleNoClip()
            noclipActive = not noclipActive

            if IsPedInAnyVehicle(PlayerPedId(), false) then
                noclipEntity = GetVehiclePedIsIn(PlayerPedId(), false)
            else
                noclipEntity = PlayerPedId()
            end

            FreezeEntityPosition(noclipEntity, noclipActive)
            SetEntityInvincible(noclipEntity, noclipActive)
            SetVehicleRadioEnabled(noclipEntity, not noclipActive) -- [[Stop radio from appearing when going upwards.]]

            if noclipActive then
                SetEntityVisible(noclipEntity, false, false)  -- Rendre invisible aux autres joueurs
                SetEntityAlpha(noclipEntity, 128, false)      -- Réduire l'opacité pour soi-même
                SetLocalPlayerVisibleLocally(noclipEntity, true)
                SetEntityCollision(noclipEntity, false, true)
            else
                SetEntityVisible(noclipEntity, true, false)   -- Rendre visible à tout le monde
                ResetEntityAlpha(noclipEntity)                -- Restaurer l'opacité normale
                SetEntityCollision(noclipEntity, true, true)
            end
        end

        local hasRank = (playerRank == '_dev' or playerRank == 'admin' or playerRank == 'superadmin' or playerRank == 'Staff' or playerRank == 'staff')

        if hasRank then
            doToggleNoClip()
        else 
            ESX.TriggerServerCallback('MannyAdmin:isAdminGroup', function(isAdmin)
                if isAdmin then
                    doToggleNoClip()
                else
                    ESX.ShowNotification("~r~Tu n'es pas admin 🩷")
                end
            end)
        end

    end, false)

    RegisterKeyMapping(config.controls.openKey, 'Activer/Désactiver NoClip', 'keyboard', 'F1')

    while true do
        Citizen.Wait(1)

        if noclipActive then
            DrawScaleformMovieFullscreen(buttons)

            local yoff = 0.0
            local zoff = 0.0
            local xoff = 0.0

            -- Gestion de la vitesse avec la molette
            if IsControlJustPressed(1, config.controls.changeSpeedUp) then
                if index < #config.speeds then
                    index = index + 1
                    currentSpeed = config.speeds[index].speed
                else
                    index = 1
                    currentSpeed = config.speeds[index].speed
                end
                buttons = setupScaleform("instructional_buttons")
            end

            if IsControlJustPressed(1, config.controls.changeSpeedDown) then
                if index > 1 then
                    index = index - 1
                    currentSpeed = config.speeds[index].speed
                else
                    index = #config.speeds
                    currentSpeed = config.speeds[index].speed
                end
                buttons = setupScaleform("instructional_buttons")
            end

            if IsControlJustPressed(1, config.controls.togglePlayerNames) then
                playerNamesVisible = not playerNamesVisible
                if playerNamesVisible then
                    showPlayerNames = true 
                    TriggerEvent('admin:togglePlayerNames', true) 
                    ESX.ShowNotification("~g~Noms des joueurs affichés")
                else
                    showPlayerNames = false
                    TriggerEvent('admin:togglePlayerNames', false)
                    ESX.ShowNotification("~r~Noms des joueurs masqués")
                end
            end

            DisableControls()

            -- Boost de vitesse avec Shift
            local moveSpeed = currentSpeed
            if IsControlPressed(0, 21) then -- VK_SHIFT
                moveSpeed = currentSpeed * 2.0
            end

            -- Mouvements
            if IsDisabledControlPressed(0, config.controls.goForward) then
                yoff = config.offsets.y
            end

            if IsDisabledControlPressed(0, config.controls.goBackward) then
                yoff = -config.offsets.y
            end

            -- Les flèches Gauche/Droite font du Strafe (déplacement latéral) au lieu de tourner
            if IsDisabledControlPressed(0, config.controls.turnLeft) then
                xoff = -config.offsets.y
            end

            if IsDisabledControlPressed(0, config.controls.turnRight) then
                xoff = config.offsets.y
            end

            -- Monter / Descendre (Absolu)
            if IsDisabledControlPressed(0, config.controls.goUp) then
                zoff = config.offsets.z
            end

            if IsDisabledControlPressed(0, config.controls.goDown) then
                zoff = -config.offsets.z
            end

            -- Rotation caméra souris
            local camRot = GetGameplayCamRot(2)
            SetEntityRotation(noclipEntity, camRot.x, camRot.y, camRot.z, 2, true)

            -- Calcul de la nouvelle position
            -- Forward/Back/Strafe sont relatifs à la rotation de l'entité (donc de la caméra)
            local newPos = GetOffsetFromEntityInWorldCoords(noclipEntity, xoff * moveSpeed, yoff * moveSpeed, 0.0)
            
            -- On ajoute le mouvement vertical absolu (World Z)
            -- Note: GetOffsetFromEntityInWorldCoords applique déjà le Z relatif si on mettait zoff dedans.
            -- Ici on veut que Zoff soit absolu (monter vers le ciel, pas "en haut de l'écran")
            newPos = vector3(newPos.x, newPos.y, newPos.z + (zoff * moveSpeed))

            SetEntityVelocity(noclipEntity, 0.0, 0.0, 0.0)
            SetEntityRotation(noclipEntity, camRot.x, camRot.y, camRot.z, 2, true) -- Force rotation again just in case
            SetEntityHeading(noclipEntity, camRot.z)
            SetEntityCoordsNoOffset(noclipEntity, newPos.x, newPos.y, newPos.z, noclipActive, noclipActive, noclipActive)

            SetLocalPlayerVisibleLocally(noclipEntity, true)
            SetEntityAlpha(noclipEntity, 128, false)
        end
        if playerNamesVisible then
            local players = GetActivePlayers()
            for i = 1, #players do
                local player = players[i]
                if player ~= PlayerId() then
                    local playerPed = GetPlayerPed(player)
                    local playerCoords = GetEntityCoords(playerPed)
                    local playerName = GetPlayerName(player)
                    local distance = #(GetEntityCoords(PlayerPedId()) - playerCoords)
                    
                    if distance <= 100.0 then -- Afficher seulement dans un rayon de 100m
                        local onScreen, screenX, screenY = World3dToScreen2d(playerCoords.x, playerCoords.y, playerCoords.z + 1.0)
                        if onScreen then
                            SetTextScale(0.35, 0.35)
                            SetTextFont(4)
                            SetTextProportional(1)
                            SetTextColour(255, 255, 255, 215)
                            SetTextEntry("STRING")
                            SetTextCentre(1)
                            AddTextComponentString(playerName .. " [" .. GetPlayerServerId(player) .. "]")
                            DrawText(screenX, screenY)
                        end
                    end
                end
            end
        end
    end
end)


--==--==--==--
-- End Of Script
--==--==--==--


mailboxCount = 0 -- Variable pour stocker le nombre

RegisterNetEvent('mailbox:receiveCount')
AddEventHandler('mailbox:receiveCount', function(count)
    mailboxCount = count
end)



RegisterNetEvent('mailbox:spawnMailBox')
AddEventHandler('mailbox:spawnMailBox', function(x, y, z, heading)
    local mailboxModel = `prop_letterbox_01`

    RequestModel(mailboxModel)
    while not HasModelLoaded(mailboxModel) do
        Wait(100)
    end

    local mailbox = CreateObject(mailboxModel, x, y, z - 1.0, false, false, false)
    SetEntityHeading(mailbox, heading)
    PlaceObjectOnGroundProperly(mailbox)
end)



local mailboxes = {}
local selectedMailbox = nil

RegisterNetEvent('mailbox:receiveMailboxes')
AddEventHandler('mailbox:receiveMailboxes', function(data)
    mailboxes = data
end)

function LoadMailboxes()
    TriggerServerEvent('mailbox:getMailboxes')
end


local allMailboxes = {}
local selectedMailbox = nil

RegisterNetEvent('mailbox:receiveAllMailboxes')
AddEventHandler('mailbox:receiveAllMailboxes', function(data)
    allMailboxes = data
end)

function LoadAllMailboxes()
    TriggerServerEvent('mailbox:getAllMailboxes')
end



local SelectedMailboxOwner = {}

function LoadMailboxOwnerInfo()
    if selectedMailbox and selectedMailbox.owner then

        ESX.TriggerServerCallback('mailbox:getOwnerInfos', function(data)
            if data then
                SelectedMailboxOwner = data
            else
                SelectedMailboxOwner = { firstname = "Inconnu", lastname = "Inconnu", dateofbirth = "Inconnu", sex = "Inconnu", job = "Inconnu", job_grade = "Inconnu", last_seen = "Inconnu" }
            end
        end, selectedMailbox.owner)
    end
end

hoveredMailbox = nil

CreateThread(function()
    while true do
        local w = 750
        if hoveredMailbox then
            DrawMarker(2, hoveredMailbox.coordsX, hoveredMailbox.coordsY, hoveredMailbox.coordsZ + 1.5, 0, 0, 0, 0, 0, 0, 0.5, 0.5, 0.5, 0, 150, 255, 255, false, false, 2, false, nil, nil, false)
            w = 0
        end
        Wait(w)
    end
end)

restrictToZone = false
adminLogsCount = 0

function updateAdminLogsCount()
    ESX.TriggerServerCallback('getAdminLogsCount', function(count)
        adminLogsCount = count
    end)
end



local playerInfoCache = {}
local playerRequestTimers = {}
local requestCooldown = 10000 -- 10 secondes
local sortMode = "id"
local filterNearby = false
local showOffline = false
local offlinePlayers = {}
local lastOfflineRequest = 0
local offlineUpdateInterval = 10000 -- 10 secondes

local onlinePlayers = {}
local lastOnlineRequest = 0
local onlineUpdateInterval = 3000 -- 3 secondes

RegisterNetEvent('MannyAdmin:ReceiveOnlinePlayers')
AddEventHandler('MannyAdmin:ReceiveOnlinePlayers', function(players)
    onlinePlayers = players or {}
    lastOnlineRequest = GetGameTimer()
end)

RegisterNetEvent('MannyAdmin:ReceivePlayerInfo')
AddEventHandler('MannyAdmin:ReceivePlayerInfo', function(playerId, firstName, lastName, dateofbirth, sex, last_seen, created_at)
    playerInfoCache[playerId] = { firstName = firstName, lastName = lastName, dateofbirth = dateofbirth, sex = sex, last_seen = last_seen, created_at = created_at }
    playerRequestTimers[playerId] = GetGameTimer() -- Met à jour le timer pour éviter de refaire une requête trop vite
end)

RegisterNetEvent('MannyAdmin:ReceiveOfflinePlayers')
AddEventHandler('MannyAdmin:ReceiveOfflinePlayers', function(players)
    offlinePlayers = {}
    for _, player in ipairs(players) do
        local serverId = player.id:lower()
        offlinePlayers[serverId] = {
            id = serverId,
            firstName = player.firstName,
            lastName = player.lastName,
            steamName = player.steamName
        }
    end
    lastOfflineRequest = GetGameTimer()
end)


function requestPlayerInfoOnce(playerId)
    if not playerInfoCache[playerId] then
        local currentTime = GetGameTimer()
        if not playerRequestTimers[playerId] or (currentTime - playerRequestTimers[playerId] > requestCooldown) then
            playerRequestTimers[playerId] = currentTime
            TriggerServerEvent('MannyAdmin:RequestPlayerInfo', playerId)
        end
    end
end

local function toggleCharacterAvailability(state)
    local license = SelectedCharacter.identifier:match("char%d+:(.+)")
    local charslot = SelectedCharacter.identifier:match("char(%d+):")

    if state then
        TriggerServerEvent('MannyAdmin:EnableCharacter', license, charslot)
        ESX.ShowNotification('~w~Le personnage a bien été ~g~activé~w~.')
    else
        TriggerServerEvent('MannyAdmin:DisableCharacter', license, charslot)
        ESX.ShowNotification('~w~Le personnage a bien été ~r~désactivé~w~.')
    end

    SelectedCharacter.disabled = not state
    TriggerServerEvent('MannyAdmin:GetCharactersByLicense', license)
end

if not ConfigTenue then
    ConfigTenue = {}
    ConfigTenue.Interactions = { markers = {} }
end

local isMenuOpen = true

Citizen.CreateThread(function()
    while true do
        if IsControlJustPressed(1, 166) then
            if type(updatePlayerGroup) == 'function' then
                updatePlayerGroup()
            end
            ESX.TriggerServerCallback('admin:getPlayerRank', function(rank)
                playerRank = rank
                RageUI.Visible(MainMenu, true)
            end)
        end
        Citizen.Wait(0)
    end
end)


Citizen.CreateThread(function()
    while true do
        TriggerServerEvent('mailbox:getCount')
        TriggerServerEvent('MannyAdmin:GetPlayerLicense2', GetPlayerServerId(PlayerId()))
        Citizen.Wait(5000) -- Attendre 2 secondes
    end
end)


-- Fonction principale
Citizen.CreateThread(function()
    while true do
        local w = 100
        RageUI.IsVisible(MainMenu, function()


                RageUI.Button("~w~📋 Factures", nil, {}, true, {
                    onSelected = function()
                        RageUI.Visible(MainMenu, false)
                        Citizen.Wait(100)
                        TriggerEvent("xBilling:openMenu")
                    end
                })


                    local xPlayer = ESX.GetPlayerData()
                    local playerJob = xPlayer.job and xPlayer.job.name or "unemployed"
                    if playerJob ~= "unemployed" then
                        RageUI.Button("~w~📢 Annonces Entreprises", nil, {}, true, {
                            onSelected = function()
                                if ESX.GetPlayerData().job.name == 'unemployed' then
                                    ESX.ShowNotification("~r~❌ [ANTICHEAT] - Vous ne pouvez pas faire ceci ! #AFHEKJFF")
                                else
                                    RageUI.Visible(MainMenu, false)
                                    Citizen.Wait(1000)
                                    ExecuteCommand('notifs')
                                end
                            end
                        })
                    end

                RageUI.Button("~w~👥 Mon Groupe", nil, {}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('groupmenu')
                    end
                })

                RageUI.Button("~w~🐶 Mes Animaux", nil, {}, true, {
                    onSelected = function()
                        local entity, distance = exports["fb_animals"]:GetClosestOwnedAnimal(10.0)
                        if entity then
                            RageUI.CloseAll()
                            exports["fb_animals"]:OpenAnimalMenu()
                        else
                            ESX.ShowNotification("~r~Vous devez avoir un animal")
                        end
                    end
                })
                local xPlayer = ESX.GetPlayerData()
                local playerJob = xPlayer.job and xPlayer.job.name or "unemployed"

                if playerJob == "police" then
                    RageUI.Button("🚔 Police", nil, {}, true, {
                        onSelected = function()
                            local onDuty = (type(IsPublicServiceOnDuty) == 'function') and IsPublicServiceOnDuty() or false
                            if not onDuty then
                                ESX.ShowNotification("~r~Vous devez être en service")
                                return
                            end
                            RageUI.Visible(MainMenu, false)
                            Citizen.Wait(50)
                            policeMenu()
                        end
                    })
                end

                if playerJob == "ambulance" then
                    RageUI.Button("🧑🏽‍⚕️ Ambulance", nil, {}, true, {
                        onSelected = function()
                            local onDuty = (type(IsPublicServiceOnDuty) == 'function') and IsPublicServiceOnDuty() or false
                            if not onDuty then
                                ESX.ShowNotification("~r~Vous devez être en service")
                                return
                            end
                            RageUI.Visible(MainMenu, false)
                            Citizen.Wait(50)
                            ambulanceMenu()
                        end
                    })
                end

                if playerJob == "mechanic" then
                    RageUI.Button("🧑‍🔧 Mecano", nil, {}, true, {onSelected = function()
                        RageUI.Visible(MainMenu, false)
                        Citizen.Wait(50)
                        mechanicMenu()
                    end})
                end

                if playerJob == "taxi" then
                    RageUI.Button("🚕 Taxi", nil, {}, true, {onSelected = function()
                        RageUI.Visible(MainMenu, false)
                        Citizen.Wait(50)
                        taxiMenu()
                    end})
                end
                if playerJob == "burgershot" then
                    RageUI.Button("🍔 Burgershot", nil, {}, true, {onSelected = function()
                        RageUI.Visible(MainMenu, false)
                        Citizen.Wait(50)
                        burgershotMenu()
                    end})
                end
                if playerJob == "vigneron" then
                    RageUI.Button("🍷 Vigneron", nil, {}, true, {onSelected = function()
                        RageUI.Visible(MainMenu, false)
                        Citizen.Wait(50)
                        vigneMenu()
                    end})
                end
                if playerJob == "tabac" then
                    RageUI.Button("🚬 Tabac", nil, {}, true, {onSelected = function()
                        RageUI.Visible(MainMenu, false)
                        Citizen.Wait(50)
                        tabacMenu()
                    end})
                end
                if playerJob == "realestateagent" then
                    RageUI.Button("🏫 Agent Immo", nil, {}, true, {onSelected = function()
                        ExecuteCommand('builderproperty')
                        RageUI.CloseAll()
                    end})
                end
                if playerJob == "cardealer" then 
                    RageUI.Button("🚗 Concessionnaire", nil, {}, true, {
                        onSelected = function()
                            TriggerEvent('fb_ui:concessopenMenu')
                            RageUI.CloseAll()
                        end
                    })
                end
                if playerJob == "tattoo" then 
                    RageUI.Button("🖋️ TattooShop", nil, {}, true, {
                        onSelected = function()
                            TriggerEvent('fb_tattoo:openMenu')
                            RageUI.CloseAll()
                        end
                    })
                end
                RageUI.Button("~w~🏠 Propriétés", nil, {}, true, {
                    onSelected = function()
                        LoadMailboxes()
                    end
                }, PropertyMenu)
                
                RageUI.Button("🔡 Animations", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.Visible(MainMenu, false)
                        Citizen.Wait(100)
                        if type(openAnimationsMenuDirect) == "function" then
                            openAnimationsMenuDirect()
                        elseif emotes and type(menuEmotes) == "function" then
                            menuEmotes()
                        end
                    end
                })
                RageUI.Button('~w~💡 Props', nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        TriggerEvent('props:openMenu')
                    end
                })
    
                RageUI.Button("🔡 Options", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        if options then
                            options()
                        end
                    end
                })

                RageUI.Button("~w~👤 Mes personnages", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        TriggerServerEvent('esx_multicharacter:requestCharacters')
                    end
                }, MyCharactersSubMenu)
                
                local hasRank = (playerRank == '_dev' or (Config.AdminPerms and Config.AdminPerms[playerRank] ~= nil))
                local playerData = ESX.GetPlayerData()
                local playerGroup = playerData.group
                local isStaffGroup = (playerGroup == 'admin' or playerGroup == 'superadmin' or playerGroup == 'owner')
                
                if hasRank or isStaffGroup then
                    RageUI.Button("~w~🔨 Administration", nil, {RightLabel = "→→"}, true, {}, AdminMenu)
                end
                    
            end)

            -- Menu Administration
            RageUI.IsVisible(AdminMenu, function()
                if HasAdminPerm('Personnel') then
                    RageUI.Button("~w~🔨 Personnel", nil, {RightLabel = "→→"}, true, {}, PersonnelSubMenu)
                end
                if HasAdminPerm('Joueurs') then
                    RageUI.Button("~w~👥 Liste des Joueurs", nil, {RightLabel = "→→"}, true, {}, JoueursSubMenu)
                end
                if HasAdminPerm('Triches') then
                    RageUI.Button("~w~🔧 Option de triches", nil, {RightLabel = "→→"}, true, {}, TrichesSubMenu)
                end
                if HasAdminPerm('Reports') then
                    RageUI.Button("~w~📋 Reports", nil, {RightLabel = "→→"}, true, {}, ReportSubMenu)
                end
                if HasAdminPerm('Serveur') then
                    RageUI.Button("~w~🌍 Gestion du monde", nil, {RightLabel = "→→"}, true, {}, ServeurSubMenu)
                end
                if HasAdminPerm('Personnages') then
                    RageUI.Button("~w~🧑 Personnages", nil, {RightLabel = "→→"}, true, {}, CharactersSubMenu)
                end
                if HasAdminPerm('Proprietes') then  
                   -- RageUI.Button("~w~🏠 Propriétés", nil, {RightLabel = "→→"}, true, {}, PropertyAdminMenu)
                    RageUI.Button("~w~🏠 Proprietes", nil, {}, true, {
                        onSelected = function()
                            RageUI.CloseAll()
                            ExecuteCommand('builderproperty')
                        end
                    })
                end
                if HasAdminPerm('Groupes') then
                    RageUI.Button("~w~💼 Groupes", nil, {}, true, {
                        onSelected = function()
                            RageUI.CloseAll()
                            ExecuteCommand('grp')
                        end
                    })
                end
                if HasAdminPerm('Vehicules') then
                    RageUI.Button('~w~🚘 Véhicules', nil, {RightLabel = "→→"}, true, {}, VehicleSubMenu)
                end
                if HasAdminPerm('Inventaires') then
                    RageUI.Button("~w~👑 Inventaires", nil, {RightLabel = "→→"}, true, {}, InventairesSubMenu)
                end
                if HasAdminPerm('Telephone') then
                    RageUI.Button("~w~📱 Téléphone & Apps", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback('fb_f5:getAllPhoneNumbers', function(phones)
                                phoneNumbersList = phones
                                filterPhones()
                            end)
                        end
                    }, TelephoneSubMenu)
                end
                if HasAdminPerm('Actions') then
                    RageUI.Button("~w~🎌 Actions", nil, {RightLabel = "→→"}, true, {}, ActionsSubMenu)
                end
                if HasAdminPerm('Vetements') then
                    RageUI.Button("~w~👔 Gestion Vêtements", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            ESX.TriggerServerCallback('clotheshop:getAllOutfits', function(outfits)
                                clotheshopOutfits = outfits
                                filterOutfits()
                            end)
                        end
                    }, VetementSubMenu)
                end
                if HasAdminPerm('Economie') then
                    RageUI.Button("~w~💸 Gestion Économique", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            ExecuteCommand('adminSocietyCreator')
                            RageUI.CloseAll()
                        end
                    })
                end
                if HasAdminPerm('Persistance') then
                    RageUI.Button("~w~🏠 Persistance", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local playerPed = PlayerPedId()
                            if IsPedInAnyVehicle(playerPed, false) then
                                TriggerEvent('MannyAdmin:OpenVehicleMenu', GetVehiclePedIsIn(playerPed, false))
                            else
                                ESX.ShowNotification("~r~Vous devez Ãªtre dans un vÃ©hicule pour ouvrir ce menu.")
                            end
                        end
                    })
                end
                if playerRank == "_dev" then
                    RageUI.Button('~w~💻 Outils Dev', nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            updateAdminLogsCount()
                        end
                    }, DevToolsSubMenu)
                end
                
            end)

            -- Menu Vêtements
            RageUI.IsVisible(VetementSubMenu, function()
                RageUI.Button("Gestion Prix Composants", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback('clotheshop:getPrices', function(comp, acc)
                            componentPrices = comp
                            accessoryPrices = acc
                        end)
                    end
                }, VetementComponentPricesSubMenu)

                RageUI.Button("Gestion Prix Accessoires", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback('clotheshop:getPrices', function(comp, acc)
                            componentPrices = comp
                            accessoryPrices = acc
                        end)
                    end
                }, VetementAccessoryPricesSubMenu)

                RageUI.Separator("↓ Gestion Tenues ↓")

                RageUI.List("Rechercher par", clotheshopSearchList, clotheshopSearchIndex, nil, {}, true, {
                    onListChange = function(Index, Item)
                        clotheshopSearchIndex = Index
                    end
                })

                RageUI.Button("Entrer la recherche", nil, {RightLabel = clotheshopSearchInput}, true, {
                    onSelected = function()
                        local input = KeyboardInput("Recherche:", "", 50)
                        if input then
                            clotheshopSearchInput = input
                            filterOutfits()
                        end
                    end
                })

                RageUI.Button("🔄 Rafraîchir la liste", nil, {}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback('clotheshop:getAllOutfits', function(outfits)
                            clotheshopOutfits = outfits
                            filterOutfits()
                        end)
                    end
                })

                RageUI.Separator("↓ Résultats (" .. #clotheshopFilteredOutfits .. ") ↓")

                if #clotheshopFilteredOutfits == 0 then
                    RageUI.Separator("Aucune tenue trouvée")
                else
                    for i, outfit in ipairs(clotheshopFilteredOutfits) do
                        local label = string.format("%s - %s", outfit.playerName, outfit.name)
                        RageUI.Button(label, "License: " .. outfit.identifier, {RightLabel = "→→"}, true, {
                            onSelected = function()
                                selectedOutfit = outfit
                            end
                        }, VetementActionsSubMenu)
                    end
                end
            end)

            RageUI.IsVisible(VetementActionsSubMenu, function()
                if selectedOutfit then
                    RageUI.Separator("Tenue: " .. selectedOutfit.name)
                    RageUI.Separator("Joueur: " .. selectedOutfit.playerName)

                    RageUI.Button("👔 Prendre la tenue", nil, {}, true, {
                        onSelected = function()
                            TriggerEvent('clotheshop:applyOutfit', selectedOutfit.outfit_data)
                        end
                    })

                    RageUI.Button("🗑️ Supprimer la tenue", nil, {Color = {BackgroundColor = {255, 0, 0, 100}}}, true, {
                        onSelected = function()
                            TriggerServerEvent('clotheshop:deleteOutfitAdmin', selectedOutfit.id, selectedOutfit.source_type)
                            -- Remove from local list
                            for k, v in pairs(clotheshopOutfits) do
                                if v.id == selectedOutfit.id and v.source_type == selectedOutfit.source_type then
                                    table.remove(clotheshopOutfits, k)
                                    break
                                end
                            end
                            filterOutfits()
                            RageUI.GoBack()
                        end
                    })
                end
            end)

            RageUI.IsVisible(VetementComponentPricesSubMenu, function()
                RageUI.Separator("↓ Prix Composants ↓")
                if componentPrices then
                    for item, price in pairs(componentPrices) do
                        RageUI.Button(item, nil, {RightLabel = "~g~" .. price .. "$"}, true, {
                            onSelected = function()
                                local input = KeyboardInput("Nouveau prix:", "", 10)
                                if input and tonumber(input) then
                                    TriggerServerEvent('clotheshop:setPrice', 'component', item, tonumber(input))
                                    componentPrices[item] = tonumber(input)
                                else
                                    ESX.ShowNotification("Prix invalide")
                                end
                            end
                        })
                    end
                end
            end)

            RageUI.IsVisible(VetementAccessoryPricesSubMenu, function()
                RageUI.Separator("↓ Prix Accessoires ↓")
                if accessoryPrices then
                    for item, price in pairs(accessoryPrices) do
                        RageUI.Button(item, nil, {RightLabel = "~g~" .. price .. "$"}, true, {
                            onSelected = function()
                                local input = KeyboardInput("Nouveau prix:", "", 10)
                                if input and tonumber(input) then
                                    TriggerServerEvent('clotheshop:setPrice', 'accessory', item, tonumber(input))
                                    accessoryPrices[item] = tonumber(input)
                                else
                                    ESX.ShowNotification("Prix invalide")
                                end
                            end
                        })
                    end
                end
            end)

            RageUI.IsVisible(VetementComponentPricesSubMenu, function()
                RageUI.Separator("↓ Prix Composants ↓")
                if componentPrices then
                    for item, price in pairs(componentPrices) do
                        RageUI.Button(item, nil, {RightLabel = "~g~" .. price .. "$"}, true, {
                            onSelected = function()
                                local input = KeyboardInput("Nouveau prix:", "", 10)
                                if input and tonumber(input) then
                                    TriggerServerEvent('clotheshop:setPrice', 'component', item, tonumber(input))
                                    componentPrices[item] = tonumber(input)
                                else
                                    ESX.ShowNotification("Prix invalide")
                                end
                            end
                        })
                    end
                end
            end)

            RageUI.IsVisible(VetementAccessoryPricesSubMenu, function()
                RageUI.Separator("↓ Prix Accessoires ↓")
                if accessoryPrices then
                    for item, price in pairs(accessoryPrices) do
                        RageUI.Button(item, nil, {RightLabel = "~g~" .. price .. "$"}, true, {
                            onSelected = function()
                                local input = KeyboardInput("Nouveau prix:", "", 10)
                                if input and tonumber(input) then
                                    TriggerServerEvent('clotheshop:setPrice', 'accessory', item, tonumber(input))
                                    accessoryPrices[item] = tonumber(input)
                                else
                                    ESX.ShowNotification("Prix invalide")
                                end
                            end
                        })
                    end
                end
            end)

            RageUI.IsVisible(TelephoneSubMenu, function()
                if not phoneListFetched then
                    phoneListFetched = true
                    ESX.TriggerServerCallback('fb_f5menu:getAllPhones', function(phones)
                        phoneNumbersList = phones
                        filterPhones()
                    end)
                end

                RageUI.Button("🔄 Rafraîchir la liste", nil, {}, true, {
                    onSelected = function()
                        ESX.TriggerServerCallback('fb_f5menu:getAllPhones', function(phones)
                            phoneNumbersList = phones
                            filterPhones()
                        end)
                    end
                })

                RageUI.Button("Entrer la recherche", nil, {RightLabel = phoneSearchInput}, true, {
                    onSelected = function()
                        local input = KeyboardInput("Recherche:", "", 50)
                        if input then
                            phoneSearchInput = input
                            filterPhones()
                        end
                    end
                })

                RageUI.Separator("↓ Résultats (" .. #phoneFilteredList .. ") ↓")

                if #phoneFilteredList == 0 then
                    RageUI.Separator("Aucun numéro trouvé")
                else
                    for _, phone in ipairs(phoneFilteredList) do
                        local ownerName = (phone.firstname or "Inconnu") .. " " .. (phone.lastname or "")
                        local label = string.format("%s - %s", ownerName, phone.phone_number)
                        local rightLabel = "📱 Give"
                        
                        local description = "Propriétaire: " .. ownerName .. "\nNuméro: " .. phone.phone_number
                        if phone.pin then
                            description = description .. "\nCode PIN: " .. phone.pin
                        end

                        RageUI.Button(label, description, {RightLabel = rightLabel}, true, {
                            onSelected = function()
                                TriggerServerEvent('fb_f5menu:givePhone', phone.phone_number)
                            end
                        })
                    end
                end
            end)


            RageUI.IsVisible(ReportSubMenu, function()
                if reportsLastFetch == 0 then
                    RefreshReportsList(true)
                end

                RageUI.Button("~w~🔄 Rafraîchir la liste", nil, { RightLabel = "⟳" }, true, {
                    onSelected = function()
                        RefreshReportsList(true)
                    end
                })

                if not reportsList or #reportsList == 0 then
                    RageUI.Separator("~r~Aucun report.")
                else
                    for _, report in ipairs(reportsList) do
                        local leftLabel = string.format("%s [ID:%s] - %s",
                            tostring(report.playerName or "Inconnu"),
                            tostring(report.playerId or "?"),
                            tostring(report.reason or ""))
                        local right = report.taken and "~g~Pris" or "~y~Ouvert"
                        RageUI.Button(leftLabel, "Date: " .. tostring(report.date or "—"), { RightLabel = right }, true, {
                            onSelected = function()
                                showReportDetails(report)
                            end
                        })
                    end
                end
            end)

            RageUI.IsVisible(TrichesSubMenu, function()
                RageUI.Button("~w~🧑 Personnage", nil, {RightLabel = "→→"}, true, {}, PersonalOptionsSubMenu)
                RageUI.Button("~w~🚗 Voiture", nil, {RightLabel = "→→"}, true, {}, VehicleOptionsSubMenu)
            end)

            RageUI.IsVisible(VehicleCustomizationSubMenu, function()
                RageUI.Separator('Customiser son véhicule')

                RageUI.Separator('Etat')
                RageUI.Checkbox("Invincible", nil, vehicleInvincible, {}, {
                    onChecked = function() vehicleInvincible = true  applyVehicleCustomizationToggles() end,
                    onUnChecked = function() vehicleInvincible = false applyVehicleCustomizationToggles() end
                })

                RageUI.Checkbox("Dégât au moteur", "Désactiver les dégâts moteur", noEngineDamage, {}, {
                    onChecked = function() noEngineDamage = true  applyVehicleCustomizationToggles() end,
                    onUnChecked = function() noEngineDamage = false applyVehicleCustomizationToggles() end
                })

                RageUI.Checkbox("Dégât visuel", "Empêcher les dégâts visuels", noVisualDamage, {}, {
                    onChecked = function() noVisualDamage = true  applyVehicleCustomizationToggles() end,
                    onUnChecked = function() noVisualDamage = false applyVehicleCustomizationToggles() end
                })

                RageUI.Checkbox("Roues fortes", nil, strongWheels, {}, {
                    onChecked = function() strongWheels = true  applyVehicleCustomizationToggles() end,
                    onUnChecked = function() strongWheels = false applyVehicleCustomizationToggles() end
                })

                RageUI.Checkbox("Godmode de rampe", nil, rampGodmode, {}, {
                    onChecked = function() rampGodmode = true  applyVehicleCustomizationToggles() end,
                    onUnChecked = function() rampGodmode = false applyVehicleCustomizationToggles() end
                })

                RageUI.Checkbox("Réparer automatiquement", nil, autoRepair, {}, {
                    onChecked = function() autoRepair = true end,
                    onUnChecked = function() autoRepair = false end
                })

                RageUI.Checkbox("Garder le véhicule propre", nil, keepVehicleClean, {}, {
                    onChecked = function() keepVehicleClean = true end,
                    onUnChecked = function() keepVehicleClean = false end
                })

                RageUI.Separator('Utilitaire')
                RageUI.List("Multiplicateur de torque", multOptions, torqueIndex, "Set the engine torque multiplier.", {}, true, {
                    onListChange = function(Index, _)
                        torqueIndex = Index
                        local ped = PlayerPedId()
                        if not IsPedInAnyVehicle(ped, false) then
                            ESX.ShowNotification("~o~Montez dans un véhicule pour appliquer le multiplicateur.")
                            return
                        end
                        applyVehicleCustomizationToggles()
                    end
                })

                RageUI.List("Multiplicateur de puissance", multOptions, powerIndex, "Set the engine power multiplier.", {}, true, {
                    onListChange = function(Index, _)
                        powerIndex = Index
                        local ped = PlayerPedId()
                        if not IsPedInAnyVehicle(ped, false) then
                            ESX.ShowNotification("~o~Montez dans un véhicule pour appliquer le multiplicateur.")
                            return
                        end
                        applyVehicleCustomizationToggles()
                    end
                })

                RageUI.Checkbox("Désactiver la turbulence", nil, noTurbulence, {}, {
                    onChecked = function() noTurbulence = true  applyVehicleCustomizationToggles() end,
                    onUnChecked = function() noTurbulence = false applyVehicleCustomizationToggles() end
                })
            end)

            RageUI.IsVisible(VehicleOptionsSubMenu, function()
                RageUI.Separator("OPTIONS DE TRICHES")

                RageUI.Button("Faire apparaître une voiture", nil, {}, true, {}, VehicleSubMenu)

                RageUI.Checkbox("Mode drift admin", nil, driftMode, {}, {
                    onChecked = function()
                        driftMode = true
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            SetVehicleReduceGrip(veh, true)
                            if notify then notify("~g~Mode drift activé") end
                        else
                            if notify then notify("~r~Montez dans un véhicule.") end
                        end
                    end,
                    onUnChecked = function()
                        driftMode = false
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            SetVehicleReduceGrip(veh, false)
                            if notify then notify("~y~Mode drift désactivé") end
                        end
                    end
                })

                RageUI.Checkbox("Mode turbo admin", nil, turboMode, {}, {
                    onChecked = function()
                        turboMode = true
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            SetVehicleEnginePowerMultiplier(veh, 50.0)
                            SetVehicleEngineTorqueMultiplier(veh, 50.0)
                            if notify then notify("~g~Turbo activé") end
                        else
                            if notify then notify("~r~Montez dans un véhicule.") end
                        end
                    end,
                    onUnChecked = function()
                        turboMode = false
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            SetVehicleEnginePowerMultiplier(veh, 1.0)
                            SetVehicleEngineTorqueMultiplier(veh, 1.0)
                            if notify then notify("~y~Turbo désactivé") end
                        end
                    end
                })

                RageUI.Button("Retourner son véhicule", nil, {}, true, {
                    onSelected = function()
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            SetVehicleOnGroundProperly(veh)
                            SetEntityRotation(veh, 0.0, 0.0, GetEntityHeading(veh), 2, true)
                            if notify then notify("~g~Véhicule remis sur ses roues") end
                        else
                            if notify then notify("~r~Montez dans un véhicule.") end
                        end
                    end
                })

                RageUI.Button("Réparer son véhicule", nil, {}, true, {
                    onSelected = function()
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            local vehicleNetId = NetworkGetNetworkIdFromEntity(veh)
                            TriggerServerEvent('admin:repairVehicle', vehicleNetId)
                        else
                            if notify then notify("~r~Montez dans un véhicule.") end
                        end
                    end
                })

                RageUI.Button("Essence pleine", nil, {}, true, {
                    onSelected = function()
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            SetVehicleFuelLevel(veh, 100.0)
                            if notify then notify("~g~Réservoir rempli") end
                        else
                            if notify then notify("~r~Montez dans un véhicule.") end
                        end
                    end
                })
                RageUI.Button("Changer la plaque", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            local newPlate = nil

                            -- Essayer via l'export input si disponible
                            local ok, res = pcall(function()
                                return (exports and exports["input"] and exports["input"].ShowSync) and exports["input"]:ShowSync("Entrez la nouvelle plaque du véhicule", true, 8, "small_text") or nil
                            end)
                            if ok and res and res ~= "" then
                                newPlate = res
                            end

                            -- Fallback: clavier natif
                            if not newPlate or newPlate == "" then
                                AddTextEntry('FMMC_KEY_TIP1', 'Entrez la nouvelle plaque du véhicule')
                                DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', '', '', '', '', '', 8)
                                while UpdateOnscreenKeyboard() == 0 do Wait(0) end
                                local result = GetOnscreenKeyboardResult()
                                if result and result ~= '' then
                                    newPlate = result
                                end
                            end

                            if newPlate and newPlate ~= "" then
                                -- Nettoyer et limiter la plaque
                                newPlate = newPlate:gsub("%s+", ""):upper()
                                if #newPlate > 8 then newPlate = newPlate:sub(1, 8) end

                                ESX.ShowNotification("~w~Nouvelle plaque ~g~enregistrée : " .. newPlate)
                                local vehicleNetId = NetworkGetNetworkIdFromEntity(veh)
                                TriggerServerEvent('MannyAdmin:ChangeVehiclePlate', vehicleNetId, newPlate)
                            else
                                ESX.ShowNotification("~r~Plaque invalide.")
                            end
                        else
                            if notify then notify("~r~Montez dans un véhicule.") end
                        end
                    end
                })

                RageUI.Checkbox("Freeze son véhicule", nil, vehicleFrozen, {}, {
                    onChecked = function()
                        vehicleFrozen = true
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            FreezeEntityPosition(veh, true)
                            if notify then notify("~y~Véhicule gelé") end
                        else
                            if notify then notify("~r~Montez dans un véhicule.") end
                        end
                    end,
                    onUnChecked = function()
                        vehicleFrozen = false
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            FreezeEntityPosition(veh, false)
                            if notify then notify("~y~Véhicule dégelé") end
                        end
                    end
                })

                RageUI.Button("Supprimer son véhicule (temporaire)", nil, {}, true, {
                    onSelected = function()
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            exports['fb_ui']:displayPrompt("Véhicule", "Supprimer votre véhicule ?", false, {
                                {
                                    text = 'Confirmer',
                                    style = { color = 'green', active = true, icon = 'confirm' },
                                    cb = function()
                                        SetEntityAsMissionEntity(veh, true, true)
                                        DeleteVehicle(veh)
                                        if DoesEntityExist(veh) then DeleteEntity(veh) end
                                        if notify then notify("~r~Véhicule supprimé") end
                                    end
                                },
                                {
                                    text = 'Annuler',
                                    style = { color = 'red', active = true, icon = 'cancel' },
                                    cb = function() end
                                }
                            })
                        else
                            if notify then notify("~r~Montez dans un véhicule.") end
                        end
                    end
                })

                RageUI.Button("Customisation de véhicule", nil, {RightLabel = ">>>"}, true, {}, VehicleCustomizationSubMenu)

                RageUI.Button("Modification du handling", nil, {}, true, {
                    onSelected = function()
                        local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                        if veh and veh ~= 0 then
                            AddTextEntry('FMMC_KEY_TIP1', 'Multiplicateur de puissance (1.0 - 50.0)')
                            DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP1', '', '5.0', '', '', '', 10)
                            while UpdateOnscreenKeyboard() == 0 do Wait(0) end
                            local result = GetOnscreenKeyboardResult()
                            if result then
                                local mult = tonumber(result)
                                if mult and mult >= 1.0 and mult <= 50.0 then
                                    SetVehicleEnginePowerMultiplier(veh, mult)
                                    SetVehicleEngineTorqueMultiplier(veh, mult)
                                    if notify then notify("~g~Puissance x" .. tostring(mult)) end
                                else
                                    if notify then notify("~r~Valeur invalide (1.0 - 50.0)") end
                                end
                            end
                        else
                            if notify then notify("~r~Montez dans un véhicule.") end
                        end
                    end
                })

                RageUI.Separator()
                RageUI.Button("Gestion des coffres", nil, {RightLabel = ">>>"}, true, {
                    onSelected = function()
                        chestManagementMenu()
                    end
                })
            end)
            RageUI.IsVisible(PersonalOptionsSubMenu, function()
                RageUI.Separator(' ~b~Options Personnelles')

                RageUI.Checkbox("~w~👻 NoClip", nil, noclipActive, {}, {
                    onChecked = function()
                        if IsPedInAnyVehicle(PlayerPedId(), false) then
                            noclipEntity = GetVehiclePedIsIn(PlayerPedId(), false)
                        else
                            noclipEntity = PlayerPedId()
                        end
                        noclipActive = true
                        FreezeEntityPosition(noclipEntity, true)
                        SetEntityInvincible(noclipEntity, true)
                        SetVehicleRadioEnabled(noclipEntity, false)
                        SetEntityVisible(noclipEntity, false, false)
                        SetEntityAlpha(noclipEntity, 128, false)
                        SetLocalPlayerVisibleLocally(noclipEntity, true)
                        SetEntityCollision(noclipEntity, false, true)
                        ESX.ShowNotification("~g~Noclip activé")
                    end,
                    onUnChecked = function()
                        local ent = noclipEntity or PlayerPedId()
                        noclipActive = false
                        SetEntityVisible(ent, true, false)
                        ResetEntityAlpha(ent)
                        SetEntityCollision(ent, true, true)
                        FreezeEntityPosition(ent, false)
                        SetEntityInvincible(ent, false)
                        ESX.ShowNotification("~r~Noclip désactivé")
                    end
                })

                RageUI.Checkbox("~w~📍 Afficher les blips des joueurs", nil, showBlips, {}, {
                    onChecked = function()
                        showBlips = true
                        TriggerEvent('admin:togglePlayerBlips', true)
                        ESX.ShowNotification("~g~Blips des joueurs affichés")
                    end,
                    onUnChecked = function()
                        showBlips = false
                        TriggerEvent('admin:togglePlayerBlips', false)
                        ESX.ShowNotification("~r~Blips des joueurs cachés")
                    end
                })

                RageUI.Checkbox("~w~📝 Afficher les noms des joueurs", nil, showPlayerNames, {}, {
                    onChecked = function()
                        showPlayerNames = true
                        TriggerEvent('admin:togglePlayerNames', true)
                        ESX.ShowNotification("~g~Noms des joueurs affichés")
                    end,
                    onUnChecked = function()
                        showPlayerNames = false
                        TriggerEvent('admin:togglePlayerNames', false)
                        ESX.ShowNotification("~r~Noms des joueurs cachés")
                    end
                })

                RageUI.Button("~w~🟢 Se Heal", nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand('heal me')
                    end
                })

                RageUI.Checkbox("~w~👻 Se rendre invisible", nil, isPlayerInvisible, {}, {
                    onChecked = function()
                        isPlayerInvisible = true
                        local ped = PlayerPedId()
                        SetEntityVisible(ped, false, false)
                        SetLocalPlayerVisibleLocally(ped, true)
                        SetEntityAlpha(ped, 128, false)
                        ESX.ShowNotification("~g~Invisibilité activée")
                    end,
                    onUnChecked = function()
                        isPlayerInvisible = false
                        local ped = PlayerPedId()
                        SetEntityVisible(ped, true, false)
                        ResetEntityAlpha(ped)
                        ESX.ShowNotification("~r~Invisibilité désactivée")
                    end
                })

                RageUI.Button("~w~💥 Explosion Aléatoire", nil, {}, true, {
                    onSelected = function()
                        local x, y, z = table.unpack(GetEntityCoords(PlayerPedId()))
                        local randomRadius = math.random(10, 50)
                        AddExplosion(x + randomRadius, y + randomRadius, z, 2, 10.0, true, false, 1.0)
                    end
                })


                RageUI.Button("~w~📍 Téléportation Aléatoire", nil, {}, true, {
                    onSelected = function()
                        local players = GetActivePlayers()
                        if not players or #players <= 1 then
                            ESX.ShowNotification("~r~Aucun autre joueur en ligne.")
                            return
                        end
                        local selfId = PlayerId()
                        local candidates = {}
                        for _, p in ipairs(players) do
                            if p ~= selfId then table.insert(candidates, p) end
                        end
                        if #candidates == 0 then
                            ESX.ShowNotification("~r~Aucun autre joueur en ligne.")
                            return
                        end
                        local target = candidates[math.random(1, #candidates)]
                        local ped = GetPlayerPed(target)
                        if ped and DoesEntityExist(ped) then
                            local coords = GetEntityCoords(ped)
                            SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z, false, false, false, false)
                            ESX.ShowNotification(("~g~Téléporté vers le joueur [ID %d]."):format(GetPlayerServerId(target)))
                        else
                            ESX.ShowNotification("~r~Cible invalide.")
                        end
                    end
                })

            end)

            RageUI.IsVisible(DevToolsSubMenu, function()


                RageUI.Separator(' ')

                RageUI.Button("~w~📦 Coffre Dev", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        local OuvertureCoffreDev = exports.ox_inventory:openInventory('stash', 'coffre-dev')
                        if not OuvertureCoffreDev then
                            TriggerServerEvent('dev:createStash')
                            Wait(100)
                            exports.ox_inventory:openInventory('stash', 'coffre-dev')
                        end
                    end
                })

                RageUI.Button("~w~💡 Duplicateur d'item", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        local NombreDuplications = exports["input"]:ShowSync("Nombre d'exemplaires", true, 20, "small_text")
                        if NombreDuplications and NombreDuplications ~= "" then
                            TriggerServerEvent('manny:DuplicateItem', GetPlayerServerId(PlayerId()), NombreDuplications)
                        end
                    end
                })

                RageUI.Button("ℹ️ Informations", nil, {RightLabel = "→→"}, true, {}, DevToolsSubMenuInfos)

            end)

            RageUI.IsVisible(DevToolsSubMenuInfos, function()

                RageUI.Separator('⚙️ Logs ')

                RageUI.Button("🗂️ Nombre de logs", nil, {RightLabel = tostring(adminLogsCount)}, true, {
                    onSelected = function()
                        ESX.ShowNotification("Il y'a actuellement " .. adminLogsCount .. " logs dans la base de données.")
                    end
                })

                
            end)

            

            RageUI.IsVisible(PersonnelSubMenu, function()

                RageUI.Checkbox("~w~Afficher les coordonnées", nil, showCoords, {}, {
                    onChecked = function()
                        showCoords = true
                        ESX.ShowNotification("~g~Coordonnées affichés")
                    end,
                    onUnChecked = function()
                        showCoords = false
                        ESX.ShowNotification("~r~Coordonnées cachés")
                    end
                })

                RageUI.Checkbox("~w~Afficher les blips", nil, showBlips, {}, {
                    onChecked = function()
                        showBlips = true
                        TriggerEvent('admin:togglePlayerBlips', true)
                        ESX.ShowNotification("~g~Blips des joueurs affichés")
                    end,
                    onUnChecked = function()
                        showBlips = false
                        TriggerEvent('admin:togglePlayerBlips', false)
                        ESX.ShowNotification("~r~Blips des joueurs cachés")
                    end
                })

                RageUI.Checkbox("~w~Activer les infos markers", nil, showMarkers, {}, {
                    onChecked = function()
                        showMarkers = true
                        ESX.ShowNotification("~g~Markers activés")
                    end,
                    onUnChecked = function()
                        showMarkers = false
                        ESX.ShowNotification("~r~Markers désactivés")
                    end
                })
                

                RageUI.Separator(' ')
            
                RageUI.Checkbox("~w~Activer Fast Run", nil, fastRun, {}, {
                    onChecked = function()
                        fastRun = true
                        SetRunSprintMultiplierForPlayer(PlayerId(), 1.49)
                        ESX.ShowNotification("~g~Fast Run activé")
                    end,
                    onUnChecked = function()
                        fastRun = false
                        SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
                        ESX.ShowNotification("~r~Fast Run désactivé")
                    end
                })

                RageUI.Checkbox("~w~Activer Fast Swim", nil, fastSwim, {}, {
                    onChecked = function()
                        fastSwim = true
                        SetSwimMultiplierForPlayer(PlayerId(), 1.49)
                        ESX.ShowNotification("~g~Fast Swim activé")
                    end,
                    onUnChecked = function()
                        fastSwim = false
                        SetSwimMultiplierForPlayer(PlayerId(), 1.0)
                        ESX.ShowNotification("~r~Fast Swim désactivé")
                    end
                })

                RageUI.Checkbox("~w~Activer le GodMod", nil, godMod, {}, {
                    onChecked = function()
                        godMod = true
                        SetEntityInvincible(PlayerPedId(), true) -- Rend le joueur invincible
                        SetPedCanRagdoll(PlayerPedId(), false) -- Empêche le ragdoll
                        SetEntityProofs(PlayerPedId(), true, true, true, true, true, true, true, true) -- Désactive tous les types de dégâts
                        ESX.ShowNotification("~g~GodMod activé")
                    end,
                    onUnChecked = function()
                        godMod = false
                        SetEntityInvincible(PlayerPedId(), false) -- Désactive l'invincibilité
                        SetPedCanRagdoll(PlayerPedId(), true) -- Réactive le ragdoll
                        SetEntityProofs(PlayerPedId(), false, false, false, false, false, false, false, false) -- Réactive tous les types de dégâts
                        ESX.ShowNotification("~r~GodMod désactivé")
                    end
                })                
    

                RageUI.Checkbox("~w~Activer No Stamina", nil, noStamina, {}, {
                    onChecked = function()
                        noStamina = true
                        ResetPlayerStamina(PlayerId())
                        ESX.ShowNotification("~g~No Stamina activé")
                    end,
                    onUnChecked = function()
                        noStamina = false
                        ESX.ShowNotification("~r~No Stamina désactivé")
                    end
                })

                RageUI.Checkbox("~w~Activer Super Jump", nil, superJump, {}, {
                    onChecked = function()
                        superJump = true
                        SetSuperJumpThisFrame(PlayerId())
                        ESX.ShowNotification("~g~Super Jump activé")
                    end,
                    onUnChecked = function()
                        superJump = false
                        ESX.ShowNotification("~r~Super Jump désactivé")
                    end
                })

                RageUI.Checkbox("~w~Désactiver l'anti bunnyhop", nil, not antiBunnyHop, {}, {
                    onChecked = function()
                        antiBunnyHop = false
                        TriggerEvent('admin:toggleAntiBunnyHop', false)
                        ESX.ShowNotification("~r~Anti bunnyhop désactivé")
                    end,
                    onUnChecked = function()
                        antiBunnyHop = true
                        TriggerEvent('admin:toggleAntiBunnyHop', true)
                        ESX.ShowNotification("~g~Anti bunnyhop activé")
                    end
                })
            end)
            
            RageUI.IsVisible(JoueursSubMenu, function()
                RageUI.List("Trier par", {"ID", "Nom RP"}, sortMode == "id" and 1 or 2, nil, {}, true, {
                    onListChange = function(index)
                        sortMode = (index == 1) and "id" or "name"
                    end
                })
            
                RageUI.Checkbox("Restreindre à ma zone (20m)", nil, filterNearby, {}, {
                    onChecked = function()
                        filterNearby = true
                    end,
                    onUnChecked = function()
                        filterNearby = false
                    end
                })
            
                RageUI.List("Afficher", {"Joueurs en ligne", "Joueurs hors ligne"}, showOffline and 2 or 1, nil, {}, true, {
                    onListChange = function(index)
                        showOffline = (index == 2)
                        if showOffline and (GetGameTimer() - lastOfflineRequest > offlineUpdateInterval) then
                            TriggerServerEvent('MannyAdmin:RequestOfflinePlayers')
                        end
                    end
                })
            
                RageUI.Separator(' ')
            
                if not showOffline and (GetGameTimer() - lastOnlineRequest > onlineUpdateInterval) then
                    TriggerServerEvent('MannyAdmin:RequestOnlinePlayers')
                end

                local players = showOffline and offlinePlayers or onlinePlayers
                local playerList = {}

                for _, player in pairs(players) do
                    local serverId, steamName, firstName, lastName, displayName, description, isOnline

                    if showOffline then
                        serverId = player.id
                        steamName = player.steamName or "Inconnu"
                        firstName = player.firstName or "Prénom"
                        lastName = player.lastName or "Nom"
                        displayName = string.format("%s %s", firstName, lastName)
                        description = string.format("Identifiant : %s", serverId)
                        isOnline = false
                    else
                        serverId = player.id
                        steamName = player.name or "Inconnu"
                        firstName = playerInfoCache[serverId] and playerInfoCache[serverId].firstName or "Prénom"
                        lastName = playerInfoCache[serverId] and playerInfoCache[serverId].lastName or "Nom"
                        displayName = string.format("[%s] %s %s - %s", serverId, firstName, lastName, steamName)
                        description = nil
                        isOnline = true
                    end

                    if not filterNearby or isOnline == false then
                        local role = (not showOffline) and (player.group or "user") or nil
                        local priority = 4
                        local colorCode = ""
                        if role == "owner" then
                            priority = 1; colorCode = "~b~"  -- Bleu
                        elseif role == "superadmin" then
                            priority = 2; colorCode = "~r~"  -- Rouge
                        elseif role == "admin" then
                            priority = 3; colorCode = "~y~"  -- Jaune
                        end

                        local labelColored = (colorCode ~= "") and (colorCode .. displayName .. "~s~") or displayName

                        table.insert(playerList, {
                            id = serverId,
                            name = displayName,    
                            label = displayName,    
                            labelColored = labelColored,
                            desc = description,
                            online = isOnline,
                            priority = priority
                        })
                    end

                    if isOnline then
                        requestPlayerInfoOnce(serverId)
                    end
                end
            
                table.sort(playerList, function(a, b)
                    if a.priority ~= b.priority then
                        return a.priority < b.priority
                    end
                    if sortMode == "id" then
                        return a.id < b.id
                    else
                        return a.name < b.name
                    end
                end)
            
                for _, playerData in ipairs(playerList) do
                    RageUI.Button(playerData.labelColored or playerData.label, playerData.desc, {}, true, {
                        onSelected = function()
                            if playerData.online then
                                openPlayerInteractionMenu(playerData)
                            else
                                openOfflinePlayerInteractionMenu(playerData)
                            end
                        end
                    })
                end
            end)
            
        RageUI.IsVisible(ServeurSubMenu, function()

            RageUI.Separator('🌧️ - Météo')

            RageUI.Button("~w~Gérer la météo", nil, {}, true, {
                onSelected = function()
                    RageUI.CloseAll()
                    ExecuteCommand('easytimes')
                end
            })

            RageUI.Separator('📢 - Chat')

            RageUI.Button("~w~Faire une annonce", nil, {}, true, {
                onSelected = function()
                    local message = exports["input"]:ShowSync("Annonce", true, 100, "small_text")
                    if message then
                        TriggerServerEvent('admin:announce', message)
                        ESX.ShowNotification("Annonce envoyée : " .. message)
                    end
                end
            })

            RageUI.Button("~w~Clear le chat", nil, {}, true, {
                onSelected = function()
                    TriggerEvent("chat:clear", -1)
                    Citizen.Wait(500)
                    TriggerServerEvent('admin:announceClear')
                end
            })

            RageUI.Button("~w~Panneau Vinewood", nil, {}, true, {
                onSelected = function()
                    ExecuteCommand('vinewood')
                    RageUI.CloseAll()
                    Citizen.Wait(500)
                end
            })
            RageUI.Separator('          📢 - Gestion joueurs')

            RageUI.Button("~r~⚠️ TP tout le serveur", nil, {}, true, {
                onSelected = function()
                    exports['fb_ui']:displayPrompt('TP Tout le serveur', 'Voulez-vous vraiment TP tout le serveur ici ?', false, {
                        {
                            text = "Annuler le BringALL",
                            style = { color = "red", active = true, icon = "cancel" },
                            cb = function()
                                ESX.ShowNotification("~p~TP de tous les joueurs annulé !")
                            end
                        },
                        {
                            text = "Confirmer le bringALL",
                            style = { color = "green", active = true, icon = "confirm" },
                            cb = function()
                                TriggerServerEvent('MannyAdmin:BringAll')
                                ESX.ShowNotification("Tous les joueurs ont été téléportés !")
                            end
                        }
                    })
                end
            })

            RageUI.Button("~r~Faire crasher tous les joueurs", nil, {}, true, {
                onSelected = function()
                    TriggerServerEvent("server:crashAll")
                    ESX.ShowNotification("💥 Tous les joueurs ont été crashés.")
                end
            })

            RageUI.Button("~w~Wipe tous les véhicules des joueurs", nil, {}, true, {
                onSelected = function()
                    TriggerServerEvent("server:wipeVehicles")
                    ESX.ShowNotification("🚗 Tous les véhicules des joueurs ont été supprimés.")
                end
            })

            RageUI.Button("~w~Déclencher un séisme", nil, {}, true, {
                onSelected = function()
                    ExecuteCommand('eq')
                end
            })

        end)





RageUI.IsVisible(InventairesSubMenu, function()

    RageUI.Button('~w~Give un item', nil, {RightLabel = "→→"}, true, {
        onSelected = function()
    
            local pattern = exports["input"]:ShowSync("Nom de l'item", true, 30, "small_text")
            if not pattern or pattern:len() == 0 then
                ESX.ShowNotification("~r~Vous devez entrer un nom pour rechercher.")
                return
            end
    
            RageUI.CloseAll()
            TriggerServerEvent("inventory:searchItems", pattern)
        end
    })
    RageUI.Button('~w~Tout les items', nil, {RightLabel = "→→"}, true, {
        onSelected = function()
            ExecuteCommand('creativechest')    
            RageUI.CloseAll()
        end
    })


    RageUI.Separator(' ')

    RageUI.Button('~w~Ouvrir un inventaire spécial', nil, {RightLabel = "→→"}, true, {}, OpenInventoryMenu)

    RageUI.Separator(' ')

    RageUI.Button('~w~Clear toutes les poubelles', nil, {RightLabel = "→→"}, true, {
        onSelected = function()
            exports['fb_ui']:displayPrompt('Confirmation', "Voulez-vous vraiment vider TOUTES les poubelles ?", false, {
                {
                    text = "Je suis plus sûr",
                    style = { color = "red", active = true, icon = "cancel" },
                    cb = function()
                        ESX.ShowNotification("~w~Intéraction ~r~annulée ~w~avec succès !")
                    end
                },
                {
                    text = "Je suis sûr (dev only)",
                    style = { color = "green", active = true, icon = "confirm" },
                    cb = function()
                        TriggerServerEvent('MannyAdmin:ClearPoubelles')
                    end
                }
            })
        end
    })

end)


function createNewChest()
    local name = exports["input"]:ShowSync("Nom du coffre :", "Nouveau Coffre")
    if not name or name == "" then
        ESX.ShowNotification("~r~Nom invalide.")
        return
    end

    local job = exports["input"]:ShowSync("Job (laisser vide pour aucun) :", "")
    if job == "" then job = nil end

    local weightInput = exports["input"]:ShowSync("Poids (en kg) :", "100")
    local weight = tonumber(weightInput) * 1000 -- Convert to grams for ox_inventory if needed, but usually ox uses grams. Wait, let's assume input is KG and convert to grams.
    if not weight or weight <= 0 then
        ESX.ShowNotification("~r~Poids invalide. Utilisation de la valeur par défaut (100kg).")
        weight = 100000
    end

    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)

    TriggerServerEvent("server:createChest", name, job, coords, weight)
    ESX.ShowNotification("~g~Coffre créé avec succès.")
    
    Citizen.Wait(500)
    loadChests()
end

function chestManagementMenu()
    currentMenu = "chestManagementMenu"

    ESX.TriggerServerCallback('server:getAllChests', function(serverChests)
        chests = serverChests

        RageUI.Visible(mainmenu_chests, true)

        Citizen.CreateThread(function()
            while currentMenu == "chestManagementMenu" and RageUI.Visible(mainmenu_chests) do
                Citizen.Wait(0)

                RageUI.IsVisible(mainmenu_chests, function()

                    RageUI.Button("🆕 Créer un coffre", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            createNewChest()
                        end
                    })

                    for _, chest in ipairs(chests) do
                        RageUI.Button("📦 " .. chest.name, string.format("Position: (%.2f, %.2f, %.2f)", chest.coords.x, chest.coords.y, chest.coords.z), {
                            RightLabel = string.format("ID:%d | Job:%s | Slots:%d | Poids:%d", chest.id, chest.job or "Aucun", chest.slots or 0, chest.weight or 0)
                        }, true, {
                            onSelected = function()
                                manageChestMenu(chest)
                            end 
                        })
                    end

            end)
            end
        end)
    end)
end

function manageChestMenu(chest)
    currentMenu = "manageChestMenu"

    RageUI.Visible(mainmenu_manageChest, true)

    Citizen.CreateThread(function()
        while currentMenu == "manageChestMenu" and RageUI.Visible(mainmenu_manageChest) do
            Citizen.Wait(0)

            RageUI.IsVisible(mainmenu_manageChest, function()

                RageUI.Button("📝 Modifier le nom", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        local newName = exports["input"]:ShowSync("Entrez le nouveau nom :", chest.name)
                        if newName and newName ~= "" then
                            TriggerServerEvent("server:updateChestName", chest.id, newName)
                            chest.name = newName
                            ESX.ShowNotification("~g~Nom mis à jour.")
                            loadChests()
                        else
                            ESX.ShowNotification("~r~Nom invalide.")
                        end
                    end
                })

                RageUI.Button("⚙️ Modifier le job", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        local newJob = exports["input"]:ShowSync("Entrez le nouveau job (laisser vide pour aucun) :", chest.job or "")
                        TriggerServerEvent("server:updateChestJob", chest.id, newJob)
                        chest.job = newJob
                        ESX.ShowNotification("~g~Job mis à jour.")
                        loadChests()
                    end
                })

                RageUI.Button("🌍 Se téléporter au coffre", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        previousPosition = GetEntityCoords(PlayerPedId())
                        SetEntityCoords(PlayerPedId(), chest.coords.x, chest.coords.y, chest.coords.z)
                        ESX.ShowNotification(string.format("~g~Téléporté au coffre '%s'.", chest.name))
                    end
                })

                RageUI.Button("↩️ Retourner à la position précédente", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        if previousPosition then
                            SetEntityCoords(PlayerPedId(), previousPosition.x, previousPosition.y, previousPosition.z)
                            ESX.ShowNotification("~g~Retour à votre position précédente.")
                        else
                            ESX.ShowNotification("~r~Aucune position précédente enregistrée.")
                        end
                    end
                })

                RageUI.Separator(string.format("ID: %d | Job: %s", chest.id, chest.job or "Aucun"))
                RageUI.Separator(string.format("Position: (%.2f, %.2f, %.2f)", chest.coords.x, chest.coords.y, chest.coords.z))
                RageUI.Separator(string.format("Slots: %d | Poids: %d", chest.slots or 0, chest.weight or 0))

                RageUI.Button("🔓 Ouvrir le coffre", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        TriggerServerEvent("server:viewChestContents", chest.id)
                    end
                })

                RageUI.Button("🔧 Modifier la taille (slots/poids)", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        local newSlotsStr = exports["input"]:ShowSync("Nouveaux slots :", tostring(chest.slots or 50))
                        local newWeightStr = exports["input"]:ShowSync("Nouveau poids (en kg) :", tostring((chest.weight or 100000) / 1000))
                        local newSlots = tonumber(newSlotsStr)
                        local newWeightKg = tonumber(newWeightStr)
                        
                        if newSlots and newWeightKg then
                            local newWeight = newWeightKg * 1000
                            TriggerServerEvent("server:updateChestSize", chest.id, newSlots, newWeight)
                            chest.slots = newSlots
                            chest.weight = newWeight
                            ESX.ShowNotification("~g~Taille mise à jour (slots/poids).")
                            loadChests()
                        else
                            ESX.ShowNotification("~r~Valeurs invalides.")
                        end
                    end
                })

                RageUI.Button("🗑️ Supprimer le coffre", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        local playerId = GetPlayerServerId(PlayerId())
                        exports['fb_ui']:displayPrompt("Supprimer le coffre", "Voulez-vous supprimer ce coffre ?", false, {
                        {
                            text = "Supprimer le Coffre",
                            style = { color = "green", active = true, icon = "confirm" },
                            cb = function()
                                TriggerServerEvent("server:deleteChest", chest.id)
                                loadChests()
                                chestManagementMenu()
                                ESX.ShowNotification("~g~Coffre supprimé.")
                            end
                        },
                        {
                            text = "Ne pas Supprimer",
                            style = { color = "red", active = true, icon = "cancel" },
                            cb = function()
                                ESX.ShowNotification("Coffre ~r~non supprimé~w~ !")
                            end
                        },
                    })
                    end
                })

            end)
        end
    end)
end

            RageUI.IsVisible(PropertyMenu, function()

                -- Charger les boîtes aux lettres à l'ouverture du menu
                LoadMailboxes()

                -- Bouton pour ajouter une boîte aux lettres
                RageUI.Button('~w~ Ajouter une boite aux lettres', "Vous avez actuellement "..#mailboxes.." boîte(s) aux lettres", {RightLabel = "📬"}, true, {
                    onSelected = function()
                        local playerPed = PlayerPedId()
                        local playerCoords = GetEntityCoords(playerPed)
                        local playerHeading = GetEntityHeading(playerPed)
                
                        local forwardVector = GetEntityForwardVector(playerPed)
                        local mailboxCoords = playerCoords + (forwardVector * 1.0)
                
                        TriggerServerEvent('mailbox:addMailBox', mailboxCoords.x, mailboxCoords.y, mailboxCoords.z, playerHeading)
                    end
                })

                -- Séparateur uniquement si le joueur a des boîtes
                if #mailboxes > 0 then
                    RageUI.Separator("↓ ~y~Vos boîtes aux lettres~s~ ↓")
                    
                    -- Affichage de chaque boîte
                    for _, mailbox in pairs(mailboxes) do
                        local coordsText = string.format("📌 X: %.1f | Y: %.1f | Z: %.1f", mailbox.coordsX, mailbox.coordsY, mailbox.coordsZ)

                        
                        RageUI.Button("📬 Boîte aux lettres n°"..mailbox.id, coordsText, {RightLabel = '🏠'}, true, {
                            onSelected = function()
                                selectedMailbox = mailbox -- Stocker la boîte sélectionnée pour le sous-menu
                            end
                        }, MailboxDetailsMenu)
                    end
                else
                    RageUI.Separator("                  ~r~Pas de boîte aux lettres.")
                end

            end)

            RageUI.IsVisible(MailboxDetailsMenu, function()
                if selectedMailbox then
                    -- Récupérer le nom de la rue
                    local streetHash = GetStreetNameAtCoord(selectedMailbox.coordsX, selectedMailbox.coordsY, selectedMailbox.coordsZ)
                    local streetName = GetStreetNameFromHashKey(streetHash)

                    -- Affichage des détails sous forme de boutons avec descriptions
                    RageUI.Button("📬 ID de la boîte", nil, {RightLabel = selectedMailbox.id, Desc = "Identifiant unique de la boîte."}, true, {})

                    RageUI.Button("📌 Position", nil, {
                        RightLabel = string.format("X: %.1f | Y: %.1f | Z: %.1f", selectedMailbox.coordsX, selectedMailbox.coordsY, selectedMailbox.coordsZ),
                        Desc = string.format("Coordonnées exactes:\nX: %.2f\nY: %.2f\nZ: %.2f", selectedMailbox.coordsX, selectedMailbox.coordsY, selectedMailbox.coordsZ)
                    }, true, {})

                    RageUI.Button("🏙 Rue", nil, {RightLabel = streetName ~= "" and streetName or "Inconnue", Desc = "Nom de la rue où se trouve la boîte."}, true, {})

                    RageUI.Button("📅 Créée le", nil, {RightLabel = selectedMailbox.created_at, Desc = "Date de création de la boîte."}, true, {})

                    RageUI.Button("📍 Mettre un point GPS", nil, {RightLabel = "📌", Desc = "Placer un marqueur sur la boîte."}, true, {
                        onSelected = function()
                            SetNewWaypoint(selectedMailbox.coordsX, selectedMailbox.coordsY)
                            ESX.ShowNotification("📍 Vous avez mis un point sur votre boîte aux lettres.")
                        end
                    })
                end
            end)
        

            RageUI.IsVisible(typeMenu, function()
                for i, type in ipairs(cardTypes) do
                    RageUI.Button(type.Name, nil, {}, true, {
                        onSelected = function()
                            selectedItem = type.Item
                            ESX.ShowNotification('~w~Type de carte sélectionné : ~g~' .. type.Name)
                            TypeCarteGive = type.Item
                        end
                    })
                end
            end)

            RageUI.IsVisible(InventairesSubMenuCraftsList, function()
                RageUI.Separator("~y~Marker ID: " .. selectedMarker.id)

                if #markerCrafts > 0 then
                    for _, craft in ipairs(markerCrafts) do
                        RageUI.Button(craft.recipe_name or 'N/A' .. " (x" .. (craft.output_quantity or 1) .. ")", "Retirer ce craft du marker", {RightLabel = "❌"}, true, {
                            onSelected = function()
                                TriggerServerEvent('crafting:removeCraftFromMarker', selectedMarker.id, craft.id)
                                ESX.ShowNotification("~r~Craft retiré du marker.")
                                ESX.TriggerServerCallback('crafting:getMarkerCrafts', function(crafts)
                                    markerCrafts = crafts
                                end, selectedMarker.id)
                            end
                        })            
                    end
                else
                    RageUI.Separator("~c~Aucun craft associé")
                end

                -- Bouton pour ajouter un nouveau craft
                RageUI.Button("~g~Ajouter un craft", nil, {RightLabel = "➕"}, true, {
                    onSelected = function()
                        OpenAddCraftMenu(selectedMarker.id)
                    end
                })
            end)

                

                RageUI.IsVisible(MarkersSubMenuGererSubMenu, function()
                    if SelectedMarker then
                        RageUI.Separator(('~g~Gestion du Marker ID: %d'):format(SelectedMarker.id))
                        
                        RageUI.Button("~w~📍 Se téléporter au marker", nil, {}, true, {
                            onSelected = function()
                                local ped = PlayerPedId()
                                SetEntityCoords(ped, SelectedMarker.x, SelectedMarker.y, SelectedMarker.z)
                                ESX.ShowNotification(('Téléporté au marker ID: %d'):format(SelectedMarker.id))
                            end
                        })

                        RageUI.List("~w~🎨 Couleur du marker", colors, selectedColorIndex, nil, {}, true, {
                            onListChange = function(Index, Item)
                                selectedColorIndex = Index
                                markerColor = Item.Color
                                ESX.ShowNotification('Couleur définie sur ' .. Item.Name)
                            end,
                            onSelected = function()
                                TriggerServerEvent('markers:updateColor', SelectedMarker.id, markerColor[1], markerColor[2], markerColor[3], markerColor[4])
                                RefreshMarkersList()
                            end
                        })

                        RageUI.Button("~w~🚶 Déplacer le marker ici", "Déplace le marker à ta position actuelle.", {}, true, {
                            onSelected = function()
                                local ped = PlayerPedId()
                                local coords = GetEntityCoords(ped)
                                TriggerServerEvent('markers:updatePosition', SelectedMarker.id, coords.x, coords.y, coords.z+1)
                                RefreshMarkersList()
                            end
                        })

                        RageUI.Button("~w~❌ ~r~Supprimer ce marker", "Attention, cette action est irréversible.", {}, true, {
                            onSelected = function()
                                if SelectedMarker and SelectedMarker.id then
                                    TriggerServerEvent('markers:deleteMarker', SelectedMarker.id)
                                    ESX.ShowNotification(('Marker ID %d supprimé.'):format(SelectedMarker.id))
                                    SelectedMarker = nil
                                    RefreshMarkersList()
                                    RageUI.CloseAll()
                                    RageUI.Visible(MarkersSubMenuGerer, true)
                                else
                                    ESX.ShowNotification("~r~Erreur : aucun marker sélectionné.")
                                end
                            end
                        })
                    end
                end)

                RageUI.IsVisible(OpenInventoryMenu, function()

                    RageUI.Separator(' ')

                    RageUI.Button("~w~Inventaire de Joueur", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local input = exports["input"]:ShowSync("ID du joueur", true, 5, "small_text")
                            local targetId = tonumber(input)
                            if not targetId then
                                ESX.ShowNotification('~r~ID invalide.')
                                return
                            end
                            local tgt = GetPlayerFromServerId(targetId)
                            if tgt == -1 then
                                ESX.ShowNotification('~r~Joueur introuvable.')
                                return
                            end
                            exports.ox_inventory:openInventory('player', targetId)
                        end
                    })

                    RageUI.Button("~w~Stash", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local IDStash = exports["input"]:ShowSync("ID du stash", true, 30, "small_text")
                            if IDStash and IDStash ~= "" then
                                local OuvertureStash = exports.ox_inventory:openInventory('stash', 'stash_' .. IDStash)
                                if not OuvertureStash then
                                    ESX.ShowNotification("Stash ~r~inconnu.")
                                end
                            end
                        end
                    })
                    
                    RageUI.Button("~w~Vehicule", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local IDVehicule = exports["input"]:ShowSync("Plaque du véhicule", true, 30, "small_text")
                            if IDVehicule and IDVehicule ~= "" then
                                local OuvertureCoffre = exports.ox_inventory:openInventory('stash', 'vehicle-' .. IDVehicule)
                                if not OuvertureCoffre then
                                    TriggerServerEvent('manny:CreateTrunk', IDVehicule)
                                    exports.ox_inventory:openInventory('stash', 'vehicle-' .. IDVehicule)
                                end
                            end
                        end
                    })
                    
                    RageUI.Button("~w~Mailbox", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local IDMailbox = exports["input"]:ShowSync("ID de la mailbox", true, 30, "small_text")
                            if IDMailbox and IDMailbox ~= "" then
                                local stashName = "Mailbox-"..IDMailbox
                                local OuvertureMailBox = exports.ox_inventory:openInventory('stash', stashName)
                                if not OuvertureMailBox then
                                    TriggerServerEvent('mailbox:RegisterStash', stashName)
                                    Citizen.Wait(200)
                                    local OuvertureMailBox2 = exports.ox_inventory:openInventory('stash', stashName)
                                    if not OuvertureMailBox2 then
                                        ESX.ShowNotification("[menu.lua] - ~r~Une erreur s'est produite. (2)")
                                    end
                                end
                            end
                        end
                    })
                    

                end)

                RageUI.IsVisible(CharactersSubMenu, function()
                    RageUI.Separator(' ~g~🟢 Online ')

                    RageUI.Button("~w~Ajouter un slot", "A partir de l'id du joueur", {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local playerId = exports["input"]:ShowSync("ID du joueur", true, 5, "small_text")
                            if playerId then
                                TriggerServerEvent('MannyAdmin:AddSlot', playerId)
                            else
                                ESX.ShowNotification('~r~ID invalide.')
                            end
                        end
                    })
                                    
                    RageUI.Button("~w~Retirer un slot", "A partir de l'id du joueur", {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local playerId = exports["input"]:ShowSync("ID du joueur", true, 5, "small_text")
                            if playerId then
                                TriggerServerEvent('MannyAdmin:RemoveSlot', playerId)
                            else
                                ESX.ShowNotification('~r~ID invalide.')
                            end
                        end
                    })
                                    
                    RageUI.Button("~w~Vérifier le nombre de slots", "A partir de l'id du joueur", {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local playerId = exports["input"]:ShowSync("ID du joueur", true, 5, "small_text")
                            if playerId then
                                TriggerServerEvent('MannyAdmin:CheckSlots', playerId)
                            else
                                ESX.ShowNotification('~r~ID invalide.')
                            end
                        end
                    })

                    RageUI.Separator(' ~r~🔴 Offline ')

                    RageUI.Button("~w~Ajouter un slot", "A partir de la license du joueur", {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local playerLicense = exports["input"]:ShowSync("License du joueur", true, 60, "small_text")
                            if playerLicense then
                                TriggerServerEvent('MannyAdmin:AddSlotByLicense', playerLicense)
                            else
                                ESX.ShowNotification('~r~License invalide.')
                            end
                        end
                    })
                                    
                    RageUI.Button("~w~Retirer un slot", "A partir de la license du joueur", {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local playerLicense = exports["input"]:ShowSync("License du joueur", true, 60, "small_text")
                            if playerLicense then
                                TriggerServerEvent('MannyAdmin:RemoveSlotByLicense', playerLicense)
                            else
                                ESX.ShowNotification('~r~License invalide.')
                            end
                        end
                    })
                                    
                    RageUI.Button("~w~Vérifier le nombre de slots", "A partir de la license du joueur", {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local playerLicense = exports["input"]:ShowSync("License du joueur", true, 60, "small_text")
                            if playerLicense then
                                TriggerServerEvent('MannyAdmin:CheckSlotsByLicense', playerLicense)
                            else
                                ESX.ShowNotification('~r~License invalide.')
                            end
                        end
                    })

                    RageUI.Separator(' ~o~🟠 Joueurs ')

                    RageUI.List("~w~Type de joueur", playerType, selectedPlayerType, nil, {}, true, {
                        onListChange = function(index, item)
                            selectedPlayerType = index
                        end,
                        onSelected = function()
                            local playerInput = exports["input"]:ShowSync("Entrer " .. playerType[selectedPlayerType], true, 60, "small_text")
                            if playerInput then
                                if playerType[selectedPlayerType] == 'ID' then
                                    TriggerServerEvent('MannyAdmin:GetCharactersByID', playerInput)
                                else
                                    local norm = NormalizeLicenseInput(playerInput)
                                    if norm then
                                        TriggerServerEvent('MannyAdmin:GetCharactersByLicense', norm)
                                    else
                                        ESX.ShowNotification('~r~License invalide.')
                                    end
                                end
                            else
                                ESX.ShowNotification('~r~Entrée invalide.')
                            end
                        end
                    })

                    RageUI.Button("~w~Tous les personnages du serveur", "Affiche tous les personnages de la base de données", {RightLabel = "↻"}, true, {
                        onSelected = function()
                            TriggerServerEvent('MannyAdmin:GetAllCharacters')
                        end
                    })

                    RageUI.Separator('~w~📋 Personnages ')
                    for _, character in ipairs(characters) do
                        local status = (character.disabled and "~r~(Désactivé)" or "~g~(Actif)")
                        RageUI.Button(string.format("%s %s %s", character.firstname or "?", character.lastname or "?", status), nil, {}, true, {
                            onSelected = function()
                                SelectedCharacter = character
                                local id = character.identifier
                                local slot = tonumber(character.slot)
                                if not slot and type(id) == 'string' then
                                    local slotStr = id:match('char(%d+):')
                                    if slotStr then slot = tonumber(slotStr) end
                                end
                                local license
                                if id then
                                    license = id:match("char%d+:(.+)") or id:match("(license:[%w:]+)") or (id:find("^license:") and id) or nil
                                end
                                if license then
                                    TriggerServerEvent('MannyAdmin:GetCharactersByLicense', license)
                                end
                                if slot then
                                    RageUI.Visible(CharactersSubMenuInfos, true)
                                else
                                    ESX.ShowNotification('~y~Sélection en cours: rafraîchissement par licence…')
                                end
                            end
                        })
                    end

                end)

                RageUI.IsVisible(CharactersSubMenuInfos, function()
                    if not SelectedCharacter then
                        RageUI.Separator('~r~Aucun personnage sélectionné')
                        return
                    end
                    RageUI.Separator('~w~📋 Identité')
                
                    local identityInfo = {
                        {"Nom", SelectedCharacter.lastname},
                        {"Prénom", SelectedCharacter.firstname},
                        {"Date de naissance", SelectedCharacter.dateofbirth},
                        {"Sexe", SelectedCharacter.sex},
                        {"Taille", SelectedCharacter.height}
                    }
                
                    for _, info in ipairs(identityInfo) do
                        RageUI.Button("~w~" .. info[1] .. " : " .. (info[2] or "Inconnu"), nil, {RightLabel = "→→"}, true, {})
                    end
                
                    RageUI.Separator('~w~🎭 Métier')
                
                    RageUI.Button("~w~Job : " .. (SelectedCharacter.job or "Aucun"), nil, {RightLabel = "→→"}, true, {})
                    RageUI.Button("~w~Grade : " .. (SelectedCharacter.job_grade or "Aucun"), nil, {RightLabel = "→→"}, true, {})
                
                    RageUI.Separator('~w~🔗 Informations')
                
                    local infoData = {
                        {"Date de création", SelectedCharacter.created_at},
                        {"Dernière connexion", SelectedCharacter.last_seen},
                        {"License", SelectedCharacter.identifier}
                    }
                
                    for _, data in ipairs(infoData) do
                        RageUI.Button("~w~" .. data[1] .. " : " .. (data[2] or "Inconnu"), nil, {RightLabel = "→→"}, true, {})
                    end

                    RageUI.Button('~b~Rafraîchir les infos', 'Recharge les informations du personnage depuis la base de données.', {RightLabel = '↻'}, true, {
                        onSelected = function()
                            local id = SelectedCharacter and SelectedCharacter.identifier
                            local license = id and id:match("char%d+:(.+)")
                            if license then
                                TriggerServerEvent('MannyAdmin:GetCharactersByLicense', license)
                            else
                                ESX.ShowNotification('~r~Impossible d\'extraire la license du personnage.')
                            end
                        end
                    })
                
                    RageUI.Separator('~w~🔒 Disponibilité')
                                
                    if SelectedCharacter.disabled then
                        RageUI.Button('~w~Personnage disponible : ❌', nil, {RightLabel = "→→"}, true, {})
                        RageUI.Button('~g~Activer le personnage', nil, {RightLabel = "→→"}, true, {
                            onSelected = function()
                                toggleCharacterAvailability(true)
                            end
                        })
                    else
                        RageUI.Button('~w~Personnage disponible : ✅', nil, {RightLabel = "→→"}, true, {})
                        RageUI.Button('~r~Désactiver le personnage', nil, {RightLabel = "→→"}, true, {
                            onSelected = function()
                                toggleCharacterAvailability(false)
                            end
                        })
                    end

                    RageUI.Separator('~w~🧭 Actions joueur')
                    RageUI.Button('~b~Prendre le contrôle', "Prends le contrôle de ce personnage (switch).", {RightLabel = '→→'}, true, {
                        onSelected = function()
                            if SelectedCharacter.is_online then
                                ESX.ShowNotification("~r~Le joueur est déjà contrôlé (en ligne).")
                                return
                            end

                            local identifier = SelectedCharacter and SelectedCharacter.identifier

                            if not identifier then
                                ESX.ShowNotification('~r~Identifiant du personnage introuvable.')
                                return
                            end
                            
                            RageUI.CloseAll()
                            TriggerServerEvent('esx_multicharacter:adminTakeControl', identifier)
                        end
                    })
                end)
                RageUI.IsVisible(MyCharactersSubMenu, function()
                    RageUI.Separator('~w~📋 Mes personnages')

                    if not characters or #characters == 0 then
                        RageUI.Separator('~c~Aucun personnage trouvé pour votre compte')
                    end

                    for _, character in ipairs(characters) do
                local status = (character.disabled and "~r~(Désactivé)" or "~g~(Actif)")
                local onlineStatus = (character.is_online and " ~g~[ON]" or "")
                local label = string.format("%s %s %s%s", character.firstname or "?", character.lastname or "?", status, onlineStatus)
                RageUI.Button(label, nil, {}, true, {
                            onSelected = function()
                                SelectedCharacter = character
                                local id = character.identifier
                                if id then
                                    local license = id:match("char%d+:(.+)")
                                    if license then
                                        TriggerServerEvent('MannyAdmin:GetCharactersByLicense', license)
                                    end
                                end
                                RageUI.Visible(MyCharactersSubMenuInfos, true)
                            end
                        })
                    end
                end)
                RageUI.IsVisible(MyCharactersSubMenuInfos, function()
                    if not SelectedCharacter then
                        RageUI.Separator('~r~Aucun personnage sélectionné')
                        return
                    end
                    RageUI.Separator('~w~📋 Identité')

                    local identityInfo = {
                        {"Nom", SelectedCharacter.lastname},
                        {"Prénom", SelectedCharacter.firstname},
                        {"Date de naissance", SelectedCharacter.dateofbirth},
                        {"Sexe", SelectedCharacter.sex},
                        {"Taille", SelectedCharacter.height}
                    }

                    for _, info in ipairs(identityInfo) do
                        RageUI.Button("~w~" .. info[1] .. " : " .. (info[2] or "Inconnu"), nil, {RightLabel = "→→"}, true, {})
                    end

                    RageUI.Separator('~w~🎭 Métier')

                    RageUI.Button("~w~Job : " .. (SelectedCharacter.job or "Aucun"), nil, {RightLabel = "→→"}, true, {})
                    RageUI.Button("~w~Grade : " .. (SelectedCharacter.job_grade or "Aucun"), nil, {RightLabel = "→→"}, true, {})

                    RageUI.Separator('~w~🔗 Informations')

                    local infoData = {
                        {"Dernière connexion", SelectedCharacter.last_seen},
                        {"License", SelectedCharacter.identifier}
                    }

                    for _, data in ipairs(infoData) do
                        RageUI.Button("~w~" .. data[1] .. " : " .. (data[2] or "Inconnu"), nil, {RightLabel = "→→"}, true, {})
                    end

                    RageUI.Button('~b~Rafraîchir les infos', 'Recharge les informations du personnage depuis la base de données.', {RightLabel = '↻'}, true, {
                        onSelected = function()
                            local id = SelectedCharacter and SelectedCharacter.identifier
                            local license = id and id:match("char%d+:(.+)")
                            if license then
                                TriggerServerEvent('MannyAdmin:GetCharactersByLicense', license)
                            else
                                ESX.ShowNotification('~r~Impossible d\'extraire la license du personnage.')
                            end
                        end
                    })

                    RageUI.Separator('~w~🔒 Disponibilité')

                    if SelectedCharacter.disabled then
                        RageUI.Button('~w~Personnage disponible : ❌', nil, {RightLabel = "→→"}, true, {})
                        RageUI.Button('~g~Activer le personnage', nil, {RightLabel = "→→"}, true, {
                            onSelected = function()
                                toggleCharacterAvailability(true)
                            end
                        })
                    else
                        RageUI.Button('~w~Personnage disponible : ✅', nil, {RightLabel = "→→"}, true, {})
                        RageUI.Button('~r~Désactiver le personnage', nil, {RightLabel = "→→"}, true, {
                            onSelected = function()
                                toggleCharacterAvailability(false)
                            end
                        })
                    end

                    RageUI.Separator('~w~🧭 Actions joueur')
                                        RageUI.Button('~b~Prendre ce personnage', "Ouvre le menu multicharacter et sélectionne ce slot pour ton compte.", {RightLabel = '→→'}, true, {
                        onSelected = function()
                            local slot = SelectedCharacter and tonumber(SelectedCharacter.slot)
                            if not slot then
                                local identifier = SelectedCharacter and SelectedCharacter.identifier
                                if not identifier then
                                    ESX.ShowNotification('~r~Identifiant du personnage introuvable.')
                                    return
                                end
                                local slotStr = identifier:match('char(%d+)')
                                if not slotStr then
                                    local lic = identifier:match('char%d+:(.+)') or identifier:match('(license:[%w:]+)') or (identifier:find('^license:') and identifier) or nil
                                    if lic then
                                        TriggerServerEvent('MannyAdmin:GetCharactersByLicense', lic)
                                    end
                                end
                                slot = slotStr and tonumber(slotStr)
                            end
                            if not slot then
                                ESX.ShowNotification('~r~Impossible d\'extraire le slot du personnage.')
                                return
                            end
                            TriggerEvent('fb_f5menu:disableExternalSelection')
                            TriggerEvent('fb_f5menu:setForcedSlot', slot)
                            RageUI.CloseAll()

                            Citizen.CreateThread(function()
                                if GetResourceState('esx_multicharacter') ~= 'started' then
                                    ESX.ShowNotification('~r~ERREUR: esx_multicharacter n\'est pas démarré !')
                                    return
                                end

                                DoScreenFadeOut(500)
                                Citizen.Wait(1000)
                                
                                local identifier = SelectedCharacter and SelectedCharacter.identifier
                                TriggerServerEvent('esx_multicharacter:CharacterChosen', slot, false, identifier)
                            end)
                        end
                    })
                end)

                RageUI.IsVisible(CharacterSelectMenu, function()
                    RageUI.Separator(('~w~Slots utilisés: %s/%s'):format(tostring(#mcCharacters), tostring(mcSlots)))

                    if #mcCharacters == 0 then
                        RageUI.Separator('~c~Aucun personnage existant')
                    end

                    for _, c in ipairs(mcCharacters) do
                        local label = string.format('%s %s', c.firstname or '?', c.lastname or '?')
                        local right = (c.disabled and '~r~Désactivé' or '~g~Actif')
                        RageUI.Button(label, nil, {RightLabel = right}, true, {
                            onSelected = function()
                                mcSelected = c
                            end
                        }, CharacterSelectInfo)
                    end

                    if mcSlots and mcSlots > 0 and #mcCharacters < mcSlots then
                        RageUI.Button('~g~Créer un nouveau personnage', 'Ouvre l\'inscription identité', {RightLabel = '→→'}, true, {
                            onSelected = function()
                                local used = {}
                                for _, cc in ipairs(mcCharacters) do
                                    if cc.id then used[tonumber(cc.id)] = true end
                                end
                                local slot
                                for i = 1, mcSlots do
                                    if not used[i] then slot = i break end
                                end
                                slot = slot or (#mcCharacters + 1)
                                TriggerServerEvent('esx_multicharacter:CharacterChosen', slot, true)
                                TriggerEvent('esx_identity:showRegisterIdentity')
                                RageUI.Visible(CharacterSelectMenu, false)
                            end
                        })
                    end
                end)

                RageUI.IsVisible(CharacterSelectInfo, function()
                    if not mcSelected then
                        RageUI.Separator('~c~Aucun personnage sélectionné')
                        return
                    end

                    RageUI.Separator('~w~📋 Identité')
                    RageUI.Button('Nom : '..(mcSelected.lastname or 'Inconnu'), nil, {}, false, {})
                    RageUI.Button('Prénom : '..(mcSelected.firstname or 'Inconnu'), nil, {}, false, {})
                    RageUI.Button('Naissance : '..(mcSelected.dateofbirth or 'Inconnue'), nil, {}, false, {})
                    RageUI.Button('Sexe : '..(mcSelected.sex or 'Inconnu'), nil, {}, false, {})

                    RageUI.Separator('~w~🎭 Métier')
                    RageUI.Button('Job : '..(mcSelected.job or 'Aucun'), nil, {}, false, {})
                    RageUI.Button('Grade : '..(mcSelected.job_grade or 'Aucun'), nil, {}, false, {})

                    RageUI.Separator('~w~Actions')
                    RageUI.Button('~r~Supprimer le personnage', 'Écrire DELETE pour confirmer', {RightLabel = '→→'}, true, {
                        onSelected = function()
                            local confirm = exports["input"] and exports["input"].ShowSync and exports["input"]:ShowSync("Écrire DELETE pour confirmer", true, 10, "small_text")
                            if confirm and string.lower(confirm) == 'delete' then
                                TriggerServerEvent('esx_multicharacter:DeleteCharacter', tonumber(mcSelected.id))
                                ESX.ShowNotification('~g~Personnage supprimé')
                                Wait(300)
                                TriggerEvent('esx_multicharacter:SetupCharacters')
                                RageUI.Visible(CharacterSelectInfo, false)
                            else
                                ESX.ShowNotification('~r~Suppression annulée')
                            end
                        end
                    })
                end)

                RageUI.IsVisible(VehicleSubMenu, function()

                    RageUI.Button("📛 Debug Preview", nil, {}, true, {
                        onSelected = function()
                            deleteHologram()
                        end
                    })

                    RageUI.Separator('Menu des véhicules')

                    for category, vehicles in pairs(Manny.VehicleCategories) do
                        RageUI.Button(category, nil, {}, true, {
                            onSelected = function()
                                selectedVehicleCategoryName = category
                                selectedVehicleList = vehicles
                            end
                        }, VehicleCategorySubMenu)
                    end

                end)

                RageUI.IsVisible(VehicleCategorySubMenu, function()
                    if not selectedVehicleCategoryName or not selectedVehicleList then
                        RageUI.Separator('~c~Aucune catégorie sélectionnée')
                        return
                    end

                    RageUI.Separator('Catégorie : ' .. selectedVehicleCategoryName)

                    for _, vehicle in ipairs(selectedVehicleList) do
                        local vModel = vehicle
                        RageUI.Button(vModel, nil, {}, true, {
                            onSelected = function()
                                showVehicleConfirmPrompt()
                            end,
                            onActive = function()
                                local hash = GetHashKey(vModel)
                                if lastSelectedVehicleHash ~= hash then
                                    spawnVehiclePreview(vModel)
                                end
                            end
                        })
                    end
                end)                

                RageUI.IsVisible(PropertyAdminMenu, function()
                    RageUI.Separator('📬 Boite aux lettres')
                
                    RageUI.Button("~w~📬 Refresh les Mailbox", nil, {}, true, {
                        onSelected = function()
                            local IdDuJoueurTempo = GetPlayerServerId(NetworkGetPlayerIndexFromPed(PlayerPedId()))
                            TriggerServerEvent('mailbox:forceRefresh', IdDuJoueurTempo)
                        end
                    })
                
                    RageUI.Button("📜 Liste des Mailbox", "Gérer toutes les boîtes aux lettres.", {}, true, {
                        onSelected = function()
                            LoadAllMailboxes()
                        end
                    }, MailboxAdminMenu)

                    RageUI.Button("~w~🏠 Propriétés", nil, {}, true, {
                        onSelected = function()
                            RageUI.CloseAll()
                            ExecuteCommand('bypass')
                        end
                    })

                    hoveredMailbox = nil
                
                end)
                
                RageUI.IsVisible(MailboxAdminMenu, function()
                    if #allMailboxes == 0 then
                        RageUI.Separator("~r~Aucune boîte trouvée en base de données.")
                    else
                        RageUI.Checkbox("📍 Restreindre à ma zone (20m)", nil, restrictToZone, {}, {
                            onChecked = function()
                                restrictToZone = true
                            end,
                            onUnChecked = function()
                                restrictToZone = false
                            end
                        })

                        RageUI.Separator(' ------------------------------- ')
    
                        local playerCoords = GetEntityCoords(PlayerPedId())
                
                        for _, mailbox in pairs(allMailboxes) do
                            local distance = #(vector3(mailbox.coordsX, mailbox.coordsY, mailbox.coordsZ) - playerCoords)
                
                            if not restrictToZone or (restrictToZone and distance <= 20.0) then
                                local coordsText = string.format("📌 X: %.1f | Y: %.1f | Z: %.1f", mailbox.coordsX, mailbox.coordsY, mailbox.coordsZ)
                
                                RageUI.Button("📬 Mailbox "..mailbox.id, nil, {RightLabel = coordsText}, true, {
                                    onSelected = function()
                                        selectedMailbox = mailbox
                                    end,
                                    onActive = function()
                                        hoveredMailbox = mailbox 
                                    end
                                }, MailboxAdminMenuInfos)
                            end
                        end
                    end
                end)
                RageUI.IsVisible(MailboxAdminMenuInfos, function()
                    if selectedMailbox then

                        hoveredMailbox = nil

                        RageUI.Button("📬 ID de la boîte", nil, {RightLabel = selectedMailbox.id}, true, {})

                        RageUI.Button("🔑 Infos propriétaire", selectedMailbox.owner, {RightLabel = '📜'}, true, {
                            onSelected = function()
                                LoadMailboxOwnerInfo()
                            end
                        }, MailboxAdminMenuInfosPlayer)

                
                        RageUI.Button("📌 Position", nil, {
                            RightLabel = string.format("X: %.1f | Y: %.1f | Z: %.1f", selectedMailbox.coordsX, selectedMailbox.coordsY, selectedMailbox.coordsZ),
                            Desc = string.format("Coordonnées exactes:\nX: %.2f\nY: %.2f\nZ: %.2f", selectedMailbox.coordsX, selectedMailbox.coordsY, selectedMailbox.coordsZ)
                        }, true, {})
                
                        RageUI.Button("🚀 Se téléporter à la boîte", nil, {RightLabel = "➡️"}, true, {
                            onSelected = function()
                                SetEntityCoords(PlayerPedId(), selectedMailbox.coordsX, selectedMailbox.coordsY, selectedMailbox.coordsZ)
                                ESX.ShowNotification("📬 Téléporté à la boîte "..selectedMailbox.id)
                            end
                        })
                
                        RageUI.Button("📦 Téléporter la boîte sur moi", nil, {RightLabel = "⬅️"}, true, {
                            onSelected = function()
                                local playerCoords = GetEntityCoords(PlayerPedId())
                                TriggerServerEvent('mailbox:moveMailbox', selectedMailbox.id, playerCoords.x, playerCoords.y, playerCoords.z)
                                ESX.ShowNotification("📬 Boîte "..selectedMailbox.id.." déplacée sur vous.")
                            end
                        })
                
                        RageUI.Button("📂 Ouvrir l'inventaire", nil, {RightLabel = "🗃"}, true, {
                            onSelected = function()
                                local stashName = "Mailbox-"..selectedMailbox.id
                                local OuvertureMailBox = exports.ox_inventory:openInventory('stash', stashName)
                                if not OuvertureMailBox then
                                    TriggerServerEvent('mailbox:RegisterStash', stashName)
                                    Citizen.Wait(200)
                                    local OuvertureMailBox2 = exports.ox_inventory:openInventory('stash', stashName)
                                    if not OuvertureMailBox2 then
                                        ESX.ShowNotification("[menu.lua] - ~r~Une erreur s'est produite.")
                                    end
                                end  
                            end
                        })

                        RageUI.Button("🗑️ Supprimer la boîte aux lettres", nil, {RightLabel = "❌"}, true, {
                            onSelected = function()
                                exports['fb_ui']:displayPrompt("Boîte aux lettres", "Voulez-vous supprimer cette boîte ?", false, {
                                    {
                                        text = 'Supprimer',
                                        style = { color = 'green', active = true, icon = 'trash' },
                                        cb = function()
                                            ESX.TriggerServerCallback('mailbox:deleteMailbox', function(success)
                                                if success then
                                                    ESX.ShowNotification("📬 La boîte "..selectedMailbox.id.." a été ~r~supprimée~w~.")
                                                    selectedMailbox = nil
                                                    TriggerServerEvent('mailbox:getAllMailboxes')
                                                else
                                                    ESX.ShowNotification("❌ ~r~Erreur lors de la suppression de la boîte.")
                                                end
                                            end, selectedMailbox.id)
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
                        

                    end
                end)

                
                RageUI.IsVisible(MailboxAdminMenuInfosPlayer, function()

                    if not SelectedMailboxOwner.firstname then
                        RageUI.Separator("~r~Aucune information disponible.")
                    else
                        RageUI.Separator('~w~📋 Identité')
                
                        RageUI.Button("~w~Nom : " .. SelectedMailboxOwner.lastname, nil, {RightLabel = "→→"}, true, {})
                        RageUI.Button("~w~Prénom : " .. SelectedMailboxOwner.firstname, nil, {RightLabel = "→→"}, true, {})
                        RageUI.Button("~w~Date de naissance : " .. SelectedMailboxOwner.dateofbirth, nil, {RightLabel = "→→"}, true, {})
                        RageUI.Button("~w~Sexe : " .. SelectedMailboxOwner.sex, nil, {RightLabel = "→→"}, true, {})
                
                        RageUI.Separator('~w~🎭 Métier')
                
                        RageUI.Button("~w~Job : " .. SelectedMailboxOwner.job, nil, {RightLabel = "→→"}, true, {})
                        RageUI.Button("~w~Grade : " .. SelectedMailboxOwner.job_grade, nil, {RightLabel = "→→"}, true, {})
                
                        RageUI.Separator('~w~🔗 Informations')
                
                        RageUI.Button("~w~Dernière connexion : " .. SelectedMailboxOwner.last_seen, nil, {RightLabel = "→→"}, true, {})
                        RageUI.Button("~w~License : " .. selectedMailbox.owner, nil, {RightLabel = "→→"}, true, {})
                    end
                
                end)
                
    

            RageUI.IsVisible(ActionsSubMenu, function()


            --    RageUI.Button("~w~🎌 Markers", nil, {RightLabel = "→→"}, true, {}, MarkersSubMenu)

                RageUI.Button("~w~Gestion Ascenseur", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        Citizen.Wait(100)
                        TriggerEvent('elevator:OpenElevatorMenu')
                    end
                })

                RageUI.Button("🧰 Gestion des Coffres", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        chestManagementMenu()
                    end
                })

                RageUI.Button("☑️ Gestion des Casiers", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('multichest')
                    end
                })
                RageUI.Button("☑️ Gestion des Doorlock", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('doorlock')
                    end
                })
                RageUI.Button("📦 Gestion des Shops", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('shopbuilder')
                    end
                })     
                 RageUI.Button("~w~💰 Builder Braquage", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        if OpenRobberyBuilder then
                            OpenRobberyBuilder()
                        else
                            ESX.ShowNotification("~r~Robbery builder non disponible")
                        end
                    end
                })
                RageUI.Button("~w~🏠 Builder Braquage Maison", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('housebuilder')
                    end
                })  
                RageUI.Button("✂️ Gestion des Coiffeurs", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('hairbuild')
                    end
                }) 
                RageUI.Button("💉 Gestion des TattooShop", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('tattoobuild')
                    end
                })
                RageUI.Button("⛽ Gestion des Station essence", nil, {}, true, {}, StationManagementSubMenu)

                RageUI.Button("🚗 Gestion des Garages Jobs", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('garagebuilder')
                    end
                })
                RageUI.Button("🚗 Gestion des Garages", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('buildergarage')
                    end
                })
                RageUI.Button("🚗 Gestion des Fourrière", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('builderfouriere')
                    end
                })
                RageUI.Button("☑️ Gestion des labos", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('sciencelabcreator')
                    end
                })
                RageUI.Button("☑️ Gestion des RDV", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        ExecuteCommand('rdv')
                    end
                })

                RageUI.Button("👔 Gestion Tenue Job", nil, {RightLabel = "→→"}, true, {}, TenueJobInteractionsSubMenu)

                RageUI.Button("~w~Gestion des Blips", nil, {}, true, {
                    onSelected = function()
                        ExecuteCommand('fb_blips')
                        RageUI.CloseAll()
                        Citizen.Wait(500)
                    end
                })

                RageUI.Button("⚙️ Liste des Jobs", nil, { RightLabel = "→→" }, true, {
                    onSelected = function()
                        fetchJobs()
                    end
                })

                RageUI.Button("📦 Liste des Items", "Rechercher par mot-clé (ou 'item' pour tout)", {}, true, {
                    onSelected = function()
                        local pattern = exports["input"]:ShowSync("Rechercher un item (ou 'item' pour tous)", true, 30, "small_text")
                        if pattern and pattern ~= "" then
                            TriggerServerEvent("inventory:searchItems", pattern)
                            ESX.ShowNotification("~g~Recherche envoyée: ~w~" .. pattern)
                        else
                            ESX.ShowNotification("~r~Recherche annulée")
                        end
                    end
                })

                -- Liste des IPLs
                RageUI.Button("🏘️ Liste des IPLs", "Saisir un nom d'IPL pour basculer (charger/retirer)", { RightLabel = "→→" }, true, {
                    onSelected = function()
                        iplMenu()
                    end
                }, IplMainMenu)

            end)

            RageUI.IsVisible(TenueJobInteractionsSubMenu, function()
                RageUI.Button("Liste des markers", nil, {RightLabel = "→→"}, true, {}, TenueJobMarkersListSubMenu)
                RageUI.Button("Créer un marker", nil, {RightLabel = "→→"}, true, {}, TenueJobMarkerCreateSubMenu)
            end)

            RageUI.IsVisible(TenueJobMarkersListSubMenu, function()
                if ConfigTenue and ConfigTenue.Interactions and ConfigTenue.Interactions.markers then
                    for i, marker in ipairs(ConfigTenue.Interactions.markers) do
                        RageUI.Button((marker.id or ("Marker " .. i)) .. " [" .. (marker.job or "No Job") .. "]", nil, {RightLabel = "→→"}, true, {
                            onSelected = function()
                                SelectedTenueMarker = marker
                            end
                        }, TenueJobMarkerDetailSubMenu)
                    end
                else
                    RageUI.Separator("Aucun marker trouvé ou ConfigTenue invalide")
                end
            end)

            RageUI.IsVisible(TenueJobMarkerDetailSubMenu, function()
                if SelectedTenueMarker then
                    RageUI.Separator("ID: " .. (SelectedTenueMarker.id or "N/A"))
                    
                    RageUI.Button("📍 Se téléporter au marker", nil, {}, true, {
                        onSelected = function()
                            SetEntityCoords(PlayerPedId(), SelectedTenueMarker.pos.x, SelectedTenueMarker.pos.y, SelectedTenueMarker.pos.z)
                            ESX.ShowNotification("~g~Téléportation effectuée !")
                        end
                    })

                    RageUI.Button("Modifier l'ID", nil, {}, true, {
                        onSelected = function()
                            local newId = exports["input"]:ShowSync("Nouvel ID", true, 50, "small_text")
                            if newId then SelectedTenueMarker.id = newId end
                        end
                    })
                    RageUI.Button("Modifier le Job (" .. (SelectedTenueMarker.job or "N/A") .. ")", nil, {}, true, {
                        onSelected = function()
                            local newJob = exports["input"]:ShowSync("Nouveau Job", true, 50, "small_text")
                            if newJob then SelectedTenueMarker.job = newJob end
                        end
                    })
                    RageUI.Button("Mettre à jour Position", "Position actuelle", {}, true, {
                        onSelected = function()
                            local coords = GetEntityCoords(PlayerPedId())
                            SelectedTenueMarker.pos = coords
                            ESX.ShowNotification("Position mise à jour")
                        end
                    })
                    RageUI.Button("~r~Supprimer le marker", nil, {}, true, {
                        onSelected = function()
                            for i, marker in ipairs(ConfigTenue.Interactions.markers) do
                                if marker == SelectedTenueMarker then
                                    table.remove(ConfigTenue.Interactions.markers, i)
                                    break
                                end
                            end
                            RageUI.GoBack()
                            ESX.ShowNotification("Marker supprimé")
                        end
                    })
                end
            end)

            RageUI.IsVisible(TenueJobMarkerCreateSubMenu, function()
                RageUI.Button("Créer à ma position", nil, {}, true, {
                    onSelected = function()
                        local id = exports["input"]:ShowSync("ID du marker", true, 50, "small_text")
                        if id then
                            local job = exports["input"]:ShowSync("Job du marker", true, 50, "small_text")
                            if job then
                                -- Vérification de sécurité et initialisation si nécessaire
                                if not ConfigTenue then ConfigTenue = {} end
                                if not ConfigTenue.Interactions then ConfigTenue.Interactions = {} end
                                if not ConfigTenue.Interactions.markers then ConfigTenue.Interactions.markers = {} end

                                local coords = GetEntityCoords(PlayerPedId())
                                table.insert(ConfigTenue.Interactions.markers, {
                                    id = id,
                                    job = job,
                                    pos = coords,
                                    marker = {
                                        type = 23,
                                        scale = vector3(1.0, 1.0, 1.0),
                                        color = {r = 0, g = 100, b = 255, a = 200},
                                        bobUpDown = false,
                                        faceCamera = false,
                                        rotate = false,
                                        drawDistance = 10.0
                                    }
                                })
                                ESX.ShowNotification("Marker créé !")
                                RageUI.GoBack()
                            end
                        end
                    end
                })
            end)

            RageUI.IsVisible(MarkersSubMenu, function()

                RageUI.Button("⚠️~r~ Reload les markers", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('stash:reloadStashes')
                        ESX.ShowNotification('~w~Markers reload avec ~g~succès~w~.')
                    end
                })

                RageUI.Button("~w~Créer un marker", nil, {RightLabel = "→→"}, true, {}, MarkersSubMenuCreate)

                RageUI.Button("~w~Gérer les markers", nil, {RightLabel = "→→"}, true, {}, MarkersSubMenuGerer)

            end)

            RageUI.IsVisible(MarkersSubMenuGerer, function()
                RefreshMarkersList()
                RageUI.Separator('~b~Liste des markers :')
            
                if #MarkersList > 0 then
                    for _, marker in ipairs(MarkersList) do
                        RageUI.Button(
                            ('~w~[ ID %d ] %s - (%.2f, %.2f, %.2f)'):format(marker.id, marker.useType, marker.x, marker.y, marker.z),
                            nil,
                            { RightLabel = "➡️" },
                            true,
                            {
                                onSelected = function()
                                    SelectedMarker = marker
                                    selectedColorIndex = 1 
                                end
                            },
                            MarkersSubMenuGererSubMenu  
                        )
                    end
                else
                    RageUI.Separator("~c~Aucun marker disponible")
                end
            end)

            RageUI.IsVisible(MarkersSubMenuCreate, function()

                RageUI.Separator(' ')
                    
                local colors = {
                    { Name = "~w~Violet", Color = {255, 0, 255, 255} },
                    { Name = "~w~Bleu", Color = {0, 0, 255, 255} },
                    { Name = "~w~Rouge", Color = {255, 0, 0, 255} },
                    { Name = "~w~Blanc", Color = {255, 255, 255, 255} },
                    { Name = "~w~Jaune", Color = {255, 255, 0, 255} }
                }
            
                RageUI.List("~w~Couleur du marker", colors, selectedColorIndex, nil, {}, true, {
                    onListChange = function(Index, Item)
                        selectedColorIndex = Index
                        markerColor = Item.Color
                        ESX.ShowNotification('Couleur définie sur ' .. Item.Name)
                    end
                })
            
                local MarkersTypes = {
                    { Name = "~w~Table de Craft", Type = 'Craftingtable'},
                    { Name = "~w~Teleportation", Type = 'Teleportation'},
                    { Name = "~w~Coffre", Type = 'Stash'},
                    { Name = "~w~Achat de Tenue", Type = 'Tenue'},
                    { Name = "~w~Créer un shop", Type = 'Shop'},
                }
            
                RageUI.List("~w~Utilisation du marker", MarkersTypes, selectedTypeIndex, nil, {}, true, {
                    onListChange = function(Index, Item)
                        selectedTypeIndex = Index
                        markerUseType = Item.Type
                        ESX.ShowNotification('Utilisation définie sur ' .. Item.Name)
                    end
                })
            
                RageUI.Button("~w~Définir les coordonnées", nil, {}, true, {
                    onSelected = function()
                        local playerPed = PlayerPedId()
                        local coords = GetEntityCoords(playerPed)
                        markerCoords = {x = coords.x, y = coords.y, z = coords.z}
                        ESX.ShowNotification(('Coordonnées définies : ~g~%.2f, %.2f, %.2f'):format(coords.x, coords.y, coords.z))
                    end
                })

                if markerUseType == 'Stash' then
                    RageUI.Button("~w~Définir le nombre de slot", nil, {}, true, {
                        onSelected = function()
                            StashSlot = exports["input"]:ShowSync("Nombre de slot", true, 30, "small_text")

                            if StashSlot and StashSlot ~= "" then
                                ESX.ShowNotification('~w~Nombre défini sur : ~g~' .. StashSlot)
                            else
                                ESX.ShowNotification('~w~Nombre ~r~invalide !')
                            end
                        end
                    })

                    RageUI.Button("~w~Poids du coffre", nil, {}, true, {
                        onSelected = function()
                            StashWeight = exports["input"]:ShowSync("Poids du coffre", true, 30, "small_text")

                            if StashWeight and StashWeight ~= "" then
                                ESX.ShowNotification('~w~Poids défini sur : ~g~' .. StashWeight)
                            else
                                ESX.ShowNotification('~w~Poids ~r~invalide !')
                            end
                        end
                    })
                end

                RageUI.Button("~w~Définir le job requis", "Laisser vide pour public", {}, true, {
                        onSelected = function()
                            local jobInput = exports["input"]:ShowSync("Nom du job requis (ou vide pour public)", true, 30, "small_text")

                            if jobInput then
                                if jobInput == "" then
                                    markerJobRestricted = nil
                                    ESX.ShowNotification("~g~Aucun job requis (marker public)")
                                else
                                    markerJobRestricted = jobInput
                                    ESX.ShowNotification("~w~Job requis défini sur : ~b~" .. markerJobRestricted)
                                end
                            else
                                ESX.ShowNotification("~r~Entrée invalide")
                            end
                        end
                    })
                RageUI.Button("~g~Créer le marker (Visible par tous)", nil, {}, true, {
                    onSelected = function()
                        local missingParams = {}
            
                        if not markerColor then
                            table.insert(missingParams, "Couleur")
                        end
                        if not markerUseType then
                            table.insert(missingParams, "Utilisation du marker")
                        end
                        if not markerCoords then
                            table.insert(missingParams, "Coordonnées")
                        end
            
                        if #missingParams > 0 then
                            ESX.ShowNotification("~r~Paramètres manquants : " .. table.concat(missingParams, ", "))
                        else
                            local adjustedCoords = { 
                                x = markerCoords.x, 
                                y = markerCoords.y, 
                                z = markerCoords.z + 1.0 
                            }
            
                            stashSlots = StashSlot or 50
                            stashWeight = StashWeight or 100000
                            TriggerServerEvent("marker:createMarker", 23, adjustedCoords, markerColor, markerUseType, stashSlots, stashWeight, markerJobRestricted)                         

                            
                            ESX.ShowNotification("~g~Marker créé en BDD!")
                            RageUI.CloseAll()
                        end
                    end
                })
            end)

            RageUI.IsVisible(StationManagementSubMenu, function()
                RageUI.Button("🆕 Créer une station ici", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        local playerPed = PlayerPedId()
                        local coords = GetEntityCoords(playerPed)
                        local heading = GetEntityHeading(playerPed)
                        local fullCoords = {x = coords.x, y = coords.y, z = coords.z, w = heading}
                        local price = exports["input"]:ShowSync("Prix du litre", true, 10, "small_text")
                        if price and tonumber(price) then
                             TriggerServerEvent('fuel:createStation', fullCoords, tonumber(price))
                             ESX.ShowNotification("~g~Station créée !")
                        else
                             ESX.ShowNotification("~r~Prix invalide")
                        end
                    end
                })

                RageUI.Button("📋 Gérer les stations existantes", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                         ESX.TriggerServerCallback('fuel:getStations', function(stations)
                             fuelStations = stations
                         end)
                    end
                }, StationListSubMenu)
            end)

            RageUI.IsVisible(StationListSubMenu, function()
                if #fuelStations == 0 then
                    RageUI.Separator("~r~Aucune station trouvée.")
                else
                    for i, station in ipairs(fuelStations) do
                        RageUI.Button("Station #" .. station.id, "Prix: " .. station.price .. "$", {RightLabel = "→→"}, true, {
                            onSelected = function()
                                selectedStation = station
                            end
                        }, StationDetailSubMenu)
                    end
                end
            end)

            RageUI.IsVisible(StationDetailSubMenu, function()
                if selectedStation then
                    RageUI.Separator("ID: " .. selectedStation.id)
                    RageUI.Separator("Prix actuel: " .. selectedStation.price .. "$")

                    RageUI.Button("✏️ Modifier le prix", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local newPrice = exports["input"]:ShowSync("Nouveau prix", true, 10, "small_text")
                            if newPrice and tonumber(newPrice) then
                                TriggerServerEvent('fuel:updatePrice', selectedStation.id, tonumber(newPrice))
                                selectedStation.price = tonumber(newPrice) -- Optimistic update
                                ESX.ShowNotification("~g~Prix mis à jour !")
                                
                                -- Update the list with the new price
                                for i, station in ipairs(fuelStations) do
                                    if station.id == selectedStation.id then
                                        station.price = selectedStation.price
                                        break
                                    end
                                end
                            else
                                ESX.ShowNotification("~r~Prix invalide")
                            end
                        end
                    })

                    RageUI.Button("🗑️ Supprimer la station", "~r~Action irréversible", {RightLabel = "→→"}, true, {
                        onSelected = function()
                            TriggerServerEvent('fuel:deleteStation', selectedStation.id)
                            ESX.ShowNotification("~r~Station supprimée !")
                            RageUI.GoBack()
                            -- Refresh list
                             ESX.TriggerServerCallback('fuel:getStations', function(stations)
                                 fuelStations = stations
                             end)
                        end
                    })
                    
                    RageUI.Button("📍 Se téléporter", nil, {RightLabel = "→→"}, true, {
                        onSelected = function()
                            local ped = PlayerPedId()
                            -- Verify coords structure
                            local coords = selectedStation.coords
                            if type(coords) == "string" then
                                coords = json.decode(coords)
                            end
                            
                            if coords and coords.x and coords.y and coords.z then
                                SetEntityCoords(ped, coords.x, coords.y, coords.z)
                            else
                                ESX.ShowNotification("~r~Coordonnées invalides pour cette station")
                            end
                        end
                    })
                end
            end)

            RageUI.IsVisible(PortesSubMenu, function()

                RageUI.Separator(' ')

                RageUI.Button("~w~Créer une porte", nil, {}, true, {
                    onSelected = function()
                        ESX.ShowNotification('~r~En dev..')
                    end
                })
                
            end)
        Citizen.Wait(0)
    end
end)

function iplMenu()
    RageUI.Visible(IplMainMenu, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(IplMainMenu) do
            Citizen.Wait(0)
            RageUI.IsVisible(IplMainMenu, function()
                if Manny and Manny.IPL_CATEGORIES and type(Manny.IPL_CATEGORIES) == "table" then
                    for category, ipls in pairs(Manny.IPL_CATEGORIES) do
                        RageUI.Button("📂 " .. category, nil, { RightLabel = "→→" }, true, {
                            onSelected = function()
                                iplCategoryMenu(category, ipls)
                            end
                        })
                    end
                else
                    RageUI.Separator("~r~Aucune catégorie IPL trouvée")
                end
            end)
        end
    end)
end

function iplCategoryMenu(category, ipls)
    if IplCategoryMenu and IplCategoryMenu.Title then
        IplCategoryMenu.Title = "IPL : " .. category
    end
    RageUI.Visible(IplCategoryMenu, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(IplCategoryMenu) do
            Citizen.Wait(0)

            RageUI.IsVisible(IplCategoryMenu, function()
                if ipls and type(ipls) == "table" then
                    for _, iplData in ipairs(ipls) do
                        RageUI.Button("🌍 " .. iplData.name, nil, { RightLabel = "→→" }, true, {
                            onSelected = function()
                                teleportToIPL(iplData.ipl, iplData.coords)
                            end
                        })
                    end
                else
                    RageUI.Separator("~r~Aucune IPL disponible")
                end

                RageUI.Button("⬅ Retour", nil, {}, true, {
                    onSelected = function()
                        RageUI.Visible(IplCategoryMenu, false)
                        iplMenu()
                    end
                })
            end)
        end
    end)
end

RegisterNetEvent('client:addChest', function(newChest)
    table.insert(chests, newChest)
    ESX.ShowNotification("~g~Un nouveau coffre a été ajouté.")
end)

function teleportToIPL(iplName, coords)
    if not iplName or type(iplName) ~= "string" then
        ESX.ShowNotification("~r~IPL invalide")
        return
    end

    if IsIplActive and IsIplActive(iplName) then
        RemoveIpl(iplName)
        ESX.ShowNotification("~y~IPL retiré: ~w~" .. iplName)
    else
        RequestIpl(iplName)
        ESX.ShowNotification("~g~IPL chargé: ~w~" .. iplName)
    end

    if coords and coords.x and coords.y and coords.z then
        local ped = PlayerPedId()
        SetEntityCoords(ped, coords.x, coords.y, coords.z, false, false, false, true)
    end
end

function loadChests()
    ESX.TriggerServerCallback('server:getAllChests', function(serverChests)
        chests = serverChests
        refreshMarkers()
    end)
end

function manageChestMenu_BROKEN_DUPLICATE(chest)
    currentMenu = "manageChestMenu"
    RageUI.Visible(mainmenu_manageChest, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(mainmenu_manageChest) do
            Citizen.Wait(0)

            RageUI.Button("📝 Modifier le nom", nil, {}, true, {
                onSelected = function()
                    local newName = exports["input"]:ShowSync("Entrez le nouveau nom :", chest.name)
                    if newName and newName ~= "" then
                        TriggerServerEvent("server:updateChestName", chest.id, newName)
                        chest.name = newName
                        ESX.ShowNotification("~g~Nom mis à jour.")
                        loadChests()
                    else
                        ESX.ShowNotification("~r~Nom invalide.")
                    end
                end
            })

            RageUI.Button("⚙️ Modifier le job", nil, {}, true, {
                onSelected = function()
                    local newJob = exports["input"]:ShowSync("Entrez le nouveau job (laisser vide pour aucun) :", chest.job or "")
                    TriggerServerEvent("server:updateChestJob", chest.id, newJob)
                    chest.job = newJob
                    ESX.ShowNotification("~g~Job mis à jour.")
                    loadChests()
                end
            })

            RageUI.Button("🌍 Se téléporter au coffre", nil, {}, true, {
                onSelected = function()
                    previousPosition = GetEntityCoords(PlayerPedId())
                    SetEntityCoords(PlayerPedId(), chest.coords.x, chest.coords.y, chest.coords.z)
                    ESX.ShowNotification(string.format("~g~Téléporté au coffre '%s'.", chest.name))
                end
            })

            RageUI.Button("↩️ Retourner à la position précédente", nil, {}, true, {
                onSelected = function()
                    if previousPosition then
                        SetEntityCoords(PlayerPedId(), previousPosition.x, previousPosition.y, previousPosition.z)
                        ESX.ShowNotification("~g~Retour à votre position précédente.")
                    else
                        ESX.ShowNotification("~r~Aucune position précédente enregistrée.")
                    end
                end
            })

            RageUI.Separator(string.format("ID: %d | Job: %s", chest.id, chest.job or "Aucun"))
            RageUI.Separator(string.format("Position: (%.2f, %.2f, %.2f)", chest.coords.x, chest.coords.y, chest.coords.z))
            RageUI.Separator(string.format("Slots: %d | Poids: %d", chest.slots or 0, chest.weight or 0))

            RageUI.Button("🔓 Ouvrir le coffre", nil, {}, true, {
                onSelected = function()
                    TriggerServerEvent("server:viewChestContents", chest.id)
                end
            })

            RageUI.Button("🔧 Modifier la taille (slots/poids)", nil, {}, true, {
                onSelected = function()
                    local newSlotsStr = exports["input"]:ShowSync("Nouveaux slots :", tostring(chest.slots or 50))
                    local newWeightStr = exports["input"]:ShowSync("Nouveau poids :", tostring(chest.weight or 100000))
                    local newSlots = tonumber(newSlotsStr)
                    local newWeight = tonumber(newWeightStr)
                    if newSlots and newWeight then
                        TriggerServerEvent("server:updateChestSize", chest.id, newSlots, newWeight)
                        chest.slots = newSlots
                        chest.weight = newWeight
                        ESX.ShowNotification("~g~Taille mise à jour (slots/poids).")
                        loadChests()
                    else
                        ESX.ShowNotification("~r~Valeurs invalides.")
                    end
                end
            })

            RageUI.Button("🗑️ Supprimer le coffre", nil, {}, true, {
                onSelected = function()
                    exports['fb_ui']:displayPrompt("Supprimer le coffre", "Voulez-vous supprimer ce coffre ?", false, {
                        {
                            text = "Supprimer le Coffre",
                            style = { color = "green", active = true, icon = "confirm" },
                            cb = function()
                                TriggerServerEvent("server:deleteChest", chest.id)
                                loadChests()
                                chestManagementMenu()
                                ESX.ShowNotification("~g~Coffre supprimé.")
                            end
                        },
                        {
                            text = "Ne pas Supprimer",
                            style = { color = "red", active = true, icon = "cancel" },
                            cb = function()
                                ESX.ShowNotification("Coffre ~r~non supprimé~w~ !")
                            end
                        },
                    })
                end
            })
        end
    end)
end

local currentMenu = nil
local name, label = "", ""

function renderJobMenu(jobs)
    currentMenu = "renderJobMenu"

    if not jobs or type(jobs) ~= "table" or #jobs == 0 then
        ESX.ShowNotification("Aucun job disponible.")
        return
    end

    RageUI.Visible(mainmenu_jobsgestion, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(mainmenu_jobsgestion) do
            Citizen.Wait(0)
            RageUI.IsVisible(mainmenu_jobsgestion, function()
                for _, job in ipairs(jobs) do
                    RageUI.Button(job.label, "⚙️", {}, true, {
                        onSelected = function()
                            manageJobMenu(job)
                        end
                    })
                end

                RageUI.Button("➕ Créer un nouveau job", nil, {}, true, {
                    onSelected = function()
                        createJobMenu(jobs)
                    end
                })

                if IsControlJustReleased(0, returnKey) then
                    serverManagementMenu()
                end
            end)
        end
    end)
end

function manageJobMenu(job)
    currentMenu = "manageJobMenu"
    RageUI.Visible(mainmenu_jobsgestion1, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(mainmenu_jobsgestion1) do
            Citizen.Wait(0)
            RageUI.IsVisible(mainmenu_jobsgestion1, function()
                RageUI.Button("✏️ Modifier le job", nil, {}, true, {
                    onSelected = function()
                        modifyJobMenu(job)
                    end
                })

                RageUI.Button("🗑️ Supprimer le job", nil, {}, true, {
                    onSelected = function()
                        deleteJob(job)
                    end
                })

                RageUI.Button("👔 Voir les grades", nil, {}, true, {
                    onSelected = function()
                        fetchJobGrades(job.name)
                    end
                })

                RageUI.Button("👤 Assigner ce job à un joueur", "Entrer l'ID serveur du joueur et le grade", {}, true, {
                    onSelected = function()
                        local targetIdStr = exports["input"]:ShowSync("ID serveur du joueur", "", 5, "small_text")
                        local gradeStr = exports["input"]:ShowSync("Grade (numérique)", "0", 2, "small_text")
                        local targetId = tonumber(targetIdStr)
                        local grade = tonumber(gradeStr) or 0
                        if not targetId then
                            ESX.ShowNotification("~r~ID serveur invalide.")
                            return
                        end
                        TriggerServerEvent("Manny:setPlayerJob", targetId, job.name, grade)
                    end
                })

                RageUI.Button("➕ Créer un grade", nil, {}, true, {
                    onSelected = function()
                        createGradeMenu(job.name)
                    end
                })

                if IsControlJustReleased(0, returnKey) then
                    fetchJobs()
                end
            end)
        end
    end)
end

function fetchJobGrades(jobName)
    TriggerServerEvent("Manny:getJobGrades", jobName)
end

RegisterNetEvent("client:receiveJobGrades", function(jobName, grades)
    if not grades or #grades == 0 then
        ESX.ShowNotification("~o~Aucun grade pour le job: " .. (jobName or "?"))
        return
    end
    renderJobGradesMenu(jobName, grades)
end)

function updateGradeSalary(gradeId, newSalary)
    TriggerServerEvent("Manny:updateGradeSalary", tonumber(gradeId), tonumber(newSalary))
end

function createJobMenu(jobs)
    currentMenu = "createJobMenu"
    RageUI.Visible(mainmenu_jobsgestion2, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(mainmenu_jobsgestion2) do
            Citizen.Wait(0)
            RageUI.IsVisible(mainmenu_jobsgestion2, function()
                RageUI.Button("Nom du job : " .. (name ~= "" and name or "Non défini"), nil, {}, true, {
                    onSelected = function()
                        name = exports["input"]:ShowSync("Nom du job", name, 50) or name
                    end
                })

                RageUI.Button("Label du job : " .. (label ~= "" and label or "Non défini"), nil, {}, true, {
                    onSelected = function()
                        label = exports["input"]:ShowSync("Label du job", label, 50) or label
                    end
                })

                RageUI.Button("✔️ Créer", nil, {}, true, {
                    onSelected = function()
                        if name ~= "" and label ~= "" then
                            TriggerServerEvent("Manny:createJob", name, label)
                            ESX.ShowNotification("✔️ Job créé avec succès.")
                            name, label = "", ""
                            renderJobMenu(jobs)
                        else
                            ESX.ShowNotification("⚠️ Veuillez remplir tous les champs.")
                        end
                    end
                })

                if IsControlJustReleased(0, returnKey) then
                    fetchJobs()
                end
            end)
        end
    end)
end

function renderJobGradesMenu(jobName, grades)
    currentMenu = "renderJobGradesMenu"
    RageUI.Visible(mainmenu_jobsgestion4, true)

    Citizen.CreateThread(function()
        while RageUI.Visible(mainmenu_jobsgestion4) do
            Citizen.Wait(0)
            RageUI.IsVisible(mainmenu_jobsgestion4, function()
                for _, grade in ipairs(grades) do
                    RageUI.Button(grade.label .. " ~w~(grade " .. tostring(grade.grade) .. ")", "Salaire actuel: ~g~" .. tostring(grade.salary) .. "$", {}, true, {
                        onSelected = function()
                            local newSalaryStr = exports["input"]:ShowSync("Nouveau salaire pour " .. grade.label, tostring(grade.salary), 6, "small_text")
                            local newSalary = tonumber(newSalaryStr)
                            if not newSalary then
                                ESX.ShowNotification("~r~Salaire invalide.")
                                return
                            end
                            updateGradeSalary(grade.id, newSalary)
                            fetchJobGrades(jobName)
                        end
                    })

                    RageUI.Button("✏️ Renommer ce grade", nil, {}, true, {
                        onSelected = function()
                            local newLabel = exports["input"]:ShowSync("Nouveau nom du grade", grade.label, 30, "small_text")
                            if not newLabel or newLabel == '' then
                                ESX.ShowNotification("~r~Nom invalide.")
                                return
                            end
                            TriggerServerEvent("Manny:renameJobGrade", grade.id, newLabel)
                            fetchJobGrades(jobName)
                        end
                    })

                    RageUI.Button("🗑️ Supprimer ce grade", nil, {}, true, {
                        onSelected = function()
                            TriggerServerEvent("Manny:deleteJobGrade", grade.id)
                            fetchJobGrades(jobName)
                        end
                    })
                end

                RageUI.Button("➕ Ajouter un nouveau grade", nil, {}, true, {
                    onSelected = function()
                        createGradeMenu(jobName)
                    end
                })

                if IsControlJustReleased(0, returnKey) then
                    manageJobMenu({ name = jobName })
                end
            end)
        end
    end)
end


RegisterNetEvent('client:removeChestMarker', function(chestId)
    for i, marker in ipairs(markers) do
        if marker.id == chestId then
            table.remove(markers, i)
            notify(string.format("~g~Le marqueur pour le coffre ID %d a été supprimé.", chestId))
            break
        end
    end
end)

function refreshMarkers()
    for _, marker in ipairs(markers) do
        RemoveBlip(marker.blip)
    end
    markers = {}

    for _, chest in ipairs(chests) do
        local blip = AddBlipForCoord(chest.coords)
        SetBlipSprite(blip, 1)
        SetBlipColour(blip, 2)
        SetBlipScale(blip, 0.8)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(chest.name)
        EndTextCommandSetBlipName(blip)

        table.insert(markers, { id = chest.id, blip = blip })
    end
end


function fetchJobs()
    jobsLoading = true
    RageUI.Visible(mainmenu_jobsgestion, true)
    Citizen.CreateThread(function()
        while jobsLoading and RageUI.Visible(mainmenu_jobsgestion) do
            Citizen.Wait(0)
            RageUI.IsVisible(mainmenu_jobsgestion, function()
                RageUI.Separator('~y~Chargement des jobs…')
                RageUI.Separator(' ')
                RageUI.Button('↩️ Retour', nil, {}, true, {
                    onSelected = function()
                        jobsLoading = false
                        RageUI.Visible(mainmenu_jobsgestion, false)
                    end
                })
            end)
        end
    end)
    TriggerServerEvent("Manny:getJobs")
end

RegisterNetEvent("client:receiveJobs", function(jobs)
    jobsLoading = false
    if not jobs or #jobs == 0 then
        Citizen.CreateThread(function()
            while RageUI.Visible(mainmenu_jobsgestion) do
                Citizen.Wait(0)
                RageUI.IsVisible(mainmenu_jobsgestion, function()
                    RageUI.Separator('~o~Aucun job disponible')
                    RageUI.Button('↩️ Retour', nil, {}, true, {
                        onSelected = function()
                            RageUI.Visible(mainmenu_jobsgestion, false)
                        end
                    })
                end)
            end
        end)
        ESX.ShowNotification("Aucun job disponible.")
        return
    end
    renderJobMenu(jobs)
end)


function OpenTrollAdminMenu(player)
    RageUI.Visible(JoueursTrollSubMenu, true)
    CreateThread(function()
        while true do
            RageUI.IsVisible(JoueursTrollSubMenu, function()

                RageUI.Separator(' ')

                RageUI.Button("~w~Faire un /me", nil, {}, true, {
                    onSelected = function()
                        local input = exports["input"]:ShowSync("Quel /me voulez-vous faire au joueur ?", true, 255, "small_text")

                        if input and input ~= "" then
                            local tgt = GetPlayerFromServerId(player.id)
                            if tgt == -1 then
                                ESX.ShowNotification("~r~Le joueur ciblé n'est pas connecté.")
                                return
                            end
                            ExecuteCommand('me ' .. player.id)
                            ESX.ShowNotification("~w~Action ~g~ effectuée ~w~!")
                        else
                            ESX.ShowNotification("~r~/me invalide.")
                        end
                    end
                })

                RageUI.Separator(' ')

                RageUI.Button("~w~Faire exploser le joueur", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:ExplodePlayer', player.id)
                        ESX.ShowNotification("~w~Le joueur a explosé ~g~avec succès ~w~!")
                    end
                })

                RageUI.Button("~w~Mettre le joueur en feu", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:SetPlayerOnFire', player.id)
                        ESX.ShowNotification("~w~Le joueur est maintenant en feu ~g~avec succès ~w~!")
                    end
                })

                RageUI.Button("~w~Arrêter la flamme du joueur", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:StopPlayerFire', player.id)
                        ESX.ShowNotification("~w~La flamme du joueur est ~g~éteinte ~w~!")
                    end
                })

                RageUI.Button("~w~Propulser le joueur en l'air", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:LaunchPlayer', player.id)
                        ESX.ShowNotification("~w~Le joueur a été propulsé en l'air ~g~avec succès ~w~!")
                    end
                })

                RageUI.Button("~w~Activer le screamer", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('ExecuteServerCommand', 'jumpscareon ' .. player.id)
                        ESX.ShowNotification("~w~Le scream a été affiché ~g~avec succès ~w~!")
                    end
                })

                RageUI.Button("~w~Retirer le screamer", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('ExecuteServerCommand', 'jumpscareoff ' .. player.id)
                        ESX.ShowNotification("~w~Le scream a été caché ~g~avec succès ~w~!")
                    end
                })
            end)

            if not RageUI.Visible(JoueursTrollSubMenu) then
                break
            end
            Wait(0)
        end
    end)
end

function openOfflinePlayerInteractionMenu(player)
    RageUI.Visible(JoueursOfflineInteractSubMenu, true)
    CreateThread(function()
        while true do
            RageUI.IsVisible(JoueursOfflineInteractSubMenu, function()

                RageUI.Separator('~w~Joueur : ~p~' .. player.name)

                RageUI.Separator(' ')

                RageUI.Button("~w~Copier la license", nil, {}, true, {
                    onSelected = function()
                        copyToClipboard(player.id)
                        ESX.ShowNotification("License copiée dans le presse-papier avec ~g~succès~w~.")
                    end
                })
                RageUI.Button("~p~Prendre le contrôle", "Vous allez temporairement adopter l'apparence et la position du joueur hors-ligne.", {}, not isImpersonatingOffline, {
                    onSelected = function()
                        TriggerServerEvent("admin:getOfflineCharacterFull", player.id)
                    end
                })

                RageUI.Button("~g~Téléporter sur sa position", "Se téléporter à la dernière position enregistrée du joueur (sans imitation).", {}, true, {
                    onSelected = function()
                        TriggerServerEvent('admin:getOfflinePosition', player.id)
                    end
                })

                if isImpersonatingOffline then
                    RageUI.Button("~r~Relâcher le contrôle", "Revenir à votre apparence et position initiales.", {}, true, {
                        onSelected = function()
                            exitOfflineImpersonation()
                        end
                    })
                end
                
            end)

            if not RageUI.Visible(JoueursOfflineInteractSubMenu) then
                break
            end
            Wait(0)
        end
    end)
end

function exitOfflineImpersonation()
    if not isImpersonatingOffline then
        ESX.ShowNotification("~y~Vous ne contrôlez actuellement aucun joueur hors-ligne.")
        return
    end
    if not impersonationBackup then
        ESX.ShowNotification("~r~Impossible de restaurer l'état précédent.")
        isImpersonatingOffline = false
        currentOfflineData = nil
        return
    end

    local restoreModel = impersonationBackup.model

    RequestModel(restoreModel)
    while not HasModelLoaded(restoreModel) do Wait(0) end

    SetPlayerModel(PlayerId(), restoreModel)
    SetModelAsNoLongerNeeded(restoreModel)

    if GetResourceState and GetResourceState('illenium-appearance') == 'started' and impersonationBackup.appearance then
        pcall(function() exports['illenium-appearance']:setPlayerAppearance(impersonationBackup.appearance) end)
    end

    if impersonationBackup.coords then
        SetEntityCoordsNoOffset(PlayerPedId(), impersonationBackup.coords.x, impersonationBackup.coords.y, impersonationBackup.coords.z, false, false, false)
    end
    if impersonationBackup.heading then
        SetEntityHeading(PlayerPedId(), impersonationBackup.heading)
    end

    if currentOfflineData and currentOfflineData.identifier then
        TriggerServerEvent("admin:saveOfflineCharacterChanges", currentOfflineData.identifier, currentOfflineData)
    end

    ESX.ShowNotification("Vous avez ~g~relâché~w~ le contrôle du joueur hors-ligne.")

    TriggerServerEvent("admin:restoreStaffAfterImpersonation")

    isImpersonatingOffline = false
    currentOfflineData = nil
    impersonationBackup = nil
end

function releaseOfflinePed(offlinePed)
    if DoesEntityExist(offlinePed) then
        local data = offlinePed._offlineData
        if data then
            TriggerServerEvent("admin:saveOfflineCharacterChanges", data.identifier, data)
        end
        DeleteEntity(offlinePed)
        ESX.ShowNotification("Vous avez relâché le joueur offline.")
    end
end

local function StartPpaPhoto()
    local playerPed = PlayerPedId()
    local startPosition = GetEntityCoords(playerPed)
    local startHeading = GetEntityHeading(playerPed)
    local cam = nil
    local draw = false
    local photoCoords = vector3(4.54, -664.56, 32.48)
    local heading = 181.84

    SetEntityCoords(playerPed, photoCoords.x, photoCoords.y, photoCoords.z, false, false, false, true)
    SetEntityHeading(playerPed, heading)
    FreezeEntityPosition(playerPed, true)

    if not cam then
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    end

    local camOffset = 2.1
    local camHeight = 0.3
    local camCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, camOffset, 0.0)
    SetCamCoord(cam, camCoords.x - 0.1, camCoords.y, camCoords.z + camHeight)
    SetCamFov(cam, 35.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 1500, true, true)

    draw = true
    CreateThread(function()
        while draw do
            DrawBox(2.9374, -664.4868, 31.58, 6.157, -664.1793, 38.1418, 20, 20, 20, 255)
            local coords = GetEntityCoords(playerPed)
            DrawLightWithRange(coords.x, coords.y, coords.z + 1.0, 255, 255, 255, 10.0, 1.0)
            Wait(0)
        end
    end)

    ExecuteCommand("e crossarms5")
    Wait(1500)
    local playerPedID = GetPlayerServerId(PlayerId())
    TriggerServerEvent('_CH:_CH_ID_CARD_SCREENSHOT', playerPedID, "ppa")
    if ESX and ESX.ShowNotification then
        ESX.ShowNotification("~g~Le permis vous a été délivré. Félicitations et bonne route !")
    end

    Wait(1500)
    draw = false
    RenderScriptCams(false, false, 0, true, true)
    if cam then
        DestroyCam(cam, false)
        cam = nil
    end
    FreezeEntityPosition(playerPed, false)
    SetEntityCoords(playerPed, startPosition.x, startPosition.y, startPosition.z, false, false, false, true)
    SetEntityHeading(playerPed, startHeading)
end



local function StartIDCardPhoto()
    local playerPed = PlayerPedId()
    local startPosition = GetEntityCoords(playerPed)
    local startHeading = GetEntityHeading(playerPed)
    local cam = nil
    local draw = false
    local photoCoords = vector3(4.54, -664.56, 32.48)
    local heading = 181.84

    SetEntityCoords(playerPed, photoCoords.x, photoCoords.y, photoCoords.z, false, false, false, true)
    SetEntityHeading(playerPed, heading)
    FreezeEntityPosition(playerPed, true)

    if not cam then
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    end

    local camOffset = 2.1
    local camHeight = 0.3
    local camCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, camOffset, 0.0)
    SetCamCoord(cam, camCoords.x - 0.1, camCoords.y, camCoords.z + camHeight)
    SetCamFov(cam, 35.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 1500, true, true)

    draw = true
    CreateThread(function()
        while draw do
            DrawBox(2.9374, -664.4868, 31.58, 6.157, -664.1793, 38.1418, 20, 20, 20, 255)
            local coords = GetEntityCoords(playerPed)
            DrawLightWithRange(coords.x, coords.y, coords.z + 1.0, 255, 255, 255, 10.0, 1.0)
            Wait(0)
        end
    end)

    ExecuteCommand("e crossarms5")
    Wait(1500)
    local playerPedID = GetPlayerServerId(PlayerId())
    TriggerServerEvent('_CH:_CH_ID_CARD_SCREENSHOT', playerPedID, "id_card")
    if ESX and ESX.ShowNotification then
        ESX.ShowNotification("~g~Le permis vous a été délivré. Félicitations et bonne route !")
    end

    Wait(1500)
    draw = false
    RenderScriptCams(false, false, 0, true, true)
    if cam then
        DestroyCam(cam, false)
        cam = nil
    end
    FreezeEntityPosition(playerPed, false)
    SetEntityCoords(playerPed, startPosition.x, startPosition.y, startPosition.z, false, false, false, true)
    SetEntityHeading(playerPed, startHeading)
end


local function StartDriverPhoto()
    local playerPed = PlayerPedId()

    local startPosition = GetEntityCoords(playerPed)
    local startHeading = GetEntityHeading(playerPed)

    local cam = nil
    local draw = false

    local photoCoords = vector3(4.54, -664.56, 32.48)
    local heading = 181.84

    SetEntityCoords(playerPed, photoCoords.x, photoCoords.y, photoCoords.z, false, false, false, true)
    SetEntityHeading(playerPed, heading)
    FreezeEntityPosition(playerPed, true)
    if not cam then
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    end
    local camOffset = 2.1
    local camHeight = 0.3
    local camCoords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, camOffset, 0.0)
    SetCamCoord(cam, camCoords.x - 0.1, camCoords.y, camCoords.z + camHeight)
    SetCamFov(cam, 35.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 1500, true, true)
    draw = true
    CreateThread(function()
        while draw do
            -- Cadre (boîte) autour du sujet
            DrawBox(2.9374, -664.4868, 31.58, 6.157, -664.1793, 38.1418, 20, 20, 20, 255)
            -- Lumière blanche douce au-dessus du joueur
            local coords = GetEntityCoords(playerPed)
            DrawLightWithRange(coords.x, coords.y, coords.z + 1.0, 255, 255, 255, 10.0, 1.0)
            Wait(0)
        end
    end)

    ExecuteCommand("e crossarms5")
    Wait(1500)
    local playerPedID = GetPlayerServerId(PlayerId())
    TriggerServerEvent('_CH:_CH_ID_CARD_SCREENSHOT', playerPedID, "driver_license")
    if ESX and ESX.ShowNotification then
        ESX.ShowNotification("~g~Le permis vous a été délivré. Félicitations et bonne route !")
    end
    Wait(1500)
    draw = false
    RenderScriptCams(false, false, 0, true, true)
    if cam then
        DestroyCam(cam, false)
        cam = nil
    end
    FreezeEntityPosition(playerPed, false)
    SetEntityCoords(playerPed, startPosition.x, startPosition.y, startPosition.z, false, false, false, true)
    SetEntityHeading(playerPed, startHeading)
end

RegisterNetEvent('admin:ppaStartPhoto')
AddEventHandler('admin:ppaStartPhoto', function()
    StartPpaPhoto()
end)

RegisterNetEvent('admin:IDCardStartPhoto')
AddEventHandler('admin:IDCardStartPhoto', function()
    StartIDCardPhoto()
end)

RegisterNetEvent('admin:DriverStartPhoto')
AddEventHandler('admin:DriverStartPhoto', function()
    StartDriverPhoto()
end)


local currentVehiclesList = {}
local selectedVehicle = nil

RegisterNetEvent('MannyAdmin:receivePlayerVehicles')
AddEventHandler('MannyAdmin:receivePlayerVehicles', function(vehicles)
    currentVehiclesList = vehicles
end)

function openPlayerInteractionMenu(player)
    local playerIdOpenInteractionMenu = GetPlayerFromServerId(player.id)
    local targetPedVehicleAdmin = GetPlayerPed(playerIdOpenInteractionMenu)

    
    PlayerIDGroupeAjouter = player.id
    TriggerServerEvent('MannyAdmin:GetPlayerLicense', PlayerIDGroupeAjouter)

    RageUI.Visible(JoueursInteractSubMenu, true)

    CreateThread(function()
        while RageUI.Visible(JoueursInteractSubMenu) or RageUI.Visible(JoueursInfosSubMenu) or RageUI.Visible(JoueursVehiclesSubMenu) or RageUI.Visible(JoueursVehicleActionsSubMenu) do
            Citizen.Wait(0)
            RageUI.IsVisible(JoueursInteractSubMenu, function()
                RageUI.Button("Joueur", nil, {RightLabel = player.name}, true, {})
                
                RageUI.Button("ℹ️ Informations joueur", nil, {RightLabel = "→→"}, true, {}, JoueursInfosSubMenu)
                RageUI.Button("🚗 Véhicules du joueur", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:getPlayerVehicles', player.id)
                    end
                }, JoueursVehiclesSubMenu)

                RageUI.Separator(' ')
                RageUI.Button("~w~Téléportation vers le joueur", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:teleportToPlayer', player.id)
                        ESX.ShowNotification("~p~Téléportation vers " .. player.name)
                    end
                })

                RageUI.Button("~w~Téléportation vers vous", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:teleportToMe', player.id)
                        ESX.ShowNotification("~p~Téléportation du joueur vers vous.")
                    end
                })

                RageUI.Button("~w~Ramener à sa dernière position", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:returnToLastPosition', player.id)
                        ESX.ShowNotification("~g~Retour du joueur à sa dernière position.")
                    end
                })

                RageUI.Button("~w~Se téléporter dans son véhicule", "Si le joueur est dans une voiture, vous téléporte à bord.", {}, true, {
                    onSelected = function()
                        local function tryWarpIntoVehicle()
                            local targetId = GetPlayerFromServerId(player.id)
                            if targetId == -1 then
                                return false, "~r~Joueur hors portée. Téléportez-vous d'abord vers lui."
                            end
                            local targetPed = GetPlayerPed(targetId)
                            if targetPed == 0 then
                                return false, "~r~Joueur introuvable."
                            end
                            if not IsPedInAnyVehicle(targetPed, false) then
                                return false, "~r~Le joueur n'est pas dans un véhicule."
                            end
                            local vehicle = GetVehiclePedIsIn(targetPed, false)
                            if vehicle == 0 then
                                return false, "~r~Véhicule introuvable."
                            end

                            local myPed = PlayerPedId()
                            local maxPassengers = GetVehicleMaxNumberOfPassengers(vehicle)

                            local seatChosen = nil
                            if IsVehicleSeatFree(vehicle, 0) then
                                seatChosen = 0
                            else
                                for seat = 1, maxPassengers do
                                    if IsVehicleSeatFree(vehicle, seat) then
                                        seatChosen = seat
                                        break
                                    end
                                end
                            end

                            if not seatChosen then
                                return false, "~r~Aucun siège libre dans le véhicule."
                            end

                            NetworkRequestControlOfEntity(vehicle)
                            TaskWarpPedIntoVehicle(myPed, vehicle, seatChosen)
                            return true, ("~g~Vous avez été téléporté dans le véhicule de %s"):format(player.name)
                        end

                        local ok, msg = tryWarpIntoVehicle()
                        if not ok then
                            -- Tentative de fallback: se téléporter vers le joueur, puis réessayer
                            if msg and string.find(msg, "Joueur hors portée") then
                                TriggerServerEvent('MannyAdmin:teleportToPlayer', player.id)
                                Citizen.Wait(1000)
                                ok, msg = tryWarpIntoVehicle()
                            end
                        end
                        ESX.ShowNotification(msg or (ok and "~g~Opération réussie" or "~r~Opération impossible"))
                    end
                })
                
                RageUI.Button("~w~Spectate le joueur", nil, {}, true, {
                    onSelected = function()
                        local targetPed = GetPlayerPed(GetPlayerFromServerId(player.id))
                        if targetPed ~= 0 then
                            NetworkSetInSpectatorMode(true, targetPed)
                            ESX.ShowNotification("~b~Spectate activé sur " .. player.name .. "~s~. ~c~Appuyez X pour arrêter.")
                        else
                            ESX.ShowNotification("~r~Joueur introuvable.")
                        end
                    end
                })

                RageUI.Separator(' ')
                
                RageUI.Button("~w~Point sur la carte", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:requestPlayerCoords', player.id)
                    end
                })

                adminModActionItems = {"DM le joueur", "Freeze le joueur", "Unfreeze le joueur"}
                adminModActionIndex = adminModActionIndex or 1
                RageUI.List("~w~Actions modération", adminModActionItems, adminModActionIndex, nil, {}, true, {
                    onListChange = function(Index, _)
                        adminModActionIndex = Index
                    end,
                    onSelected = function(Index, _)
                        local choice = adminModActionItems[Index]
                        if choice == "DM le joueur" then
                            local input = exports["input"]:ShowSync("Que voulez-vous dire au joueur ?", true, 255, "small_text")
                            if input and input ~= "" then
                                ESX.ShowNotification("~g~Message enregistré !")
                                TriggerServerEvent('MannyAdmin:sendDMToPlayer', player.id, input)
                            else
                                ESX.ShowNotification("~r~Message invalide.")
                            end
                        elseif choice == "Freeze le joueur" then
                            TriggerServerEvent('MannyAdmin:FreezePlayer', player.id)
                            ESX.ShowNotification("Vous avez freeze " .. player.name)
                        elseif choice == "Unfreeze le joueur" then
                            TriggerServerEvent('MannyAdmin:UnFreezePlayer', player.id)
                            ESX.ShowNotification("Vous avez unfreeze " .. player.name)
                        end
                    end
                })

                RageUI.Button("Inventaire", nil, {}, true, {
                    onSelected = function()
                        local targetId = player.id
                        local opened = exports.ox_inventory:openInventory('player', targetId)
                        if not opened then
                            ESX.ShowNotification("~r~Impossible d'ouvrir l'inventaire de " .. player.name)
                        end
                    end
                })

                RageUI.Button("Menu Skin", nil, {}, true, {
                    onSelected = function()
                        TriggerServerEvent('MannyAdmin:openAppearanceMenuForPlayer', player.id)
                        ESX.ShowNotification("~p~Ouverture du menu d'apparence pour " .. player.name)
                    end
                })

                RageUI.Button("~w~Ouvrir BarberShop", nil, {}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        Citizen.Wait(1000)
                        ExecuteCommand('barbermenu '..' '..targetServerId)
                    end
                })
                RageUI.Button("~w~Ouvrir TattooShop", nil, {}, true, {
                    onSelected = function()
                        RageUI.CloseAll()
                        Citizen.Wait(1000)
                        ExecuteCommand('tattoomenu '..' '..targetServerId)
                    end
                })

                RageUI.Button("~o~🤡 Menu Troll", nil, {}, true, {
                    onSelected = function()
                        RageUI.Visible(JoueursInteractSubMenu, false)
                        OpenTrollAdminMenu(player)
                    end
                })

                if not isWatching then
                    RageUI.Button("~o~🖥️ Regarder", nil, {}, true, {
                        onSelected = function()
                            ExecuteCommand('watch ' .. player.id)
                            isWatching = true
                            watchingTarget = player.id
                        end
                    })
                end
                
                if isWatching then
                    RageUI.Button("~o~🖥️ Arrêter de regarder", nil, {}, true, {
                        onSelected = function()
                            ExecuteCommand('watch ' .. player.id)
                            isWatching = false
                            watchingTarget = nil
                        end
                    })
                end
                RageUI.Separator(' ')

                adminActionItems = adminActionItems or {"Revive","Heal","Feed","Donner armure","Retirer armure"}
                adminActionIndex = adminActionIndex or 1
                RageUI.List("~w~Actions joueur", adminActionItems, adminActionIndex, nil, {}, true, {
                    onListChange = function(Index, _)
                        adminActionIndex = Index
                    end,
                    onSelected = function(Index, _)
                        local choice = adminActionItems[Index]
                        if choice == "Revive" then
                            ExecuteCommand('revive ' .. player.id)
                            ESX.ShowNotification("Vous avez revive " .. player.name)
                        elseif choice == "Heal" then
                            ExecuteCommand('heal ' .. player.id)
                            ESX.ShowNotification("Vous avez heal " .. player.name)
                        elseif choice == "Feed" then
                            ExecuteCommand('feed ' .. player.id)
                            ESX.ShowNotification("Vous avez feed " .. player.name)
                        elseif choice == "Donner armure" then
                            TriggerServerEvent('MannyAdmin:GiveArmor', player.id)
                            ESX.ShowNotification("Vous avez donné de l'armure à " .. player.name)
                        elseif choice == "Retirer armure" then
                            TriggerServerEvent('MannyAdmin:RemoveArmor', player.id)
                            ESX.ShowNotification("Vous avez retiré l'armure de " .. player.name)
                        end
                    end
                })

                RageUI.Separator(' ')

                adminActionItems2 = {"Carte d'identité", "PPA", "Permis"}
                adminActionIndex2 = adminActionIndex2 or 1
                RageUI.List("~w~Documents joueur", adminActionItems2, adminActionIndex2, nil, {}, true, {
                    onListChange = function(Index, _)
                        adminActionIndex2 = Index
                    end,
                    onSelected = function(Index, _)
                        local choice = adminActionItems2[Index]
                        if choice == "Carte d'identité" then
                            ESX.ShowNotification("Vous avez donné une carte d'identité à " .. player.name)
                            TriggerServerEvent("admin:giveID", player.id)
                        elseif choice == "PPA" then
                            TriggerServerEvent("admin:givePPA", player.id)
                            ESX.ShowNotification("Vous avez donné un PPA à " .. player.name)
                        elseif choice == "Permis" then
                            TriggerServerEvent("admin:givePermis", player.id)
                            ESX.ShowNotification("Vous avez donné un permis à " .. player.name)
                        end
                    end
                })
                               
                RageUI.Button("~w~Donner un item au joueur", nil, {}, true, {
                    onSelected = function()
                        local OwnPlayerID = GetPlayerServerId(PlayerId())
                        RageUI.CloseAll()
                        Citizen.Wait(1000)
                        TriggerServerEvent('manny:GiveItemInventory', OwnPlayerID, player.id, false)
                    end
                })

                RageUI.Button("~w~Kick le joueur", nil, {}, true, {
                    onSelected = function()
                        local reason = exports["input"]:ShowSync("Raison du kick", true, 120, "small_text")
                        if not reason or reason == "" then
                            ESX.ShowNotification("~y~Aucune raison fournie. Utilisation de la valeur par défaut.")
                            reason = "Kick par staff"
                        end
                        TriggerServerEvent('MannyAdmin:KickPlayer', player.id, reason)
                        ESX.ShowNotification("Vous avez kick " .. (player.name or 'joueur') .. " (~o~"..reason.."~s~)")
                    end
                })

                RageUI.Button("~w~Bannir le joueur", nil, {}, true, {
                    onSelected = function()
                        local reason = exports["input"]:ShowSync("Raison du ban", true, 120, "small_text")
                        if not reason or reason == "" then reason = "Ban par staff" end

                        local banType = exports["input"]:ShowSync("Type de ban (temp/perma)", true, 10, "small_text")
                        if not banType or banType == "" then
                            ESX.ShowNotification("~r~Type de ban invalide.")
                            return
                        end
                        banType = string.lower(banType)

                        local isPermanent = (banType == 'perma' or banType == 'def' or banType == 'definitif')
                        local expiresAtStr = nil
                        if not isPermanent then
                            expiresAtStr = exports["input"]:ShowSync("Date fin (JJ/MM/AAAA HH:MM)", true, 16, "small_text")
                            if not expiresAtStr or expiresAtStr == "" then
                                ESX.ShowNotification("~r~Date de fin manquante.")
                                return
                            end
                        end

                        TriggerServerEvent('MannyAdmin:BanPlayer', player.id, reason, isPermanent, expiresAtStr)
                        if isPermanent then
                            ESX.ShowNotification("Vous avez banni définitivement " .. (player.name or 'joueur') .. " (~o~"..reason.."~s~)")
                        else
                            ESX.ShowNotification("Vous avez banni temporairement " .. (player.name or 'joueur') .. " jusqu'au ~y~"..expiresAtStr.."~s~ (~o~"..reason.."~s~)")
                        end
                    end
                })
            end)

            RageUI.IsVisible(JoueursInfosSubMenu, function()
                RageUI.Separator('~w~Joueur : ~p~' .. player.name)

                requestPlayerInfoOnce(player.id)
                local info = playerInfoCache[player.id] or {}
                local firstName = info.firstName or "Prénom"
                local lastName = info.lastName or "Nom"
                local dob = info.dateofbirth or "Inconnu"
                local sexCode = info.sex or "Inconnu"
                local sex = (sexCode == "m" or sexCode == "M") and "Homme" or ((sexCode == "f" or sexCode == "F") and "Femme" or sexCode)
                local lastSeen = info.last_seen or "Inconnue"

                local targetPed = GetPlayerPed(GetPlayerFromServerId(player.id))
                local pedName = "Inconnu"
                if targetPed and targetPed ~= 0 then
                    local pedHash = GetEntityModel(targetPed)
                    if pedHash == GetHashKey("mp_m_freemode_01") then
                        pedName = "mp_m_freemode_01"
                    elseif pedHash == GetHashKey("mp_f_freemode_01") then
                        pedName = "mp_f_freemode_01"
                    else
                        pedName = tostring(pedHash)
                    end
                end

                RageUI.Button("Id du personnage", nil, {RightLabel = tostring(player.id)}, true, {})
                RageUI.Button("Prénom", nil, {RightLabel = tostring(firstName)}, true, {
                    onSelected = function()
                        local newFirstName = exports["input"]:ShowSync("Nouveau Prénom", true, 20, "small_text")
                        if newFirstName then
                            TriggerServerEvent('MannyAdmin:updatePlayerInfo', player.id, 'firstname', newFirstName)
                            -- Force local update for UI feedback
                            if playerInfoCache[player.id] then
                                playerInfoCache[player.id].firstName = newFirstName
                            end
                        end
                    end
                })
                RageUI.Button("Nom", nil, {RightLabel = tostring(lastName)}, true, {
                    onSelected = function()
                        local newLastName = exports["input"]:ShowSync("Nouveau Nom", true, 20, "small_text")
                        if newLastName then
                            TriggerServerEvent('MannyAdmin:updatePlayerInfo', player.id, 'lastname', newLastName)
                            if playerInfoCache[player.id] then
                                playerInfoCache[player.id].lastName = newLastName
                            end
                        end
                    end
                })
                RageUI.Button("Nom du créateur", nil, {RightLabel = tostring(player.name)}, true, {})
                local createdAtStr = playerInfoCache[player.id] and playerInfoCache[player.id].created_at or "Inconnue"
                local lastSeenStr = lastSeen or "Inconnue"
                RageUI.Button("Date de création", nil, {RightLabel = tostring(createdAtStr)}, true, {})
                RageUI.Button("Dernière utilisation", nil, {RightLabel = tostring(lastSeenStr)}, true, {})
                RageUI.Button("Date de Naissance", nil, {RightLabel = tostring(dob)}, true, {
                    onSelected = function()
                        local newDob = exports["input"]:ShowSync("Date (YYYY-MM-DD)", true, 10, "small_text")
                        if newDob then
                            TriggerServerEvent('MannyAdmin:updatePlayerInfo', player.id, 'dateofbirth', newDob)
                            if playerInfoCache[player.id] then
                                playerInfoCache[player.id].dateofbirth = newDob
                            end
                        end
                    end
                })
                RageUI.Button("Sexe", nil, {RightLabel = tostring(sex)}, true, {
                    onSelected = function()
                        local newSex = exports["input"]:ShowSync("Sexe (m/f)", true, 1, "small_text")
                        if newSex and (newSex == 'm' or newSex == 'M' or newSex == 'f' or newSex == 'F') then
                            local finalSex = string.lower(newSex)
                            TriggerServerEvent('MannyAdmin:updatePlayerInfo', player.id, 'sex', finalSex)
                            if playerInfoCache[player.id] then
                                playerInfoCache[player.id].sex = finalSex
                            end
                        else
                            ESX.ShowNotification("~r~Format invalide. Utilisez 'm' ou 'f'.")
                        end
                    end
                })
                RageUI.Button("Ped", nil, {RightLabel = tostring(pedName)}, true, {})

            end)

            RageUI.IsVisible(JoueursVehiclesSubMenu, function()
                RageUI.Separator('~w~Véhicules de : ~p~' .. player.name)
                
                if #currentVehiclesList == 0 then
                    RageUI.Separator("~r~Aucun véhicule trouvé")
                else
                    for _, vehicle in ipairs(currentVehiclesList) do
                        local label = vehicle.plate
                        local vehicleData = json.decode(vehicle.vehicle)
                        local modelLabel = "Inconnu"
                        if vehicleData and vehicleData.model then
                            modelLabel = GetDisplayNameFromVehicleModel(vehicleData.model)
                        end
                        label = label .. " (" .. modelLabel .. ")"
                        
                        RageUI.Button("🚘 " .. label, "Type: " .. (vehicle.type or 'auto') .. " | Job: " .. (vehicle.job or 'Aucun'), {RightLabel = "Actions →→"}, true, {
                            onSelected = function()
                                selectedVehicle = vehicle
                            end
                        }, JoueursVehicleActionsSubMenu)
                    end
                end
            end)

            RageUI.IsVisible(JoueursVehicleActionsSubMenu, function()
                if selectedVehicle then
                    RageUI.Separator("Plaque : " .. selectedVehicle.plate)
                    
                    RageUI.Button("Faire apparaître (Spawn)", "Fait apparaître le véhicule à côté de vous", {}, true, {
                        onSelected = function()
                            exports['fb_ui']:displayPrompt("Véhicule", "Faire apparaître ce véhicule ?", false, {
                                {
                                    text = 'Confirmer',
                                    style = { color = 'green', active = true, icon = 'confirm' },
                                    cb = function()
                                        local playerPed = PlayerPedId()
                                        local coords = GetEntityCoords(playerPed)
                                        local heading = GetEntityHeading(playerPed)
                                        local vehicleData = json.decode(selectedVehicle.vehicle)
                                        
                                        ESX.Game.SpawnVehicle(vehicleData.model, coords, heading, function(callback_vehicle)
                                            ESX.Game.SetVehicleProperties(callback_vehicle, vehicleData)
                                            SetVehicleNumberPlateText(callback_vehicle, selectedVehicle.plate)
                                            TaskWarpPedIntoVehicle(playerPed, callback_vehicle, -1)
                                            ESX.ShowNotification("~g~Véhicule apparu !")
                                        end)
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

                    RageUI.Button("~r~Supprimer définitivement", "Supprime le véhicule de la base de données (Irréversible)", {}, true, {
                        onSelected = function()
                            local confirm = exports["input"]:ShowSync("Ecrivez 'OUI' pour confirmer la suppression", true, 10, "small_text")
                            if confirm == 'OUI' then
                                TriggerServerEvent('MannyAdmin:deleteVehicleDB', selectedVehicle.plate)
                                RageUI.GoBack()
                                -- Refresh list
                                TriggerServerEvent('MannyAdmin:getPlayerVehicles', player.id)
                            else
                                ESX.ShowNotification("~r~Suppression annulée.")
                            end
                        end
                    })
                end
            end)
        end
    end)
end


RegisterNetEvent('checkPlayerVehicleStatusClient')
AddEventHandler('checkPlayerVehicleStatusClient', function(adminId)
    local playerPed = PlayerPedId()
    local isInVehicle = IsPedInAnyVehicle(playerPed, false)
    local vehicle = nil

    if isInVehicle then
        vehicle = GetVehiclePedIsIn(playerPed, false)
    end

    TriggerServerEvent('returnPlayerVehicleStatus', adminId, isInVehicle, vehicle)
end)

RegisterNetEvent('MannyAdmin:AdminVehicleMenu2')
AddEventHandler('MannyAdmin:AdminVehicleMenu2', function(adminId, vehicle)
        TriggerServerEvent('MannyAdmin:AdminVehicleMenu')
end)


-- Commande pour ouvrir le sous-menu Informations joueur (sur soi-même)
RegisterCommand('joueurinfos', function()
    local pid = PlayerId()
    local playerData = {
        id = GetPlayerServerId(pid),
        name = GetPlayerName(pid)
    }
    openPlayerInteractionMenu(playerData)
    RageUI.Visible(JoueursInfosSubMenu, true)
end)


RegisterNetEvent('custom:restoreHungerThirst')
AddEventHandler('custom:restoreHungerThirst', function()
    TriggerEvent('esx_status:set', 'hunger', 1000000)
    TriggerEvent('esx_status:set', 'thirst', 1000000)
    ESX.ShowNotification("Votre faim et votre soif ont été restaurées.")
end)


local currentVehicleData = {
    id = 0,
    model = "Inconnu",
    plate = "Inconnu", 
    characterId = "Aucun",
    groupId = 791,
    instance = "Aucune",
    resaleBlocked = false
}

function OpenAdminVehicleMenu()
    if currentVehicle then
        local vehicleModel = GetEntityModel(currentVehicle)
        local vehiclePlate = GetVehicleNumberPlateText(currentVehicle)
        local vehicleDisplayName = GetDisplayNameFromVehicleModel(vehicleModel) or "Inconnu"
        
        currentVehicleData.model = vehicleDisplayName
        currentVehicleData.plate = vehiclePlate
        currentVehicleData.id = NetworkGetNetworkIdFromEntity(currentVehicle)
        
        TriggerServerEvent('admin:getVehicleFullInfo', vehiclePlate)
    end

    RageUI.Visible(VehicleInteractSubMenu, true)
    CreateThread(function()
        while true do
            RageUI.IsVisible(VehicleInteractSubMenu, function()
                
                RageUI.Separator("~y~GESTION D'UNE VOITURE")
                RageUI.Separator("~w~Informations")
                
                RageUI.Button("Id du véhicule", nil, {RightLabel = tostring(currentVehicleData.id)}, true, {})
                RageUI.Button("Modèle", nil, {RightLabel = currentVehicleData.model}, true, {})
                RageUI.Button("Plaque", nil, {RightLabel = currentVehicleData.plate}, true, {})
                RageUI.Button("Id du personnage", nil, {RightLabel = currentVehicleData.characterId}, true, {})
                RageUI.Button("~r~Groupe lié", nil, {RightLabel = tostring(currentVehicleData.groupId)}, true, {})
                RageUI.Button("Instance", nil, {RightLabel = currentVehicleData.instance}, true, {})
                
                RageUI.Separator("~w~Management")
                
                RageUI.Button("Coffre", nil, {RightLabel = ">>>"}, true, {
                    onSelected = function()
                        if currentVehicle then
                            local vehiclePlate = GetVehicleNumberPlateText(currentVehicle)
                            local OuvertureCoffre = exports.ox_inventory:openInventory('stash', 'vehicle-' .. vehiclePlate)
                            if not OuvertureCoffre then
                                TriggerServerEvent('manny:CreateTrunk', vehiclePlate)
                                exports.ox_inventory:openInventory('stash', 'vehicle-' .. vehiclePlate)
                            end
                        end
                    end
                })
                
                RageUI.Button("Boîte à gant", nil, {RightLabel = ">>>"}, true, {
                    onSelected = function()
                        if currentVehicle then
                            local plate = GetVehicleNumberPlateText(currentVehicle)
                            local opened = exports.ox_inventory:openInventory('stash', 'glovebox-' .. plate)
                            if not opened then
                                TriggerServerEvent('manny:CreateGlovebox', plate)
                                exports.ox_inventory:openInventory('stash', 'glovebox-' .. plate)
                            end
                        else
                            ESX.ShowNotification("~r~Aucun véhicule trouvé.")
                        end
                    end
                })
                
                RageUI.Separator("~w~Actions")
                
                RageUI.Button("Attribuer à", nil, {RightLabel = "< Joueur proche >"}, true, {
                    onSelected = function()
                        if currentVehicle then
                            local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                            if closestPlayer ~= -1 and closestDistance <= 5.0 then
                                local targetServerId = GetPlayerServerId(closestPlayer)
                                local vehiclePlate = GetVehicleNumberPlateText(currentVehicle)
                                TriggerServerEvent('admin:assignVehicleToPlayer', vehiclePlate, targetServerId)
                                ESX.ShowNotification("~g~Véhicule attribué au joueur proche!")
                            else
                                ESX.ShowNotification("~r~Aucun joueur à proximité.")
                            end
                        end
                    end
                })
                
                RageUI.Checkbox("Bloquer la revente", nil, currentVehicleData.resaleBlocked, {}, {
                    onChecked = function()
                        currentVehicleData.resaleBlocked = true
                        if currentVehicle then
                            local vehiclePlate = GetVehicleNumberPlateText(currentVehicle)
                            TriggerServerEvent('admin:toggleVehicleResale', vehiclePlate, true)
                            ESX.ShowNotification("~r~Revente bloquée pour ce véhicule.")
                        end
                    end,
                    onUnChecked = function()
                        currentVehicleData.resaleBlocked = false
                        if currentVehicle then
                            local vehiclePlate = GetVehicleNumberPlateText(currentVehicle)
                            TriggerServerEvent('admin:toggleVehicleResale', vehiclePlate, false)
                            ESX.ShowNotification("~g~Revente autorisée pour ce véhicule.")
                        end
                    end
                })

                RageUI.Separator(' ')

                RageUI.Button("~w~Supprimer le véhicule", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        if currentVehicle then
                            local vehicleNetId = NetworkGetNetworkIdFromEntity(currentVehicle)
                            TriggerServerEvent('admin:deleteVehicle', vehicleNetId)
                            currentVehicle = nil
                            isAdminMenuOpen = false
                        end
                    end
                })
                
                RageUI.Button("~w~Réparer le véhicule", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        if currentVehicle then
                            local vehicleNetId = NetworkGetNetworkIdFromEntity(currentVehicle)
                            TriggerServerEvent('admin:repairVehicle', vehicleNetId)
                        end
                    end
                })

                RageUI.Button("~w~Mettre le véhicule sur le dos", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        if currentVehicle then
                            local vehicleNetId = NetworkGetNetworkIdFromEntity(currentVehicle)
                            TriggerServerEvent('MannyAdmin:FlipVehicle', vehicleNetId)
                            ESX.ShowNotification("~w~Le véhicule a été retourné ~g~avec succès ~w~!")
                        end
                    end
                })

                RageUI.Button("~w~Téléporter le véhicule ici", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        if currentVehicle then
                            local playerPed = PlayerPedId()
                            local playerCoords = GetEntityCoords(playerPed)
                            local vehicleNetId = NetworkGetNetworkIdFromEntity(currentVehicle)
                            TriggerServerEvent('MannyAdmin:TeleportVehicle', vehicleNetId, playerCoords)
                            ESX.ShowNotification("~w~Le véhicule a été téléporté ~g~avec succès ~w~!")
                        else
                            ESX.ShowNotification("~r~Aucun véhicule trouvé.")
                        end
                    end
                })

                RageUI.Button("~w~Changer la plaque", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        if currentVehicle then
                            local newPlate = exports["input"]:ShowSync("Entrez la nouvelle plaque du véhicule", true, 8, "small_text")
                
                            if newPlate and newPlate ~= "" then
                                ESX.ShowNotification("~w~Nouvelle plaque ~g~enregistrée : " .. newPlate)
                                local vehicleNetId = NetworkGetNetworkIdFromEntity(currentVehicle)
                                TriggerServerEvent('MannyAdmin:ChangeVehiclePlate', vehicleNetId, newPlate)
                                currentVehicleData.plate = newPlate
                            else
                                ESX.ShowNotification("~r~Plaque invalide.")
                            end
                        end
                    end
                })

                RageUI.Button("~w~Rentrer dans son véhicule", nil, {RightLabel = "→→"}, true, {
                    onSelected = function()
                        if currentVehicle then
                            local playerPed = PlayerPedId()
                            local maxSeats = GetVehicleModelNumberOfSeats(GetEntityModel(currentVehicle))
                
                            local seatFound = false
                            for seat = -1, maxSeats - 2 do
                                if IsVehicleSeatFree(currentVehicle, seat) then
                                    TaskWarpPedIntoVehicle(playerPed, currentVehicle, seat)
                                    ESX.ShowNotification("~w~Vous êtes rentrés dans le véhicule avec ~g~succès ~w~! (Place " .. seat .. ")")
                                    seatFound = true
                                    break
                                end
                            end
                
                            if not seatFound then
                                ESX.ShowNotification("~r~Aucune place libre dans le véhicule.")
                            end
                        else
                            ESX.ShowNotification("~r~Aucun véhicule trouvé.")
                        end
                    end
                })

            end)

            if not RageUI.Visible(VehicleInteractSubMenu) then
                break
            end
            Wait(0)
        end
    end)
end


local playerGroupCheckResult = nil


exports('isPlayerInGroup', function(playerLicense, groupId)

    playerGroupCheckResult = nil

    TriggerServerEvent('MannyAdmin:CheckPlayerGroupByLicense', playerLicense, groupId)

    Citizen.Wait(500)  

    return playerGroupCheckResult 
end)

RegisterNetEvent('MannyAdmin:CheckPlayerGroupResponse')
AddEventHandler('MannyAdmin:CheckPlayerGroupResponse', function(isInGroup)
    playerGroupCheckResult = isInGroup
end)

CreateThread(function()
    SwitchTrainTrack(0, true)
    SwitchTrainTrack(3, true)
    N_0x21973bbf8d17edfa(0, 120000)
    SetRandomTrains(true)
end)

CreateThread(function()
    Wait(1000) -- Wait for ESX
    loadChests()
    while true do
        local sleep = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        if chests and #chests > 0 then
            for _, chest in ipairs(chests) do
                local dist = #(playerCoords - chest.coords)

                if dist < 10.0 then
                    sleep = 0
                    DrawMarker(2, chest.coords.x, chest.coords.y, chest.coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.3, 0, 255, 0, 100, false, true, 2, nil, nil, false)
                    
                    if dist < 2.0 then
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le coffre ~b~" .. chest.name)
                        if IsControlJustReleased(0, 38) then
                            exports.ox_inventory:openInventory('stash', tostring(chest.id))
                        end
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

RegisterNetEvent('client:updateChestMarker', function(id, newName)
    for _, chest in ipairs(chests) do
        if chest.id == id then
            chest.name = newName
            break
        end
    end
    refreshMarkers()
end)