-------------------------------------
-- ESX Multi-Character (Client)
-- Version RageUI
-------------------------------------

-- 🔧 Récupération de l’objet partagé ESX selon le framework défini dans Config
local frameworkExport = exports[Config.Framework]
local ESX = frameworkExport:getSharedObject()

-- 🌍 Variables globales
local characters = {}      -- Liste des personnages
local dataLoaded = false   -- Indicateur de chargement
local menuCam = nil        -- Caméra du menu
local mainMenu = RageUI.CreateMenu("Personnages", "CHOIX DU PERSONNAGE")
local isMenuOpen = false
local canCreateCached = nil
local lastCreateCheck = 0

local function FetchCanCreate()
    -- Throttle to avoid network overflow
    if GetGameTimer() - lastCreateCheck < 1500 then return end
    lastCreateCheck = GetGameTimer()
    ESX.TriggerServerCallback("esx_multicharacter:canCreateCharacter", function(canCreate)
        canCreateCached = canCreate
    end)
end

-------------------------------------
-- 📦 Événement : réception des personnages depuis le serveur
-------------------------------------
RegisterNetEvent("esx_multicharacter:sendCharacters")
AddEventHandler("esx_multicharacter:sendCharacters", function(data)
    characters = data or {}
    dataLoaded = true
    -- Avoid reopening/closing the menu repeatedly; just refresh cache
    FetchCanCreate()
end)

-------------------------------------
-- 🔄 Charger les données du joueur
-------------------------------------
function LoadCharacterData()
    ESX.TriggerServerCallback("esx_multicharacter:test", function(success)
        if success then
            TriggerServerEvent("esx_multicharacter:requestCharacters")
        else
            TryAlternativeMethod()
        end
    end)

    Citizen.SetTimeout(5000, function()
        if not dataLoaded then
            TryAlternativeMethod()
        end
    end)
end

-------------------------------------
-- ⚙️ Méthode alternative (fallback)
-------------------------------------
function TryAlternativeMethod()
    if ESX.TriggerServerCallback then
        ESX.TriggerServerCallback("esx_multicharacter:setupCharacters", function(data)
            characters = data or {}
            dataLoaded = true
            OpenCharacterMenu()
        end)
    else
        characters = {}
        dataLoaded = true
        OpenCharacterMenu()
    end
end

-------------------------------------
-- 🎨 Ouverture du menu RageUI
-------------------------------------
function OpenCharacterMenu()
    if isMenuOpen then
        RageUI.CloseAll()
        isMenuOpen = false
        return
    end

    RageUI.Visible(mainMenu, true)
    isMenuOpen = true
    FetchCanCreate()

    Citizen.CreateThread(function()
        while isMenuOpen do
            Citizen.Wait(1)

            RageUI.IsVisible(mainMenu, function()
                -- Aucun personnage => proposer création
                if #characters == 0 then
                    RageUI.Separator("~b~Aucun personnage trouvé")
                    RageUI.Button("Créer votre personnage", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            RageUI.CloseAll()
                            isMenuOpen = false
                            TriggerEvent("esx_multicharacter:registerCharacter")
                        end
                    })
                else
                    -- Afficher le bouton de création en fonction du cache
                    if canCreateCached then
                        RageUI.Button("Créer un nouveau personnage", nil, {RightLabel = "→"}, true, {
                            onSelected = function()
                                RageUI.CloseAll()
                                isMenuOpen = false
                                TriggerEvent("esx_multicharacter:registerCharacter")
                            end
                        })
                        RageUI.Separator("↓ Vos personnages ↓")
                    end

                    -- Liste des personnages existants
                    for i, char in ipairs(characters) do
                        local name = (char.firstname or "Perso") .. " " .. (char.lastname or "")
                        local job = char.job or "Aucun métier"
                        local info = ("Sexe: %s | Date: %s | Job: %s"):format(char.sex or "?", char.dateofbirth or "?", job)

                        RageUI.Button(name, info, {RightLabel = "Sélectionner"}, true, {
                            onSelected = function()
                                RageUI.CloseAll()
                                isMenuOpen = false
                                DoScreenFadeOut(0)
                                Citizen.Wait(500)
                                local slotId = char.id
                                if not slotId and type(char.identifier) == 'string' then
                                    local m = string.match(char.identifier, '^char(%d+):')
                                    if m then slotId = tonumber(m) end
                                end
                                if not slotId then slotId = i end
                                local isNew = false
                                if char.disabled == 1 or char.disabled == true then
                                    isNew = true
                                elseif not char.firstname or char.firstname == '' then
                                    isNew = true
                                elseif not char.sex or char.sex == '' then
                                    isNew = true
                                elseif char.skin == nil then
                                    isNew = true
                                end
                                TriggerServerEvent("esx_multicharacter:CharacterChosen", slotId, isNew, char.identifier)
                                TriggerEvent("destroycam")
                                DoScreenFadeIn(500)
                                ESX.ShowNotification(("~r~Chargement du personnage n°%s"):format(slotId))
                            end
                        })
                    end
                end
            end)
        end
    end)
end

-------------------------------------
-- 🚪 Ouverture du menu Multi-Character
-------------------------------------
function OpenMultiCharacterCustom()
    dataLoaded = false
    characters = {}

    LoadCharacterData()
    OpenCharacterMenu()
end

-------------------------------------
-- 🔁 Relog / Reconnexion au menu
-------------------------------------
function OpenMulticharMenu()
    TriggerServerEvent("esx_multicharacter:relog")
    OpenMultiCharacterCustom()
end

-------------------------------------
-- 🎥 Suppression de la caméra du menu
-------------------------------------
function RemoveMenuCam()
    if menuCam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(menuCam, false)
        menuCam = nil
    end
end

-------------------------------------
-- 🧩 Événement : setup UI
-------------------------------------
RegisterNetEvent("benewww:setupui")
AddEventHandler("benewww:setupui", function()
    OpenMultiCharacterCustom()
end)

-------------------------------------
-- 🔄 Rafraîchir la liste des personnages
-------------------------------------
RegisterNetEvent("esx_multicharacter:refreshCharacters")
AddEventHandler("esx_multicharacter:refreshCharacters", function()
    dataLoaded = false
    characters = {}
    LoadCharacterData()
end)

-------------------------------------
-- 💬 Commande manuelle pour ouvrir le menu
-------------------------------------
RegisterCommand("multichar", function()
    ESX.ShowNotification("~b~Ouverture du menu multi-personnage...")
    OpenMultiCharacterCustom()
end, false)
