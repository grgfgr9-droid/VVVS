Config = {}

-- ═══════════════════════════════════════════════════════════════
--  PARAMÈTRES GÉNÉRAUX
-- ═══════════════════════════════════════════════════════════════
Config.MinimumDistance = 1.0           -- Distance minimale entre les tables (en mètres)
Config.MaxPots = 10                    -- Nombre maximum de tables à placer
Config.PotModel = `bkr_prop_weed_table_01b`  -- Modèle de la table vide
Config.TotalGrowthTime = 1             -- Temps total de croissance (minutes)

-- ═══════════════════════════════════════════════════════════════
--  POLICE & NOTIFICATIONS
-- ═══════════════════════════════════════════════════════════════
Config.EnablePoliceNotification = true
Config.PoliceJobs = { 'police', 'sheriff' }
Config.PoliceNotificationChance = 30       -- en pourcentage (0-100)
Config.NotificationCoordOffset = 50        -- décalage aléatoire du blip (mètres)

-- ═══════════════════════════════════════════════════════════════
--  ÉTATS DES TABLES DE PRODUCTION
-- ═══════════════════════════════════════════════════════════════
Config.PotStates = {
    empty = {
        title = "Table vide",
        subtitle = "(0/?)",
        texture_dict = "lotso_pot",
        texture_name = "pot_stage1",
        stats = {
            "?",
            "?",
            "?",
            "Evolution"
        }
    },
    coke = {
        title = "Table à cocaine",
        subtitle = {
            [1] = "Ajoutez les ingrédients (1/2)",
            [2] = "Production terminée (2/2)"
        },
        rewards = {
            [2] = {
                item = 'coke',
                min = 3,
                max = 8
            }
        },
        texture_dict = "lotso_pot",     -- Utilise le même fichier YTD que empty
        texture_name = "pot_stage",  -- Cherchera pot_stage1, pot_stage2, etc.
        stats = {
            "~b~Kérosène ",
            "~y~Ammoniaque ",
            "~g~Acide ",
            "~w~Production"
        }
    }
}

-- ═══════════════════════════════════════════════════════════════
--  SYSTÈME DE PRODUCTION DE MÉTHAMPHÉTAMINE
-- ═══════════════════════════════════════════════════════════════
-- Stage 1 : Remplir les ingrédients à 100%
--   - Methylamine : 5× item "methylamine" (+20% chacun)
--   - Température : 5× item "batterie" (+20% chacun)
--   - Amoniaque : 2× item "amoniaque" (+60% chacun)
-- Stage 2 : Production terminée, prêt à récolter (3-8 meth)
-- ═══════════════════════════════════════════════════════════════
Config.CokeProductionStages = {
    [1] = {
        minMethylamine = 100,     -- Methylamine requis : 100%
        minTemperature = 100,     -- Température requise : 100%
        minAmoniaque = 100,       -- Amoniaque requis : 100%
        duration = 0,             -- Progression instantanée quand les 3 barres = 100%
        consumeMethylamine = 0,
        consumeTemperature = 0,
        consumeAmoniaque = 0
    },
    [2] = {
        minMethylamine = 0,       -- Stage final - prêt à récolter
        minTemperature = 0,
        minAmoniaque = 0,
        duration = 0,
        consumeMethylamine = 0,
        consumeTemperature = 0,
        consumeAmoniaque = 0
    }
}

-- ═══════════════════════════════════════════════════════════════
--  SYSTÈME DE CROISSANCE (pour weed/coke - non utilisé pour meth)
-- ═══════════════════════════════════════════════════════════════
Config.GrowthStages = {
    [1] = {
        minWater = 20,
        waterConsumption = 20,
        minLight = 50,
        lightConsumption = 0,
        minFertilizer = 50,
        fertilizerConsumption = 0,
        duration = 350000
    },
    [2] = {
        minWater = 20,
        waterConsumption = 20,
        minLight = 50,
        lightConsumption = 0,
        minFertilizer = 50,
        fertilizerConsumption = 0,
        duration = 350000
    },
    [3] = {
        minWater = 20,
        waterConsumption = 20,
        minLight = 50,
        lightConsumption = 0,
        minFertilizer = 50,
        fertilizerConsumption = 0,
        duration = 350000
    },
    [4] = {
        minWater = 20,
        waterConsumption = 20,
        minLight = 50,
        lightConsumption = 0,
        minFertilizer = 50,
        fertilizerConsumption = 0,
        duration = 350000
    }
}

-- ═══════════════════════════════════════════════════════════════
--  TEXTURES & VISUELS
-- ═══════════════════════════════════════════════════════════════
Config.Textures = {
    "pot_empty",
    "pot_stage1",
    "pot_stage2",
    "pot_stage3",
    "pot_stage4"
}

Config.Colors = {
    Valid = {0, 255, 0, 100},      -- Vert avec transparence (placement valide)
    Invalid = {255, 0, 0, 100}     -- Rouge avec transparence (placement invalide)
}

-- ═══════════════════════════════════════════════════════════════
--  ANIMATIONS
-- ═══════════════════════════════════════════════════════════════
Config.Animations = {
    Watering = {
        Dictionary = "amb@prop_human_bum_bin@base",
        Clip = "base",
        Flag = 1
    },
    Fertilizing = {
        Dictionary = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@",
        Clip = "machinic_loop_mechandplayer",
        Flag = 1
    },
    PlacingLight = {
        Dictionary = "anim@heists@box_carry@",
        Clip = "idle",
        Flag = 50
    }
}

-- ═══════════════════════════════════════════════════════════════
--  TEXTES D'INTERFACE
-- ═══════════════════════════════════════════════════════════════
Config.Texts = {
    PlaceObject = "Placer une table (Placement continu)",
    CancelPlacement = "Arrêter le placement avec X",
    TooClose = "~r~Trop près d'un autre objet",
    PotPlaced = "~g~Table placée avec succès",
    PotTitle = "Table",
    PotTitleEmpty = "Table Vide",
    PotEvolution = "Evolution",
    PotStage = "Étape",
    NoMorePots = "~y~Vous n'avez plus de tables à placer"
}
