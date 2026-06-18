--[[
    Ryzen Craft - Configuration
    Système d'assemblage d'armes avec détection souris précise
]]

Config = {}
Config.Debug = false

-- ═══════════════════════════════════════════════════════════════════════════
-- PARAMÈTRES DE DÉTECTION ET PLACEMENT
-- ═══════════════════════════════════════════════════════════════════════════

-- Tolérance pour le snap magnétique (distance en unités monde)
Config.SnapDistance = 0.12

-- Tolérance pour la détection souris sur les props (marge en % écran)
Config.MouseDetectionMargin = 0.03

-- Hauteur de la caméra au-dessus de la table
Config.CameraHeight = 1.8
Config.CameraMinHeight = 1.2
Config.CameraMaxHeight = 2.5

-- FOV de la caméra
Config.CameraFOV = 45.0

-- Hauteur des props au-dessus de la table
Config.PropHeight = 0.95

-- ═══════════════════════════════════════════════════════════════════════════
-- SYSTÈME DE VALIDATION SIMPLIFIÉ
-- ═══════════════════════════════════════════════════════════════════════════
-- Au lieu de vérifier les distances entre pièces (trop complexe),
-- on vérifie simplement si chaque pièce est proche de son slot cible.

-- Distance maximale entre deux pièces pour être considérées "assemblées" (parfait)
Config.SlotPerfectDistance = 0.12

-- Distance maximale pour être considérée "proche" (orange)
Config.SlotCloseDistance = 0.20

-- Distance maximale du groupe pour valider (toutes les pièces doivent être dans ce rayon)
-- Plus grande pour les armes avec beaucoup de pièces comme l'AK-47
Config.MaxGroupRadius = 0.40

-- ═══════════════════════════════════════════════════════════════════════════
-- TABLES DE CRAFT
-- ═══════════════════════════════════════════════════════════════════════════

Config.Locations = {
    {
        coords = vector3(232.30, 108.18, 93.91),
        heading = 166.0,
        prop = 'prop_tool_bench02',
        label = 'Table de craft'
    },
    {
        coords = vector3(1399.07, 3602.57, 38.94),
        heading = 110.0,
        prop = 'prop_tool_bench02',
        label = 'Table de craft'
    }
}

-- ═══════════════════════════════════════════════════════════════════════════
-- RECETTES DE CRAFT
-- ═══════════════════════════════════════════════════════════════════════════
--[[
    Structure d'une recette :
    - label : Nom affiché
    - weaponGive : Item donné à la fin du craft
    - items : Liste des pièces à placer (dans l'ordre)
        - model : Nom du prop 3D
        - zOffset : Hauteur relative sur la table
    - Distances : Distances horizontales entre chaque pièce consécutive
    - DistanceTolerance : Tolérance pour valider le placement
    - HeadingTolerance : Tolérance d'angle (en degrés)
    - TargetHeading : Orientation finale souhaitée
    - requirements : Items requis dans l'inventaire
]]

Config.Recipes = {
    ['weapon_combatpistol'] = {
        label = 'Glock 20',
        weaponGive = 'weapon_combatpistol',
        
        items = {
            { model = 'glock_canon', zOffset = 0.91 },
            { model = 'glock_lower', zOffset = 0.85 },
            { model = 'glock_upper', zOffset = 0.90 },
        },
        
        TargetHeading = 270.0,
        
        -- Paramètres stricts pour le pistolet (il est petit)
        SlotPerfectDistance = 0.08, -- Les pièces doivent être très proches
        SlotCloseDistance = 0.12,
        MaxGroupRadius = 0.15,      -- Le pistolet entier tient dans un rayon de 15cm
        
        requirements = {
            { item = 'glock_canon', quantity = 1 },
            { item = 'glock_lower', quantity = 1 },
            { item = 'glock_upper', quantity = 1 },
        }
    },

    ['weapon_sawnoffshotgun'] = {
        label = 'Canon Scié',
        weaponGive = 'weapon_sawnoffshotgun',
        
        items = {
            { model = 'sawnoff_canon', zOffset = 0.885 },
            { model = 'sawnoff_lower', zOffset = 0.805 },
            { model = 'sawnoff_main', zOffset = 0.90 },
            { model = 'sawnoff_poignee', zOffset = 0.795 },
        },
        
        TargetHeading = 270.0,
        
        -- Paramètres moyens pour le canon scié
        SlotPerfectDistance = 0.10,
        SlotCloseDistance = 0.15,
        MaxGroupRadius = 0.30,
        
        requirements = {
            { item = 'sawnoff_canon', quantity = 1 },
            { item = 'sawnoff_lower', quantity = 1 },
            { item = 'sawnoff_main', quantity = 1 },
            { item = 'sawnoff_poignee', quantity = 1 },
        }
    },

    ['weapon_assaultrifle'] = {
        label = 'AK-47',
        weaponGive = 'weapon_assaultrifle',
        
        items = {
            { model = 'assaultrifle_canon', zOffset = 0.878 },
            { model = 'assaultrifle_clip', zOffset = 0.818 },
            { model = 'assaultrifle_cross', zOffset = 0.855 },
            { model = 'assaultrifle_main', zOffset = 0.848 },
            { model = 'assaultrifle_poignee', zOffset = 0.877 },
        },
        
        TargetHeading = 270.0,
        
        requirements = {
            { item = 'assaultrifle_canon', quantity = 1 },
            { item = 'assaultrifle_clip', quantity = 1 },
            { item = 'assaultrifle_cross', quantity = 1 },
            { item = 'assaultrifle_main', quantity = 1 },
            { item = 'assaultrifle_poignee', quantity = 1 },
        }
    },
}

-- ═══════════════════════════════════════════════════════════════════════════
-- TEXTES
-- ═══════════════════════════════════════════════════════════════════════════

Config.Text = {
    craftSuccess = '~g~%s assemblé avec succès !',
    craftFail = '~r~Assemblage échoué ! Les pièces ne sont pas bien placées.',
    missingItems = '~r~Items manquants pour ce craft.',
    helpCraft = '[CLIC GAUCHE] Glisser les pièces | [ENTRÉE] Valider | [ECHAP] Annuler | [MOLETTE] Zoom',
    helpTable = '[E] Accéder à l\'établi',
}
