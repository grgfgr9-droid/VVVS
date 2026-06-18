Config = {}

Config.UseOkokTextUI = false -- true = okokTextUI (I recommend you using this since it is way more optimized than the default ShowHelpNotification) | false = ShowHelpNotification

Config.Key = 38 -- [E] Key to open the interaction, check here the keys ID: https://docs.fivem.net/docs/game-references/controls/#controls

Config.HideMinimap = true -- If true it'll hide the minimap when the Crafting menu is opened

Config.ShowBlips = false -- If true it'll show the crafting blips on the map

Config.ShowFloorBlips = false -- If true it'll show the crafting markers on the floor

Config.Framework = 'es_extended'

Config.Colors = {
    rgb = "rgb(255, 0, 0)",
}

-- LE MMARKER PAR DEFAUT SI LE MARKER EST PAS CONFIG DANS LA TABLE !
Config.DefaultMarker = {
    type = 0,
    scale = {x = 0.4, y = 0.4, z = 0.4},
    color = {r = 73, g = 2, b = 190, a = 155},
    rotate = true,
    bobUpAndDown = false,
    faceCamera = false,
	drawDistance = 10.0,
	offsetZ = 0.98,
}

--[[
	Pour remplacer un marker par un ped, ajoutez une entrée "ped" sur la table concernée :
	ped = {
		enabled = true,
		model = 's_m_m_highsec_01', -- modèle du ped
		coords = vector3(1060.05, -2440.90, 23.80), -- optionnel, utilise les coordonnées de la table par défaut
		heading = 180.0, -- rotation du ped
		scenario = 'WORLD_HUMAN_CLIPBOARD', -- optionnel, vous pouvez utiliser un scenario ou une animation
		-- animation = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', name = 'machinic_loop_mechandplayer', flag = 1 },
		freeze = true, -- garde le ped immobile
		invincible = true,
	spawnZOffset = 0.0, -- ajoute un offset vertical si nécessaire (laisser 0.0 pour utiliser la coordonnée telle quelle)
		drawMarker = false -- mettez true pour conserver également le marker au sol
	}

	Pour désactiver entièrement le marker au sol, vous pouvez aussi définir marker = false sur la table de craft.

	Pour ajouter des props décoratifs à proximité d'une table, utilisez "props" (table) ou "prop" (objet unique) :
	props = {
		{
			model = 'prop_tool_bench02', -- modèle du prop
			offset = vector3(0.0, -1.0, 0.0), -- décalage relatif depuis les coordonnées de la table
			heading = 90.0, -- orientation du prop
			placeOnGround = true, -- ajuste automatiquement le prop au sol (true par défaut)
			freeze = true -- fige le prop (true par défaut)
		},
		-- Vous pouvez ajouter d'autres props ici
	}

	-- Vous pouvez également fournir coords = vector3(x, y, z) pour une position absolue au lieu de offset.
]]

Config.Crafting = {
	{
		coordinates = vector3(1060.0589599609, -2440.9079589844, 23.8036668396), -- coordinates of the table
		radius = 1, -- radius of the table
		maxCraftRadius = 5, -- if you are further it will stop the craft
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
		tableName = 'Weed', -- Title
		tableID = '1', -- make a different one for every table with NO spaces
		marker = {
            type = 0, -- le type de marker rendez vous ici : https://docs.fivem.net/docs/game-references/markers/
            scale = {x = 0.5, y = 0.5, z = 0.5}, -- sa taille
            color = {r = 1, g = 201, b = 255, a = 155}, -- couleur et l'opacité
            rotate = false, -- tourne sur lui même
            bobUpAndDown = false, -- si il rebondit de haut en bas 
            faceCamera = false, -- si il regarde toujours dans la direction du joueur
            drawDistance = 10.0 -- la distance d'affichage du marker 
        },
		crafts = { -- What items are available for crafting and the recipe
			{
				item = 'trimmedweed',
				time = 80,
				successCraftPercentage = 100,
				amount = 8,
				isItem = true, -- if true = is item | if false = is weapon
				recipe = {
					{'tronchese',1, true},
					{'weed_untrimmed',10, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'weedounce',
				time = 200,
				successCraftPercentage = 100,
				amount = 6,
				isItem = true,
				recipe = {
					{'trimmedweed',8, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'weedqtr',
				time = 10,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'empty_bag',1, true},
					{'weedounce',6, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'weed_4_oz',
				time = 50,
				successCraftPercentage = 100,
				amount = 5,
				isItem = true,
				recipe = {
					{'empty_bag',5, true},
					{'weedqtr',1, true},
				},
				job = {
					''
				},
			},
			{
				item = 'weed_oz',
				time = 50,
				successCraftPercentage = 100,
				amount = 5,
				isItem = true,
				recipe = {
					{'empty_bag',5, true},
					{'weed_4_oz',1, true},
				},
				job = {
					''
				},
			},
			{
				item = 'joint',
				time = 50,
				successCraftPercentage = 100,
				amount = 5,
				isItem = true,
				recipe = {
					{'tabacco2',1, true},
					{'rolling_paper',1, true},
					{'weed_oz',1, true},
				},
				job = {
					''
				},
			},
			{
				item = 'weed_sativa1',
				time = 50,
				successCraftPercentage = 100,
				amount = 10,
				isItem = true,
				recipe = {
					{'weed_4_oz',1, true},
					{'empty_bag',10, true},
				},
				job = {
					''
				},
			},
			{
				item = 'weed_sativa2',
				time = 50,
				successCraftPercentage = 100,
				amount = 10,
				isItem = true,
				recipe = {
					{'weed_4_oz',1, true},
					{'empty_bag',10, true},
				},
				job = {
					''
				},
			},
			{
				item = 'weed_indica1',
				time = 50,
				successCraftPercentage = 100,
				amount = 10,
				isItem = true,
				recipe = {
					{'weed_4_oz',1, true},
					{'empty_bag',10, true},
				},
				job = {
					''
				},
			},

			{
				item = 'weed_indica2',
				time = 50,
				successCraftPercentage = 100,
				amount = 10,
				isItem = true,
				recipe = {
					{'weed_4_oz',1, true},
					{'empty_bag',10, true},
				},
				job = {
					''
				},
			},
			{
				item = 'weed_hybride1',
				time = 50,
				successCraftPercentage = 100,
				amount = 10,
				isItem = true,
				recipe = {
					{'weed_4_oz',1, true},
					{'empty_bag',10, true},
				},
				job = {
					''
				},
			},
			{
				item = 'weed_hybride2',
				time = 50,
				successCraftPercentage = 100,
				amount = 10,
				isItem = true,
				recipe = {
					{'weed_4_oz',1, true},
					{'empty_bag',10, true},
				},
				job = {
					''
				},
			},
		},
	},
	{
		coordinates = vector3(133.51, -1027.48, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Laboratoire de crack',
		tableID = '2',
		crafts = {
			{
				item = 'crack_cocaine',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'cocaina1',5, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'crackounce',
				time = 10,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'crack_cocaine',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'crack',
				time = 20,
				successCraftPercentage = 100,
				amount = 10,
				isItem = true,
				recipe = {
					{'crackounce',1, true},
					{'empty_bag',10, true},
				},
				job = {
					''
				},
			},	
		},
	},

	{
		coordinates = vector3(155.58, -1035.38, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Impression contrat',
		tableID = '3',
		crafts = {
			{
				item = 'contrat',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {},
				job = {
					''
				},
			},	
			{
				item = 'cartedevisite',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {},
				job = {
					''
				},
			},	
			{
				item = 'stickynote',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {},
				job = {
					''
				},
			},	
			{
				item = 'printerdocument',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {},
				job = {
					''
				},
			},	
		},
	},

	{
		coordinates = vector3(145.53, -1031.26, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Munition',
		tableID = '4',
		crafts = {
			{
				item = 'ammo_pistol_box',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'gunpowder',24, true},
					{'metalscrap',48, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'ammo_shotgun_box',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'gunpowder',48, true},
					{'metalscrap',24, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'ammo_rifle_box',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'gunpowder',48, true},
					{'metalscrap',40, true},
				},
				job = {
					''
				},
			},
			
			{
				item = 'ammo_smg_box',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'gunpowder',48, true},
					{'metalscrap',40, true},
				},
				job = {
					''
				},
			},	
		},
	},
	{
		coordinates = vector3(139.53, -1029.08, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Composants pistolets',
		tableID = '5',
		crafts = {
			{
				item = 'canon',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',2, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'ressort',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'poignee_pistolet',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',5, true},
				},
				job = {
					''
				},
			},
			
			{
				item = 'mire',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',3, true},
				},
				job = {
					''
				},
			},
			{
				item = 'moule_pistolet',
				time = 40,
				successCraftPercentage = 100,
				amount = 2,
				isItem = true,
				recipe = {
					{'acier_compact',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'weapon_pistol',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'poignee_pistolet',1, true},
					{'canon',1, true},
					{'moule_pistolet',1, true},
					{'mire',1, true},
					{'ressort',1, true},
				},
				job = {
					''
				},
			},		
		},
	},
	{
		coordinates = vector3(128.06, -1025.23, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Assemblage d\'AK-U',
		tableID = '6',
		crafts = {
			{
				item = 'weapon_compactrifle',
				time = 60,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'detendeur_aku',1, true},
					{'canon_aku',1, true},
					{'corps_aku',1, true},
					{'unknown_metal',6, true},
					{'money',26000, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'detendeur_aku',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',2, true},
					{'wood',30, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'canon_aku',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',2, true},
				},
				job = {
					''
				},
			},
			
			{
				item = 'corps_aku',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',4, true},
					{'wood',20, true},
				},
				job = {
					''
				},
			},
		},
	},
	{
		coordinates = vector3(123.50, -1023.30, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Assemblage du canon sciée',
		tableID = '7',
		crafts = {
			{
				item = 'corps_canon_scie',
				time = 30,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',8, true},
				},
				job = {
					''
				},
			},	

			{
				item = 'weapon_sawnoffshotgun',
				time = 60,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'unknown_metal',6, true},
					{'corps_canon_scie',1, true},
				},
				job = {
					''
				},
			},	
		},
	},

	{
		coordinates = vector3(119.81566619873, -1022.6047973633, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Assemblage minismg',
		tableID = '8',
		crafts = {
			{
				item = 'weapon_minismg',
				time = 40,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'unknown_metal',2, true},
					{'crosse_skorpion',1, true},
					{'chargeur_skorpion',1, true},
					{'corps_skorpion',1, true},
				},
				job = {
					''
				},
			},	

			{
				item = 'crosse_skorpion',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',2, true},
					{'wood',10, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'corps_skorpion',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',4, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'chargeur_skorpion',
				time = 10,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',3, true},
				},
				job = {
					''
				},
			},	
			
		},
	},
	{
		coordinates = vector3(115.80402374268, -1024.1398925781, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Assemblage uzi',
		tableID = '9',
		crafts = {
			{
				item = 'weapon_microsmg',
				time = 60,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'unknown_metal',3, true},
					{'chassis_uzi',1, true},
					{'corps_uzi',1, true},
				},
				job = {
					''
				},
			},	

			{
				item = 'chassis_uzi',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',4, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'corps_uzi',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',5, true},
				},
				job = {
					''
				},
			},	
			
		},
	},
	{
		coordinates = vector3(114.03074645996, -1027.2127685547, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Assemblage du tec9',
		tableID = '10',
		crafts = {
			{
				item = 'frein_de_bouche',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',3, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'corps_tec9',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',6, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'weapon_machinepistol',
				time = 60,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'unknown_metal',3, true},
					{'corps_tec9',1, true},
					{'frein_de_bouche',1, true},
				},
				job = {
					''
				},
			},	
			
		},
	},

	{
		coordinates = vector3(111.94718170166, -1032.2707519531, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Assemblage d\'une AK-47',
		tableID = '11',
		crafts = {
			{
				item = 'weapon_assaultrifle',
				time = 40,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'corps_ak47',1, true},
					{'unknown_metal',6, true},
					{'crosse_ak47',1, true},
					{'money',27000, true},
					{'canon_ak47',1, true},
				},
				job = {
					''
				},
			},	

			{
				item = 'canon_ak47',
				time = 10,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',3, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'crosse_ak47',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',3, true},
					{'plastic',20, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'corps_ak47',
				time = 10,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',4, true},
					{'plastic',20, true},
				},
				job = {
					''
				},
			},	
		},
	},
	{
		coordinates = vector3(110.20175170898, -1036.7490234375, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Boisson bar',
		tableID = '12',
		crafts = {
			{
				item = 'champagne_glass',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'champagnebottle',1, true},
				},
				job = {
					''
				},
			},	

			{
				item = 'glass_of_whiskey',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'whiskeybottle',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'vodka2',
				time = 15,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'cherenkovvodka',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'rhum',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'rumbottle',1, true},
				},
				job = {
					''
				},
			},	

			{
				item = 'cognacglass',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'cognacbottle',1, true},
				},
				job = {
					''
				},
			},	

			
			{
				item = 'brandyglass',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'brandybottle',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'whiskeyglass',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'whiskey',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'tequila2',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'tequila',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'tequila3',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'tequilabottle',1, true},
				},
				job = {
					''
				},
			},
			{
				item = 'vinoa',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'white_wine_bottle',1, true},
				},
				job = {
					''
				},
			},
			{
				item = 'vinorosso',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'vine',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'wineglass',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'wine',1, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'vodkashot',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'vodkabottle',1, true},
				},
				job = {
					''
				},
			},			
		},
	},
	{
		coordinates = vector3(108.64856719971, -1040.7966308594, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Hotsmoothie',
		tableID = '13',
		crafts = {
			{
				item = 'pinklady',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
				},
				job = {
					''
				},
			},	

			{
				item = 'sandisland',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
				},
				job = {
					''
				},
			},	
			{
				item = 'swimmingpool',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
				},
				job = {
					''
				},
			},

			{
				item = 'redking',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'cognacbottle',1, true},
				},
				job = {
					''
				},
			},	

			
			{
				item = 'mojito',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
				},
				job = {
					''
				},
			},	
			{
				item = 'sexandhotbeaches',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
				},
				job = {
					''
				},
			},	
			{
				item = 'legreenlove',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
				},
				job = {
					''
				},
			},	
			{
				item = 'bubblewafe',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
				},
				job = {
					''
				},
			},
		},
	},
	{
		coordinates = vector3(106.79, -1044.98, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Assemblage pistolet vintage',
		tableID = '14',
		crafts = {
			{
				item = 'weapon_vintagepistol',
				time = 60,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'poignee_pistolet',1, true},
					{'ressort',1, true},
					{'unknown_metal',1, true},
					{'canon',1, true},
					{'mire',1, true},
				},
				job = {
					''
				},
			},	

			{
				item = 'mire',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',3, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'barillet',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier_compact',1, true},
				},
				job = {
					''
				},
			},

			{
				item = 'poignee_pistolet',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
				},
				job = {
					''
				},
			},	

			
			{
				item = 'ressort',
				time = 0,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acier',30, true},
				},
				job = {
					''
				},
			},	
		
		},
	},
	{
		coordinates = vector3(105.60, -1050.13, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'GAZ BZ',
		tableID = '15',
		crafts = {
			{
				item = 'weapon_bzgas',
				time = 60,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'acide_nitrique',35, true},
					{'acier',20, true},

				},
				job = {
					''
				},
			},	

		
		},
	},

	{
		coordinates = vector3(151.38, -1027.69, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'BRUCIE\'S AUTOS',
		tableID = '16',
		crafts = {
			{
				item = 'advrepairkit',
				time = 50,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'wrench',1, true},
					{'toolbox',1, true},
					{'screwdriverset',1, true},

				},
				job = {
					''
				},
			},	
			{
				item = 'cleaning_goods',
				time = 10,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'sponge',1, true},
					{'ammonia',1, true},


				},
				job = {
					''
				},
			},
			{
				item = 'advanced_lockpick',
				time = 30,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'tronchese',1, true},
					{'copper_wire',1, true},
					{'lighter',1, true},

				},
				job = {
					''
				},
			},
			{
				item = 'repair_toolkit',
				time = 50,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'wrench',1, true},
					{'toolbox',1, true},
					{'screwdriverset',1, true},

				},
				job = {
					''
				},
			},
		},
	},
	{
		coordinates = vector3(156.29, -1039.97, 29.80),
		radius = 1,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Laboratoire de cocaine.',
		tableID = '17',
		crafts = {
			{
				item = 'coke_small_brick',
				time = 20,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'cocaina1',5, true},
				},
				job = {
					''
				},
			},	
			{
				item = 'cocaine',
				time = 10,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'coke_small_brick',1, true},


				},
				job = {
					''
				},
			},
			{
				item = 'cocaine_baggy',
				time = 20,
				successCraftPercentage = 100,
				amount = 10,
				isItem = true,
				recipe = {
					{'empty_bag',10, true},
					{'cocaine',1, true},

				},
				job = {
					''
				},
			},
		},
	},
	{
		coordinates = vector3(2764.9951171875, 1713.4760742188, 25.59189414978),
		radius = 10,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Petrol 1',
		tableID = '18',
		crafts = {
			{
				item = 'refined_petrol',
				time = 20,
				successCraftPercentage = 100,
				amount = 10,
				isItem = true,
				recipe = {
					{'raw_petrol',20, true},
				},
				job = {
					''
				},
			},
		},		
	},
	{
		coordinates = vector3(2681.84765625, 2798.4626464844, 40.381065368652),
		radius = 10,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Forge',
		tableID = '19',
		ped = {
			enabled = true,
			model = 's_m_y_construct_01', -- modèle du ped
			coords = vector3(2681.9387207031, 2796.2668457031, 39.691555023193), -- optionnel, utilise les coordonnées de la table par défaut
			heading = 0.77, -- rotation du ped
			scenario = 'WORLD_HUMAN_CLIPBOARD', -- optionnel, vous pouvez utiliser un scenario ou une animation
			-- animation = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', name = 'machinic_loop_mechandplayer', flag = 1 },
			freeze = true, -- garde le ped immobile
			invincible = true,
			spawnZOffset = 0.0, -- ajoute un offset vertical si nécessaire (laisser 0.0 pour utiliser la coordonnée telle quelle)
			drawMarker = false -- mettez true pour conserver également le marker au sol
		},
		crafts = {
			{
				item = 'washed_stone',
				time = 3,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'pietra',25, true},
				},
				job = {
					''
				},
			},
			{
				item = 'scrap_iron',
				time = 5,
				successCraftPercentage = 90,
				amount = 1,
				isItem = true,
				recipe = {
					{'pietra',25, true},
				},
				job = {
					''
				},
			},
			{
				item = 'rawgold',
				time = 7,
				successCraftPercentage = 80,
				amount = 1,
				isItem = true,
				recipe = {
					{'pietra',25, true},
				},
				job = {
					''
				},
			},
			{
				item = 'uncut_ruby',
				time = 10,
				successCraftPercentage = 60,
				amount = 1,
				isItem = true,
				recipe = {
					{'pietra',25, true},
				},
				job = {
					''
				},
			},
			{
				item = 'uncut_sapphire',
				time = 15,
				successCraftPercentage = 35,
				amount = 1,
				isItem = true,
				recipe = {
					{'pietra',25, true},
				},
				job = {
					''
				},
			},
			{
				item = 'uncut_emerald',
				time = 20,
				successCraftPercentage = 20,
				amount = 1,
				isItem = true,
				recipe = {
					{'pietra',25, true},
				},
				job = {
					''
				},
			},
						{
				item = 'uncut_diamond',
				time = 25,
				successCraftPercentage = 16,
				amount = 1,
				isItem = true,
				recipe = {
					{'pietra',25, true},
				},
				job = {
					''
				},
			},
		},		
	},
	{
		coordinates = vector3(1710.0571289062, 4728.3486328125, 42.148994445801),
		radius = 5,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Transformmation du tabac',
		tableID = '20',
		crafts = {
			{
				item = 'tabacco2',
				time = 1,
				successCraftPercentage = 99,
				amount = 1,
				isItem = true,
				recipe = {
					{'tabacco1',2, true},
				},
				job = {
					''
				},
			},
		},		
	},
	{
		coordinates = vector3(1707.6606445312, 4736.9926757812, 42.145458221436),
		radius = 5,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Assemblage des cigarettes',
		tableID = '21',
		crafts = {
			{
				item = 'cigarett',
				time = 1,
				successCraftPercentage = 99,
				amount = 1,
				isItem = true,
				recipe = {
					{'tabacco2',1, true},
				},
				job = {
					''
				},
			},
						{
				item = 'brand_pack',
				time = 1,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'cigarett',8, true},
				},
				job = {
					''
				},
			},
		},		
	},
	{
		coordinates = vector3(1085.7950439453, -2003.2440185547, 32.999603271484),
		radius = 10,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Fabrication d\'acier',
		tableID = '22',
		crafts = {
			{
				item = 'acier',
				time = 15,
				successCraftPercentage = 95,
				amount = 2,
				isItem = true,
				recipe = {
					{'charbon',1, true},
					{'iron_bar',2, true},
				},
				job = {
					''
				},
			},
			{
				item = 'acier_compact',
				time = 25,
				successCraftPercentage = 95,
				amount = 2,
				isItem = true,
				recipe = {
					{'cigarett',8, true},
				},
				job = {
					''
				},
			},
			{
				item = 'iron_bar',
				time = 7,
				successCraftPercentage = 95,
				amount = 2,
				isItem = true,
				recipe = {
					{'scrap_steel',2, true},
				},
				job = {
					''
				},
			},
			{
				item = 'copper_ingot',
				time = 5,
				successCraftPercentage = 95,
				amount = 2,
				isItem = true,
				recipe = {
					{'charbon',1, true},
					{'copper',3, true},
				},
				job = {
					''
				},
			},
		},		
	},
	{
		coordinates = vector3(431.54135131836, 3074.9416503906, 41.944118499756),
		radius = 10,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'Traitement Sac LD Organics',
		tableID = '23',
		props = {
			{
				model = 'gr_prop_gr_cnc_01c',
				coords = vector4(431.366241,3072.291260,40.944107, 167.0), 
				placeOnGround = false,
				freeze = true
			}
		},
		crafts = {
			{
				item = 'paperbag',
				time = 5,
				successCraftPercentage = 95,
				amount = 10,
				isItem = true,
				recipe = {
					{'trash_paper',1, true},
				},
				job = {
					''
				},
			},
		},		
	},
	{
		coordinates = vector3(861.81280517578, -2900.3068847656, 5.9005784988403),
		radius = 10,
		maxCraftRadius = 5,
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"},
		tableName = 'LDO | Mise en cartons',
		tableID = '24',
		ped = {
			enabled = true,
			model = 's_m_y_garbage',
			coords = vector3(861.71472167969, -2900.3388671875, 4.9005875587463),
			heading = 180.0,
			scenario = 'WORLD_HUMAN_CLIPBOARD',
			freeze = true,
			invincible = true,
			spawnZOffset = 0.0,
			drawMarker = false
		},
		crafts = {
			{
				item = 'cartons',
				time = 2,
				successCraftPercentage = 100,
				amount = 1,
				isItem = true,
				recipe = {
					{'paperbag',150, true},
				},
				job = {
					''
				},
			},
		},		
	},
}


-------------------------- DISCORD LOGS

-- To set your Discord Webhook URL go to server.lua, line 3

Config.BotName = 'ServerName' -- Write the desired bot name

Config.ServerName = 'ServerName' -- Write your server's name

Config.IconURL = '' -- Insert your desired image link

Config.DateFormat = '%d/%m/%Y [%X]' -- To change the date format check this website - https://www.lua.org/pil/22.1.html

-- To change a webhook color you need to set the decimal value of a color, you can use this website to do that - https://www.mathsisfun.com/hexadecimal-decimal-colors.html

Config.StartCraftWebhookColor = '16127'

Config.ConcludeCraftWebhookColor = '65352'

Config.AnticheatProtectionWebhookColor = '16776960'

Config.FailWebhookColor = '16711680'