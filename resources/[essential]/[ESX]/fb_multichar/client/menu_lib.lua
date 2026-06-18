-------------------------------------
-- ESX Multi-Character (Client)
-- Version RageUI
-------------------------------------

-- 🔧 Initialisation du framework
local ESX = exports[Config.Framework]:getSharedObject()

-- 🧩 Variables principales
local characterList = {}
local isLoaded = false
local menuCam = nil
local isMenuOpen = false
local canCreateCached = nil
local lastCreateCheck = 0

local function FetchCanCreate()
    if GetGameTimer() - lastCreateCheck < 1500 then return end
    lastCreateCheck = GetGameTimer()
    ESX.TriggerServerCallback("esx_multicharacter:canCreateCharacter", function(canCreate)
        canCreateCached = canCreate
    end)
end

-- Création du menu principal RageUI
local mainMenu = RageUI.CreateMenu("Personnages", "CHOIX DU PERSONNAGE")

-------------------------------------
-- 📦 Réception des personnages du serveur
-------------------------------------
RegisterNetEvent("esx_multicharacter:sendCharacters", function(data)
    characterList = data or {}
    isLoaded = true
    -- Ne pas réouvrir le menu pour éviter le clignotement
    FetchCanCreate()
end)

-------------------------------------
-- 🔁 Charger les données des personnages
-------------------------------------
function LoadCharacterData()
    ESX.TriggerServerCallback("esx_multicharacter:test", function(success)
        if success then
            TriggerServerEvent("esx_multicharacter:requestCharacters")
        else
            TryAlternativeMethod()
        end
    end)

    -- Si au bout de 5 secondes rien n’est chargé → fallback
    Citizen.SetTimeout(5000, function()
        if not isLoaded then
            TryAlternativeMethod()
        end
    end)
end

-------------------------------------
-- ⚙️ Méthode de secours (fallback)
-------------------------------------
function TryAlternativeMethod()
    if ESX.TriggerServerCallback then
        ESX.TriggerServerCallback("esx_multicharacter:setupCharacters", function(data)
            characterList = data or {}
            isLoaded = true
            OpenCharacterMenu()
        end)
    else
        characterList = {}
        isLoaded = true
        OpenCharacterMenu()
    end
end

-------------------------------------
-- 🧍 Menu RageUI des personnages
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

                if #characterList == 0 then
                    RageUI.Separator("~b~Aucun personnage trouvé")
                    RageUI.Button("Créer votre personnage", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            RageUI.CloseAll()
                            isMenuOpen = false
                            TriggerEvent("esx_multicharacter:registerCharacter")
                        end
                    })
                else
                    -- Affichage en fonction du cache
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

                    for index, char in ipairs(characterList) do
                        local firstname = char.firstname or "Perso"
                        local lastname = char.lastname or ""
                        local fullName = firstname .. " " .. lastname
                        local job = char.job or "Aucun métier"
                        local info = ("Sexe: %s | Date: %s | Job: %s"):format(char.sex or "?", char.dateofbirth or "?", job)

                        RageUI.Button(fullName, info, {RightLabel = "Sélectionner"}, true, {
                            onSelected = function()
                                RageUI.CloseAll()
                                isMenuOpen = false
                                DoScreenFadeOut(0)
                                Citizen.Wait(500)
                                local slotId = char.id or index
                                TriggerServerEvent("esx_multicharacter:CharacterChosen", slotId, false)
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
-- 🚪 Ouvrir le menu multi-personnages
-------------------------------------
function OpenMultiCharacterMenu()
    isLoaded = false
    characterList = {}
    LoadCharacterData()
    OpenCharacterMenu()
end

-------------------------------------
-- 🔁 Reconnexion (relog)
-------------------------------------
function ReopenMultiCharacterMenu()
    TriggerServerEvent("esx_multicharacter:relog")
    OpenMultiCharacterMenu()
end

-------------------------------------
-- 📸 Supprimer la caméra du menu
-------------------------------------
function RemoveMenuCam()
    if menuCam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(menuCam, false)
        menuCam = nil
    end
end

-------------------------------------
-- 🧩 Événement : initialisation de l’UI
-------------------------------------
-- benewww:setupui est géré dans client.lua pour éviter les doublons d’ouverture

-------------------------------------
-- 🔄 Rafraîchir la liste des personnages
-------------------------------------
RegisterNetEvent("esx_multicharacter:refreshCharacters", function()
    isLoaded = false
    characterList = {}
    LoadCharacterData()
end)

-------------------------------------
-- 💬 Commande pour ouvrir le menu
-------------------------------------
-- Commande /multichar définie dans client.lua (éviter doublons)
