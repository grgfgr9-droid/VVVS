Locales = {}

-- Translate the script to your language here
-- Just copy the English table, rename the key to your language and translate the values, then set the locale in the config to your language

-- English
Locales["en"] = {
	menu = {
		title = "Voulez-vous jouer à Pierre, Papier, Ciseaux ?",
		menuYes = "Oui",
		menuNo = "Non",
	},
	notify = {
		Requested = "Vous avez demandé une partie de Roche, Papier, Ciseaux avec %s", -- %s est le nom du joueur
		Accepted = "%s a accepté votre demande", -- %s est le nom du joueur
		Choose = "Veuillez choisir Roche, Papier ou Ciseaux",
		NobodyClose = "Personne n'est assez proche pour jouer avec vous",
		Won = "Vous avez gagné !",
		Lost = "Vous avez perdu !",
		Tie = "C'est un match nul !",
        Cooldown = "Vous ne pouvez pas utiliser la commande avant %s secondes !", -- %s est le temps de refroidissement restant
	},
}


-- Česky
Locales["cs"] = {
	menu = {
		title = "Chceš si zahrát kámen, nůžky, papír?",
		menuYes = "Ano",
		menuNo = "Ne",
	},
	notify = {
		Requested = "Požádal jste o hru kámen, nůžky, papír s %s",
		Accepted = "%s přijmul vaší žádost",
		Choose = "Vyber si kámen, nůžky nebo papír",
		NobodyClose = "Nikdo není dost blízko, aby s vámi mohl hrát",
		Won = "Vyhrál jsi!",
		Lost = "Prohrál jsi!",
		Tie = "Je to remíza!",
        Cooldown = "Tento příkaz nemůžeš použít dalších %s vteřin!",
	},
}