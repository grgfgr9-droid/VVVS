Config = {}

-- =========================
-- ===== CONFIG GENERALE =====
-- =========================


Config.PayHour = 2 -- A quelle heure (entre 0 et 23) les loyers seront payés
Config.PayMinute = 0 -- A quelle minute (entre 0 et 59) les loyers seront payés

Config.AdminGroup = "admin" -- Groupe qui peut forcer le paiement des loyers

Config.MarkerDistance = 10 -- Distance à laquelle les markers sont affichés
Config.TextDistance = 1.5 -- Distance à laquelle les textes sont affichés

Config.SlotsValue = 20 -- Nombre de slots maximum que peut contenir un coffre
Config.WeightValue = 10000 -- Poids maximum que peut contenir un coffre

Config.ComputerCoords = {x = -75.47, y = -824.48, z = 326.18} -- Coordonnées du point pour ouvrir le menu de gestion des propriétés
Config.HigherRank = "boss" -- Rang le plus haut pour le job Agent Immobilier
Config.JobName = 'realestateagent' -- Nom du job Agent Immobilier
Config.PoliceJob = 'police' -- Nom du job Police utilisé pour la perquisition

Config.ComputerClientCoords = {x = -70.97, y = -819.21, z = 326.18} -- Coordonnées du point pour ouvrir le menu des visites

-- =========================
-- ===== CONFIG DEV =====
-- =========================

Config.AutopayCommandName = "autopay" -- Nom de la commande pour forcer le paiement des loyers

Config.WebhookLink = "https://discord.com/api/webhooks/1343700534909206548/iCbBvjdBBvBiV1E4-ZlZfX3WC32lE9O1CH7aATNLrYRZv2mwRFn9PbEhIxEzhdg9akI6" -- Lien du webhook pour les logs
Config.WebhookName = "Property" -- Nom du webhook pour les logs

-- =========================
-- ===== GARAGE LAYOUTS =====
-- =========================

Config.GarageLayouts = {
    [2] = {
        { abs = true, x = 171.12, y = -1003.3, z = -99.41, h = 181.16 },
        { abs = true, x = 175.14, y = -1003.23, z = -99.41, h = 179.14 },
    },
    [4] = {
        { abs = true, x = -76.5, y = -815.16, z = 284.44, h = 286.01 },
        { abs = true, x = -77.78, y = -819.2, z = 284.44, h = 280.05 },
        { abs = true, x = -78.9, y = -822.57, z = 284.44, h = 276.71 },
        { abs = true, x = -79.59, y = -826.25, z = 284.44, h = 273.7 },

    },
    [6] = {
        { abs = true, x = -1079.88, y = -68.52, z = -95.16, h = 0.16 },
        { abs = true, x = -1079.59, y = -75.92, z = -95.16, h = 1.14 },
        { abs = true, x = -1079.44, y = -83.06, z = -95.16, h = 2.86 },
        { abs = true, x = -1065.07, y = -66.22, z = -95.16, h = 3.36 },
        { abs = true, x = -1065.25, y = -75.06, z = -95.16, h = 359.95 },
        { abs = true, x = -1065.25, y = -80.78, z = -95.16, h = 359.88 },
    },
    [10] = {
        { abs = true, x = -186.98, y = -572.3, z = 135.44, h = 204.07 },
        { abs = true, x = -183.67, y = -571.09, z = 135.44, h = 184.73 },
        { abs = true, x = -180.18, y = -571.27, z = 135.44, h = 155.98 },
        { abs = true, x = -176.74, y = -572.36, z = 135.44, h = 151.5 },
        { abs = true, x = -173.9, y = -574.0, z = 135.44, h = 130.39 },
        { abs = true, x = -172.5, y = -576.99, z = 135.44, h = 105.29 },
        { abs = true, x = -171.49, y = -580.3, z = 135.44, h = 92.61 },
        { abs = true, x = -171.99, y = -584.28, z = 135.44, h = 25.44 },
        { abs = true, x = -174.27, y = -586.18, z = 135.44, h = 21.35 },
        { abs = true, x = -177.31, y = -586.7, z = 135.44, h = 15.65 },
    },
    [12] = {
        { abs = true, x = 515.36, y = -2632.97, z = -49.56, h = 244.16 },
        { abs = true, x = 515.38, y = -2629.45, z = -49.56, h = 245.61 },
        { abs = true, x = 515.17, y = -2626.26, z = -49.56, h = 245.77 },
        { abs = true, x = 514.93, y = -2622.44, z = -49.56, h = 244.28 },
        { abs = true, x = 515.06, y = -2618.9, z = -49.56, h = 246.66 },
        { abs = true, x = 514.75, y = -2614.75, z = -49.56, h = 243.39 },
        { abs = true, x = 525.4, y = -2632.21, z = -49.56, h = 125.22 },
        { abs = true, x = 524.97, y = -2628.54, z = -49.56, h = 116.68 },
        { abs = true, x = 525.2, y = -2624.88, z = -49.56, h = 113.91 },
        { abs = true, x = 525.21, y = -2621.3, z = -49.56, h = 112.59 },
        { abs = true, x = 524.51, y = -2618.0, z = -49.56, h = 115.33 },
        { abs = true, x = 524.5, y = -2614.28, z = -49.56, h = 116.62 },

    }
}

