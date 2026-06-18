Config = {}

-- Configuration du Script en général

Config.InputType = 'input' -- Pas modifier

-- Configuration de la partie Capture

Config.CaptureTime = 30 -- Temps de capture en secondes

-- Configuration de la partie Vente de Drogue

Config.DrugsItem = {
    pochonweed = {min = 100, max = 300},
    pochoncoke = {min = 250, max = 350},
    pochonmeth = {min = 350, max = 400}

}

Config.ShopItem = {
    {item = 'pochonweed', price = 100},
    {item = 'pochoncoke', price = 200},
    {item = 'pochonmeth', price = 300}
}

Config.ZoneMultiplier = 5 -- Multiplieur de prix en fonction de si le joueur contrôle la zone ou non

Config.DeclinePercentage = 40 -- Pourcentage de chance de refuser une vente de drogue
Config.PolicePercentage = 30 -- Pourcentage de chance que le pnj appelle la police


Config.GroupJobs = {
    -- ["NomDuGroupe"] = "NomDuJob",
    -- Exemple :
    ["police"] = "police",
    ["mecano"] = "mechanic",
    ["ambulance"] = "ambulance"
}