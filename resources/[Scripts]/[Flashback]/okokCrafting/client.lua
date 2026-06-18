    -- okokCrafting Client Script
    -- Système de crafting pour FiveM

    local framework, ESX
    local isCrafting, isMenuOpen, isInCraftZone, currentTable, currentTableData, currentCraft, playerCoords
    local craftingTables, searchResults, foundTables, isAdminMenuOpen, newTableData, newCraftData
    local tablePeds, tableProps, hasSearched, searchTerm, searchType

    -- Initialisation ESX
    framework = Config.Framework
    local frameworkExports = exports[framework]
    ESX = frameworkExports.getSharedObject(frameworkExports)

    -- Variables globales
    isCrafting = false
    isMenuOpen = false
    isInCraftZone = false
    currentTable = nil
    currentTableData = nil
    currentCraft = nil
    playerCoords = nil
    craftingTables = {}
    searchResults = {}
    foundTables = false
    isAdminMenuOpen = false
    newTableData = {}
    newCraftData = {}
    tablePeds = {}
    tableProps = {}
    hasSearched = false
    searchTerm = ""
    searchType = ""

    -- Fonction pour convertir en vector3
    function ToVector3(coords)
        if not coords then
            return vector3(0.0, 0.0, 0.0)
        end
        
        local coordType = type(coords)
        if coordType == "vector3" then
            return coords
        end
        
        if coordType == "vector4" then
            return vector3(coords.x, coords.y, coords.z)
        end
        
        if coordType == "table" then
            local x = coords.x or coords[1] or 0.0
            local y = coords.y or coords[2] or 0.0
            local z = coords.z or coords[3] or 0.0
            return vector3(x + 0.0, y + 0.0, z + 0.0)
        end
        
        return vector3(0.0, 0.0, 0.0)
    end

    -- Fonction pour normaliser les ingrédients
    function NormalizeIngredients(ingredients, fallback)
        local normalized = {}
        
        if type(ingredients) == "table" then
            for _, ingredient in ipairs(ingredients) do
                if type(ingredient) == "table" then
                    if ingredient.item then
                        table.insert(normalized, {
                            ingredient.item,
                            ingredient.quantity or ingredient.count or ingredient.amount or ingredient[2] or 1,
                            ingredient.remove ~= false
                        })
                    else
                        table.insert(normalized, {
                            ingredient[1],
                            ingredient[2] or 1,
                            ingredient[3] ~= false
                        })
                    end
                end
            end
        end
        
        if #normalized == 0 and type(fallback) == "table" then
            for _, ingredient in ipairs(fallback) do
                if type(ingredient) == "table" then
                    table.insert(normalized, {
                        ingredient[1],
                        ingredient[2] or 1,
                        ingredient[3] ~= false
                    })
                end
            end
        end
        
        return normalized
    end

    -- Fonction pour normaliser un craft
    function NormalizeCraft(craft, fallback)
        local normalized = {}
        
        normalized.item = craft.item
        normalized.label = craft.label or (fallback and fallback.label) or craft.item
        normalized.amount = craft.quantity or craft.amount or (fallback and fallback.amount) or 1
        normalized.time = craft.time or (fallback and fallback.time) or 80
        normalized.successCraftPercentage = craft.successRate or craft.successCraftPercentage or (fallback and fallback.successCraftPercentage) or 100
        normalized.hideSuccessRate = craft.hideSuccessRate
        normalized.isItem = craft.isItem ~= nil and craft.isItem or (fallback and fallback.isItem) or true
        normalized.recipe = {}
        normalized.job = craft.job or (fallback and fallback.job) or {""}
        normalized.personalDailyLimit = craft.personalDailyLimit or (fallback and fallback.personalDailyLimit)
        normalized.globalDailyLimit = craft.globalDailyLimit or (fallback and fallback.globalDailyLimit)
        normalized.personalWeeklyLimit = craft.personalWeeklyLimit or (fallback and fallback.personalWeeklyLimit)
        normalized.globalWeeklyLimit = craft.globalWeeklyLimit or (fallback and fallback.globalWeeklyLimit)
        
        if normalized.hideSuccessRate == nil then
            normalized.hideSuccessRate = (fallback and fallback.hideSuccessRate) or false
        end
        
        normalized.recipe = NormalizeIngredients(craft.ingredients or craft.recipe, fallback and fallback.recipe)
        
        return normalized
    end

    -- Fonction pour charger les tables de crafting
    function LoadCraftingTables(tables)
        if type(Config.Crafting) ~= "table" then
            Config.Crafting = {}
        end
        
        local tableMap = {}
        
        -- Créer une map des tables existantes
        for _, table in ipairs(Config.Crafting) do
            if table.tableID then
                tableMap[tostring(table.tableID)] = table
            end
        end
        
        -- Traiter les nouvelles tables
        for _, tableData in ipairs(tables or {}) do
            local tableID = tostring(tableData.id)
            local existingTable = tableMap[tableID]
            local craftMap = {}
            
            -- Créer une map des crafts existants
            if existingTable then
                for _, craft in ipairs(existingTable.crafts or {}) do
                    craftMap[craft.item] = craft
                end
            end
            
            local normalizedCrafts = {}
            
            -- Normaliser les crafts
            for _, craft in ipairs(tableData.crafts or {}) do
                local normalizedCraft = NormalizeCraft(craft, craftMap[craft.item])
                table.insert(normalizedCrafts, normalizedCraft)
            end
            
            -- Mettre à jour ou créer la table
            if existingTable then
                existingTable.tableName = existingTable.tableName or tableData.name
                existingTable.coordinates = ToVector3(tableData.coordinates)
                existingTable.radius = existingTable.radius or tableData.radius
                existingTable.maxCraftRadius = existingTable.maxCraftRadius or tableData.maxCraftRadius
                existingTable.showBlipRadius = existingTable.showBlipRadius or tableData.showBlipRadius
                existingTable.blip = existingTable.blip or tableData.blip
                existingTable.crafts = #normalizedCrafts > 0 and normalizedCrafts or existingTable.crafts or {}
            else
                local newTable = {
                    tableID = tableID,
                    tableName = tableData.name or "Table " .. tableID,
                    coordinates = ToVector3(tableData.coordinates),
                    radius = tableData.radius or 1.0,
                    maxCraftRadius = tableData.maxCraftRadius or 5.0,
                    showBlipRadius = tableData.showBlipRadius or 50.0,
                    blip = tableData.blip or {
                        blipId = 89,
                        blipColor = 3,
                        blipScale = 0.9,
                        blipText = tableData.name or "Craft"
                    },
                    crafts = normalizedCrafts
                }
                
                table.insert(Config.Crafting, newTable)
                tableMap[tableID] = newTable
            end
        end
    end

    -- Fonction pour obtenir les coordonnées d'une table
    function GetTableCoordinates(tableData)
        if not tableData then
            return vector3(0.0, 0.0, 0.0)
        end
        
        if tableData.ped and tableData.ped.enabled and tableData.ped.coords then
            return ToVector3(tableData.ped.coords)
        end
        
        return ToVector3(tableData.coordinates)
    end

    -- Fonction pour charger un modèle
    function LoadModel(model)
        local modelHash = type(model) == "number" and model or GetHashKey(model)
        
        if not IsModelInCdimage(modelHash) or not IsModelValid(modelHash) then
            return nil
        end
        
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Citizen.Wait(10)
        end
        
        return modelHash
    end

    -- Fonction pour charger un dictionnaire d'animation
    function LoadAnimDict(dict)
        if not dict then return end
        
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do
            Citizen.Wait(10)
        end
    end

    -- Fonction pour supprimer un ped de table
    function RemoveTablePed(tableID)
        local ped = tablePeds[tableID]
        if ped and DoesEntityExist(ped) then
            DeletePed(ped)
        end
        tablePeds[tableID] = nil
    end

    -- Fonction pour supprimer les props d'une table
    function RemoveTableProps(tableID)
        local props = tableProps[tableID]
        if not props then return end
        
        for _, prop in ipairs(props) do
            if prop and DoesEntityExist(prop) then
                DeleteObject(prop)
            end
        end
        
        tableProps[tableID] = nil
    end

    -- Fonction pour obtenir les props d'une table
    function GetTableProps(tableData)
        local props = {}
        
        if tableData.prop and tableData.prop.model then
            table.insert(props, tableData.prop)
        end
        
        if tableData.props then
            for _, prop in ipairs(tableData.props) do
                if prop and prop.model then
                    table.insert(props, prop)
                end
            end
        end
        
        return props
    end

    -- Fonction pour calculer la position d'un prop
    function CalculatePropPosition(baseCoords, propData)
        local offset = propData.offset and ToVector3(propData.offset) or vector3(0.0, 0.0, 0.0)
        
        return vector3(
            baseCoords.x + offset.x,
            baseCoords.y + offset.y,
            baseCoords.z + offset.z
        )
    end

    -- Fonction pour spawn les props d'une table
    function SpawnTableProps(tableID, tableData)
        local props = GetTableProps(tableData)
        
        if #props == 0 then
            RemoveTableProps(tableID)
            return
        end
        
        local existingProps = tableProps[tableID]
        local shouldRespawn = false
        
        if existingProps then
            if #existingProps == #props then
                for _, prop in ipairs(existingProps) do
                    if not prop or not DoesEntityExist(prop) then
                        shouldRespawn = true
                        break
                    end
                end
            else
                shouldRespawn = true
            end
        end
        
        if shouldRespawn then
            RemoveTableProps(tableID)
        end
        
        tableProps[tableID] = {}
        local baseCoords = ToVector3(tableData.coordinates)
        
        for _, propData in ipairs(props) do
            local modelHash = LoadModel(propData.model)
            if not modelHash then
                print(("[okokCrafting] Impossible de charger le modèle \"%s\" pour la table %s"):format(
                    tostring(propData.model), 
                    tostring(tableData.tableID or tableID)
                ))
            else
                local position = CalculatePropPosition(baseCoords, propData)
                
                local heading = propData.heading
                if not heading then
                    if propData.coords and propData.coords.w then
                        heading = propData.coords.w
                    elseif propData.useTableHeading and tableData.heading then
                        heading = tableData.heading
                    elseif tableData.ped and tableData.ped.heading then
                        heading = tableData.ped.heading
                    else
                        heading = 0.0
                    end
                end
                
                local zOffset = propData.zOffset or 0.0
                
                local object = CreateObject(
                    modelHash,
                    position.x,
                    position.y,
                    position.z + zOffset,
                    false,
                    false,
                    false
                )
                
                if object and object ~= 0 then
                    SetEntityAsMissionEntity(object, true, true)
                    
                    if propData.placeOnGround ~= false then
                        PlaceObjectOnGroundProperly(object)
                    end
                    
                    if heading then
                        SetEntityHeading(object, heading + 0.0)
                    end
                    
                    if propData.freeze ~= false then
                        FreezeEntityPosition(object, true)
                    end
                    
                    if propData.visible == false then
                        SetEntityVisible(object, false, false)
                    end
                    
                    if propData.collision == false then
                        SetEntityCollision(object, false, false)
                    end
                    
                    if propData.alpha then
                        SetEntityAlpha(object, math.floor(propData.alpha), false)
                    end
                    
                    table.insert(tableProps[tableID], object)
                else
                    print(("[okokCrafting] Échec de création du prop \"%s\" pour la table %s"):format(
                        tostring(propData.model),
                        tostring(tableData.tableID or tableID)
                    ))
                end
                
                SetModelAsNoLongerNeeded(modelHash)
            end
        end
    end

    -- Fonction pour spawn le ped d'une table
    function SpawnTablePed(tableID, tableData)
        if not tableData.ped or not tableData.ped.enabled or not tableData.ped.model then
            RemoveTablePed(tableID)
            return
        end
        
        local existingPed = tablePeds[tableID]
        if existingPed and DoesEntityExist(existingPed) then
            return
        end
        
        local modelHash = LoadModel(tableData.ped.model)
        if not modelHash then
            print(("[okokCrafting] Impossible de charger le modèle '%s' pour la table %s"):format(
                tostring(tableData.ped.model),
                tostring(tableData.tableID or tableID)
            ))
            return
        end
        
        local coords = GetTableCoordinates(tableData)
        local zOffset = tableData.ped.spawnZOffset or 0.0
        local heading = tableData.ped.heading or 0.0
        
        if tableData.ped.coords and tableData.ped.coords.w then
            heading = tableData.ped.coords.w
        end
        
        local ped = CreatePed(
            tableData.ped.pedType or 4,
            modelHash,
            coords.x,
            coords.y,
            coords.z + zOffset,
            heading,
            false,
            true
        )
        
        if DoesEntityExist(ped) then
            SetEntityHeading(ped, heading)
            SetEntityInvincible(ped, tableData.ped.invincible ~= false)
            SetBlockingOfNonTemporaryEvents(ped, true)
            FreezeEntityPosition(ped, tableData.ped.freeze ~= false)
            SetEntityAsMissionEntity(ped, true, true)
            SetPedCanRagdoll(ped, false)
            SetPedDiesWhenInjured(ped, false)
            SetPedDropsWeaponsWhenDead(ped, false)
            
            if tableData.ped.scenario then
                TaskStartScenarioInPlace(ped, tableData.ped.scenario, 0, true)
            elseif tableData.ped.animation and tableData.ped.animation.dict and tableData.ped.animation.name then
                LoadAnimDict(tableData.ped.animation.dict)
                TaskPlayAnim(
                    ped,
                    tableData.ped.animation.dict,
                    tableData.ped.animation.name,
                    8.0,
                    -8.0,
                    -1,
                    tableData.ped.animation.flag or 1,
                    0.0,
                    false,
                    false,
                    false
                )
            end
            
            tablePeds[tableID] = ped
        end
        
        SetModelAsNoLongerNeeded(modelHash)
    end

    -- Thread principal pour gérer les tables
    Citizen.CreateThread(function()
        while true do
            for tableID, tableData in ipairs(Config.Crafting or {}) do
                SpawnTablePed(tableID, tableData)
                SpawnTableProps(tableID, tableData)
            end
            Citizen.Wait(5000)
        end
    end)

    -- Nettoyage des ressources
    AddEventHandler("onResourceStop", function(resourceName)
        if GetCurrentResourceName() ~= resourceName then
            return
        end
        
        for tableID, ped in pairs(tablePeds) do
            if ped and DoesEntityExist(ped) then
                DeletePed(ped)
            end
            tablePeds[tableID] = nil
        end
        
        for tableID, props in pairs(tableProps) do
            if props then
                for _, prop in ipairs(props) do
                    if prop and DoesEntityExist(prop) then
                        DeleteObject(prop)
                    end
                end
            end
            tableProps[tableID] = nil
        end
    end)

    -- Fonction pour obtenir les tables de crafting
    function GetCraftingTables()
        return Config.Crafting or {}
    end

    -- Événements de synchronisation
    RegisterNetEvent("okokCrafting:SyncCraftData")
    AddEventHandler("okokCrafting:SyncCraftData", function(data)
        if type(data) ~= "table" then return end
        LoadCraftingTables(data)
        GetCraftingTables()
    end)

    RegisterNetEvent("okokCrafting:ReceiveCraftTables")
    AddEventHandler("okokCrafting:ReceiveCraftTables", function(data)
        if type(data) ~= "table" then return end
        LoadCraftingTables(data)
        GetCraftingTables()
    end)

    RegisterNetEvent("okokCrafting:RefreshMarkers")
    AddEventHandler("okokCrafting:RefreshMarkers", function()
        GetCraftingTables()
        hasSearched = false
    end)

    -- Thread pour demander le rafraîchissement des tables
    Citizen.CreateThread(function()
        Citizen.Wait(1000)
        TriggerServerEvent("okokCrafting:RequestRefreshCraftTables")
    end)

    -- Fonction pour afficher une boîte de dialogue
    function ShowInputDialog(title, description, maxLength, inputType)
        return exports.fb_ui.ShowInput(
            title,
            description or false,
            maxLength or 30,
            inputType or "small_text"
        )
    end

    -- Fonction pour générer un ID de table unique
    function GenerateTableID()
        local maxID = 0
        for _, tableData in pairs(GetCraftingTables()) do
            local id = tableData.tableID:match("craft(%d+)")
            if id then
                id = tonumber(id)
                if maxID < id then
                    maxID = id
                end
            end
        end
        return "craft" .. (maxID + 1)
    end

    -- Fonction pour rechercher des tables
    function SearchCraftTables(searchType, searchTerm)
        searchResults = {}
        foundTables = false
        
        if not searchTerm or searchTerm == "" then
            foundTables = false
            return
        end
        
        local lowerSearchTerm = string.lower(searchTerm)
        
        for tableIndex, tableData in ipairs(GetCraftingTables()) do
            if searchType == "id" then
                if string.find(string.lower(tableData.tableID), lowerSearchTerm) then
                    table.insert(searchResults, {
                        tableIndex = tableIndex,
                        table = tableData
                    })
                end
            elseif searchType == "name" then
                if string.find(string.lower(tableData.tableName), lowerSearchTerm) then
                    table.insert(searchResults, {
                        tableIndex = tableIndex,
                        table = tableData
                    })
                end
            elseif searchType == "resultItem" then
                for craftIndex, craft in ipairs(tableData.crafts) do
                    if string.find(string.lower(craft.item), lowerSearchTerm) then
                        table.insert(searchResults, {
                            tableIndex = tableIndex,
                            table = tableData,
                            craftIndex = craftIndex,
                            craft = craft
                        })
                    end
                end
            elseif searchType == "ingredient" then
                for craftIndex, craft in ipairs(tableData.crafts) do
                    for _, ingredient in ipairs(craft.recipe) do
                        if type(ingredient) == "table" then
                            if string.find(string.lower(ingredient[1]), lowerSearchTerm) then
                                table.insert(searchResults, {
                                    tableIndex = tableIndex,
                                    table = tableData,
                                    craftIndex = craftIndex,
                                    craft = craft
                                })
                                break
                            end
                        end
                    end
                end
            end
        end
        
        foundTables = #searchResults > 0
        hasSearched = true
        this.searchTerm = searchTerm
    end

    -- Fonction pour ouvrir le menu admin
    function OpenAdminMenu()
        if isAdminMenuOpen then
            isAdminMenuOpen = false
            RageUI.CloseAll()
            return
        end
        
        GetCraftingTables()
        
        local mainMenu = RageUI.CreateMenu("Admin", "CRAFTS")
        local tablesMenu = RageUI.CreateSubMenu(mainMenu, "Admin", "LISTE DES TABLES DE CRAFT")
        local createTableMenu = RageUI.CreateSubMenu(mainMenu, "Admin", "CRÉER UNE TABLE DE CRAFT")
        local tableDetailsMenu = RageUI.CreateSubMenu(tablesMenu, "Admin", "DÉTAILS DE LA TABLE")
        local craftDetailsMenu = RageUI.CreateSubMenu(tableDetailsMenu, "Admin", "DÉTAILS DU CRAFT")
        local addCraftMenu = RageUI.CreateSubMenu(tableDetailsMenu, "Admin", "AJOUTER UN CRAFT")
        local searchResultsMenu = RageUI.CreateSubMenu(mainMenu, "Admin", "RÉSULTATS DE RECHERCHE")
        
        newTableData = {
            coordinates = vector3(0.0, 0.0, 0.0),
            radius = 1.0,
            maxCraftRadius = 5.0,
            showBlipRadius = 50,
            blip = {
                blipId = 89,
                blipColor = 3,
                blipScale = 0.9,
                blipText = "Crafting"
            },
            tableName = "Nouvelle table",
            tableID = GenerateTableID(),
            crafts = {}
        }
        
        newCraftData = {
            item = "",
            time = 10,
            successCraftPercentage = 100,
            amount = 1,
            isItem = true,
            recipe = {},
            job = {""}
        }
        
        isAdminMenuOpen = true
        RageUI.Visible(mainMenu, true)
        
        Citizen.CreateThread(function()
            while isAdminMenuOpen do
                RageUI.IsVisible(mainMenu, function()
                    -- Menu principal admin
                end)
                
                RageUI.IsVisible(tablesMenu, function()
                    -- Menu des tables
                end)
                
                RageUI.IsVisible(createTableMenu, function()
                    -- Menu de création de table
                end)
                
                RageUI.IsVisible(tableDetailsMenu, function()
                    -- Menu des détails de table
                end)
                
                RageUI.IsVisible(craftDetailsMenu, function()
                    -- Menu des détails de craft
                end)
                
                RageUI.IsVisible(addCraftMenu, function()
                    -- Menu d'ajout de craft
                end)
                
                RageUI.IsVisible(searchResultsMenu, function()
                    -- Menu des résultats de recherche
                end)
                
                Citizen.Wait(0)
            end
        end)
    end

    -- Fonction pour vérifier si le joueur peut utiliser une table
    function CanUseTable(tableData)
        if not tableData or not tableData.job then
            return true
        end
        
        local playerJob = ESX.GetPlayerData().job.name
        
        for _, job in ipairs(tableData.job) do
            if job == "" or job == playerJob then
                return true
            end
        end
        
        return false
    end

    -- Thread principal pour gérer l'interaction
    Citizen.CreateThread(function()
        Citizen.Wait(2000) -- Attendre un peu que tout charge
        print("[DEBUG] Démarrage du thread d'interaction")
        local tables = GetCraftingTables()
        print("[DEBUG] Nombre de tables trouvées : " .. #tables)
        
        local debugTimer = 0
        
        while true do
            local sleep = 1000
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            
            local closestDist = 10000.0
            local closestTableID = "none"
            
            for i, tableData in ipairs(GetCraftingTables()) do
                local tableCoords = ToVector3(tableData.coordinates)
                local dist = #(playerCoords - tableCoords)
                
                if dist < closestDist then
                    closestDist = dist
                    closestTableID = tableData.tableID
                end
                
                if dist <= (tableData.showBlipRadius or 50.0) then
                    sleep = 500
                    -- Dessiner un marker pour debug visuel si on est proche
                    if dist < 10.0 then
                        DrawMarker(2, tableCoords.x, tableCoords.y, tableCoords.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.3, 255, 0, 0, 100, false, true, 2, false, nil, nil, false)
                    end

                    if dist <= (tableData.radius or 2.0) then
                        sleep = 0
                        if not isMenuOpen then
                            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le menu de craft")
                            if IsControlJustReleased(0, 38) then -- E key
                                print("[DEBUG] Touche E appuyée pour la table " .. tableData.tableID)
                                OpenCraftingMenu(tableData.tableID)
                            end
                        end
                    end
                end
            end
            
            if GetGameTimer() - debugTimer > 3000 then
                print(string.format("[DEBUG] Table la plus proche: %s à distance: %.2f", closestTableID, closestDist))
                debugTimer = GetGameTimer()
            end
            
            Citizen.Wait(sleep)
        end
    end)

    -- Fonction pour ouvrir le menu de crafting
    function OpenCraftingMenu(tableID)
        local tableData = nil
        
        for _, data in ipairs(GetCraftingTables()) do
            if data.tableID == tableID then
                tableData = data
                break
            end
        end
        
        if not tableData then return false end
        
        if not CanUseTable(tableData) then
            TriggerEvent('esx:showNotification', 'Vous n\'avez pas le métier requis pour utiliser cette table')
            return false
        end
        
        local itemNames = {}
        for _, craft in ipairs(tableData.crafts) do
            itemNames[craft.item] = craft.label or craft.item
        end
        
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = "openCraft",
            name = tableData.tableName,
            craft = tableData.crafts,
            itemNames = itemNames,
            job = ESX.GetPlayerData().job.name,
            wb = tableData.tableID,
            colors = Config.Colors
        })
        
        return true
    end

    -- Callbacks NUI
    RegisterNUICallback("close", function(data, cb)
        SetNuiFocus(false, false)
        isMenuOpen = false
        cb('ok')
    end)

    RegisterNUICallback("craft", function(data, cb)
        print("[DEBUG] Tentative de craft reçue du NUI : ", json.encode(data))
        
        local item = data.item
        local tableID = data.table
        local amount = data.amount
        
        if not item or not tableID then 
            print("[DEBUG] Données de craft invalides")
            cb('error')
            return 
        end
        
        -- Trouver l'index du craft dans la table
        local craftIndex = nil
        local tableData = nil
        
        for _, t in ipairs(GetCraftingTables()) do
            if t.tableID == tableID then
                tableData = t
                break
            end
        end
        
        if tableData then
            for i, c in ipairs(tableData.crafts) do
                if c.item == item then
                    craftIndex = i
                    break
                end
            end
        end
        
        if craftIndex then
            TriggerServerEvent("okokCrafting:CraftItem", tableID, craftIndex)
        else
            print("[DEBUG] Craft non trouvé pour l'item " .. tostring(item) .. " sur la table " .. tostring(tableID))
        end
        
        cb('ok')
    end)

    -- Commande de test pour ouvrir le menu
    RegisterCommand("testcraft", function()
        -- On essaie d'ouvrir la première table disponible ou une table de test
        local tables = GetCraftingTables()
        if #tables > 0 then
            OpenCraftingMenu(tables[1].tableID)
            print("Tentative d'ouverture de la table: " .. tables[1].tableID)
        else
            print("Aucune table de crafting trouvée.")
        end
    end, false)

    -- Exports
    exports("OpenCraftingMenu", OpenCraftingMenu)

    exports("GetConfig", function()
        return Config
    end)

    -- Événement de rafraîchissement des marqueurs
    RegisterNetEvent("okokCrafting:RefreshMarkers")
    AddEventHandler("okokCrafting:RefreshMarkers", function()
        for tableID, tableData in pairs(Config.Crafting) do
            SpawnTablePed(tableID, tableData)
            SpawnTableProps(tableID, tableData)
        end
    end)
