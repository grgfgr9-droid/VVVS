local Config = {}

Config.JobName = "burgershot" -- Le nom du job requis pour gérer les commandes
Config.SocietyAccount = "society_burgershot" -- Compte société pour l'argent (mettre nil pour désactiver)
Config.TicketItem = "npaper" -- Nom de l'item à donner comme ticket (doit supporter les metadata)

Config.Kiosks = { -- zone pour avoir le Appuyez sur E 
    vector3(-1183.67, -885.03, 14.38),
    vector3(-1180.61, -888.32, 18.48),
    vector3(-1180.178, -888.800, 13.431),
    vector3(-1182.79, -885.69, 18.48)
}

Config.Items = {
    { name = "classic_burger", label = "Burger", price = 25 },
    { name = "frites", label = "Frites", price = 12 },
    { name = "cola", label = "Soda", price = 10 }
}

Config.Menu = {
    { label = "Menus", items = {
        { name = "menu", label = "Menu", price = 15 },
        { name = "menu_double", label = "Menu Double", price = 20 },
        { name = "menu_xl", label = "Menu XL", price = 30 }

    }},
    { label = "Burgers", items = {
        { name = "hamburger", label = "Hamburger", price = 2},
        { name = "burger", label = "Burger", price = 3},
        { name = "cheeseburger", label = "Cheese", price = 5},
        { name = "doublecheese", label = "Double Cheese", price = 7 },
        { name = "cheesebacon", label = "Cheese Bacon", price = 8 },
        { name = "fishburger", label = "Burger Fish", price = 6},
        { name = "chickenburger", label = "Chicken Burger", price = 9 },
    }},
    { label = "Frites", items = {
        { name = "frites", label = "Frites", price = 1 },
        { name = "fritesbacon", label = "Frites Bacon", price = 3 },
        { name = "fritecheddar", label = "Frites Cheddar", price = 2 }
    }},
    { label = "Poulet", items = {
        { name = "chicken_nuggets", label = "Nuggets (6)", price = 18 }
    }},
    { label = "Boissons", items = {
        { name = "soda", label = "Soda", price = 10 },
        { name = "cola", label = "Coca", price = 10 },
        { name = "icedcoffee", label = "Café", price = 10 },
        { name = "sprite", label = "Sprite", price = 10 },
        { name = "water", label = "Eau", price = 6 }
    }},
    { label = "Desserts", items = {
        { name = "icecream", label = "Glace", price = 14 }
    }}
}

Config.InteractionKey = 38
Config.OpenDistance = 2.0

Config.Notification = function(message)
    local ESX = exports["es_extended"]:getSharedObject()
    ESX.ShowNotification(message)
end

Config.Bell = {
    Coords = vector3(-1195.0, -893.5, 13.98),
    Distance = 25.0,
    Sound = "sound",
    Volume = 0.5
}

Config.StaffZones = {
    { coords = vector3(-1188.12, -896.57, 14.38), radius = 3.0 }
}


-- tablette employée 
Config.StaffTablet = {
    Enable = true,
    Model = "prop_cs_tablet",
    Bone = 60309,
    Offset = { x = 0.13, y = 0.02, z = 0.0 },
    Rotation = { x = 0.0, y = 0.0, z = -10.0 }
}

Config.CustomerTablet = {
    Enable = false,
    Model = "uniqx_burgershot_orderam",
    Bone = 60309,
    Offset = { x = 0.13, y = 0.02, z = 0.0 },
    Rotation = { x = 0.0, y = 0.0, z = -10.0 },
    DistMul = 1.15
}

Config.UI = {
    Transform = { x = 0, y = -13, scale = 1.51 },
    Panel = { width = 362, height = 688, padTop = 84, padX = 69, padBottom = 211 },
    ShowKioskBackground = true -- true: Affiche kiosk.png en fond
}

_ENV.Config = Config
