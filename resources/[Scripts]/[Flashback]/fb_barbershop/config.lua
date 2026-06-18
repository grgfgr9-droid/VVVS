Config = {}
Configk2rUI = {}

Config.Resource = 'fb_ui'-- Nom de votre fb_ui laissez fb_ui pour eviter les erreurs 

Config.Jobs = true --si il et true que le job peut interagir avec l'interface et si il et sur false tout le monde peut interagir avec l'interface 

Config.Framework = "es_extended"

Config.Prices = { -- prix par categories
    hair = 200,
    beard = 150,
    eyebrows = 100,
    makeup = 180,
    lipstick = 120,
    chestHair = 100,
    blush = 80,
    bodyBlemish = 60,
    hairTattoo = 250
}

Config.Commandopen = 'hairmenu' -- commande pour ouvrir le menu

Config.BuilderRoles = { -- mettez true ou false suivant les roles qui peuvent avoir acces au menu build
    dev = true,
    admin = true,
    superadmin = true,
    owner = true,
    moderator = true
}

Config.Commandbuild = 'hairbuild' -- commande pour ouvrir le menu de build pour creer un point pour un tattoo

Config.Helpnotif = "Appuyez sur ~INPUT_CONTEXT~ pour accéder au salon de coiffure" -- texte pour ouvrir le menu
