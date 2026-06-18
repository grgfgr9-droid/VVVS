Config = {}

Config.Locales = "fr"               -- Langue du script

Config.Framework = "es_extended"    -- Framework utilisé

Config.ArgentItem = "money"   -- Item pour l'argent sale

Config.CooldownGoFast = 600000      -- 10 minutes par défaut

Config.DurationSupprimerVehicle = 1 -- 1 minute par défaut

Config.LivraisonTime = 10           -- 10 minutes par défaut

Config.DamageMultiplier = 1.2       -- 1.2 par défaut (dégâts du véhicule = - mooins d'argent)

Config.MacronExplosion = false      -- True pour activer, false pour désactiver

Config.Message = {
    ["fr"] = {
        ShowHelpNotification = "Appuyez sur ~INPUT_CONTEXT~ pour intéragir",
        ShowHelpNotification2 = "Appuyez sur ~INPUT_CONTEXT~ pour terminer la course.",
        GetItem = "~b~Chargement de la drogue dans le coffre du véhicule...",
        Start = "~g~Vous avez commencé une course GoFast, récupérez les items et livrez les à la destination indiquée.",
        Finish = "~g~Vous avez terminé la course, votre argent est dans le coffre du véhicule.",
        NotCar = "~r~Ce n'est pas le bon véhicule de livraison.",
        NotItem = "~r~Vous n'avez pas les items nécessaires pour livrer.",
        NoVehicleLivraison = "~r~Vous n'avez pas de véhicule de livraison.",
        DeleteVehicle = "~g~Votre véhicule va être supprimé dans %s minute.",
        MacronExplosion = "~g~Conseil mon ami, saute du véhicule."
    },
    ["en"] = {
        ShowHelpNotification = "Press ~INPUT_CONTEXT~ to interact",
        ShowHelpNotification2 = "Press ~INPUT_CONTEXT~ to finish the GoFast race.",
        GetItem = "~b~Loading drugs into the vehicle's trunk...",
        Start = "~g~You started a GoFast race, collect the items and deliver them to the destination indicated.",
        Finish = "~g~You have completed the race, your money is in the vehicle's trunk.",
        NotCar = "~r~This is not the right delivery vehicle.",
        NotItem = "~r~You do not have the necessary items to deliver.",
        NoVehicleLivraison = "~r~You do not have a delivery vehicle.",
        DeleteVehicle = "~g~Your vehicle will be deleted in %s minute.",
        MacronExplosion = "~g~Advice my friend, jump from the vehicle."
    }
}

Config.Position = { -- Position du marker
    Marker = {
        Position = vector3(711.1720, 4185.3784, 40.10),
        DrawMarker = 25,
        SizeMarker = { x = 0.5, y = 0.5, z = 0.5 },
        ColorMarker = { r = 255, g = 255, b = 255, a = 255 },
    },
}

Config.SpawnVehicle = { -- Position de spawn des véhicules
    Position = {
        vector4(714.5549, 4175.3242, 40.7092, 280.2514),
    },
    facile = "jugular",
    moyen = "sultan",
    difficile = "burrito",
}

Config.Item = { -- Items à récupérer
    facile = {
        name = "weed_gofast",
        count = 15,
    },
    moyen = {
        name = "coke_gofast",
        count = 12,
    },
    difficile = {
        name = "meth_gofast",
        count = 14,
    },
}

Config.Timer = { -- Timer pour récupérer les items
    facile = 1000,
    moyen = 1000,
    difficile = 1000,
}

Config.Livraison = { -- Livraison des items et récompenses
    facile = {
        timer = 5000,
        coords = vector3(-441.5757, 6341.7583, 12.7205),
        reward = 185, -- Argent donné en sale
    },
    moyen = {
        timer = 45000,
        coords = vector3(374.3364, 796.5392, 187.2842),
        reward = 240, -- Argent donné en sale
    },
    difficile = {
        timer = 60000,
        coords = vector3(845.1716, -2361.9116, 30.3445),
        reward = 365, -- Argent donné en sale
    }
}
