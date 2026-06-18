Config = {}
Config.ESXVersion = "new" -- ou "old"
Config.PoliceJob = "police" -- Votre job police
Config.AgenceImmoJob = "realestateagent" -- Votre job agence immo
Config.AmbulanceJob = "ambulance" -- Votre job ambulance
Config.MechanicJob = "mechanic"

Config.Jobs = {
    { name = "ambulance", label = "Ambulance" , requiredGrade = 2,  action = function() openJobMenu("ambulance") end },
    { name = "police", label = "Police" , requiredGrade = 2,  action = function() openJobMenu("police") end },
    { name = "realestateagent", label = "Agence Immobilière", requiredGrade = 2, action = function() openJobMenu("realestateagent") end },
    { name = "mechanic", label = "Mécanicien", requiredGrade = 2, action = function() openJobMenu("mechanic") end },
    { name = "taxi", label = "Taxi", requiredGrade = 2, action = function() openJobMenu("taxi") end }
    -- Ajouter d'autres jobs ici
}

Config.AdminPerms = {
    mod = {
        Personnel = true,
        Joueurs = true,
        Triches = false,
        Reports = true,
        Serveur = false,
        Personnages = true,
        Proprietes = false,
        Groupes = false,
        Vehicules = true,
        Inventaires = true,
        Telephone = false,
        Actions = false,
        Vetements = false,
        Economie = false,
        Persistance = true
    },
    admin = {
        Personnel = true,
        Joueurs = true,
        Triches = false,
        Reports = true,
        Serveur = false,
        Personnages = false,
        Proprietes = false,
        Groupes = true,
        Vehicules = true,
        Inventaires = true,
        Telephone = false,
        Actions = false,
        Vetements = false,
        Economie = false,
        Persistance = true
    },
    superadmin = {
        -- Full access
    }
}



--JOB VIGNERON

rdl_vigneron = {
    SellPrice = 25,
    Pos = {
        Recolte = {x = -1803.3, y = 2206.11, z = 94.71},
        Traitement = {x = -53.62, y = 1904.24, z = 195.36},
        Vente = {x = -158.3, y = -54.21, z = 54.4}
    },
    Marker = {
        Type = 6,
        R = 0,
        V = 0,
        B = 0 
    },
    Blip = {
        Pos = {x = -1875.85, y = 2061.20, z = 145.58},
        Sprite = 85,
        Display = 4,
        Scale = 0.8,
        Colour = 7,
        Title = "Vigneron"
    },
}


--job tabac

rdl_tabac = {
    SellPrice = 25,
    Pos = {
        Recolte = {x = 2906.08, y = 4497.54, z = 48.25},
        Traitement = {x = 2885.22, y = 4498.28, z = 48.15},
        Vente = {x = -158.3, y = -54.21, z = 54.4}
    },
    Marker = {
        Type = 6,
        R = 0,
        V = 0,
        B = 0 
    },
}