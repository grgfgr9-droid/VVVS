Config = {}

-- Configuration générale
Config.Debug = true
Config.Locale = 'fr'

-- Configuration du PED docteur
Config.Doctor = {
    model = 's_m_y_autopsy_01', -- Modèle du PED docteur
    spawnInterval = 48 * 60 * 60 * 1000, -- 48 heures en millisecondes
    despawnTime = 30 * 60 * 1000, -- 30 minutes avant despawn
    revivePrice = 5000, -- Prix en argent sale pour revive
    currency = 'money' -- Type de monnaie (black_money = argent sale)
}

-- Configuration de l'inventaire
Config.InventorySystem = 'ox_inventory' -- 'esx' ou 'ox_inventory'

-- Positions possibles pour le spawn du docteur
Config.DoctorPositions = {
    { x = 685.0259, y = -773.0051, z = 23.6647, h = 261.1292 }
}

-- Messages
Config.Text = {
    ['revive_prompt'] = 'Appuyez sur ~INPUT_CONTEXT~ pour parler au docteur',
    ['revive_menu'] = 'Docteur clandestin',
    ['revive_description'] = 'Ranimer une personne en coma - %s$ (argent sale)',
    ['not_enough_money'] = 'Vous n\'avez pas assez d\'argent sale!',
    ['no_unconscious_nearby'] = 'Aucune personne inconsciente à proximité!',
    ['revive_success'] = 'Personne ranimée avec succès!',
    ['player_revived'] = 'Vous avez été ranimé par un docteur clandestin!'
}

-- Distance de détection
Config.InteractionDistance = 2.0
Config.ReviveDistance = 15.0

-- Configuration ox_target
Config.UseOxTarget = false -- Mettre à false pour utiliser le système d'interaction classique
Config.TargetOptions = {
    icon = 'fas fa-user-md',
    label = 'Parler au Docteur Clandestin',
    distance = 2.5
}

-- Configuration du médecin NPC pour l'animation de réanimation
Config.ReviveMedic = {
    model = 's_m_m_migrant_01', -- Modèle du médecin NPC pour animation
    spawnDistance = 3.0, -- Distance de spawn autour du joueur mort (si pas de coordonnées fixes)
    animationDuration = 5000, -- Durée de l'animation en millisecondes
    walkSpeed = 1.0, -- Vitesse de marche du médecin
    useFixedCoords = true, -- Utiliser des coordonnées fixes au lieu du spawn automatique
    fixedSpawnCoords = {
        { x = 689.16, y = -782.73, z = 23.45, h = 171.59 },
    }
}