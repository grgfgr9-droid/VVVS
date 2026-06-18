print("[DEBUG] interaction.lua chargé")

local ESX = exports.es_extended:getSharedObject()
local RMenu = RageUI.CreateMenu("Animal", "Intéractions")
local RMenuOrders = RageUI.CreateSubMenu(RMenu, "Ordres", "Donner des ordres")
local RMenuStats = RageUI.CreateSubMenu(RMenu, "Statistiques", "État de l'animal")

RMenu.Closed = function()
    -- Rien de spécial à la fermeture
end

local currentAnimal = nil

-- Fonction pour ouvrir le menu
function OpenAnimalMenu()
    print("[DEBUG] Tentative d'ouverture du menu")
    -- Chercher l'animal le plus proche appartenant au joueur
    -- On utilise l'export défini dans client.lua
    local entity, distance = exports[GetCurrentResourceName()]:GetClosestOwnedAnimal(10.0)
    
    print("[DEBUG] Animal trouvé:", entity, "Distance:", distance)

    if not entity then
        ESX.ShowNotification("~r~Aucun animal à proximité")
        return
    end
    
    currentAnimal = entity
    RageUI.Visible(RMenu, not RageUI.Visible(RMenu))
end
exports("OpenAnimalMenu", OpenAnimalMenu)

-- Commande et Keymapping supprimés sur demande
-- RegisterCommand("animal", ...)
-- RegisterKeyMapping("animal", ...)

-- Boucle du menu
Citizen.CreateThread(function()
    while true do
        local wait = 500
        
        if RageUI.Visible(RMenu) or RageUI.Visible(RMenuOrders) or RageUI.Visible(RMenuStats) then
            wait = 0
            
            -- Vérifier si l'animal est toujours là
            if not currentAnimal or not DoesEntityExist(currentAnimal) then
                RageUI.CloseAll()
                currentAnimal = nil
            else
                local animalData = exports["fb_animals"]:GetAnimalData(currentAnimal)
                
                RageUI.IsVisible(RMenu, function()
                    RageUI.Separator("Gestion: " .. (animalData and animalData.metadata.label or "Animal"))
                    
                    RageUI.Button("Donner des ordres", nil, {RightLabel = "→"}, true, {}, RMenuOrders)
                    RageUI.Button("Voir l'état", nil, {RightLabel = "→"}, true, {}, RMenuStats)
                    
                    RageUI.Separator("Actions")
                    
                    local isVisible = exports["fb_animals"]:IsAnimalDUIVisible(currentAnimal)
                    RageUI.Checkbox("Afficher les infos", "Affiche les informations (nom, état) au dessus de l'animal", isVisible, {}, {
                        onChecked = function()
                            exports["fb_animals"]:ToggleAnimalDUI(currentAnimal, true)
                        end,
                        onUnChecked = function()
                            exports["fb_animals"]:ToggleAnimalDUI(currentAnimal, false)
                        end
                    })

                    RageUI.Button("Rentrer l'animal", "L'animal retournera dans votre inventaire", {RightLabel = "↩"}, true, {
                        onSelected = function()
                            local success = exports["fb_animals"]:RetrieveAnimal(currentAnimal)
                            if success then
                                ESX.ShowNotification("~g~Animal rentré dans l'inventaire")
                                RageUI.CloseAll()
                            end
                        end
                    })
                end)
                
                RageUI.IsVisible(RMenuOrders, function()
                    RageUI.Button("Suivre", "L'animal vous suivra", {}, true, {
                        onSelected = function()
                            exports["fb_animals"]:CommandAnimalFollow(currentAnimal, 1) -- 1 = marche, 2 = course ? À tester
                            ESX.ShowNotification("~g~L'animal vous suit")
                        end
                    })
                    
                    RageUI.Button("Pas bouger", "L'animal restera sur place", {}, true, {
                        onSelected = function()
                            exports["fb_animals"]:StopAnimalFollow(currentAnimal)
                            ESX.ShowNotification("~o~L'animal s'arrête")
                        end
                    })
                    
                    -- Autres ordres si disponibles
                end)
                
                RageUI.IsVisible(RMenuStats, function()
                    if animalData and animalData.metadata then
                        local m = animalData.metadata
                        RageUI.Button("Faim", nil, {RightLabel = math.floor(m.hunger or 0) .. "%"}, true, {})
                        RageUI.Button("Soif", nil, {RightLabel = math.floor(m.thirst or 0) .. "%"}, true, {})
                        RageUI.Button("Énergie", nil, {RightLabel = math.floor(m.energy or 0) .. "%"}, true, {})
                        RageUI.Button("Bonheur", nil, {RightLabel = math.floor(m.happiness or 0) .. "%"}, true, {})
                    end
                end)
            end
        end
        
        Citizen.Wait(wait)
    end
end)
