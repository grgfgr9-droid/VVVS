Config = {}

Config.Debug = true
Config.DoorRadius = 3.0
Config.DrillRadius = 3.0
Config.LockerRadius = 1.2
Config.LockerDefaultReward = 8000
Config.MaxCodeAttempts = 3
Config.DrillTimeMs = 25000
Config.VarSegments = 3
Config.VarSpeed = 10
Config.VarTolerance = 2

Config.LockerIndicators = true
Config.LockerIndicatorsRequireVaultOpen = false
Config.LockerIndicatorSize = 0.04
Config.LockerIndicatorAlpha = 180
Config.IndicatorColorAvailable = {255, 168, 0}
Config.IndicatorColorNearest = {30, 144, 255}
Config.IndicatorColorOpened = {220, 40, 40}


-- Seuil de vitesse pour permettre l'avancée du foret
Config.DrillSpeedThreshold = 0.30

Config.ContractItemName = 'fb_contract'
Config.BlankContractItemName = 'contrat_vierge'

-- Points de piratage pour obtenir les contrats
Config.HackPoints = {
    {
        pos = vector3(1275.64, -1710.42, 54.77), -- Exemple: Salle serveurs Lester
        bankId = 'fleeca_gohwy', -- ID de la banque concernée
        label = 'Pirater le serveur (Fleeca GOH)',
        minigameDifficulty = 'easy' -- 'easy', 'medium', 'hard'
    },
    {
        pos = vector3(-1201.16, -338.49, 38.09), -- Exemple: Autre point
        bankId = 'fleeca_delperro',
        label = 'Pirater le serveur (Fleeca Del Perro)',
        minigameDifficulty = 'medium'
    }
}
Config.ContractSelectionRadius = 2.0

Config.DrillSafeMin = 0.25      -- Zone de vitesse minimale sûre (doit être < Threshold)
Config.DrillSafeMax = 0.45      -- Zone de vitesse maximale sûre (réduire pour rendre plus difficile, défaut ~0.55)
Config.DrillHeatGainBase = 0.30 -- Facteur de montée en température (0.02 défaut) - Augmenter pour chauffer plus vite
Config.DrillHeatCoolBase = 0.04 -- Facteur de refroidissement (0.06 défaut) - Réduire pour refroidir moins vite
Config.DrillOverheatGrace = 0.4 -- Temps en secondes avant que la surchauffe ne casse le foret (0.6 défaut)
Config.VoltTimeSec = 120

--Faire en sorte que
Config.Banks = {
    paleto = {
        label = 'Paleto Bank',
        code = '0451',
        doorPos = vector3(-105.2, 6479.6, 31.7),
        hackPos = vector3(-105.2, 6479.6, 31.7),
        vaultPos = vector3(-107.0, 6474.8, 31.7),
        drillPos = vector3(-105.8, 6475.6, 31.7),
        doorLockId = 1001,
        vaultDoorLockId = 1002,
        drillDoorLockId = 1002,
        Lockers = {
            A1 = { pos = vector3(-106.8, 6475.8, 31.7), code = '1111', reward = 6000 },
            B1 = { pos = vector3(-106.6, 6475.8, 31.7), code = '2222', reward = 6000 },
            C1 = { pos = vector3(-106.4, 6475.8, 31.7), code = '3333', reward = 6000 },
            D1 = { pos = vector3(-106.2, 6475.8, 31.7), code = '4444', reward = 6000 },
            E1 = { pos = vector3(-106.0, 6475.8, 31.7), code = '5555', reward = 6000 },
        },
    },
    fleeca_gohwy = {
        label = 'Fleeca Great Ocean Hwy',
        doorPos = vector3(-2957.6, 477.8, 15.7),
        hackPos = vector3(-2957.6, 477.8, 15.7),
        vaultPos = vector3(-2958.6, 482.2, 15.7),
        drillPos = vector3(-2954.8, 488.0, 15.7),
        doorLockId = 2001,
        vaultOpenHeading = 90.0,
        Lockers = {
            A1 = { pos = vector3(-2959.3, 482.0, 15.7), code = '1201', reward = 8000 },
            B1 = { pos = vector3(-2958.9, 482.0, 15.7), code = '1202', reward = 8000 },
            C1 = { pos = vector3(-2958.5, 482.0, 15.7), code = '1203', reward = 8000 },
            D1 = { pos = vector3(-2958.1, 482.0, 15.7), code = '1204', reward = 8000 },
            E1 = { pos = vector3(-2957.7, 482.0, 15.7), code = '1205', reward = 8000 },
            A2 = { pos = vector3(-2959.3, 481.6, 15.7), code = '2201', reward = 9000 },
            B2 = { pos = vector3(-2958.9, 481.6, 15.7), code = '2202', reward = 9000 },
            C2 = { pos = vector3(-2958.5, 481.6, 15.7), code = '2203', reward = 9000 },
            D2 = { pos = vector3(-2958.1, 481.6, 15.7), code = '2204', reward = 9000 },
            E2 = { pos = vector3(-2957.7, 481.6, 15.7), code = '2205', reward = 9000 },
            A3 = { pos = vector3(-2959.3, 481.2, 15.7), code = '3201', reward = 10000 },
            B3 = { pos = vector3(-2958.9, 481.2, 15.7), code = '3202', reward = 10000 },
            C3 = { pos = vector3(-2958.5, 481.2, 15.7), code = '3203', reward = 10000 },
            D3 = { pos = vector3(-2958.1, 481.2, 15.7), code = '3204', reward = 10000 },
            E3 = { pos = vector3(-2957.7, 481.2, 15.7), code = '3205', reward = 10000 },
        },
    },
    fleeca_delperro = {
        label = 'Fleeca Del Perro',
        doorPos = vector3(-1209.0, -335.29, 37.76), --position de la porte hacking
        hackPos = vector3(-1212.11, -333.32, 37.7), --position pour clé de décryptage 
        vaultPos = vector3(-1211.26, -334.55, 37.91), --position de la porte blindée 
        drillPos = vector3(-1211.22, -336.62, 36.78), --position pour drilling
        doorLockId = 116,
        vaultOpenHeading = 45.0,
        Lockers = {
            A1 = { pos = vector3(-1205.826, -338.804, 38.208), code = '1201', reward = 8000 },
            B1 = { pos = vector3(-1206.200, -338.994, 38.214), code = '1202', reward = 8000 },
            C1 = { pos = vector3(-1206.561, -339.176, 38.215), code = '1203', reward = 8000 },
            D1 = { pos = vector3(-1206.937, -339.367, 38.212), code = '1204', reward = 8000 },
            E1 = { pos = vector3(-1207.306, -339.554, 38.211), code = '1205', reward = 8000 },
            A2 = { pos = vector3(-1205.816, -338.799, 38.021), code = '2201', reward = 9000 },
            B2 = { pos = vector3(-1206.196, -338.991, 38.023), code = '2202', reward = 9000 },
            C2 = { pos = vector3(-1206.554, -339.173, 38.018), code = '2203', reward = 9000 },
            D2 = { pos = vector3(-1206.937, -339.367, 38.021), code = '2204', reward = 9000 },
            E2 = { pos = vector3(-1207.322, -339.562, 38.008), code = '2205', reward = 9000 },
            A3 = { pos = vector3(-1205.817, -338.800, 37.825), code = '3201', reward = 10000 },
            B3 = { pos = vector3(-1206.193, -338.990, 37.823), code = '3202', reward = 10000 },
            C3 = { pos = vector3(-1206.549, -339.170, 37.823), code = '3203', reward = 10000 },
            D3 = { pos = vector3(-1206.945, -339.371, 37.821), code = '3204', reward = 10000 },
            E3 = { pos = vector3(-1207.287, -339.544, 37.825), code = '3205', reward = 10000 },
        },
    },
    fleeca_hawick = {
        label = 'Pacific Banque',
        code = '3579',
        doorPos = vector3(245.630, 226.740, 99.201),
        hackPos = vector3(245.986816, 226.430770, 98.448364),
        vaultPos = vector3(276.097, 235.469, 98.608),
        vaultDoorModel = 'molo_pacificabanks_props_door2', -- Modèle de la porte du coffre (facultatif)
        drillPos = vector3(277.13, 235.58, 97.47),
  --      doorLockId = 117,
        vaultOpenHeading = 13.0,
        Lockers = {
            A1 = { pos = vector3(247.444, 240.489, 99.513), code = '1201', reward = 8000 },
            B1 = { pos = vector3(248.107, 240.788, 99.473), code = '1202', reward = 8000 },
            C1 = { pos = vector3(248.894, 241.142, 99.559), code = '1203', reward = 8000 },
            D1 = { pos = vector3(249.747, 241.526, 99.611), code = '1204', reward = 8000 },
            E1 = { pos = vector3(250.466, 241.850, 99.487), code = '1205', reward = 8000 },
            A2 = { pos = vector3(248.190, 236.515, 99.312), code = '2201', reward = 9000 },
            B2 = { pos = vector3(247.820, 237.336, 99.032), code = '2202', reward = 9000 },
            C2 = { pos = vector3(247.528, 237.986, 99.110), code = '2203', reward = 9000 },
            D2 = { pos = vector3(247.262, 238.577, 99.062), code = '2204', reward = 9000 },
            E2 = { pos = vector3(246.789, 239.628, 99.170), code = '2205', reward = 9000 },
            A3 = { pos = vector3(251.463, 240.729, 99.071), code = '3201', reward = 10000 },
            B3 = { pos = vector3(251.850, 239.871, 99.110), code = '3202', reward = 10000 },
            C3 = { pos = vector3(252.139, 239.228, 99.056), code = '3203', reward = 10000 },
            D3 = { pos = vector3(252.329, 238.806, 99.091), code = '3204', reward = 10000 },
            E3 = { pos = vector3(252.642, 238.111, 99.073), code = '3205', reward = 10000 },
        },
    },
    fleeca_rockford = {
        label = 'Fleeca Rockford',
        code = '8642',
        doorPos = vector3(-353.8, -54.0, 49.0),
        hackPos = vector3(-353.8, -54.0, 49.0),
        vaultPos = vector3(-350.2, -57.8, 49.0),
        drillPos = vector3(-349.6, -57.6, 49.0),
        doorLockId = 5001,
        vaultDoorLockId = 5002,
        drillDoorLockId = 5002,
        Lockers = {},
    },
    fleeca_legion = {
        label = 'Fleeca Legion',
        code = '9753',
        doorPos = vector3(147.6, -1044.6, 29.4),
        hackPos = vector3(147.6, -1044.6, 29.4),
        vaultPos = vector3(148.8, -1050.6, 29.4),
        drillPos = vector3(148.2, -1050.0, 29.4),
        doorLockId = 6001,
        vaultDoorLockId = 6002,
        drillDoorLockId = 6002,
        Lockers = {},
    },
    fleeca_route68 = {
        label = 'Fleeca Route 68',
        code = '5317',
        doorPos = vector3(1176.0, 2711.8, 38.1),
        hackPos = vector3(1176.0, 2711.8, 38.1),
        vaultPos = vector3(1179.6, 2715.0, 38.1),
        drillPos = vector3(1179.0, 2714.6, 38.1),
        doorLockId = 7001,
        vaultDoorLockId = 7002,
        drillDoorLockId = 7002,
        Lockers = {},
    },
}
