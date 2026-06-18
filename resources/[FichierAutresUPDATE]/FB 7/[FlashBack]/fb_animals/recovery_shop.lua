local RecoveryConfig = Config.Recovery or {}
if not RecoveryConfig.Enabled then return end

local ESX = exports.es_extended:getSharedObject()
local RMenu = RageUI.CreateMenu("Flashback", "ANIMAUX")
local PaymentMenu = RageUI.CreateSubMenu(RMenu, "Paiement", "Moyen de paiement")
RMenu.Closed = function()
    RMenu.Visible = false
end

local recoverableAnimals = {}
local menuIndexes = {}

local function FormatAnimalLabel(animal)
    if type(animal) ~= "table" then return "Animal" end
    
    local metadata = animal.metadata or {}
    local animalId = metadata.animalId or animal.animalId or "???"
    
    local name = metadata.customName
    if not name or name == "" then
        local itemConfig = Config.Animals[animal.itemName]
        if itemConfig and itemConfig.name then
            name = itemConfig.name
        else
            name = animal.itemName or "Animal"
        end
    end
    
    return string.format("%s | Animal N°%s", name, animalId)
end

local function RefreshAnimals()
    ESX.TriggerServerCallback("fb_animals:getRecoverableAnimals", function(animals)
        recoverableAnimals = animals or {}
        table.sort(recoverableAnimals, function(a, b)
            local idA = tonumber(a.animalId) or math.huge
            local idB = tonumber(b.animalId) or math.huge
            
            if idA == idB then
                local dateA = a.updatedAt or 0
                local dateB = b.updatedAt or 0
                if dateA == dateB then
                    local nameA = a.itemName or ""
                    local nameB = b.itemName or ""
                    return nameA < nameB
                end
                return dateA > dateB
            end
            return idA < idB
        end)
        menuIndexes = {}
    end)
end

local function RecoverAnimal(animal, paymentType, accountData)
    ESX.TriggerServerCallback("fb_animals:recoverAnimal", function(success)
        if success then
            ESX.ShowNotification("~g~Animal récupéré")
            RefreshAnimals()
        end
    end, animal.animalId, paymentType, accountData)
end

local selectedAnimalForRecovery = nil

local function ProcessRecovery(animal)
    local price = tonumber(RecoveryConfig.Price) or 0
    if price <= 0 then
        RecoverAnimal(animal, "free")
        return
    end
    
    selectedAnimalForRecovery = animal
    RageUI.Visible(PaymentMenu, true)
end

local isMenuOpen = false
local function OpenRecoveryMenu()
    if isMenuOpen then return end
    RefreshAnimals()
    
    isMenuOpen = true
    RageUI.Visible(RMenu, true)
    
    CreateThread(function()
        while isMenuOpen do
            RageUI.IsVisible(RMenu, function()
                local price = tonumber(RecoveryConfig.Price) or 0
                
                if #recoverableAnimals == 0 then
                    RageUI.Separator("~r~Aucun animal à récupérer")
                else
                    for i = 1, #recoverableAnimals do
                        local animal = recoverableAnimals[i]
                        local label = FormatAnimalLabel(animal)
                        
                        if not menuIndexes[i] then menuIndexes[i] = 1 end
                        
                        RageUI.List(label, {"Récupérer"}, menuIndexes[i], nil, {}, true, {
                            onListChange = function(index)
                                menuIndexes[i] = index
                            end,
                            onSelected = function(index)
                                if index == 1 then
                                    ProcessRecovery(animal)
                                end
                            end
                        })
                    end
                end
            end)

            RageUI.IsVisible(PaymentMenu, function()
                RageUI.Separator("Prix: ~g~" .. (RecoveryConfig.Price or 0) .. "$")
                
                RageUI.Button("Payer en espèces", nil, {RightLabel = "→"}, true, {
                    onSelected = function()
                        if selectedAnimalForRecovery then
                            RecoverAnimal(selectedAnimalForRecovery, "cash")
                            RageUI.CloseAll()
                            isMenuOpen = false
                        end
                    end
                })
                
                if RecoveryConfig.AllowBank ~= false then
                    RageUI.Button("Payer par carte", nil, {RightLabel = "→"}, true, {
                        onSelected = function()
                            if selectedAnimalForRecovery then
                                RecoverAnimal(selectedAnimalForRecovery, "bank")
                                RageUI.CloseAll()
                                isMenuOpen = false
                            end
                        end
                    })
                end
            end)
            
            if not RageUI.Visible(RMenu) and not RageUI.Visible(PaymentMenu) then
                isMenuOpen = false
                RageUI.Visible(RMenu, false)
            end
            
            Wait(0)
        end
    end)
end

local function InitPed()
    if not RecoveryConfig.Ped or not RecoveryConfig.Ped.Enabled then return end
    
    local coords = RecoveryConfig.Coords
    if not coords then return end
    
    local model = GetHashKey(RecoveryConfig.Ped.Model or "s_m_m_ciasec_01")
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end
    
    local ped = CreatePed(4, model, coords.x, coords.y, coords.z - 1.0, RecoveryConfig.Ped.Heading or 0.0, false, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityInvincible(ped, (RecoveryConfig.Ped.Invincible ~= false))
    FreezeEntityPosition(ped, true)
    
    if RecoveryConfig.Ped.Scenario and RecoveryConfig.Ped.Scenario ~= "" then
        TaskStartScenarioInPlace(ped, RecoveryConfig.Ped.Scenario, 0, true)
    end
end

local function InitBlip()
    if not RecoveryConfig.Blip or not RecoveryConfig.Blip.Enabled then return end
    
    local coords = RecoveryConfig.Coords
    if not coords then return end
    
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, RecoveryConfig.Blip.Sprite or 442)
    SetBlipColour(blip, RecoveryConfig.Blip.Color or 31)
    SetBlipScale(blip, RecoveryConfig.Blip.Scale or 0.75)
    SetBlipAsShortRange(blip, true)
    
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(RecoveryConfig.Blip.Label or "Flashback - Chenil")
    EndTextCommandSetBlipName(blip)
end

CreateThread(function()
    InitPed()
    InitBlip()
    
    local coords = RecoveryConfig.Coords
    if not coords then return end
    
    local interactDist = RecoveryConfig.InteractDistance or 2.0
    local markerConfig = RecoveryConfig.Marker or {}
    local drawDist = markerConfig.DrawDistance or 25.0
    local scale = markerConfig.Scale or {x=1.0, y=1.0, z=1.0}
    local color = markerConfig.Color or {r=255, g=165, b=0, a=180}
    
    while true do
        local wait = 1000
        local playerPed = PlayerPedId()
        local pCoords = GetEntityCoords(playerPed)
        local dist = #(pCoords - vector3(coords.x, coords.y, coords.z))
        
        if dist < drawDist then
            wait = 0
            if markerConfig.Enabled then
                DrawMarker(markerConfig.Type or 1, coords.x, coords.y, coords.z - 1.0, 
                    0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 
                    scale.x or 1.0, scale.y or 1.0, scale.z or 1.0, 
                    color.r or 255, color.g or 165, color.b or 0, color.a or 180, 
                    false, true, 2, false, nil, nil, false)
            end
            
            if dist <= interactDist then
                ESX.ShowHelpNotification(RecoveryConfig.HelpNotification or "Appuyez sur ~INPUT_CONTEXT~ pour accéder au chenil")
                if IsControlJustReleased(0, 38) then
                    OpenRecoveryMenu()
                end
            end
        end
        
        Wait(wait)
    end
end)
