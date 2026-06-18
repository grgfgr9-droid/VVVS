Config = {}

-- N'OUBLIEZ PAS DE CHANGER L'URL DU WEBHOOK DANS LES FICHIERS SERVEUR -> server/main.lua ligne 3

Config.Framework = "ESX" -- Le framework que vous utilisez -> ESX, QBCore, custom (si vous utilisez un framework personnalisé, vous devez implémenter les fonctions dans les fichiers framework.lua et utils.lua)

Config.TargetSystem = false -- Mettez à true si vous voulez utiliser un système de target comme qb-target ou ox_target, sinon mettez à false. Par défaut configuré pour ox_target. Si vous avez autre chose, vous pouvez le changer dans utils.lua

Config.Trains = {
    ["metro"] = {
        variations = { 28 }, -- Quand un train apparaît, il choisit une variation aléatoire dans cette liste https://docs.fivem.net/natives/?_0x63C6CCA8E68AE8C8
        maxSpeed = 80, -- la vitesse maximale du train en km/h
    },
    ["train"] = {
        variations = { 2, 5, 6, 9, 10, 11, 12, 19, 20, 24 },
        maxSpeed = 130,
    },
}

Config.Positions = {
    -- Le Métro de Los Santos
    ["metro"] = {
        NPC = {
            model = "ig_josh", -- Le modèle du PNJ qui donne le job
            coords = vector3(-532.6339, -1264.7200, 26.8915), -- La position du PNJ
            heading = 337.4612, -- L'orientation du PNJ
        },
        railPos = vector3(-530.0886, -1270.5343, 25.9033), -- La position où le train apparaîtra
        endPos = vector3(-533.3856, -1265.9607, 26.9016), -- La position où le joueur sera téléporté quand le job est fini (ou quand il force la fin du job)
        direction = true, -- La direction du train sur les rails (true = avant, false = arrière)
    },
    ["train"] = {
        NPC = {
            model = "ig_josh", -- Le modèle du PNJ qui donne le job
            coords = vector3(2618.7878, 1692.8821, 27.5986), -- La position du PNJ
            heading = 91.8387, -- L'orientation du PNJ
        },
        railPos = vector3(2610.9312, 1691.5001, 26.9047),
        endPos = vector3(2620.1904, 1672.3811, 27.5996),
        direction = false,
    },
}

-- Le temps en secondes que le joueur doit attendre à la gare avant que le train puisse partir
Config.WaitTime = {
    ["metro"] = 5, -- SECONDES
    ["train"] = 15,
}

-- Les valeurs min et max sont utilisées pour calculer un montant aléatoire d'argent que le joueur reçoit quand il complète une station instantanément
-- Le bonus est multiplié par le nombre de stations que le joueur a complété et ne sera reçu que s'il complète toute la ligne
-- Cela a été fait pour empêcher les abus, pour que les joueurs ne puissent pas spammer le job et ne conduire qu'à une seule station pour avoir le bonus puis redémarrer le job
-- Comme les fichiers serveur sont open source, vous pouvez changer cela à votre guise mais il est recommandé de garder le bonus tel quel
Config.Rewards = {
    ["metro"] = { min = 1800, max = 2000, bonus = 850 },
    ["train"] = { min = 3400, max = 3600, bonus = 3500 },
}

-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc

Config.Blips = {
    ["metro"] = {
        sprite = 795, -- Le sprite du blip
        color = 3, -- La couleur du blip
        scale = 0.8, -- La taille du blip
        name = "Conducteur de Métro", -- Le nom du blip
    },
    ["train"] = {
        sprite = 795,
        color = 8,
        scale = 0.8,
        name = "Conducteur de Train",
    },
}

-- La configuration UI pour la limite de vitesse et l'affichage de la distance
Config.UI = {
    speed_limit = {
        unit = "kmh", -- "mph" -> miles par heure, "kmh" -> kilomètres par heure
        position = { bottom = "1vh", left = "1vw" }, -- La position de l'affichage de la limite de vitesse sur l'écran
    },
    distance = {
        unit = "km", -- "m" -> mètres, "km" -> kilomètres, "mi" -> miles
        text = "Prochain Arrêt :",
        position = { top = "32vh", left = "1vw" }, -- La position de l'affichage de la distance sur l'écran
    }
}

Config.Language = {
    npc_help_notification = "Appuyez sur E pour commencer le travail",
    waiting_at_station = "Attente...",
    not_at_station = "Vous n'êtes pas encore arrivé à la gare !",
    job_started = "C'est parti ! Appuyez deux fois sur F pour terminer le travail !",
    missed_station = "Vous avez manqué la gare ! Arrêtez-vous à la prochaine gare marquée et ouvrez les portes avec E",
    job_ended = "Le travail est terminé !",
    mission_text_1 = "Appuyez sur ~p~E~s~ pour ouvrir les portes",
    mission_text_2 = "Appuyez sur ~p~Z~s~ pour accélérer et ~p~S~s~ pour freiner", -- Changed W to Z for AZERTY/French keyboards? Actually user might be QWERTY but typically French use ZQSD. Wait, usually script binds to keys 32 (W) and 31 (S) which are W/S on QWERTY but on AZERTY 32 is Z? No, Key mapping is physical.
    -- Control 32 is usually W (Move Up). On AZERTY keyboard, the physical key is Z.
    -- Control 31 is usually S (Move Down). On AZERTY keyboard, the physical key is S.
    -- So "Press W" should be "Press Z" for French users usually, but technically it depends on keybinds. I'll stick to Z/S for French context or just "Avancer/Freiner".
    -- Let's check the code: IsControlPressed(0, 32) -- W.
    -- If I translate to French, I should probably say "Z" assuming they use AZERTY.
    -- However, often players know W/S. I will use Z for "Avancer" as it's standard French gaming.
}


-- Les positions des gares pour le métro et le train
Config.Stations = {
    ["metro"] = {
        {
            name = "Strawberry", -- Le nom de la station
            pos = vector3(258.7029, -1210.0177, 38.0746), -- La position de la station où le joueur doit s'arrêter
            heading = 270.0, -- L'orientation de la station (Dans quelle direction le train fait face)
        },
        {
            name = "Burton",
            pos = vector3(-287.1656, -332.1422, 9.1726),
            heading = 0.0,
        },
        {
            name = "Portola Drive",
            pos = vector3(-817.9713, -130.5173, 19.0597),
            heading = 120.0,
        },
        {
            name = "Del Perro",
            pos = vector3(-1359.2241, -467.0545, 14.1547),
            heading = 210.0,
        },
        {
            name = "Little Seoul",
            pos = vector3(-502.5719, -680.8267, 10.9186),
            heading = 270.0,
        },
        {
            name = "Pillbox South",
            pos = vector3(-218.0561, -1032.5148, 29.3254),
            heading = 160.0,
            newMaxSpeed = 50, -- Nouvelle vitesse maximale après cette station en km/h
        },
        {
            name = "Davis",
            pos = vector3(112.9824, -1729.3881, 29.0559),
            heading = 230.0,
            -- Note : SI il n'y a pas de newMaxSpeed défini, le train utilisera à nouveau la vitesse par défaut définie dans Config.Trains["metro"].maxSpeed
        },
        {
            name = "Davis",
            pos = vector3(119.3929, -1723.7031, 29.1272),
            heading = 230.0,
            newMaxSpeed = 50, -- Nouvelle vitesse maximale après cette station en km/h
        },
        {
            name = "Pillbox South",
            pos = vector3(-208.0023, -1032.1862, 29.3227),
            heading = 340.2458,
        },
        {
            name = "Little Seoul",
            pos = vector3(-500.5500, -665.4594, 10.9198),
            heading = 90.2,
        },
        {
            name = "Del Perro",
            pos = vector3(-1345.5730, -459.9233, 14.1551),
            heading = 29.85,
        },
        {
            name = "Portola Drive",
            pos = vector3(-810.7444, -143.7276, 19.0599),
            heading = 300.0,
        },
        {
            name = "Burton",
            pos = vector3(-302.2440, -332.0439, 9.1726),
            heading = 0.0,
        },
        {
            name = "Strawberry",
            pos = vector3(263.1355, -1198.4581, 38.0757),
            heading = 90.0,
        },
        {
            name = "Puerto Del Sol (Terminus)",
            pos = vector3(-545.2571, -1281.0559, 25.9053),
            heading = 155.64,
            isEnd = true, -- Cette station est la fin de la ligne de métro
        },
    },
    ["train"] = {
        {
            name = "Mines de Fer",
            pos = vector3(2612.4163, 2930.6208, 39.8856),
            heading = 324.0,
        },
        {
            name = "Paleto Bay",
            pos = vector3(-139.8481, 6142.5410, 31.5772),
            heading = 135.0,
        },
        {
            name = "Mines de Fer",
            pos = vector3(2607.4248, 2934.0396, 40.0196),
            heading = 144.0,
        },
        {
            name = "Mirror Park",
            pos = vector3(664.5507, -898.7147, 22.2379),
            heading = 0.0,
        },
        {
            name = "Passage à Niveau (Pas d'arrêt)",
            pos = vector3(556.1844, -1496.6737, 21.4630),
            heading = 181.6500,
            isSkipping = true, -- Cette station est sautée, le train ne s'arrête pas ici (Ces stations sont utilisées pour changer la vitesse du train sans s'arrêter)
            newMaxSpeed = 50, -- Nouvelle vitesse maximale après cette station en km/h
        },
        {
            name = "Harbourbridge (Pas d'arrêt)",
            pos = vector3(146.5812, -2055.6763, 18.3216),
            heading = 174.8581,
            isSkipping = true,
            newMaxSpeed = 130,
        },
        {
            name = "Harbourbridge (Pas d'arrêt)",
            pos = vector3(692.0786, -2566.0730, 12.0574),
            heading = 327.6513,
            isSkipping = true,
            newMaxSpeed = 180,
        },
        {
            name = "Passage Terminus (Pas d'arrêt)",
            pos = vector3(2610.7798, 1467.4595, 31.9006),
            heading = 357.8342,
            isSkipping = true,
            newMaxSpeed = 45,
        },
        {
            name = "Terminus",
            pos = vector3(2611.1006, 1698.0022, 26.7970),
            heading = 0.0,
            isEnd = true,
        },
    }
}

-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc
-- https://primeleaks.cc
