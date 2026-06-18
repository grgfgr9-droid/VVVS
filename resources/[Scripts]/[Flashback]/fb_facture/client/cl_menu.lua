ESX = exports["es_extended"]:getSharedObject()

local resultCibleClient, resultSourceClient, resultGroupClient = {}, {}, {}

local searchFactureId = nil
local allBills = {}

RegisterNetEvent('xBilling:resultciblefacture')
AddEventHandler('xBilling:resultciblefacture', function(resultCibleServer)
    resultCibleClient = resultCibleServer
end)

RegisterNetEvent('xBilling:resultsourcefacture')
AddEventHandler('xBilling:resultsourcefacture', function(resultSourceServer)
    resultSourceClient = resultSourceServer
end)

RegisterNetEvent('xBilling:resultgroupfacture')
AddEventHandler('xBilling:resultgroupfacture', function(resultGroupServer)
    resultGroupClient = resultGroupServer
end)

function MenuBilling(openCreate)
    local mainMenu = RageUI.CreateMenu('Factures', 'FACTURES')
    local f_create = RageUI.CreateSubMenu(mainMenu, 'Factures', 'CREATION DE FACTURE')
    local f_view = RageUI.CreateSubMenu(mainMenu, 'Factures', 'DETAIL FACTURE')
    local f_gview = RageUI.CreateSubMenu(mainMenu, 'Factures', 'DETAIL FACTURE')
    f_recherche = RageUI.CreateSubMenu(mainMenu, 'Factures', 'RECHERCHER UNE FACTURE')
    local raison, montant, groupe, cible, ftype, jour, rep = "??????", 0, nil, nil, nil, 1, 1
    local customIndexGroupe, customIndexCible, customIndexFactureType, customIndexRepetition = 1, 1, 1, 1
    local selectedBill = nil
    local groupes = {"SASP", "SAMD", "CARDEALER"}
    local typesFacture = {"Unique", "Recurente"}

    mainMenu.Closed = function()
        TriggerEvent('xBilling:hidePaymentTerminal')
    end 

    -- Nettoyer le terminal à la fermeture du sous-menu de création
    f_create.Closed = function()
        TriggerEvent('xBilling:hidePaymentTerminal')
    end

    if openCreate then
        RageUI.Visible(f_create, true)
        TriggerEvent('xBilling:showPaymentTerminal')
    else
        RageUI.Visible(mainMenu, not RageUI.Visible(mainMenu))
    end

    TriggerServerEvent("xBilling:tcheckfactureCible")
    TriggerServerEvent("xBilling:tcheckfactureSource")
    TriggerServerEvent("xBilling:tcheckfactureGroup")
    while mainMenu do
        Citizen.Wait(0)
        RageUI.IsVisible(mainMenu, function()
            RageUI.Button("Créer une facture", nil, {RightLabel = "→→→"}, true, {
                onSelected = function()
                    TriggerEvent('xBilling:showPaymentTerminal')
                end
            }, f_create)
            RageUI.Button("Rechercher une facture", nil, {RightLabel = "→→→"}, true, {
                onSelected = function()
                    searchFactureById()
                end
            })
            RageUI.Separator("Facture pour vous")
            if resultCibleClient and #resultCibleClient > 0 then
                for _, v in ipairs(resultCibleClient) do
                    RageUI.Button(("💰 Facture N°%s"):format(v.id), nil, {RightLabel = "→→→"}, true, {
                        onSelected = function()
                            selectedBill = v
                        end
                    }, f_view)
                end
            else
                RageUI.Button("Aucune facture pour vous", nil, {RightLabel = "→→→"}, false, {})
            end
            RageUI.Separator("Vos factures")
            if resultSourceClient and #resultSourceClient > 0 then
                for _, v in ipairs(resultSourceClient) do
                    if v.sender == ESX.PlayerData.identifier then
                        RageUI.Button(("💰 Facture N°%s"):format(v.id), nil, {RightLabel = "→→→"}, true, {
                            onSelected = function()
                                local payment = exports["input"]:ShowSync('Voulez vous annuler cette facture ? (Y: Oui ; N: Non)', false, 999, "small_text")
                                if payment == "Y" then
                                    TriggerServerEvent("xBilling:annuler", v.id, v.montant, v.groupe, v.sender)
                                    Citizen.Wait(100)
                                    TriggerServerEvent("xBilling:tcheckfactureSource")
                                elseif payment == "N" then
                                    ESX.ShowNotification("~r~La facture n'a pas été annulé.")
                                else
                                    ESX.ShowNotification("~r~Veuillez rentrer Y pour oui.")
                                end
                            end
                        })
                    end
                end
            else
                RageUI.Button("Vous n'avez plus de facture impayée", nil, {RightLabel = "→→→"}, false, {})
            end
            local test = #resultGroupClient
            RageUI.Separator("Factures groupe : " .. ESX.PlayerData.job.label .. " (" .. test .. ")")
            for _, v in ipairs(resultGroupClient) do
                RageUI.Button(("💰 Facture N°%s"):format(v.id), nil, {RightLabel = "→→→"}, true, {
                    onSelected = function()
                        selectedBill = v
                    end
                }, f_gview)
            end
        end)

        RageUI.IsVisible(f_recherche, function()
            if not searchFactureId or #allBills == 0 then
                RageUI.Separator("Aucune facture trouvée")
            else
                local found = false
                for _, v in pairs(allBills) do
                    if searchFactureId == v.id then
                        found = true
                        RageUI.Button(("💰 Facture N°%s"):format(v.id), nil, {RightLabel = "→→→"}, true, {
                            onSelected = function()
                                selectedBill = v
                                RageUI.Visible(f_gview, true)
                            end
                        })
                    end
                end
                if not found then
                    RageUI.Separator("Aucune facture correspondante")
                end
            end
        end)

        RageUI.IsVisible(f_gview, function()
            if selectedBill then
                local function formatDate(timestamp)
                    local seconds = tonumber(timestamp) / 1000
                    local year = 1970
                    local day = math.floor(seconds / 86400)
                    seconds = seconds % 86400
                    local hour = math.floor(seconds / 3600)
                    seconds = seconds % 3600
                    local min = math.floor(seconds / 60)
                    return string.format("%02dh%02d %02d/%02d/%04d", hour, min, day % 30 + 1, (day // 30) % 12 + 1, year + (day // 365))
                end
                RageUI.Button("Id de facture", nil, {RightLabel = tostring(selectedBill.id)}, true, {})
                RageUI.Button("Etat", nil, {RightLabel = "⌛ Payable"}, true, {})
                RageUI.Button("Nom du Groupe lié", nil, {RightLabel = selectedBill.groupe}, true, {})
                RageUI.Button("Nom du créateur", nil, {RightLabel = selectedBill.name}, true, {})
                RageUI.Button("Nom du ciblé", nil, {RightLabel = selectedBill.name2}, true, {})
                RageUI.Button("Montant", nil, {RightLabel = selectedBill.montant}, true, {})
                RageUI.Button("Raison", nil, {RightLabel = selectedBill.raison}, true, {})
                RageUI.Button("Temps de création", nil, {RightLabel = tostring(selectedBill.created_at)}, true, {})
                RageUI.Button("Type de facture", nil, {RightLabel = selectedBill.ftype}, true, {})
            end
        end)


        RageUI.IsVisible(f_view, function()
            if selectedBill then
                local function formatDate(timestamp)
                    local seconds = tonumber(timestamp) / 1000
                    local year = 1970
                    local day = math.floor(seconds / 86400)
                    seconds = seconds % 86400
                    local hour = math.floor(seconds / 3600)
                    seconds = seconds % 3600
                    local min = math.floor(seconds / 60)
                    return string.format("%02dh%02d %02d/%02d/%04d", hour, min, day % 30 + 1, (day // 30) % 12 + 1, year + (day // 365))
                end
                RageUI.Button("Id de facture", nil, {RightLabel = tostring(selectedBill.id)}, true, {})
                RageUI.Button("Etat", nil, {RightLabel = "⌛ Payable"}, true, {})
                RageUI.Button("Nom du Groupe lié", nil, {RightLabel = selectedBill.groupe}, true, {})
                RageUI.Button("Nom du créateur", nil, {RightLabel = selectedBill.name}, true, {})
                RageUI.Button("Nom du ciblé", nil, {RightLabel = selectedBill.name2}, true, {})
                RageUI.Button("Montant", nil, {RightLabel = selectedBill.montant}, true, {})
                RageUI.Button("Raison", nil, {RightLabel = selectedBill.raison}, true, {})
                RageUI.Button("Temps de création", nil, {RightLabel = tostring(selectedBill.created_at)}, true, {})
--                RageUI.Button("Temps de création", nil, {RightLabel = formatDate(selectedBill.date)}, true, {})
                RageUI.Button("Type de facture", nil, {RightLabel = selectedBill.ftype}, true, {})
                RageUI.Button("Payer la facture", nil, {RightLabel = "→→→"}, true, {
                    onSelected = function()
                        print(json.encode(selectedBill))
                        TriggerEvent("xBilling:requestfacture", selectedBill.id, selectedBill.montant)
                        selectedBill = nil
                        TriggerEvent('xBilling:hidePaymentTerminal')
                        mainMenu.Closed()
                        RageUI.CloseAll()
                    end
                })
            end
        end)
        RageUI.IsVisible(f_create, function()
            -- afficher tant que le sous-menu est visible, et prévoir une suppression à la fermeture via event existant
            local jobName = ESX.PlayerData.job and ESX.PlayerData.job.name or nil
            local jobLabel = ESX.PlayerData.job and ESX.PlayerData.job.label or "Sans métier"

            -- Forcer le groupe selon le métier
            groupe = nil
            if not jobName or jobName == 'unemployed' then
                RageUI.Separator("Vous devez avoir un métier pour créer une facture")
            else
                if jobName == 'police' then
                    groupe = 'LSPD'
                elseif jobName == 'ambulance' then
                    groupe = 'SAMD'
                end

                if groupe then
                    RageUI.Separator(("Groupe sélectionné: %s"):format(groupe))
                end
            end

            -- Champs de la facture
            RageUI.Button("Raison", nil, {RightLabel = raison}, true, {
                onSelected = function()
                    raison = exports["input"]:ShowSync('Raison de la facture', false, 999, "small_text")
                    raison = raison and tostring(raison) or "??????"                            
                end
            })
            RageUI.Button("Montant", nil, {RightLabel = montant}, true, {
                onSelected = function()
                    local montantInput = exports["input"]:ShowSync('Montant de la facture', false, 6, "small_text")
                    montant = montantInput and tonumber(montantInput) or 0                            
                end
            })
            RageUI.List("Cible", {"Personne Proche"}, customIndexCible, nil, {}, true, {
                onListChange = function(Index)
                    customIndexCible = Index
                    if customIndexCible == 1 then
                        local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                        if closestPlayer ~= -1 and closestDistance <= 3.0 then
                            ESX.ShowNotification('La personne a bien été enregistrée', 7500)
                            cible = GetPlayerServerId(closestPlayer)
                        else
                            ESX.ShowNotification('Personne autour de vous', 7500)
                            cible = nil
                        end
                    end
                end,
            })
            if customIndexCible == 2 then
                RageUI.Button("IBAN", nil, {RightLabel = "→→→"}, true, {
                    onSelected = function()
                        local ibanInput = exports["input"]:ShowSync('IBAN de la personne', false, 999, "small_text")
                        cible = tonumber(ibanInput) or ESX.ShowNotification('Veuillez entrer un IBAN valide', 7500)
                    end
                })
            end
            RageUI.List("Type de facture", {"Unique", "Recurente"}, customIndexFactureType, nil, {}, true, {
                onListChange = function(Index)
                    customIndexFactureType = Index
                    ftype = typesFacture[customIndexFactureType]                            
                end,
            })
            if customIndexFactureType == 2 then
                RageUI.List("Répétition", {"Illimité", "Personnalisé"}, customIndexRepetition, nil, {}, true, {
                    onListChange = function(Index)
                        customIndexRepetition = Index
                    end,
                })
                if customIndexRepetition == 2 then
                    RageUI.Button("Nombre de répétitions", nil, {RightLabel = rep}, true, {
                        onSelected = function()
                            rep = tonumber(exports["input"]:ShowSync('Nombre de répétitions', false, 999, "small_text"))
                        end
                    })
                end
            end
            RageUI.Button("Valider la facture", nil, {RightLabel = "→→→"}, (groupe ~= nil), {
                onSelected = function()
                    if not groupe then
                        ESX.ShowNotification("~r~Vous devez avoir un métier autorisé pour créer une facture", 7500)
                        return
                    end
                    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                    if closestPlayer ~= -1 and closestDistance <= 3.0 then
                        cible = GetPlayerServerId(closestPlayer)
                        ESX.ShowNotification('La personne a bien été enregistrée', 7500)
                    else
                        ESX.ShowNotification('Personne autour de vous', 7500)
                        cible = nil
                    end
                    TriggerServerEvent("xBilling:createbill", raison, montant, groupe, cible, typesFacture[customIndexFactureType], jour, rep)
                    print("")
                    TriggerEvent('xBilling:hidePaymentTerminal')
                    mainMenu.Closed()
                    RageUI.CloseAll()
                    raison, montant, cible, ftype, jour, rep = "??????", 0, nil, nil, 1, 1
                end
            })
        end)


    end

    if not RageUI.Visible(mainMenu) then
        mainMenu = RMenu:DeleteType("Factures", true)
    end
    
end

function searchFactureById() 
    local inputId = exports["input"]:ShowSync("Entrez l'ID de la facture", false, 500, "small_text")
    if inputId and inputId ~= "" then
        inputId = tonumber(inputId)
        if inputId then
            searchFactureId = inputId
            local uniqueBills = {}
            allBills = {}
            for _, group in ipairs({resultGroupClient, resultSourceClient, resultCibleClient}) do
                for _, v in pairs(group) do
                    if not uniqueBills[v.id] then
                        uniqueBills[v.id] = true
                        table.insert(allBills, v)
                    end
                end
            end
            print("")
            RageUI.CloseAll()
            RageUI.Visible(f_recherche, true)
        end
    end
end





RegisterNetEvent("xBilling:openMenu")
AddEventHandler("xBilling:openMenu", function()
    -- Ne pas afficher le terminal à l'ouverture du menu principal
    MenuBilling()
end)

RegisterCommand("creerfacture", function()
    MenuBilling(true)
end)

RegisterCommand("facture", function()
    --TriggerEvent("billing:spawnProp")
    MenuBilling()
end)
