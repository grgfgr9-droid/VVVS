Config = {}

Config.Marker = true -- Active le marker

Config.MarkerType = 23 -- Type de marker

Config.MarkerPos = vec3(461.51, -1009.09, 26.39) -- Position du marker

Config.MarkerScale = vec3(1.0, 1.0, 1.0) -- Taille du marker

Config.MarkerColor = { r = 255, g = 0, b = 0, a = 50 } -- Couleur du marker (rouge avec transparence)

Config.MarkerTextUI = "Appuyez sur ~INPUT_CONTEXT~ pour réaliser un test d'identité."

Config.PoliceJobName = 'police'

Config.RestrictionPolice = true -- Valide pour le marker, et pour l'item

Config.Item = true -- Active l'item requis pour faire le test (ox_inventory)

Config.ItemName = 'digitalID' -- (ox_inventory)

Config.MarkerFalsePositiveChance = 0.10 -- 1 chance sur 10 d'un faux positif avec le marker

Config.ItemFalsePositiveChance = 0.05 -- 1 chance sur 20 d'un faux positif avec l'item

Config.FalseFirstNames = { "Thomas", "Alexandre", "Lucas", "Julien", "Nicolas" } 

Config.FalseLastNames = { "Dubois", "Morel", "Leroy", "Fontaine", "Lemoine" }
