Config = {}

-- Configuration des animaux disponibles
Config.Animals = {
    -- Chiens
    kennelretriever = {
        model = "a_c_retriever",
        name = "Retriever",
        type = "dog",
        icon = "bone.svg"
    },
    kennelwesty = {
        model = "a_c_westy",
        name = "Westy",
        type = "dog",
        icon = "bone.svg"
    },
    kennelchop = {
        model = "a_c_chop",
        name = "Chop",
        type = "dog",
        icon = "bone.svg"
    },
    kennelhusky = {
        model = "a_c_husky",
        name = "Husky",
        type = "dog",
        icon = "bone.svg"
    },
    kennelpug = {
        model = "a_c_pug",
        name = "Pug",
        type = "dog",
        icon = "bone.svg"
    },
    kennelshepherd = {
        model = "a_c_shepherd",
        name = "Berger Allemand",
        type = "dog",
        icon = "bone.svg"
    },
    kennelrottweiler = {
        model = "a_c_rottweiler",
        name = "Rottweiler",
        type = "dog",
        icon = "bone.svg"
    },
    kennelpoodle = {
        model = "a_c_poodle",
        name = "Caniche",
        type = "dog",
        icon = "bone.svg"
    },
    -- Autres animaux
    kennelcat = {
        model = "a_c_cat_01",
        name = "Chat",
        type = "cat",
        icon = "cat.svg"
    },
    cagedrabbit = {
        model = "a_c_rabbit_01",
        name = "Lapin",
        type = "rabbit",
        icon = "rabbit.svg"
    },
    pet_chicken = {
        model = "a_c_hen",
        name = "Poulet",
        type = "bird",
        icon = "chicken.svg"
    },
    kennelpig = {
        model = "a_c_pig",
        name = "Cochon",
        type = "pig",
        icon = "pig.svg"
    },
    boeuf = {
        model = "a_c_cow",
        name = "Boeuf",
        type = "cow",
        icon = "cow.svg"
    }
}

-- Configuration des items utilisables sur les animaux
Config.Items = {
    -- Items de nourriture
    croquettes = {
        label = "Croquettes",
        effects = {
            hunger = 25,
            happiness = 5,
            energy = 15
        },
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"dog", "cat"}
    },
    bone_fragment = {
        label = "Fragments d'os",
        effects = {
            happiness = 30,
            energy = 13
        },
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"dog"}
    },
    dog_food = {
        label = "Paté pour animaux",
        effects = {
            hunger = 35,
            thirst = 12,
            happiness = 10,
            energy = 20
        },
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"dog", "cat"}
    },
    foin = {
        label = "Foin",
        effects = {
            hunger = 40,
            happiness = 9
        },
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"cow", "pig", "rabbit"}
    },
    carrot = {
        label = "Carotte",
        effects = {
            hunger = 25,
            happiness = 15
        },
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"rabbit"}
    },
    salad = {
        label = "Salade",
        effects = {
            hunger = 20,
            happiness = 8
        },
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"rabbit"}
    },
    seed = {
        label = "Graines",
        effects = {
            hunger = 15,
            happiness = 8
        },
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"bird"}
    },
    treat = {
        label = "Gourmandise pour animaux",
        effects = {
            happiness = 25,
            energy = 25
        },
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"dog", "cat"}
    },
    -- Items spéciaux
    water = {
        label = "Bouteille d'Eau",
        effects = {
            thirst = 20,
            happiness = 4,
            energy = 20
        },
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"dog", "cat", "rabbit", "bird", "pig", "cow"}
    },
    dog_collar = {
        label = "Collier pour animal",
        effect = "collar",
        amount = 0,
        animation = {
            dict = "amb@world_human_crouch_female@base",
            name = "base",
            flag = 49
        },
        duration = 4000,
        allowedTypes = {"dog", "cat"}
    }
}


Config.ThirstPenaltyPerHunger = 0.1 -- Quand on donne à manger ca lui enlève un peu de soif en gros

-- Configuration des vitesses de suivi
Config.FollowSpeeds = {
    [1] = { label = "Très lent", moveRate = 1.0, taskSpeed = 2.0, distance = 1.4 },
    [2] = { label = "Lent", moveRate = 1.2, taskSpeed = 3.5, distance = 1.3 },
    [3] = { label = "Normal", moveRate = 1.5, taskSpeed = 5.0, distance = 1.2 },
    [4] = { label = "Rapide", moveRate = 1.8, taskSpeed = 6.5, distance = 1.1 },
    [5] = { label = "Très rapide", moveRate = 2.2, taskSpeed = 8.0, distance = 1.0 }
}

-- Configuration des coûts/récompenses par action
Config.AnimalActions = {
    caress = {
        rewards = { happiness = 12, energy = 3 } -- Quand on caresse un animal il est content et un peu fatigué
    },
    follow = { -- Suivre le joueur
        minEnergy = 15, -- Nécessite au moins 15 d'énergie pour suivre
        baseRefusalChance = 0.05, -- Chance de refus 
        refusalChanceLowEnergy = 0.45, -- Si l'énergie est basse, chance de refus
        refusalPenalty = { happiness = -4 }, -- Si il refuse ca lui enlève 4 de bonheur
        drainPerMinute = {
            [1] = { energy = 1.0, thirst = 0.4 }, 
            [2] = { energy = 1.5, thirst = 0.6 },
            [3] = { energy = 2.0, thirst = 0.8 },
            [4] = { energy = 3.0, thirst = 1.0 },
            [5] = { energy = 4.0, thirst = 1.25 }
        },
        rewardsPerVariant = {
            [1] = { happiness = 2 },
            [2] = { happiness = 3 },
            [3] = { happiness = 4 },
            [4] = { happiness = 5 },
            [5] = { happiness = 6 }
        }
    },
    go_to = {
        minEnergy = 18, -- Nécessite au moins 18 d'énergie pour aller
        refusalChanceLowEnergy = 0.55, -- Si l'énergie est basse, chance de refus
        costs = { energy = 5.0, thirst = 2.0, hunger = 3.0 }, -- Coût de 5 d'énergie, 2 de soif et 3 de faim pour aller
        refusalPenalty = { happiness = -3 } -- Si il refuse ca lui enlève 3 de bonheur
    },
    look = {
        minEnergy = 0,
        refusalChanceLowEnergy = 0.35,
        rewards = { happiness = 2 }
    },
    attack = {
        minEnergy = 35,
        minHunger = 25,
        minThirst = 25,
        refusalChanceLowEnergy = 0.75,
        refusalChanceLowHunger = 0.6,
        refusalPenalty = { happiness = -6 },
        costs = { energy = 18.0, hunger = 8.0, thirst = 6.0, happiness = 4 }
    },
    intimidate = {
        minEnergy = 25,
        minHappiness = 20,
        refusalChanceLowEnergy = 0.5,
        refusalChanceLowHappiness = 0.45,
        costs = { energy = 10.0, thirst = 4.0 },
        rewards = { happiness = 5 }
    },
    sniff = {
        minEnergy = 20,
        minHunger = 20,
        refusalChanceLowEnergy = 0.45,
        refusalChanceLowHunger = 0.4,
        costs = { energy = 8.0, thirst = 3.0, hunger = 2.0 },
        rewards = { happiness = 6 }
    }
}

-- Configuration DUI
Config.DUI = {
    scale = 1.25,
    offsetZ = 0.8,
    offsetForward = 0.0,
    drawDistance = 10.0,
    removeDistance = 10.0,
    updateInterval = 1500,
    aspect = 1.85,
    url = "nui://fb_animals/html/index.html",
    width = 1280,
    height = 720
}

-- Intervalle (ms) entre chaque tick de dégradation passive
Config.StatsTickInterval = 30000 -- toutes les 30 secondes

-- Dégradation des stats toutes les x secondes (Configurable via Config.StatsTickInterval)
Config.StatsDegradation = {
    thirst = 0.05,    -- -0.05% (Soif)
    hunger = 0.04,    -- -0.04% (Faim)
    energy = 0.03,    -- -0.03% (Énergie)
    happiness = 0.02  -- -0.02% (Bonheur)
}

-- Seuils critiques (notifications)
Config.CriticalThresholds = {
    thirst = 20,
    hunger = 20,
    energy = 15,
    happiness = 10
}

Config.Recovery = {
    Enabled = true,
    Price = 50,
    AllowBank = true,
    Coords = vec3(-660.65417480469, -942.49822998047, 21.829250335693),
    InteractDistance = 2.0,
    HelpNotification = "Appuyez sur ~INPUT_CONTEXT~ pour récupérer mon animal",
    Marker = {
        Enabled = false,
        Type = 1,
        DrawDistance = 25.0,
        Scale = { x = 0.8, y = 0.8, z = 0.8 },
        Color = { r = 255, g = 140, b = 0, a = 180 }
    },
    Ped = {
        Enabled = false,
        Model = "s_m_m_ciasec_01",
        Heading = 92.0,
        Scenario = "WORLD_HUMAN_CLIPBOARD",
        Invincible = true
    },
    Blip = {
        Enabled = false,
        Sprite = 442,
        Color = 31,
        Scale = 0.75,
        Label = "Flashback - Chenil"
    }
}