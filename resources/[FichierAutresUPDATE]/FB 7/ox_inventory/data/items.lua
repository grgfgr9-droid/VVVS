local baseItems = {
	['testburger'] = {
		label = 'Test Burger',
		weight = 220,
		degrade = 60,
		client = {
			image = 'burger_chicken.png',
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			export = 'ox_inventory_examples.testburger'
		},
		server = {
			export = 'ox_inventory_examples.testburger',
			test = 'what an amazingly delicious burger, amirite?'
		},
		buttons = {
			{
				label = 'Lick it',
				action = function(slot)
					print('You licked the burger')
				end
			},
			{
				label = 'Squeeze it',
				action = function(slot)
					print('You squeezed the burger :(')
				end
			},
			{
				label = 'What do you call a vegan burger?',
				group = 'Hamburger Puns',
				action = function(slot)
					print('A misteak.')
				end
			},
			{
				label = 'What do frogs like to eat with their hamburgers?',
				group = 'Hamburger Puns',
				action = function(slot)
					print('French flies.')
				end
			},
			{
				label = 'Why were the burger and fries running?',
				group = 'Hamburger Puns',
				action = function(slot)
					print('Because they\'re fast food.')
				end
			}
		},
		consume = 0.3
	},
	
	['cloth_outfit'] = {
		label = 'Tenue',
		weight = 100,
		stack = true, 
		close = true,
	},

		['croquettes'] = {
		label = "Croquettes",
		weight = 100.0,
	},
	['dog_collar'] = {
		label = "Collier pour animal",
		weight = 100.0,
	},
	['dog_food'] = {
		label = "Paté pour animaux",
		weight = 100.0,
	},
	
	['basketball'] = {
		label = 'BasketBall',
		weight = 100,
		stack = true, 
		close = true,
	},
	['basketball_hoop'] = {
		label = 'basketball_hoop',
		weight = 100,
		stack = true, 
		close = true,
	},
	['hazmat_outfit'] = {
		label = 'Tenue Hazmat',
		weight = 100,
		stack = false,
		close = true,
		description = 'Une combinaison de protection indispensable pour cuisiner.',
		client = {
			event = 'kq_meth:client:toggleHazmat'
		}
	},
	
	['molotov_mod'] = {
		label = 'Molotov Moddé',
		weight = 500,
		stack = true,
		close = true,
		description = 'Un cocktail molotov personnalisé.',
		client = {
			image = 'molotov_mod.png', -- Si vous avez une icône
		}
	},
	['wheelchair'] = {
		label = 'Fauteuil roulant',
		weight = 5.0, 
		stack = false, 
		close = true, 
		client = {
			event = 'vape:wheelchair-useItem',
		},
	},
	['zetony'] = {
		label = 'Jetons',
		weight = 10,
		stack = true, 
		close = false,
	},
	['casino_vip'] = {
		label = 'Pass VIP Casino',
		weight = 10,
		stack = true, 
		close = false,
	},
	['casino_member'] = {
		label = 'Membre Casino',
		weight = 10,
		stack = true, 
		close = false,
	},	
	['casino_goldchip'] = {
		label = 'Pass Casino',
		weight = 10,
		stack = true, 
		close = false,
	},

	['headbag'] = {
		label = 'Headbag',
		weight = 150,
		stack = true,
		description = "Bag that you can put on other people's heads",
		client = {
			export = 'wx_headbag.headbag',
		},
	},
	['job_outfit'] = {
		label = 'Tenue Job',
		weight = 100,
		stack = false, 
		close = false,
	},
	['cloth_torso'] = {
		label = 'Veste',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_tshirt'] = {
		label = 'T-Shirt',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_arms'] = {
		label = 'Bras',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_pants'] = {
		label = 'Pantalon',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_shoes'] = {
		label = 'Chaussures',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_decals'] = {
		label = 'Calques',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_ears'] = {
		label = "Boucle d'Oreilles",
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_mask'] = {
		label = 'Masque',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_bproof'] = {
		label = 'Gilet Par Balle',
		weight = 500,
		stack = false,
		close = false,
	},
	['cloth_chain'] = {
		label = 'Collier',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_bags'] = {
		label = 'Sac',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_glasses'] = {
		label = 'Lunettes',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_watches'] = {
		label = 'Montre',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_bracelets'] = {
		label = 'Bracelet',
		weight = 0,
		stack = false,
		close = false,
	},
	['cloth_helmet'] = {
		label = 'Chapeaux',
		weight = 0,
		stack = false,
		close = false,
	},

	['shovel'] = {
		label = 'Pelle',
		weight = 0,
		stack = false,
		close = false,
	},
	['coffin'] = {
		label = 'Chapeaux',
		weight = 0,
		stack = false,
		close = false,
	},
	['visite_card'] = {
        label = 'Carte de Visite',
        weight = 0.5,
        stack = false,
        description = 'Une carte de visite personnalisée.',
        close = true,
        client = {
            export = 'md_visitcard.visite_card'
        }
    },

    ["visite_empty_card"] = {
        label = "Carte de visite vierge",
        weight = 0.05,
        stack = true,
        close = true,
        client = {
            export = 'md_visitcard.visite_empty_card'
        }
    },

	['mdt'] = {
		label = 'Tablette Police',
		weight = 500,
		stack = false,
		close = true,
		description = 'Accéder au terminal de police'
	},
	
	['mdtambulance'] = {
		label = 'Tablette Ambulance',
		weight = 500,
		stack = false,
		close = true,
		description = 'Accéder au terminal de police'
	},
	
	['mdt_paper2'] = {
		label = 'Dossier Ems',
		weight = 500,
		stack = false,
		close = true,
		description = "Une copie papier des rapports de police.",
		client = {
			export = 'ambulance_mdt.usePaperMdt' -- Ouvre l'interface en mode papier
		}
	},	

	['mdt_paper'] = {
		label = 'Dossier Police',
		weight = 500,
		stack = false,
		close = true,
		description = "Une copie papier des rapports de police.",
		client = {
			export = 'police_mdt.usePaperMdt' -- Ouvre l'interface en mode papier
		}
	},
	['tabachumide'] = {
		label = 'Tabac Humide',
		weight = 100,
		stack = true, 
		close = true,
	},
	['tabacsec'] = {
		label = 'Tabac Sec',
		weight = 100,
		stack = true, 
		close = true,
	},
	
	['cigarette'] = {
		label = 'Cigarette',
		weight = 100,
		stack = true, 
		close = true,
	},
	
	['paquetdecigarettes'] = {
		label = 'Paquet de Cigarette',
		weight = 100,
		stack = true, 
		close = true,
	},
	
	['laptop_hacker'] = {
		label = 'PC de Piratage',
		weight = 2000,
		stack = false,
		close = true,
		description = "Un ordinateur portable équipé de logiciels de décryptage pour les systèmes bancaires."
	},

	['thermite'] = {
		label = 'Thermite',
		weight = 1000,
		stack = true,
		close = true,
		description = "Un mélange pyrotechnique qui brûle à très haute température (2500°C)."
	},

	['gold_bar'] = {
		label = 'Lingot d\'or',
		weight = 500,
		stack = true,
		close = true,
		description = "Un lingot d'or pur 24 carats frappé du sceau de la Pacific Standard."
	},

	
	["gasmask"] = {
		label = "Masque a Gaz",
		weight = 100, 
		stack = true,
		close = true, 
	},	
	["cutter"] = {
		label = "Cutter",
		weight = 0.05, 
		stack = true,
		close = true, 
	},
	["kq_meth_lab_kit"] = {
		label = "Kit Meth",
		weight = 500, 
		stack = true,
		close = true, 
	},
	["kq_acetone"] = {
		label = "Acetone",
		weight = 10, 
		stack = true,
		close = true, 
	},	
	["kq_ammonia"] = {
		label = "Ammonia",
		weight = 10, 
		stack = true,
		close = true, 
	},	
	["kq_ethanol"] = {
		label = "Ethanol",
		weight = 10, 
		stack = true,
		close = true, 
	},	
	["kq_lithium"] = {
		label = "Lithium",
		weight = 10, 
		stack = true,
		close = true, 
	},	
		["kq_meth_pills"] = {
		label = "Pille",
		weight = 10, 
		stack = true,
		close = true, 
	},
	["kq_meth_low"] = {
		label = "Meth qualité low",
		weight = 20, 
		stack = true,
		close = true, 
	},	

	["kq_meth_mid"] = {
		label = "Meth qualité mid",
		weight = 30, 
		stack = true,
		close = true, 
	},	
	["kq_meth_high"] = {
		label = "Meth qualité extra",
		weight = 50, 
		stack = true,
		close = true, 
	},
	['kennelretriever'] = {
		label = 'Retriever',
		weight = 5000,
		stack = false,
		close = true,
		description = 'Un chien Retriever loyal',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['kennelwesty'] = {
		label = 'Westy',
		weight = 3000,
		stack = false,
		close = true,
		description = 'Un petit Westy énergique',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['kennelchop'] = {
		label = 'Chop',
		weight = 6000,
		stack = false,
		close = true,
		description = 'Le fidèle Chop',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['kennelhusky'] = {
		label = 'Husky',
		weight = 5500,
		stack = false,
		close = true,
		description = 'Un Husky majestueux',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['kennelpug'] = {
		label = 'Carlin',
		weight = 2500,
		stack = false,
		close = true,
		description = 'Un adorable Carlin',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['kennelshepherd'] = {
		label = 'Berger Allemand',
		weight = 7000,
		stack = false,
		close = true,
		description = 'Un Berger Allemand fidèle',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['kennelrottweiler'] = {
		label = 'Rottweiler',
		weight = 8000,
		stack = false,
		close = true,
		description = 'Un Rottweiler puissant',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['kennelpoodle'] = {
		label = 'Caniche',
		weight = 3000,
		stack = false,
		close = true,
		description = 'Un Caniche élégant',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['kennelcat'] = {
		label = 'Chat',
		weight = 2000,
		stack = false,
		close = true,
		description = 'Un chat indépendant',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['cagedrabbit'] = {
		label = 'Lapin',
		weight = 1500,
		stack = false,
		close = true,
		description = 'Un lapin mignon',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['pet_chicken'] = {
		label = 'Poulet',
		weight = 2000,
		stack = false,
		close = true,
		description = 'Un poulet domestique',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['kennelpig'] = {
		label = 'Cochon',
		weight = 10000,
		stack = false,
		close = true,
		description = 'Un cochon sympathique',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},
	['boeuf'] = {
		label = 'Boeuf',
		weight = 50000,
		stack = false,
		close = true,
		description = 'Un boeuf imposant',
		client = {
			event = 'fb_animals:useAnimalItem'
		}
	},	
	['boombox'] = {
		label = 'Enceinte Boombox',
		weight = 1500,
		stack = false,
		close = true,
	},
	['tv'] = {
		label = 'Télévision',
		weight = 5000, -- Lourd car encombrant
		stack = false,
		close = true,
	},
	['microwave'] = {
		label = 'Micro-ondes',
		weight = 3000,
		stack = false,
		close = true,
	},
	["vandiamond"] = {
		label = "Diamant Brut",
		weight = 5000, 
		stack = true,
		close = true, 
	},	
	["vanpanther"] = {
		label = "Panthére en Diamant",
		weight = 2000, 
		stack = true,
		close = true, 
	},	
	["vannecklace"] = {
		label = "Collier en Diamant",
		weight = 0.05, 
		stack = true,
		close = true, 
	},	
	["vanbottle"] = {
		label = "Bouteille en Diamant",
		weight = 0.05, 
		stack = true,
		close = true, 
	},	
	["painting"] = {
		label = "Tableau",
		weight = 1000, 
		stack = true,
		close = true, 
	},	
	["paintingi"] = {
		label = "Tableau 2",
		weight = 2000, 
		stack = true,
		close = true, 
	},	
	["paintingh"] = {
		label = "Tableau 3",
		weight = 3000, 
		stack = true,
		close = true, 
	},
	["paintingj"] = {
		label = "Tableau 4",
		weight = 5000, 
		stack = true,
		close = true, 
	},
	["goldwatch"] = {
		label = "Montre en Or",
		weight = 500, 
		stack = true,
		close = true, 
	},
	["jewels"] = {
		label = "Bijoux",
		weight = 500, 
		stack = true,
		close = true, 
	},

	["fer"] = {
		label = "Fer",
		weight = 500, 
		stack = true,
		close = true, 
	},

	["tablevide_coke"] = {
		label = "Table à cocaïne",
		weight = 200,
		stack = true,
		close = true,
		description = "Table vide destinée à la presse de cocaïne",
		client = {
			export = "fb_coke.tablevide_coke"
		}
	},

	["machinecoke"] = {
		label = "Presse de cocaïne",
		weight = 1000,
		stack = true,
		close = true,
		description = "Matériel pour la cocaïne",
		client = {
			export = "fb_coke.machinecoke"
		}
	},

	["methylamine_coke"] = {
		label = "Kerosene",
		weight = 100,
		stack = true,
		close = true,
		description = "Agent chimique pour la cocaïne",
		client = {
			export = "fb_coke.methylamine_coke"
		}
	},

	["amoniaque_coke"] = {
		label = "Acide Chloridrique",
		weight = 100,
		stack = true,
		close = true,
		description = "Agent chimique pour la cocaïne",
		client = {
			export = "fb_coke.amoniaque_coke"
		}
	},

	["batterie_coke"] = {
		label = "Amoniaque",
		weight = 300,
		stack = true,
		close = true,
		description = "Batterie pour régler la température",
		client = {
			export = "fb_coke.batterie_coke"
		}
	},

	['tablevide'] = {
		label = 'Table de fabrication vide',
		weight = 5000,
		stack = true,
		close = true,
		description = 'Une table pour fabriquer de la méthamphétamine',
		client = {
			export = 'fb_meth.tablevide'
		}
    },

    ['machinemeth'] = {
        label = 'Machine à méthamphétamine',
        weight = 2000,
        stack = true,
        close = true,
        description = 'Machine pour produire de la méthamphétamine',
        client = {
            export = 'fb_meth.machinemeth'
        }
    },

    ['methylamine'] = {
        label = 'Méthylamine',
        weight = 500,
        stack = true,
        close = true,
        description = 'Composant chimique pour la production de méthamphétamine',
        client = {
            export = 'fb_meth.methylamine'
        }
    },
    ['amoniaque'] = {
        label = 'Amoniaque',
        weight = 500,
        stack = true,
        close = true,
        description = 'Composant chimique pour accélérer la production',
        client = {
            export = 'fb_meth.amoniaque'
        }
    },

    ['batterie'] = {
        label = 'Batterie industrielle',
        weight = 3000,
        stack = true,
        close = true,
        description = 'Batterie pour alimenter l\'équipement de production',
        client = {
            export = 'fb_meth.batterie'
        }
    },

	["cuivre"] = {
		label = "Cuivre",
		weight = 300, 
		stack = true,
		close = true, 
	},
	["argent"] = {
		label = "Argent",
		weight = 700, 
		stack = true,
		close = true, 
	},
	["acier"] = {
		label = "Acier",
		weight = 700, 
		stack = true,
		close = true, 
	},
	['door'] = {
		label = 'Réparation Porte',
		weight = 5.0,
		stack = false,
		close = true,
		client = {
			event = 'benewww:mechanic:usedoor',
		},
	},

	['tlift'] = {
		label = 'Chèvre de levage',
		weight = 5.0,
		stack = false,
		close = true,
		client = {
			event = 'benewww:mechanic:uselift',
		},
	},

	['pontlevage'] = {
		label = 'Pont de levage',
		weight = 5.0,
		stack = false,
		close = true,
		client = {
			event = 'benewww:mechanic:usepontlevage',
		},
	},

	['chlevage'] = {
		label = 'Chèvre de levage',
		weight = 5.0,
		stack = false,
		close = true,
		client = {
			event = 'benewww:mechanic:usechevre',
		},
	},
	["fonte"] = {
		label = "Fonte",
		weight = 200, 
		stack = true,
		close = true, 
	},
	["stingray_device"] = {
		label = "Stingray Device",
		weight = 1000, 
		stack = false,
		close = false,
		client = {
			export = 'wiretap.use'
		}
	},
	['patate'] = {
		label = 'Pomme de terre',
		weight = 120,
		stack = true,
		close = true,
		description = nil,
	},

	['empty_cup'] = {
		label = 'Gobelet',
		weight = 150,
		stack = true,
		close = true,
		description = nil,
	},	
	['ice'] = {
		label = 'Glacon',
		weight = 150,
		stack = true,
		close = true,
		description = nil,
	},	
	['viande_1'] = {
		label = 'Steak haché cru',
		weight = 200,
		stack = true,
		close = true,
		description = nil,
	},

	['cheese'] = {
		label = 'Cheddar',
		weight = 200,
		stack = true,
		close = true,
		description = nil,
	},
	['poulet'] = {
		label = 'Chicken',
		weight = 200,
		stack = true,
		close = true,
		description = nil,
	},
	['bacon'] = {
		label = 'bacon',
		weight = 200,
		stack = true,
		close = true,
		description = nil,
	},
	['salade'] = {
		label = 'Salade',
		weight = 200,
		stack = true,
		close = true,
		description = nil,
	},
	['tomato'] = {
		label = 'Tomate',
		weight = 200,
		stack = true,
		close = true,
		description = nil,
	},
	['buns'] = {
		label = 'Pain Hamburger',
		weight = 200,
		stack = true,
		close = true,
		description = nil,
	},
	['steak'] = {
		label = 'Steak cuit',
		weight = 180,
		stack = true,
		close = true,
		description = nil,
	},
	["drill"] = {
		label = "Perceuse containeur",
		weight = 1000, 
		stack = true,
		close = true, 
	},
	['decrypt_key'] = {
		label = 'Clé de décryptage',
		weight = 0,
		stack = false,
		close = true,
		consume = 1,
		client = { export = 'fb_bankrobbery.decrypt_key' }
	},

	['drill2'] = {
		label = 'Foreuse',
		weight = 0,
		stack = false,
		close = true,
		consume = 0,
		client = { export = 'fb_bankrobbery.drill2' }
	},
	["raisin"] = {
		label = "Raisin",
		weight = 200, 
		stack = true,
		close = true, 
	},
	['jusraisin'] = {
		label = 'Jus de Raisin',
		weight = 500.0,
		consumable = true,
		stack = true,
		close = false,
		degrade = 5880,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = 'prop_ld_flow_bottle', 
			pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 2500
		},
	},
	['vine'] = {
		label = 'Vin',
		weight = 200,
		stack = true,
		close = true,
		consume = 0.2, -- % de l’item consommé (si stackable)
		client = {
			status = { thirst = 200000, drunk = 250000 }, -- hydrate + ivresse
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' }, -- animation boire
			prop = { model = `prop_wine_bot_01`, bone = 18905, pos = vec3(0.13, 0.05, 0.02), rot = vec3(-120.0, -100.0, 0.0) },
			usetime = 5000,
			export = 'ox_inventory.vineEffect'
		}
	},
	["bouteillevide"] = {
		label = "Bouteille Vide",
		weight = 200, 
		stack = true,
		close = true, 
	},

	['lockpick'] = {
        label = 'Lockpick',
        weight = 150,
        stack = true,
        close = true, 
        client = {
            export = 'nz_lockpicking.useLockpick'
        }
    },

	['lockpickhouse'] = {
		label = 'Crochet de maison',
		weight = 160,
		stack = true,
		close = true,
		description = 'Un outil spécialisé pour crocheter les serrures de maison.',
	},

	['simcard'] = {
        label = 'Carte Sim',
        weight = 50,
        stack = false,
        close = true,
        consume = 0,
        server = { export = "lb-phone-simcards.simcard" },
    },

	['water'] = {
		label = 'Bouteille d\'Eau',
		weight = 500.0,
        drop = { model = 'prop_ld_flow_bottle' },
		consumable = true,
		stack = true,
		close = false,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = 'prop_ld_flow_bottle', 
			pos = vec3(0.03, 0.03, 0.02), rot = vec3(0.0, 0.0, -1.5) },
			usetime = 2500,
			export = 'fb_drugs.water'
		},
	},

	['purplelight'] = {
		label = "Lumière violette",
		weight = 1000,
		stack = true,
		close = true,
		description = "Une lampe spéciale émettant une lumière violette idéale pour la croissance des plantes.",
		consume = 0,
		client = {
			export = 'fb_drugs.purplelight'
		}
	},

	['flowerpot'] = {
		label = 'Pot de Fleurs',
		weight = 500,
		stack = true,
		close = true,
		description = "Un pot pour cultiver des plantes",
		client = {
			event = 'fb_drugs:placePot',
		},
	},

	['fertilizer'] = {
		label = 'Fertilisant',
		weight = 100,
		stack = true,
		close = true,
		description = "Fertilisant pour vos plantes",
		client = {
			export = "fb_drugs.fertilizer"  
		}
	},
	
	['fan'] = {
		label = 'Ventilateur',
		weight = 3500,
		stack = false,
		consume = 0,
		client = {
			event = 'fb_drugs:useFan'
		}
	},
	['weed_nutrition'] = {
		label = 'Engrais',
		weight = 300,
		stack = true,
		close = true,
		description = "Nutrition pour vos plantes",
		client = {
			event = 'fb_drugs:useNutrition',
		},
	},

    ['coke_seed'] = {
		label = 'Graine de coke',
		weight = 100,
		stack = true,
		close = true,
		description = 'Une graine de cocaïne à planter',
		client = {
			export = 'fb_drugs.coke_seed'
		}
	},
	['weed_seed'] = {
		label = 'Graine de chanvre',
		weight = 100,
		stack = true,
		close = true,
		description = 'Une graine de carotte à planter',
		client = {
			export = 'fb_drugs.weed_seed'
		}
	},

	['sechoir'] = {
		label = "Séchoir à Cannabis",
		weight = 1000,
		stack = true,
		close = true,
		description = "Un séchoir pour faire sécher votre cannabis.",
		consume = 0,
		client = {
			export = 'fb_drugs.sechoir'
		}
	},
	['cartetresor'] = {
		label = 'Carte au Trésor',
		weight = 100,
		stack = true,
		close = true,
		client = {
			event = 'tresor:useCartetresor',
			usetime = 2500,
		}
	},

	['bandage'] = {
		label = 'Bandage',
		weight = 115,
		client = {
			anim = { dict = 'missheistdockssetup1clipboard@idle_a', clip = 'idle_a', flag = 49 },
			prop = { model = `prop_rolled_sock_02`, pos = vec3(-0.14, -0.14, -0.08), rot = vec3(-50.0, -50.0, 0.0) },
			disable = { move = true, car = true, combat = true },
			usetime = 2500,
		}
	},

	['sabot_vehicule'] = {
		label = 'Sabot de véhicule',
		weight = 1000,
		stack = true,
		close = true,
		description = 'Un sabot pour immobiliser les véhicules',
		client = {
			image = 'sabot_vehicule.png',
			anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' },
			usetime = 2500,
		}
	},

	['cle_sabot'] = {
		label = 'Clé de sabot',
		weight = 200,
		stack = true,
		close = true,
		description = 'Permet de retirer un sabot de véhicule',
		client = {
			image = 'cle_sabot.png',
			anim = { dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@', clip = 'machinic_loop_mechandplayer' },
			usetime = 2500,
		}
	},

	['mask'] = {
		label = 'Masque',
		weight = 100,
		stack = false,
	},

	['gas_mask'] = {
    	label = 'Masque à Gaz',
    	weight = 100,
    	stack = true,
    	close = true,
    	description = 'Protège contre les gaz toxiques.'
	},

	['hat'] = {
		label = 'Chapeaux',
		weight = 100,
		stack = false,
	},

	
	['cb'] = {
		label = 'Carte Bancaire',
		weight = 100,
		stack = false,
	},

	['earrings'] = {
		label = 'Boucles d oreilles',
		weight = 100,
		stack = false,
	},

	['glasses'] = {
		label = 'Lunettes',
		weight = 100,
		stack = false,
	},

	['chain'] = {
		label = 'Chaine',
		weight = 100,
		stack = false,
	},

	['undershirt'] = {
		label = 'Tee Shirt',
		weight = 100,
		stack = false,
	},

	['jacket'] = {
		label = 'Veste',
		weight = 100,
		stack = false,
	},

	['bodyarmor'] = {
		label = 'Gillet Par Balle',
		weight = 100,
		stack = false,
	},

	['bracelet'] = {
		label = 'Bracelet',
		weight = 100,
		stack = false,
	},

	['watch'] = {
		label = 'Montres',
		weight = 100,
		stack = false,
	},

	['bag'] = {
		label = 'Sac',
		weight = 100,
		stack = false,
		server = {
			export = 'ox_inventory.useBag'
		},
		buttons = {
			{
				label = 'Equiper le sac',
				action = function(slot)
					TriggerServerEvent('ox_inventory:useItem', slot)
				end
			}
		}
	},

	['pants'] = {
		label = 'Pantalon',
		weight = 100,
		stack = false,
	},

	['shoes'] = {
		label = 'Chaussure',
		weight = 100,
		stack = false,
	},

	['gloves'] = {
		label = 'Gants',
		weight = 100,
		stack = false,
	},

	['trombone'] = {
		label = 'Trombone',
		weight = 100,
		stack = false,
	},

	['burger'] = {
		label = 'Burger',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez mangé un burger'
		},
	},
	['cheeseburger'] = {
		label = 'Cheeseburger',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 250000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez mangé un cheeseburger'
		},
	},
	['doublecheese'] = {
		label = 'Doublecheese',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 300000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez mangé un doublecheese'
		},
	},
	['cheesebacon'] = {
		label = 'Cheesebacon',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 300000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez mangé un cheesebacon'
		},
	},
	['chickenburger'] = {
		label = 'Chicken Burger',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 300000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez mangé un chicken burger'
		},
	},
	['frites'] = {
		label = 'Frites',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez mangé des frites'
		},
	},
	['fritecheese'] = {
		label = 'Frites cheddar',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 250000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez mangé des frites cheddar'
		},
	},
	['fritesbacon'] = {
		label = 'Frite bacon cheddar',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 300000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez mangé des frites cheddar bacon'
		},
	},
	['menu'] = {
		label = 'Menu',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 250000, thirst = 250000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez consommé un menu'
		},
	},
	['menudouble'] = {
		label = 'Menu Double',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 500000, thirst = 500000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez consommé un doublemenu'
		},
	},
	['menu_xl'] = {
		label = 'Menu XL',
		weight = 220,
		degrade = 2880,
		client = {
			status = { hunger = 1000000, thirst = 1000000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez consommé un menu XL'
		},
	},
	['tacos'] = {
		label = 'Tacos',
		weight = 220,
		degrade = 2,
		client = {
			status = { hunger = 200000 },
			anim = 'eating',
			prop = 'burger',
			usetime = 2500,
			notification = 'Vous avez consommé un tacos'
		},
	},

	['sprunk'] = {
		label = 'Sprunk',
		weight = 350,
		client = {
			status = { thirst = 200000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_can_01`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 2500,
			notification = 'Vous avez bu un sprunk'
		}
	},
	['coca'] = {
		label = 'Cola',
		weight = 350,
		client = {
			status = { thirst = 250000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_can_01`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 2500,
			notification = 'Vous avez bu un cola'
		}
	},

		['icedcoffee'] = {
		label = 'Coffee',
		weight = 350,
		client = {
			status = { thirst = 250000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_can_01`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 2500,
			notification = 'Vous avez bu un café'
		}
	},

	['soda'] = {
		label = 'Soda',
		weight = 350,
		client = {
			status = { thirst = 300000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_can_01`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 2500,
			notification = 'Vous avez bu un soda'
		}
	},
	['sprite'] = {
		label = 'Sprite',
		weight = 350,
		client = {
			status = { thirst = 300000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_ld_can_01`, pos = vec3(0.01, 0.01, 0.06), rot = vec3(5.0, 5.0, -180.5) },
			usetime = 2500,
			notification = 'Vous avez bu un sprite'
		}
	},
	['certificat_medical'] = {
		label = 'Certificat Médical',
		weight = 100,
		stack = false,
	    client = {
			export = 'openMedicDossierUI'
        }
	},

	['healthrecord'] = {
    	label = 'Dossier Médical',
    	weight = 1000,
    	stack = false,
   		close = true,
    	description = 'Un dossier contenant les informations médicales d\'un individu.',
    	consume = 0,
    	server = {
        	export = 'healthrecord.useItem'
    	}
	},
	
	['digitalid'] = {
		label = 'Lecteur d\'Empreinte',
		weight = 500,
		stack = false,
		close = true, -- Ferme l'inventaire après utilisation
		description = 'Permet d\'identifier une personne via ses empreintes digitales',
		client = {
			export = 'ex_DigitalID.digitalID' -- Appelle une fonction côté client
		}
	},
    

	['parachute'] = {
		label = 'Parachute',
		weight = 8000,
		stack = false,
		client = {
			anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
			usetime = 1500
		}
	},

	['garbage'] = {
		label = 'Garbage',
	},

	['paperbag'] = {
		label = 'Paper Bag',
		weight = 1,
		stack = false,
		close = false,
		consume = 0
	},


	["card_sasp"] = {
        label = "Carte SASP",
        stack = false,
    },

	['carkeys'] = {
		label = 'Car Key',
		weight = 500,
		stack = true,
		client = {
			event = 'sy_carkeys:llavesindatos'
		}
	},

	['fb_contract'] = {
		label = 'Contrat de Banque',
		weight = 100,
		stack = false,
		close = true,
		description = "Un contrat contenant des codes d'accès sécurisés.",
		client = {
			event = 'fb_bankrobbery:useContractItem'
		}
	},
	
	['contrat_vierge'] = {
        label = 'Contrat Vierge',
        weight = 50,
        stack = true,
        close = true,
        description = 'Un contrat vierge à remplir',
        client = {
            export = 'fb_contract.contrat_vierge'
        }
    },

    ['contrat'] = {
        label = 'Contrat Signé',
        weight = 50,
        stack = false,
        close = true,
        description = 'Un contrat officiel signé',
        client = {
            export = 'fb_contract.contrat'
        }
    },

	['id_card'] = {
		label = 'Carte D\'identité',
		weight = 100,
		stack = false,
		close = true,
		client = {
			event = '_CH:_CH_OPEN_ID_CARD',
		}
	},

	['driver_license'] = {
		label = 'Permis de conduire',
		weight = 100,
		stack = false,
		close = true,
		client = {
			event = '_CH:_CH_OPEN_ID_CARD',
		}
	},
	['ppa'] = {
		label = 'Permis de port d arme',
		weight = 100,
		stack = false,
		close = true,
		client = {
			event = '_CH:_CH_OPEN_ID_CARD',
		}
	},
	["tablet"] = {
		label = "Tablet",
		weight = 840,
		stack = false,
		consume = 0,
		client = {
			event = "tablet:toggleOpen"
		}
	},
	['cpd_card'] = {
		label = 'Carte LAPD',
		weight = 100,
		stack = false,
		close = true,
		client = {
			event = '_CH:_CH_OPEN_ID_CARD',
		}
	},

	['facture'] = {
		label = 'Facture',
		weight = 100,
		stack = false,
		close = true,
		description = nil,
	},

	['card_grise'] = {
		label = 'Carte Grise',
		weight = 100,
		stack = false,
		close = true,
		client = {
			event = '_CH:_CH_OPEN_ID_CARD',
		}
	},

	['vehicle_card'] = {
		label = 'Carte Grise',
		weight = 100,
		stack = false,
		close = true,
		client = {
			event = '_CH:_CH_OPEN_ID_CARD',
		}
	},

	['lawyerpass'] = {
		label = 'Carte D\'avocat',
		weight = 100,
		stack = false,
		close = true,
		description = "Carte D\'avocat de Chicago",
		client = { image = 'lawyerpass.png' }
	},


	['ambulance_card'] = {
		label = 'Carte de Medecin',
		weight = 100,
		stack = false,
		close = true,
		description = "Carte de Medecin de Chicago",
		client = { image = 'ambulance_card.png' }
	},

	['gouvernement_card'] = {
		label = 'Carte gouvernemental',
		weight = 100,
		stack = false,
		close = true,
		description = "Carte gouvernemental de Chicago",
		client = { image = 'gouvernement_card.png' }
	},

	['chasse_card'] = {
		label = 'Permis de chasse',
		weight = 100,
		stack = false,
		close = true,
		description = "Permis de chasse de Chicago",
		client = { image = 'hunting_license.png' }
	},

	['belier'] = {
		label = "Bélier",
		weight = 1000,
        stack = false,
	},
	['warehouse_key'] = {
		label = 'Portes Clés',
		weight = 100,
	},

	['sealed_evidence_bag'] = {
		label = 'Douille',
		weight = 200,
		stack = false,
		close = true,
		description = 'Une douille de balle ramassée sur une scène de crime.',
		consume = 0,
		client = { export = 'xelo_douille:onUseDouille' },
	--	server = { export = 'xelo_douille:onUseDouille' }
	},

	['panties'] = {
		label = 'Knickers',
		weight = 10,
		consume = 0,
		client = {
			status = { thirst = -100000, stress = -25000 },
			anim = { dict = 'mp_player_intdrink', clip = 'loop_bottle' },
			prop = { model = `prop_cs_panties_02`, pos = vec3(0.03, 0.0, 0.02), rot = vec3(0.0, -13.5, -1.5) },
			usetime = 2500,
		}
	},

	['phone'] = {
		label = 'Phone',
		weight = 190,
		stack = false,
		close = true,
		consume = 0,
		description = "Un téléphone mobile",
	},

	['money'] = {
		label = 'Money',
	},

	['radio'] = {
		label = 'Radio',
		weight = 1000,
		stack = false,
		allowArmed = true,  -- ❌ ne peut PAS être utilisé si le joueur a une arme à la main
		client = {
			export = 'fb_ui.useRadio'  -- ✅ PAS besoin que le fichier soit client.lua, juste que le nom de ressource soit bon
		}
	},

	['armour'] = {
		label = 'Gillet Par Balle',
		weight = 3000,
		stack = false,
		client = {
			anim = { dict = 'clothingshirt', clip = 'try_shirt_positive_d' },
			usetime = 3500
		}
	},

	["alive_chicken"] = {
		label = "Living chicken",
		weight = 100,
		stack = true,
		close = true,
	},

	["blowpipe"] = {
		label = "Blowtorch",
		weight = 2,
		stack = true,
		close = true,
	},

	["bread"] = {
		label = "Pain",
		weight = 100,
		stack = true,
		degrade = 2880,
		close = true,
	},

	["cannabis"] = {
		label = "Cannabis",
		weight = 3,
		stack = true,
		close = true,
	},

	["carokit"] = {
		label = "Body Kit",
		weight = 300,
		stack = true,
		close = true,
	},

	["carotool"] = {
		label = "Tools",
		weight = 200,
		stack = true,
		close = true,
	},

	["cloth"] = {
		label = "Tenue",
		weight = 100,
		stack = true,
		close = true,
	},

	["copper"] = {
		label = "Copper",
		weight = 100,
		stack = true,
		close = true,
	},

	["cutted_wood"] = {
		label = "Cut wood",
		weight = 100,
		stack = true,
		close = true,
	},

	["diamond"] = {
		label = "Diamant",
		weight = 3000,
		stack = true,
		close = true,
	},

	["essence"] = {
		label = "Gas",
		weight = 3000,
		stack = true,
		close = true,
	},

	["fabric"] = {
		label = "Fabric",
		weight = 1,
		stack = true,
		close = true,
	},

	["fish"] = {
		label = "Fish",
		weight = 1000,
		stack = true,
		close = true,
		degrade = 1500,
	},

	["fixkit"] = {
		label = "Repair Kit",
		weight = 1000,
		stack = true,
		close = true,
	},

	["fixtool"] = {
		label = "Repair Tools",
		weight = 1000,
		stack = true,
		close = true,
	},

	["gazbottle"] = {
		label = "Gas Bottle",
		weight = 2000,
		stack = true,
		close = true,
	},

	["gold"] = {
		label = "Gold",
		weight = 3000,
		stack = true,
		close = true,
	},
	["pepitegold"] = {
		label = "Pepite d'or",
		weight = 500,
		stack = true,
		close = true,
	},
	["iron"] = {
		label = "Iron",
		weight = 1000,
		stack = true,
		close = true,
	},

	["marijuana"] = {
		label = "Marijuana",
		weight = 2000,
		stack = true,
		close = true,
	},

	["medikit"] = {
		label = "Medikit",
		weight = 2000,
		stack = true,
		close = true,
	},

	["packaged_chicken"] = {
		label = "Chicken fillet",
		weight = 3000,
		stack = true,
		close = true,
	},

	["packaged_plank"] = {
		label = "Packaged wood",
		weight = 1,
		stack = true,
		close = true,
	},

	["petrol"] = {
		label = "Oil",
		weight = 1000,
		stack = true,
		close = true,
	},

	['camera'] = {
        label = 'appareil photo',
        weight = 1000,
        stack = true,
        close = true, 
        client = {
            export = 'fb_cam.camera',
        },
    },

	['sdcard'] = {
        label = 'carte sd',
        weight = 100,
        stack = false,
        close = true, 
        client = {
            export = 'fb_cam.sdcard',
        },
    },

	["petrol_raffin"] = {
		label = "Processed oil",
		weight = 1,
		stack = true,
		close = true,
	},

	["slaughtered_chicken"] = {
		label = "Slaughtered chicken",
		weight = 1,
		stack = true,
		close = true,
	},

	["stone"] = {
		label = "Stone",
		weight = 1,
		stack = true,
		close = true,
	},

	["washed_stone"] = {
		label = "Washed stone",
		weight = 1,
		stack = true,
		close = true,
	},

	["wood"] = {
		label = "Wood",
		weight = 1000,
		stack = true,
		close = true,
	},

	["wool"] = {
		label = "Wool",
		weight = 1000,
		stack = true,
		close = true,
	},
	["spray"] = {
		label = "Spray",
		weight = 1,
		stack = true,
		close = true,
	},
	
	["spray_remover"] = {
		label = "Spray Remover",
		weight = 1,
		stack = true,
		close = true,
	},

	['stethoscope'] = {	
        label = 'stethoscope',
        weight = 500,
        stack = true,
		client = {
			export = 'nz_medic.OpenMedicOnClosestPlayer'
		}  
    },

	["pochonweed"] = {
		label = "Pochon de Weed",
		weight = 300,
		stack = true,
		close = true,
	},
	
	["pochonamensia"] = {
		label = "Pochon d'Amnesia",
		weight = 300,
		stack = true,
		close = true,
	},
	
	["coke"] = {
		label = "Cocaine",
		weight = 200,
		stack = true,
		close = true,
	},

	["weed"] = {
		label = "Weed",
		weight = 200,
		stack = true,
		close = true,
	},
	["weedseche"] = {
		label = "Amnesia",
		weight = 200,
		stack = true,
		close = true,
	},
	["meth"] = {
		label = "Méthamphétamine",
		weight = 200,
		stack = true,
		close = true,
	},

	["pochonmeth"] = {
		label = "Pochon de méthamphétamine",
		weight = 500,
		stack = true,
		close = true,
	},
	["uvlight"] = {
		label = "UV Flashlight",
		weight = 100,
		stack = true,
		close = true,
	},

	["pochoncoke"] = {
		label = "Pochon de Cocaine",
		weight = 500,
		stack = true,
		close = true,
	},

	["black_phone"] = {
		label = "Black Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["white_phone"] = {
		label = "White Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["blue_phone"] = {
		label = "Blue Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["wet_white_phone"] = {
		label = "Wet White Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["wet_red_phone"] = {
		label = "Wet Red Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["phone_hack"] = {
		label = "Phone Hack",
		weight = 10,
		stack = true,
		close = true,
	},

	["phone_module"] = {
		label = "Phone Module",
		weight = 10,
		stack = true,
		close = true,
	},

	["classic_phone"] = {
		label = "Classic Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["powerbank"] = {
		label = "Power Bank",
		weight = 10,
		stack = true,
		close = true,
	},

	["stretcher"] = {
		label = "stretcher",
		weight = 100,
		stack = true,
		close = true,
	},

	["red_phone"] = {
		label = "Red Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["wet_black_phone"] = {
		label = "Wet Black Phone",
		weight = 10,
		stack = true,
		close = true,
	},
	['clef_casier'] = {
		label = 'Clé Casier',
		weight = 100,
		stack = false, -- TRÈS IMPORTANT pour que chaque metadata soit unique
		description = 'Clé liée à un coffre multi-chest.',
		client = {
			image = 'clef_multichest.png',
		}
	},
	['clef_multichest'] = {
		label = 'Clé Multi-Chest',
		weight = 100,
		stack = false, -- TRÈS IMPORTANT pour que chaque metadata soit unique
		description = 'Clé liée à un coffre multi-chest.',
		client = {
			image = 'clef_multichest.png',
		}
	},
	['clef_maison'] = {
		label = 'Clé Maison',
		weight = 100,
		stack = false, -- TRÈS IMPORTANT pour que chaque metadata soit unique
		description = 'Clé liée à un appartement',
		client = {
			image = 'clef_maison.png',
		}
	},
	['clef_porte'] = {
		label = 'Clé de Porte',
		weight = 100,
		stack = false, -- TRÈS IMPORTANT pour que chaque metadata soit unique
		description = 'Clé liée à une porte',
		client = {
			image = 'clef_porte.png',
		}
	},
	["key_chain"] = {
		label = "Porte Clés",
		weight = 1000,
		stack = true,
		close = true,
	},
	["portedocument"] = {
		label = "Porte Documents",
		weight = 1000,
		stack = true,
		close = true,
	},
	["wallet"] = {
		label = "Portefeuille",
		weight = 1000,
		stack = true,
		close = true,
	},
	["npaper"] = {
		label = "Papier",
		weight = 100,
		stack = true,
		close = true,
	},
	["clepolice"] = {
		label = "Clé Police",
		weight = 100,
		stack = true,
		close = true,
	},
	["Clé Propriété"] = {
		label = "key_property",
		weight = 100,
		stack = true,
		close = true,
	},
	["menottes"] = {
		label = "Menottes",
		weight = 100,
		stack = true,
		close = true,
	},	
	["key_menotte"] = {
		label = "Clé Menottes",
		weight = 100,
		stack = true,
		close = true,
	},
	['postit'] = {
		label = 'Post-it',
		weight = 0,             -- pas de poids
		stack = false,          -- chaque post-it est unique (pour le metadata)
		close = true,           -- ferme l’inventaire après usage
		description = 'Un petit papier autocollant',
		client = {
			-- Associe l’item à la fonction export "usePostIt"
			export = 'ex_Postit.usePostIt'
		}
	},
	
	["green_phone"] = {
		label = "Green Phone",
		weight = 100,
		stack = true,
		close = true,
	},
	["fanta"] = {
		label = "Fanta",
		weight = 100,
		stack = true,
		close = true,
	},

	['evidence_case'] = {
        label = 'echantillon de douille',
        weight = 500,
        stack = false, 
    },
	['evidence_projectil'] = {
        label = 'Projectile de balle',
        weight = 500,
        stack = false, 
    },
	['evidence_blood'] = {
        label = 'echantillon de sang',
        weight = 500,
        stack = false, 
    },
	['evidence_annalyse'] = {	
        label = 'Raport d\'analyse',
        weight = 500,
        stack = false, 
		client = {  
			export = 'nz_scientifique.showAnnalyse'
		}
    }, 
	
	['notepad'] = {
		label = 'Bloc-notes',
		weight = 100,
		stack = false,
		consume = 0,
		description = 'Un bloc-notes pour écrire des notes.',
		client = {
			use = function()
				print("Bloc-notes utilisé") -- Vérification console
		
				local notepadItem = exports.ox_inventory:Search('slots', 'notepad')[1]
				if not notepadItem then
					print("Aucun bloc-notes trouvé dans l'inventaire")
					return
				end
		
				local text = notepadItem.metadata and notepadItem.metadata.signed_text or ""
				print("Texte récupéré : ", text)
		
				TriggerEvent('nui:fb_notepad:open', text, false)
			end,
		},		
		metadata = {
			signed_text = nil,
			signed_at = nil
		},
	},
	["wet_pink_phone"] = {
		label = "Wet Pink Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["gold_phone"] = {
		label = "Gold Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["greenlight_phone"] = {
		label = "Green Light Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["pink_phone"] = {
		label = "Pink Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["drone_flyer_1"] = {
		label = "Basic Drone 1",
		weight = 1,
		stack = true,
		close = true,
	},

	["drone_flyer_2"] = {
		label = "Basic Drone 2",
		weight = 1,
		stack = true,
		close = true,
	},

	["drone_flyer_3"] = {
		label = "Basic Drone 3",
		weight = 1,
		stack = true,
		close = true,
	},

	["drone_flyer_4"] = {
		label = "Advanced Drone 1",
		weight = 1,
		stack = true,
		close = true,
	},

	["drone_flyer_5"] = {
		label = "Advanced Drone 2",
		weight = 1,
		stack = true,
		close = true,
	},

	["drone_flyer_6"] = {
		label = "Advanced Drone 3",
		weight = 1,
		stack = true,
		close = true,
	},

	["drone_flyer_7"] = {
		label = "Police Drone",
		weight = 1,
		stack = true,
		close = true,
	},

	["wet_blue_phone"] = {
		label = "Wet Blue Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["wet_classic_phone"] = {
		label = "Wet Classic Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["wet_gold_phone"] = {
		label = "Wet Gold Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["wet_greenlight_phone"] = {
		label = "Wet Green Light Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["wet_green_phone"] = {
		label = "Wet Green Phone",
		weight = 10,
		stack = true,
		close = true,
	},

	["wet_phone"] = {
		label = "Wet Phone",
		weight = 10,
		stack = true,
		close = true,
	},

		["ammo_pistol_box"] = {
		label = "Boîte de munitions (Pistolet)",
		weight = 200,
		stack = true,
		close = true,
		consume = 1,
		client = {
			usetime = 2500,
			anim = { dict = 'mp_arresting', clip = 'a_uncuff' },
		}
	},
	["ammo_smg_box"] = {
		label = "Boîte de munitions (SMG)",
		weight = 250,
		stack = true,
		close = true,
		consume = 1,
		client = {
			usetime = 2500,
			anim = { dict = 'mp_arresting', clip = 'a_uncuff' },
		}
	},
	["ammo_rifle_box"] = {
		label = "Boîte de munitions (Rifle)",
		weight = 300,
		stack = true,
		close = true,
		consume = 1,
		client = {
			usetime = 2500,
			anim = { dict = 'mp_arresting', clip = 'a_uncuff' },
		}
	},
	["ammo_shotgun_box"] = {
		label = "Boîte de munitions (Fusil à pompe)",
		weight = 350,
		stack = true,
		close = true,
		consume = 1,
		client = {
			usetime = 2500,
			anim = { dict = 'mp_arresting', clip = 'a_uncuff' },
		}
	},
	
	["clothe"] = {
		label = "Cloth",
		weight = 1,
		stack = true,
		close = true,
	},

	["assaultrifle_canon"] = {
		label = "Canon fusil d assaut",
		weight = 200,
		stack = true,
		close = false,
	},	

	["assaultrifle_clip"] = {
		label = "Chargeur fusil d assaut",
		weight = 300,
		stack = true,
		close = false,
	},	

	["assaultrifle_cross"] = {
		label = "Cross fusil d assaut",
		weight = 300,
		stack = true,
		close = false,
	},	

	["assaultrifle_main"] = {
		label = "Garde main fusil d'assaut",
		weight = 500,
		stack = true,
		close = false,
	},
	
	["assaultrifle_poignee"] = {
		label = "Poignée fusil d'assaut",
		weight = 300,
		stack = true,
		close = false,
	},
}

return baseItems