Config = {}

Config.UseOkokTextUI = false -- true = okokTextUI (I recommend you using this since it is way more optimized than the default ShowHelpNotification) | false = ShowHelpNotification

Config.Key = 38 -- [E] Key to open the interaction, check here the keys ID: https://docs.fivem.net/docs/game-references/controls/#controls

Config.HideMinimap = true -- If true it'll hide the minimap when the Crafting menu is opened

Config.ShowBlips = false -- If true it'll show the crafting blips on the map

Config.ShowFloorBlips = true -- If true it'll show the crafting markers on the floor

Config.Crafting = {
	{
		coordinates = vector3(-6.48, -2498.77, -8.95), -- coordinates of the table
		radius = 1, -- radius of the table
		maxCraftRadius = 5, -- if you are further it will stop the craft
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
		tableName = 'Weed', -- Title
		tableID = 'weed', -- make a different one for every table with NO spaces
		crafts = { -- What items are available for crafting and the recipe
			{
				item = 'pochonweed', -- Item id and name of the image
				amount = 1,
				successCraftPercentage = 75, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
					{'weed', 5, true},
				},
				job = { -- What jobs can craft this item in this workbench
					''
				},
			},
			{
				item = 'pochonamensia', -- Item id and name of the image
				amount = 1,
				successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 10, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
					{'weedseche', 5, true},
				},
				job = { -- What jobs can craft this item in this workbench
					''
				},
			},
		},
	},
	{
		coordinates = vector3(-481.586823, -1411.606689, 11.323), -- coordinates of the table
		radius = 1, -- radius of the table
		maxCraftRadius = 5, -- if you are further it will stop the craft
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
		tableName = 'Coke', -- Title
		tableID = 'coke', -- make a different one for every table with NO spaces
		crafts = { -- What items are available for crafting and the recipe
			{
				item = 'pochoncoke', -- Item id and name of the image
				amount = 1,
				successCraftPercentage = 75, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
					{'coke', 5, true},
				},
				job = { -- What jobs can craft this item in this workbench
					''
				},
			},
		},
	},
	{
		coordinates = vector3(1389.232666, 3604.875732, 38.94194), -- coordinates of the table
		radius = 1, -- radius of the table
		maxCraftRadius = 5, -- if you are further it will stop the craft
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
		tableName = 'Meth', -- Title
		tableID = 'meth', -- make a different one for every table with NO spaces
		crafts = { -- What items are available for crafting and the recipe
			{
				item = 'pochonmeth', -- Item id and name of the image
				amount = 2,
				successCraftPercentage = 75, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
					{'kq_meth_low', 5, true},
				},
				job = { -- What jobs can craft this item in this workbench
					''
				},
			},
						{
				item = 'pochonmeth', -- Item id and name of the image
				amount = 5,
				successCraftPercentage = 80, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 5, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
					{'kq_meth_mid', 2, true},
				},
				job = { -- What jobs can craft this item in this workbench
					''
				},
			},
			{
				item = 'pochonmeth', -- Item id and name of the image
				amount = 10,
				successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
					{'kq_meth_high', 1, true},
				},
				job = { -- What jobs can craft this item in this workbench
					''
				},
			},
		},
	},
	{
		coordinates = vector3(-65.61, 6242.61, 31.08), -- coordinates of the table
		radius = 1, -- radius of the table
		maxCraftRadius = 5, -- if you are further it will stop the craft
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
		tableName = 'Chasse', -- Title
		tableID = 'general2', -- make a different one for every table with NO spaces
		crafts = { -- What items are available for crafting and the recipe
			{
				item = 'steak', -- Item id and name of the image
				amount = 5,
				successCraftPercentage = 75, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
					{'viande_1', 2, true},
				},
				job = { -- What jobs can craft this item in this workbench
					''
				},
			},
			{
				item = 'steak', -- Item id and name of the image
				amount = 5,
				successCraftPercentage = 75, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
					{'viande_2', 2, true},
				},
				job = { -- What jobs can craft this item in this workbench
					''
				},
			},
		},
	},
	{
		coordinates = vector3(2885.22,4498.28, 47.15), -- coordinates of the table
		radius = 1, -- radius of the table
		maxCraftRadius = 5, -- if you are further it will stop the craft
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
		tableName = 'tabac', -- Title
		tableID = 'tabac', -- make a different one for every table with NO spaces
		crafts = { -- What items are available for crafting and the recipe
		{
			item = 'tabacsec', -- Item id and name of the image
			amount = 1,
			successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
			isItem = true, -- if true = is item | if false = is weapon
			time = 6, -- Time to craft (in seconds)
			recipe = { -- Recipe to craft it
				{'tabachumide', 3, true}, -- item/amount/if the item should be removed when crafting
		
			},
			job = { -- What jobs can craft this item in this workbench
				'tabac'
				},
			},
		},
	},

	{
	coordinates = vector3(-697.39, -859.02, 22.69), -- coordinates of the table
	radius = 1, -- radius of the table
	maxCraftRadius = 5, -- if you are further it will stop the craft
	showBlipRadius = 50,
	blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
	tableName = 'tabac2', -- Title
	tableID = 'tabac2', -- make a different one for every table with NO spaces
	crafts = { -- What items are available for crafting and the recipe
	{
		item = 'cigarette', -- Item id and name of the image
		amount = 1,
		successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
		isItem = true, -- if true = is item | if false = is weapon
		time = 6, -- Time to craft (in seconds)
		recipe = { -- Recipe to craft it
			{'tabacsec', 3, true}, -- item/amount/if the item should be removed when crafting
	
		},
		job = { -- What jobs can craft this item in this workbench
			'tabac'
		},
	},
	{
		item = 'paquetdecigarettes', -- Item id and name of the image
		amount = 1,
		successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
		isItem = true, -- if true = is item | if false = is weapon
		time = 6, -- Time to craft (in seconds)
		recipe = { -- Recipe to craft it
			{'cigarette', 20, true}, -- item/amount/if the item should be removed when crafting
	
		},
		job = { -- What jobs can craft this item in this workbench
			'tabac'
		},
	},
	

},	
},

{
	coordinates = vector3(-1184.91, -899.92, 14.38), -- coordinates of the table
	radius = 1, -- radius of the table
	maxCraftRadius = 5, -- if you are further it will stop the craft
	showBlipRadius = 50,
	blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
	tableName = 'BurgerShot', -- Title
	tableID = 'burgershot', -- make a different one for every table with NO spaces
	crafts = { -- What items are available for crafting and the recipe
		{
			item = 'hamburger', -- Item id and name of the image
			amount = 1,
			successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
			isItem = true, -- if true = is item | if false = is weapon
			time = 6, -- Time to craft (in seconds)
			recipe = { -- Recipe to craft it
				{'steak', 1, true}, -- item/amount/if the item should be removed when crafting
				{'buns', 2, true},
		
			},
			job = { -- What jobs can craft this item in this workbench
				'burgershot'
			},
		},
		{
			item = 'cheeseburger', -- Item id and name of the image
			amount = 1,
			successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
			isItem = true, -- if true = is item | if false = is weapon
			time = 6, -- Time to craft (in seconds)
			recipe = { -- Recipe to craft it
				{'steak', 1, true}, -- item/amount/if the item should be removed when crafting
				{'buns', 2, true},
				{'cheese', 2, true},
			},
			job = { -- What jobs can craft this item in this workbench
				'burgershot'
			},
		},
		{
			item = 'doublecheese', -- Item id and name of the image
			amount = 1,
			successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
			isItem = true, -- if true = is item | if false = is weapon
			time = 6, -- Time to craft (in seconds)
			recipe = { -- Recipe to craft it
				{'steak', 2, true}, -- item/amount/if the item should be removed when crafting
				{'buns', 3, true},
				{'cheese', 4, true},
			},
			job = { -- What jobs can craft this item in this workbench
				'burgershot'
			},
		},

		{
			item = 'cheesebacon', -- Item id and name of the image
			amount = 1,
			successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
			isItem = true, -- if true = is item | if false = is weapon
			time = 6, -- Time to craft (in seconds)
			recipe = { -- Recipe to craft it
				{'steak', 1, true}, -- item/amount/if the item should be removed when crafting
				{'buns', 2, true},
				{'cheese', 2, true},
				{'bacon', 2, true},
		
			},
			job = { -- What jobs can craft this item in this workbench
				'burgershot'
			},
		},

		{
			item = 'chickenburger',
			amount = 1,
			successCraftPercentage = 100,
			isItem = true,
			time = 6,
			recipe = {
				{'poulet', 2, true}, -- item/amount/if the item should be removed when crafting
				{'buns', .3, true},
				{'cheese', 4, true},
			},
			job = {'burgershot'},
		},
		{
			item = 'frites',
			label = 'Frites',			
			amount = 2,
			successCraftPercentage = 100,
			isItem = true,
			time = 6,
			recipe = {
				{'patate', 3, true},
			--	{'huile', 1, true},
			},
			job = {'burgershot'},
		},
		{
			item = 'fritesbacon',
			label = 'Frites Bacon',			
			amount = 2,
			successCraftPercentage = 100,
			isItem = true,
			time = 6,
			recipe = {
				{'patate', 3, true},
			--	{'huile', 1, true},
				{'cheese', 2, true},
				{'bacon', 4, true},
			},
			job = {'burgershot'},
		},
		{
			item = 'fritecheese',
			label = 'Frites cheese',			
			amount = 2,
			successCraftPercentage = 100,
			isItem = true,
			time = 6,
			recipe = {
				{'patate', 3, true},
		--		{'huile', 1, true},
				{'cheese', 3, true},
			},
			job = {'burgershot'},
		},
		{
			item = 'menu', 
			label = 'Menu',			
			amount = 1,
			successCraftPercentage = 100, 
			isItem = true, 
			time = 6, 
			recipe = { 
				{'steak', 1, true}, -- item/amount/if the item should be removed when crafting
				{'buns', 1, true},
				{'cheese', 2, true},
				{'empty_cup', 1, true}, -- item/amount/if the item should be removed when crafting
				{'ice', 1, true},

			},
			job = {
				'burgershot'
			},
		},
		{
			item = 'menu_double', 
			label = 'Menu Double',			
			amount = 1,
			successCraftPercentage = 100, 
			isItem = true, 
			time = 6, 
			recipe = { 
				{'steak', 2, true}, -- item/amount/if the item should be removed when crafting
				{'buns', 3, true},
				{'cheese', 6, true},
				{'empty_cup', 1, true}, -- item/amount/if the item should be removed when crafting
				{'ice', 2, true},
			},
			job = {
				'burgershot'
			},
		},
		{
			item = 'menu_xl', 
			label = 'Menu XL',			
			amount = 1,
			successCraftPercentage = 100, 
			isItem = true, 
			time = 6, 
			recipe = { 
				{'steak', 4, true}, -- item/amount/if the item should be removed when crafting
				{'buns', 3, true},
				{'cheese', 8, true},
				{'empty_cup', 1, true}, -- item/amount/if the item should be removed when crafting
				{'ice', 3, true},
			},
			job = {
				'burgershot'
			},
		},
			
	},	
	
},

	 {
		coordinates = vector3(-1191.3,-898.44,13.89), -- coordinates of the table
		radius = 1, -- radius of the table
		maxCraftRadius = 5, -- if you are further it will stop the craft
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
		tableName = 'BoissonsBurgerShot', -- Title
		tableID = 'burgershotboisoons', -- make a different one for every table with NO spaces
		crafts = { -- What items are available for crafting and the recipe
			{
				item = 'coca', -- Item id and name of the image
				label = 'Coca',			
				amount = 1,
				successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
					{'empty_cup', 1, true}, -- item/amount/if the item should be removed when crafting
					{'ice', 1, true},
	
			
				},
				job = { -- What jobs can craft this item in this workbench
					'burgershot'
				},
			},
			{
				item = 'icedcoffee', -- Item id and name of the image
				label = 'Café',			
				amount = 1,
				successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
				{'empty_cup', 1, true}, -- item/amount/if the item should be removed when crafting
				{'ice', 1, true},
			
				},
				job = { -- What jobs can craft this item in this workbench
					'burgershot'
				},
			},

			{
				item = 'soda', -- Item id and name of the image
				label = 'Soda',							
				amount = 1,
				successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
				{'empty_cup', 1, true}, -- item/amount/if the item should be removed when crafting
				{'ice', 1, true},
			
				},
				job = { -- What jobs can craft this item in this workbench
					'burgershot'
				},
			},
			{
				label = 'Sprite',			
				item = 'sprite', -- Item id and name of the image
				amount = 1,
				successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
				isItem = true, -- if true = is item | if false = is weapon
				time = 6, -- Time to craft (in seconds)
				recipe = { -- Recipe to craft it
				{'empty_cup', 1, true}, -- item/amount/if the item should be removed when crafting
				{'ice', 1, true},
			
				},
				job = { -- What jobs can craft this item in this workbench
					'burgershot'
				},
			},	
		

		
		},	
		
	 },
	 	{
		coordinates = vector3(2757.4,1710.9, 24.62), -- coordinates of the table
		radius = 1, -- radius of the table
		maxCraftRadius = 5, -- if you are further it will stop the craft
		showBlipRadius = 50,
		blip = {blipId = 89, blipColor = 3, blipScale = 0.9, blipText = "Crafting"}, -- to get blips and colors check this: https://wiki.gtanet.work/index.php?title=Blips
		tableName = 'petrol', -- Title
		tableID = 'petrol', -- make a different one for every table with NO spaces
		crafts = { -- What items are available for crafting and the recipe
		{	
			label = 'Jeerycan',			
			item = 'WEAPON_PETROLCAN', -- Item id and name of the image
			amount = 1,
			successCraftPercentage = 100, -- Percentage of successful craft 0 = 0% | 50 = 50% | 100 = 100%
			isItem = true, -- if true = is item | if false = is weapon
			time = 6, -- Time to craft (in seconds)
			recipe = { -- Recipe to craft it
				{'rawn_petrol', 5, true}, -- item/amount/if the item should be removed when crafting
		
			},
			job = { -- What jobs can craft this item in this workbench
				''
				},
			},
		},
	},
	 
}

-------------------------- DISCORD LOGS

-- To set your Discord Webhook URL go to server.lua, line 3

Config.BotName = 'ServerName' -- Write the desired bot name

Config.ServerName = 'Manny' -- Write your server's name

Config.IconURL = '' -- Insert your desired image link

Config.DateFormat = '%d/%m/%Y [%X]' -- To change the date format check this website - https://www.lua.org/pil/22.1.html

-- To change a webhook color you need to set the decimal value of a color, you can use this website to do that - https://www.mathsisfun.com/hexadecimal-decimal-colors.html

Config.StartCraftWebhookColor = '16127'

Config.ConcludeCraftWebhookColor = '65352'

Config.AnticheatProtectionWebhookColor = '16776960'

Config.FailWebhookColor = '16711680'