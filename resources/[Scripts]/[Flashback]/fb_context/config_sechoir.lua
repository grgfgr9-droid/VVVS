-- Configuration du système de séchage de cannabis pour fb_context

Config = Config or {}

Config.WeedDrying = {
    -- Temps de séchage en secondes (défaut: 30 secondes)
    dryingTime = 3600,
    
    -- Nombre maximum de plantes par séchoir
    maxPlantsPerDryer = 8,
    
    -- Modèle de l'objet séchoir
    dryerModel = "p_w_manny",
    
    -- Modèle des plantes à afficher visuellement
    plantModel = "bkr_prop_weed_drying_01a",
    
    -- Positions des plantes sur le séchoir (offsets)
    plantPositions = {
        {-0.6, -0.17, 0.20, 0.7, 180}, 
        {-0.0, 0.17, 0.20, 0.7, 0},   
        {-0.2, -0.17, 0.20, 0.7, 0},     
        {-0.4, 0.17, 0.20, 0.7, 0},      
        {0.2, -0.17, 0.20, 0.7, 45},     
        {0.4, 0.17, 0.20, 0.7, 270},     
        {0.8, 0.17, 0.20, 0.7, 135},      
        {0.6, -0.17, 0.20, 0.7, 90},     
    },
    
    -- Item à utiliser pour le séchage
    sourceItem = "weed",
    
    -- Animation lors de l'interaction
    animation = "PROP_HUMAN_BUM_BIN",
    
    -- Durée de l'animation en ms
    animationDuration = 3000,
    
    -- Messages de notification
    notifications = {
        noWeed = "~r~Vous n'avez pas de cannabis à faire sécher.",
        dryerBusy = "~r~Ce séchoir contient déjà des plantes en cours de séchage.",
        networkError = "~r~Impossible de synchroniser ce séchoir avec le serveur.",
        placementSuccess = "~g~Vous avez placé %d cannabis sur le séchoir.",
        notReady = "~r~Les plantes ne sont pas encore complètement séchées.",
        harvestSuccess = "~g~Vous avez récolté %d cannabis séchés.",
        noPlants = "~r~Ce séchoir est vide."
    }
}
