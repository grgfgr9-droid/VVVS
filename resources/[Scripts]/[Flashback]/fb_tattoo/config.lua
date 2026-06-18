Config = {}
Configk2rUI = {}

Config.MaxTattoos = 10 -- Nombre maximum de tatouages par joueur
Config.DefaultTattooPrice = 500 -- Prix par défaut pour un tatouage

Config.Resource = 'fb_ui'-- Nom de votre fb_ui laissez fb_ui pour eviter les erreurs 

Config.Framework = "es_extended"


Config.BuilderRoles = { -- mettez true ou false suivant les roles qui peuvent avoir acces au menu build
    dev = true,
    admin = true,
    superadmin = true,
    owner = true,
    moderator = true,
    chef = true,
    responsable = true
}


Config.Commandbuild = 'tattoobuild' -- commande pour ouvrir le menu de build pour creer un point pour un tattoo

Config.CommandTattoo = {
    name = 'tattoomenu', -- nom de la commande pour ouvrir le menu sans
    active = true      -- true = activée, false = désactivée
}