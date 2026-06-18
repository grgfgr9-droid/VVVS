FBCustom = {}
FBCustom.Functions = {}

FBCustom.Keys = {
    ['ESC'] = 322, ['F1'] = 288, ['F2'] = 289, ['F3'] = 170, ['F5'] = 166, ['F6'] = 167, ['F7'] = 168, ['F8'] = 169, ['F9'] = 56, ['F10'] = 57,
    ['~'] = 243, ['1'] = 157, ['2'] = 158, ['3'] = 160, ['4'] = 164, ['5'] = 165, ['6'] = 159, ['7'] = 161, ['8'] = 162, ['9'] = 163, ['-'] = 84, ['='] = 83, ['BACKSPACE'] = 177,
    ['TAB'] = 37, ['Q'] = 44, ['W'] = 32, ['E'] = 38, ['R'] = 45, ['T'] = 245, ['Y'] = 246, ['U'] = 303, ['P'] = 199, ['['] = 39, [']'] = 40, ['ENTER'] = 18,
    ['CAPS'] = 137, ['A'] = 34, ['S'] = 8, ['D'] = 9, ['F'] = 23, ['G'] = 47, ['H'] = 74, ['K'] = 311, ['L'] = 182,
    ['LEFTSHIFT'] = 21, ['Z'] = 20, ['X'] = 73, ['C'] = 26, ['V'] = 0, ['B'] = 29, ['N'] = 249, ['M'] = 244, [','] = 82, ['.'] = 81,
    ['LEFTCTRL'] = 36, ['LEFTALT'] = 19, ['SPACE'] = 22, ['RIGHTCTRL'] = 70,
    ['HOME'] = 213, ['PAGEUP'] = 10, ['PAGEDOWN'] = 11, ['DELETE'] = 178,
    ['LEFT'] = 174, ['RIGHT'] = 175, ['TOP'] = 27, ['DOWN'] = 173,
    ['NENTER'] = 201, ['N4'] = 108, ['N5'] = 60, ['N6'] = 107, ['N+'] = 96, ['N-'] = 97, ['N7'] = 117, ['N8'] = 61, ['N9'] = 118
}

FBCustom.MarkerConfig = {
    -- https://docs.fivem.net/docs/game-references/markers/
    ShowMarker = true,
    Color = { r = 2, g = 2, b = 2 , a = 200 }, -- a = opacité du marker
    Size = 2.0,
    Type = 6,
    ShowDistance = 10.0,
    ShowHelpNotification = {
        Enabled = true,
        Text = "Appuyez sur ~INPUT_PICKUP~ pour customiser le véhicule",
        AffichageDistance = 5
    },
    Interaction = {
        key = FBCustom.Keys["E"],
        distance = 2
    },
}

FBCustom.Debug = {
    Enabled = true,
    CommandName = "fb-custom", -- La commande sera créer si vous activez le mod debug juste ci-dessus
    Language = "en",
    PricePerfomances = 500, -- Ceci est le prix sur les performances
    PricesAlls = 250, -- Ceci est le prix sur tous le reste des customisations du vehicules
    CreateExport = true, -- Ceci permet de créer un export dans la ressource fb-custom pour ouvrir l'ui de customisation dans d'autres ressources (FBCustomOpenExportUI)
    CreateEvent = true -- Ceci permet de créer un évenement pour ouvrir l'ui de customisation dans d'autres ressources (FBCustomOpenExportUI)
}

FBCustom.UI = {
    ShowLogo = true -- Cette option vous permet de choisir si vous voulez afficher le logo "D4RK0"
}

FBCustom.Position = {
    vec3(148.153854, -711.797791, 33.121582),
    vec3(165.679123, -704.953857, 33.121582),
    vec3(-194.017578, -1326.883545, 31.285034),
    vec3(-326.558228, -136.087906, 39.002197)
}

FBCustom.Functions.Notification = function(message)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(message)
    DrawNotification(false, true)
end

FBCustom.Functions.HelpNotification = function(message)
    AddTextEntry("FbCustomHelpnotification", message)
    BeginTextCommandDisplayHelp("FbCustomHelpnotification")
    EndTextCommandDisplayHelp(0, false, true, -1)
end

-- INUTILE POUR LE MOMENT, VIENDRA PAR LA SUITE
-- FBCustom.Functions.CalculatePrice = function(classVehicle)
--     print(classVehicle)
-- end

FBCustom.Functions.Validation = function(price)
    ESX.ShowNotification(_U("validation"):format(price))
    print(price)
end