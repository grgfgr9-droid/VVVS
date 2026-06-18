ESX = exports["es_extended"]:getSharedObject()

Configk2rUI = {}

Configk2rUI.Menu = {
    CouleurBouton = { R = 173, G = 36, B = 36},
    DegraderBanniere = { R = 138, G = 43, B = 226}
}

local open = false
local mainMenu = RageUI.CreateMenu('Carte de Visite', 'Création')
local cardUrl, cardName, cardDesc, cardNumber, cardWidth, cardHeight, cardImageRight = nil, nil, nil, nil, nil, nil, nil
local menuDescription = "Créer votre carte de visite"

exports('openVisitCardCreator', function(caca)  
    if open then
        open = false
        RageUI.Visible(mainMenu, false)
        return
    else
        open = true
        RageUI.Visible(mainMenu, true)

        CreateThread(function()
            while open do
                RageUI.IsVisible(mainMenu, function() 
                    RageUI.Button('URL de l\'image', menuDescription, { RightLabel = cardImageRight or ">>>" }, true, {
                        onSelected = function()
                            cardUrl = exports['fb_ui']:ShowInput('Entrez l\'URL de l\'image', true, 999999, 'text', '', false, 'top-right')
                            cardImageRight = (string.len(cardUrl) > 30) and (string.sub(cardUrl, 1, 30) .. "...") or cardUrl
                        end
                    }) 

                    RageUI.Button('Nom de carte', menuDescription, { RightLabel = cardName or ">>>" }, true, {
                        onSelected = function()
                            cardName = exports['fb_ui']:ShowInput('Entrez le nom', true, 100, 'small_text', '', false, 'top-right')
                        end
                    }) 

                    RageUI.Button('Description de carte', menuDescription, { RightLabel = cardDesc or ">>>" }, true, {
                        onSelected = function()
                            cardDesc = exports['fb_ui']:ShowInput('Entrez la description', true, 100, 'text', '', false, 'top-right')
                        end
                    }) 

                    RageUI.Button('Numéro de carte', menuDescription, { RightLabel = cardNumber or ">>>" }, true, {
                        onSelected = function()
                            cardNumber = exports['fb_ui']:ShowInput('Entrez le numéro', true, 100, 'small_text', '', false, 'top-right')
                        end
                    }) 

                    RageUI.Button('Largeur de carte', menuDescription, { RightLabel = (cardWidth and (cardWidth..'%') or ">>>") }, true, {
                        onSelected = function()
                            cardWidth = exports['fb_ui']:ShowInput('Entrez la largeur (%)', true, 100, 'number', '', false, 'top-right')
                        end
                    }) 

                    RageUI.Button('Hauteur de carte', menuDescription, { RightLabel = (cardHeight and (cardHeight..'%') or ">>>") }, true, {
                        onSelected = function()
                            cardHeight = exports['fb_ui']:ShowInput('Entrez la hauteur (%)', true, 100, 'number', '', false, 'top-right')
                        end
                    })
                 --   RageUI.IsVisible(mainMenu, function() 
                  --  RageUI.Separator("Création d'un item Ox Inventory")

                    RageUI.Button('Nom technique (ex: pain)', menuDescription, { RightLabel = itemName or ">>>" }, true, {
                        onSelected = function()
                            itemName = exports['fb_ui']:ShowInput('Nom technique (sans espace)', true, 100, 'small_text', '', false, 'top-right')
                        end
                    })

                    RageUI.Button('Label (ex: Pain frais)', menuDescription, { RightLabel = itemLabel or ">>>" }, true, {
                        onSelected = function()
                            itemLabel = exports['fb_ui']:ShowInput('Nom affiché dans l\'inventaire', true, 100, 'text', '', false, 'top-right')
                        end
                    })

                    RageUI.Button('Poids (en grammes)', menuDescription, { RightLabel = (itemWeight and (itemWeight.."g") or ">>>") }, true, {
                        onSelected = function()
                            itemWeight = tonumber(exports['fb_ui']:ShowInput('Poids de l\'item', true, 5, 'number', '', false, 'top-right'))
                        end
                    })

                    RageUI.Button('Description', menuDescription, { RightLabel = itemDescription or ">>>" }, true, {
                        onSelected = function()
                            itemDescription = exports['fb_ui']:ShowInput('Description visible dans l\'inventaire', true, 200, 'text', '', false, 'top-right')
                        end
                    })

                    RageUI.Button('Nom de l\'image (ex: bread.png)', menuDescription, { RightLabel = itemImage or ">>>" }, true, {
                        onSelected = function()
                            itemImage = exports['fb_ui']:ShowInput('Nom de l\'image (dans ox_inventory/web/images/items)', true, 100, 'text', '', false, 'top-right')
                        end
                    })

                    RageUI.Separator('~g~Créer l\'item')

                    RageUI.Button('~g~Valider et créer', menuDescription, {}, true, {
                        onSelected = function()
                            if not itemName or itemName == "" or not itemLabel or not itemWeight then
                                ESX.ShowNotification("~r~Champs obligatoires manquants !")
                                return
                            end

                            TriggerServerEvent('ox:itembuilder:createItem', {
                                name = itemName,
                                label = itemLabel,
                                weight = itemWeight,
                                description = itemDescription or '',
                                image = itemImage or ''
                            })

                            ESX.ShowNotification("~g~Item envoyé au serveur pour création !")
                        end
                    })
                    
                    RageUI.Separator('Créer la carte')

                    RageUI.Button('~g~ Visualiser la carte', menuDescription, { RightLabel = ">>>" }, true, {
                        onSelected = function()
                            local data = {
                                action = "open", 
                                name = cardName, 
                                description = cardDesc, 
                                number = cardNumber, 
                                image = cardUrl,
                                width = cardWidth, 
                                height = cardHeight,
                                blur = false, 
                                tilt = false 
                            }
                            TriggerEvent('md:card:show', data)
                        end
                    }) 

                    RageUI.Button('Créer la carte', menuDescription, { RightLabel = ">>>" }, true, {
                        onSelected = function()
                            if not cardUrl or cardUrl == "" then
                                ESX.ShowNotification("~r~Veuillez entrer une URL d'image avant de créer la carte !")
                                return
                            end
                    
                            local data = {
                                action = "open", 
                                name = cardName, 
                                description = cardDesc, 
                                number = cardNumber, 
                                image = cardUrl,
                                width = cardWidth, 
                                height = cardHeight,
                                blur = false, 
                                tilt = false 
                            } 
                    
                            TriggerServerEvent('md:giveVisitCard', data)
                    
                            if caca then 
                                TriggerServerEvent('md:delEmptyCard')
                            end
                        end
                    })                      

                end)

                Wait(0)
            end
        end)
    end
end)

RegisterCommand("visitcard", function()
    exports["md_visitcard"]:openVisitCardCreator(false)
end, false)  

RegisterNetEvent('md_visitcard:useVisitCard', function(metadata)
    TriggerServerEvent('md:server:useVisitCard', metadata, 3)   
end)

exports('visite_card', function(data, slot)
    TriggerServerEvent('md:server:useVisitCard', slot.metadata, 3)
end)

exports('visite_empty_card', function(data, slot)
    exports['md_visitcard']:openVisitCardCreator(true)
end)
