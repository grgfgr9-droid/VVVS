local ESX = exports.es_extended:getSharedObject()
local menuOpen = false
local mainMenu = RageUI.CreateMenu(mainMenu, "Gestionnaire de laboratoires")
local pointListMenu = RageUI.CreateSubMenu(mainMenu, "Gestion des Points", "Liste des points de labo")
local pointManagementMenu = RageUI.CreateSubMenu(pointListMenu, "Gestion Point", "Gérer le point sélectionné")
local positionTypes = {"Sur soi", "Personnalisée"}
local selectedPositionType = 1
local menuOptions = {"Se téléporter", "Modifier nom", "Modifier position", "Supprimer"}
local selectedOption = 1
local sortOptions = {"Nom A-Z", "Nom Z-A", "ID croissant", "ID décroissant"}
local selectedSortOption = 1
local newPointData = {}
newPointData.id = nil
newPointData.name = nil
local newPointPosition = {}
newPointPosition.x = 0.0
newPointPosition.y = 0.0
newPointPosition.z = 0.0
newPointData.pos = newPointPosition
newPointData.type = "labo"

local selectedPoint = nil
local labPoints = {}

-- Display lab information in the RageUI menu.
local function displayLabInfo(lab, panel)
  if lab then
    RageUI.Separator("Informations du labo")

    -- Display lab name
    local labName = lab.name or "Non défini"
    local nameOptions = {RightLabel = lab.name or "N/A"}
    RageUI.Button("Nom", labName, nameOptions, false, {})

    -- Display lab ID
    local labId = lab.id or "N/A"
    local idOptions = {RightLabel = tostring(labId)}
    RageUI.Button("ID", "Identifiant unique", idOptions, false, {})

    -- Display lab position
    local positionString = string.format("X:%.2f Y:%.2f Z:%.2f", lab.pos.x or 0, lab.pos.y or 0, lab.pos.z or 0)
    local positionOptions = {RightLabel = positionString}
    RageUI.Button("Position", positionString, positionOptions, false, {})

    RageUI.Separator("Actions")

    -- Teleport to lab action
    local teleportOptions = {RightLabel = ">>>"}
    local teleportAction = function()
      local playerPed = PlayerPedId()
      if lab.pos and lab.pos.x and lab.pos.y and lab.pos.z then
        SetEntityCoords(playerPed, lab.pos.x, lab.pos.y, lab.pos.z, false, false, false, true)
        config.notif("~g~Téléporté au laboratoire avec succès")
      else
        config.notif("~r~Position invalide pour ce laboratoire")
      end
    end
    RageUI.Button("Se téléporter", "Aller au laboratoire", teleportOptions, true, {onSelected = teleportAction})

    -- Rename lab action
    local renameOptions = {RightLabel = lab.name or "N/A"}
    local renameAction = function()
      local newName = exports.fb_ui:ShowInput("Entrez le nouveau nom", true, 100, "small_text", "", false, "top-right")
      if newName then
        TriggerServerEvent("nz:scientifique:renamePoint", lab.id, newName)
        lab.name = newName
        config.notif("~g~Nom modifié avec succès")
      end
    end
    RageUI.Button("Modifier le nom", "Changer le nom du laboratoire", renameOptions, true, {onSelected = renameAction})

    -- Modify position options
    local positionOptionsList = {"Get Current Position", "Enter Coordinates"} -- List of options for modifying the lab position.
    local currentPosition = 1
    local changePositionOptions = {
      onListChange = function(selectedOption)
        currentPosition = selectedOption
      end,
      onSelected = function()
        if currentPosition == 1 then --Get current position
          local playerPed = PlayerPedId()
          local playerCoords = GetEntityCoords(playerPed)

          local newPosition = {
            x = playerCoords.x,
            y = playerCoords.y,
            z = playerCoords.z
          }

          TriggerServerEvent("nz:scientifique:changePointPos", lab.id, newPosition)
          lab.pos = newPosition
          config.notif("~g~Position modifiée avec succès")

        elseif currentPosition == 2 then -- Enter coordinates manually
          local coordinatesInput = exports.fb_ui:ShowInput("Entrez les coordonnées (x,y,z)", true, 100, "small_text", "", false, "top-right")
          if coordinatesInput then
            local coordinates = {}
            for coordinate in string.gmatch(coordinatesInput, "[^,]+") do
              table.insert(coordinates, tonumber(coordinate))
            end

            if #coordinates == 3 then
              local newPosition = {
                x = coordinates[1],
                y = coordinates[2],
                z = coordinates[3]
              }

              TriggerServerEvent("nz:scientifique:changePointPos", lab.id, newPosition)
              lab.pos = newPosition
              config.notif("~g~Position modifiée avec succès")
            else
              config.notif("~r~Format invalide. Utilisez: x,y,z")
            end
          end
        end
      end
    }
    RageUI.List("Modifier la position", positionOptionsList, currentPosition, "Changer la position", {}, true, changePositionOptions)

    RageUI.Separator("Zone de danger")

    -- Delete lab action
    local deleteOptions = {RightLabel = "!!!"}
    local deleteAction = function()
      TriggerServerEvent("nz:scientifique:deletePoint", lab.id)
      config.notif("~r~Laboratoire supprimé")
      RageUI.Visible(panel, false)
      lab = nil
    end
    RageUI.Button("~r~Supprimer le labo", "Supprimer définitivement ce laboratoire", deleteOptions, true, {onSelected = deleteAction})
  end
end

-- Function to sort lab points based on different criteria.
local function sortLabPoints(points, sortType)
  local sortedPoints = {}

  -- Copy all points to the temporary table.
  for i, point in pairs(points) do
    table.insert(sortedPoints, point)
  end

  if sortType == 1 then -- Sort by name A-Z
    table.sort(sortedPoints, function(a, b)
      local nameA = (a.name or ""):lower()
      local nameB = (b.name or ""):lower()
      return nameA < nameB
    end)
  elseif sortType == 2 then -- Sort by name Z-A
    table.sort(sortedPoints, function(a, b)
      local nameA = (a.name or ""):lower()
      local nameB = (b.name or ""):lower()
      return nameA > nameB
    end)
  elseif sortType == 3 then -- Sort by ID ascending
    table.sort(sortedPoints, function(a, b)
      local idA = a.id or 0
      local idB = b.id or 0
      return idA < idB
    end)
  elseif sortType == 4 then -- Sort by ID descending
    table.sort(sortedPoints, function(a, b)
      local idA = a.id or 0
      local idB = b.id or 0
      return idA > idB
    end)
  end

  return sortedPoints
end

-- Function to toggle the main menu.
local function toggleMainMenu()
  if menuOpen then
    menuOpen = false
    RageUI.Visible(mainMenu, false)
    return
  else
    menuOpen = true
    RageUI.Visible(mainMenu, true)

    -- Fetch the next available ID from the server.
    ESX.TriggerServerCallback("nz:scientifique:getNextId", function(nextId)
      newPointData.id = nextId
    end)

    -- Create a thread to handle menu visibility and interaction.
    CreateThread(function()
      while true do
        if not menuOpen then
          break
        end

        -- Handle main menu display.
        RageUI.IsVisible(mainMenu, function()
          RageUI.Separator("Créer un nouveau labo")

          -- Button to set the lab name.
          RageUI.Button("Nom du labo", "Définir le nom du laboratoire", {RightLabel = newPointData.name or "non défini"}, true, {
            onSelected = function()
              local labName = exports.fb_ui:ShowInput("Entrez le nom du labo", true, 100, "small_text", "", false, "top-right")
              if labName then
                newPointData.name = labName
              end
            end
          })

          -- List to choose the position type.
          RageUI.List("Définir la position", positionTypes, selectedPositionType, "Choisir le type de position", {}, true, {
            onListChange = function(index)
              selectedPositionType = index
            end,
            onSelected = function()
              if selectedPositionType == 1 then -- Set position to player's current position.
                local playerPed = PlayerPedId()
                local playerPosition = GetEntityCoords(playerPed)
                newPointData.pos.x = playerPosition.x
                newPointData.pos.y = playerPosition.y
                newPointData.pos.z = playerPosition.z
                config.notif("~g~Position définie sur votre position actuelle")
              end
            end
          })

          if selectedPositionType == 2 then -- If "Personnalisée" is selected, show coordinate inputs.
            -- Button to set X coordinate.
            RageUI.Button("Définir X", "Coordonnée X", {RightLabel = string.format("%.2f", newPointData.pos.x)}, true, {
              onSelected = function()
                local inputX = exports.fb_ui:ShowInput("Entrez la coordonnée X", true, 100, "number", "", false, "top-right")
                if inputX then
                  local x = tonumber(inputX)
                  if not x then
                    x = 0.0
                  end
                  newPointData.pos.x = x
                end
              end
            })

            -- Button to set Y coordinate.
            RageUI.Button("Définir Y", "Coordonnée Y", {RightLabel = string.format("%.2f", newPointData.pos.y)}, true, {
              onSelected = function()
                local inputY = exports.fb_ui:ShowInput("Entrez la coordonnée Y", true, 100, "number", "", false, "top-right")
                if inputY then
                  local y = tonumber(inputY)
                  if not y then
                    y = 0.0
                  end
                  newPointData.pos.y = y
                end
              end
            })

            -- Button to set Z coordinate.
            RageUI.Button("Définir Z", "Coordonnée Z", {RightLabel = string.format("%.2f", newPointData.pos.z)}, true, {
              onSelected = function()
                local inputZ = exports.fb_ui:ShowInput("Entrez la coordonnée Z", true, 100, "number", "", false, "top-right")
                if inputZ then
                  local z = tonumber(inputZ)
                  if not z then
                    z = 0.0
                  end
                  newPointData.pos.z = z
                end
              end
            })
          end

          RageUI.Separator("Créer le point")

          -- Button to finalize and save the new lab point.
          RageUI.Button("Créer le labo", "Finaliser la création du laboratoire", {RightLabel = ">>>"}, true, {
            onSelected = function()
              if not newPointData.name then
                config.notif("~r~Veuillez définir un nom pour le labo")
                return
              end

              -- Save the new point to the server.
              TriggerServerEvent("nz:scientifique:saveDataPoint", newPointData)
              config.notif("~g~Labo créé avec succès !")

              -- Reset new point data.
              newPointData.id = newPointData.id + 1
              newPointData.name = nil
              newPointData.pos = {x = 0.0, y = 0.0, z = 0.0}
            end
          })

          RageUI.Separator("Gérer les labos existants")

          -- Button to open the lab point list.
          RageUI.Button("Gérer les labos", "Afficher et gérer les laboratoires existants", {RightLabel = ">>>"}, true, {
            onSelected = function()
              -- Retrieve all lab points from the server.
              ESX.TriggerServerCallback("nz:scientifique:getAllPoints", function(allPoints)
                labPoints = allPoints
              end)
            end
          }, pointListMenu)
        end, pointListMenu)

        -- Handle lab point list menu display.
        RageUI.IsVisible(pointListMenu, function()
          RageUI.Separator("Laboratoires disponibles")

          -- List to select the sorting option.
          RageUI.List("Trier par", sortOptions, selectedSortOption, "Choisir le tri", {}, true, {
            onListChange = function(index)
              selectedSortOption = index
            end
          })

          RageUI.Separator("Liste des labos")

          -- Display the list of lab points.
          local sortedPoints = sortLabPoints(labPoints, selectedSortOption)

          for i, point in ipairs(sortedPoints) do
            local positionString = string.format("X:%.1f Y:%.1f Z:%.1f", (point.pos or {}).x or 0, (point.pos or {}).y or 0, (point.pos or {}).z or 0)
            RageUI.Button(point.name or "Labo sans nom", "ID: " .. (point.id or "N/A") .. " | " .. positionString, {RightLabel = ">>>"}, true, {
              onSelected = function()
                selectedPoint = point
              end
            }, pointManagementMenu) -- open management menu
          end

          -- Button to refresh the lab point list.
          RageUI.Button("Actualiser", "Recharger la liste des laboratoires", {}, true, {
            onSelected = function()
              -- Refresh lab points from the server.
              ESX.TriggerServerCallback("nz:scientifique:getAllPoints", function(allPoints)
                labPoints = allPoints
                config.notif("~g~Liste actualisée")
              end)
            end
          })
        end)

        -- Handle lab point management menu display.
        RageUI.IsVisible(pointManagementMenu, function()
          RageUI.Separator("Gestion du labo")
          displayLabInfo(selectedPoint, pointManagementMenu)
        end)
        Wait(0)
      end
    end)
  end
end

-- Function to open lab creator
local openLaboCreator = function()
  toggleMainMenu()
end

exports("openLaboCreator", openLaboCreator)

-- Register command to open lab creator
local creatorCommand = config.creatorCommand or "sciencelabcreator"
local function handleCreatorCommand()
  if config.hasPerm() then
    openLaboCreator()
  else
    config.notif("~r~Vous n'avez pas la permission.")
  end
end
RegisterCommand(creatorCommand, handleCreatorCommand, false)
TriggerEvent("chat:addSuggestion", "/" .. creatorCommand, "Ouvrir le menu de création de laboratoire", {})

-- Register event to update lab data
local function updateLabData(newData)
  labPoints = newData -- Update the local labPoints variable
  config.notif("~g~Données des laboratoires mises à jour")
end

RegisterNetEvent("nz:scientifique:updateDataPoints", updateLabData)