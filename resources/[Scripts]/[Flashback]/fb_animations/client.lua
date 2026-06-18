local RMenu = RMenu
local RageUI = RageUI

-- Initialisation du menu
RMenu.Add('fb_animations', 'main', RageUI.CreateMenu("Animations", "Liste des animations"))
RMenu.Add('fb_animations', 'options', RageUI.CreateSubMenu(RMenu:Get('fb_animations', 'main'), "Options", "Choisir une action"))

local selectedDict = nil
local commonNames = {
    "base", "idle", "intro", "static", "loop", "enter", "exit", 
    "1", "2", "3", "anim", "animation", "dance", "move"
}

local function ShowNotification(msg)
    SetNotificationTextEntry('STRING')
    AddTextComponentString(msg)
    DrawNotification(false, true)
end

local function PlayAnim(dict, anim)
    local ped = PlayerPedId()
    RequestAnimDict(dict)
    local timeout = 0
    while not HasAnimDictLoaded(dict) and timeout < 100 do
        Citizen.Wait(10)
        timeout = timeout + 1
    end
    
    if HasAnimDictLoaded(dict) then
        TaskPlayAnim(ped, dict, anim, 8.0, -8.0, -1, 1, 0, false, false, false)
        ShowNotification("~g~Playing: ~w~" .. dict .. " / " .. anim)
    else
        ShowNotification("~r~Error: ~w~Could not load dictionary " .. dict)
    end
end

-- Fonction de test automatique (similaire à guessanim)
local function BruteForceTest(dict)
    local candidates = {}
    table.insert(candidates, dict)
    if string.find(dict, "@") then
        for part in string.gmatch(dict, "[^@]+") do
            table.insert(candidates, part)
        end
    end
    for _, name in ipairs(commonNames) do 
        table.insert(candidates, name) 
    end

    Citizen.CreateThread(function()
        ShowNotification("~b~Début du test automatique...")
        for _, anim in ipairs(candidates) do
            ShowNotification("Testing: " .. anim)
            PlayAnim(dict, anim)
            Citizen.Wait(2000)
        end
        ClearPedTasks(PlayerPedId())
        ShowNotification("~g~Test terminé.")
    end)
end

Citizen.CreateThread(function()
    while true do
        local sleep = 500
        
        RageUI.IsVisible(RMenu:Get('fb_animations', 'main'), function()
            sleep = 0
            for i, dict in ipairs(Config.Animations) do
                RageUI.Button(dict, "Ouvrir les options pour cette animation", {RightLabel = "→"}, true, {
                    onSelected = function()
                        selectedDict = dict
                    end
                }, RMenu:Get('fb_animations', 'options'))
            end
        end)

        RageUI.IsVisible(RMenu:Get('fb_animations', 'options'), function()
            sleep = 0
            RageUI.Separator("Dictionnaire : " .. (selectedDict or "Aucun"))

            if selectedDict then
                RageUI.Button("Lancer le test automatique (Guess)", "Teste les noms communs un par un", {RightLabel = "Run"}, true, {
                    onSelected = function()
                        BruteForceTest(selectedDict)
                    end
                })

                RageUI.Separator("Variantes communes")

                for _, animName in ipairs(commonNames) do
                    RageUI.Button("Jouer '" .. animName .. "'", nil, {RightLabel = "Play"}, true, {
                        onSelected = function()
                            PlayAnim(selectedDict, animName)
                        end
                    })
                end
            end
        end)

        Citizen.Wait(sleep)
    end
end)

-- Commande pour ouvrir le menu
RegisterCommand('animmenu', function()
    RageUI.Visible(RMenu:Get('fb_animations', 'main'), not RageUI.Visible(RMenu:Get('fb_animations', 'main')))
end, false)

RegisterKeyMapping('animmenu', 'Ouvrir le menu d\'animations Flashback', 'keyboard', 'F5')

-- Commandes utilitaires conservées
RegisterCommand('stopanim', function()
    ClearPedTasks(PlayerPedId())
end, false)

RegisterCommand('guessanim', function(source, args)
    local index = tonumber(args[1])
    if index and Config.Animations[index] then
        BruteForceTest(Config.Animations[index])
    end
end, false)
