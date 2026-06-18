Menu = {}

function Menu:CheckModel(character)
    if not character.model and character.skin then
        if character.skin.model then
            character.model = character.skin.model
        elseif character.skin.sex == 1 then
            character.model = `mp_f_freemode_01`
        else
            character.model = `mp_m_freemode_01`
        end
    end
end

local GetSlot = function()
    -- Use configured slots as fallback when Multicharacter.slots is not yet set
    local maxSlots = Multicharacter.slots or Config.Slots or 3
    if type(maxSlots) ~= "number" or maxSlots < 1 then maxSlots = 3 end

    for i = 1, maxSlots do
        if not Multicharacter.Characters[i] then
            return i
        end
    end
    return nil
end

RegisterNetEvent('esx_multicharacter:registerCharacter')
AddEventHandler('esx_multicharacter:registerCharacter', function()
    Menu:NewCharacter()
end)

function Menu:NewCharacter()
    local slot = GetSlot()
    if not slot then
        ESX.ShowNotification("~r~Aucun slot disponible pour créer un personnage.")
        return
    end

    -- Marquer localement que nous créons un nouveau personnage
    -- Cela permet de forcer le spawn par défaut côté client
    Multicharacter.justCreated = true

    TriggerServerEvent("esx_multicharacter:CharacterChosen", slot, true)
    -- Laisser le serveur enregistrer le slot choisi avant la complétion
    Wait(300)
    -- Finaliser l'inscription immédiatement avec des valeurs d'identité par défaut
    TriggerServerEvent("esx_multicharacter:RegistrationComplete", {
        firstname = "Inconnu",
        lastname = "Inconnu",
        dateofbirth = "2000-01-01",
        sex = "m",
        height = 170,
    })

    -- Le créateur sera ouvert côté serveur après l'initialisation ESX

    local playerPed = PlayerPedId()
    -- Assurer la visibilité du joueur dans le créateur
    SetPedAoBlobRendering(playerPed, true)
    ResetEntityAlpha(playerPed)
    SetEntityVisible(playerPed, true, false)

    Multicharacter:CloseUI()
end

local menuCam = nil

RegisterNetEvent('destroycam')
AddEventHandler('destroycam', function()
    Menu:RemoveMenuCam()
end)

function Menu:RemoveMenuCam()
    if menuCam then
        RenderScriptCams(false, false, 0, true, true)
        DestroyCam(menuCam, false)
        menuCam = nil
    end
end

function Menu:InitCharacter()
    local Characters = Multicharacter.Characters
    local Character = next(Characters)
    self:CheckModel(Characters[Character])

    if not Multicharacter.spawned then
        Multicharacter:SetupCharacter(Character)
        -- Ne pas créer/activer une deuxième caméra ici.
        -- On conserve la caméra initiale créée par Multicharacter:SetupCamera
        -- pour éviter le basculement de vue après quelques secondes.
    end
    Wait(500)
    
    TriggerEvent('benewww:setupui')

    SetNuiFocus(false, false)
end

function Menu:SelectCharacter(index)
    Multicharacter:SetupCharacter(index)
    local playerPed = PlayerPedId()
    SetPedAoBlobRendering(playerPed, true)
    ResetEntityAlpha(playerPed)
end

function Menu:PlayCharacter()
    Multicharacter:CloseUI()
    TriggerServerEvent("esx_multicharacter:CharacterChosen", Multicharacter.spawned, false)
end

function Menu:DeleteCharacter()
    TriggerServerEvent("esx_multicharacter:DeleteCharacter", Multicharacter.spawned)
    Multicharacter.spawned = false
end

RegisterNetEvent('esx_multicharacter:selectCharacter')
AddEventHandler('esx_multicharacter:selectCharacter', function(index)
    Menu:SelectCharacter(index)
    Menu:PlayCharacter()
end)
