Config = {}

-- Tenue de prisonnier
Config.JailOutfit = {
    tshirt_1 = 15,  -- Tshirt
    tshirt_2 = 0,
    torso_1 = 700,  -- Torse
    torso_2 = 0,
    arms = 0,       -- Bras (souvent nécessaire pour que le torse s'affiche bien)
    pants_1 = 3,    -- Pantalon (optionnel, mis par défaut)
    pants_2 = 7,
    shoes_1 = 7,    -- Chaussures
    shoes_2 = 0,
}

-- Items donnés en prison
Config.JailItems = {
    {name = "water", count = 5},
    {name = "bread", count = 5}
}

-- Position de la prison (Centre de la zone)
Config.JailCenter = vector3(1679.0, 2513.0, 45.5)
Config.JailRadius = 250.0 -- Rayon de la zone de prison

-- Position de sortie (quand le temps est fini)
Config.ReleasePoint = vector3(1847.0, 2586.0, 45.6)

-- Tâches disponibles
-- Tâches disponibles
Config.Tasks = {
    {
        label = "Réparer le boîtier électrique",
        type = "electric",
        coords = vector3(1685.66, 2553.24, 45.56),
        timeReduction = 2, -- Minutes en moins
        animDict = "anim@gangops@facility@servers@",
        animName = "hotwire",
        duration = 10000 -- Durée de l'action en ms
    },
    {
        label = "Réparer le boîtier électrique 2",
        type = "electric",
        coords = vector3(1760.55, 2518.65, 45.56),
        timeReduction = 2, -- Minutes en moins
        animDict = "anim@gangops@facility@servers@",
        animName = "hotwire",
        duration = 10000 -- Durée de l'action en ms
    },
    {
        label = "Balayer la cour",
        type = "sweeping",
        coords = vector3(1643.0, 2528.0, 45.56),
        timeReduction = 1,
        animDict = "amb@world_human_janitor@male@base",
        animName = "base",
        duration = 20000
    }
}