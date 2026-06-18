--[[

    MERCI A VOUS D'AVOIR ACHETE CE SCRIPT ! FAIT PAR TOAD, SI VOUS AVEZ DES QUESTIONS SUR LE SCRIPT, VOUS POUVEZ ME CONTACTER SUR DISCORD : https://discord.gg/5Dru2UeCSk (en cours de création) 
    ou sur discord : https://discord.gg/chinaleak

    LES COMMANDES POUR LES BUILDERS : 
    /buildergarage ouvre le menu pour créer les garages
    /builderfouriere ouvre le menu pour les fourrières

    AVANT DE DEMANDER DE L'AIDE MERCI DE BIEN LIRE CHAQUE COMMENTAIRE A COTER DES CONFIGS !
]]

Configk2rUI = {}

Configk2rUI.Menu = {
    CouleurBouton = { R = 173, G = 36, B = 36},
    DegraderBanniere = { R = 138, G = 43, B = 226}
}


Config = {
    Framework = 'es_extended',  -- seulement le nom de votre framework là donc es_extended de base ou si le nom est different merci de le changer !

    OrgaType = 'ex_gang', -- Type d'organisation: 'job2', 'gang' ou 'ex_gang' (pour le système d'Exost) selon votre système d'organisation

    Groups = {
        Mode = 'database', -- 'export' pour utiliser un export, 'database' pour la table SQL
        Export = {
            resource = 'ZoneIllegales',
            functionName = 'GetPlayerGroupId'
        },
        Database = {
            table = 'ex_GroupsPlayer',
            identifierColumn = 'identifier',
            groupIdColumn = 'group_id'
        }
    },
    
    StyleMenu = 'rageui', -- Style de menu à utiliser: 'menulib' pour ma lib ou , 'rageui' pour RageUI v2
    
    Locker = {
        AdminGroups = {
            ['admin'] = true, -- check des perms qui peuvent ouvrir le builder 
            ['superadmin'] = true -- check des perms qui peuvent ouvrir le builder 
        },
        AuthorizedIdentifiers = {
            ['b0c60921301368fcbf77f97465d4c9dda52344e6'] = true 
        },
    },

    Garage = {
        UsePed = false, -- si vous voulez mettre un ped à la place du marker pour ouvrir le garage ! 'true'
        GarageUnique = false,  -- SI VOUS METTEZ 'true' POUR RENDRE UNIQUE CHAQUE GARAGE MERCI DE BIEN CREER VOS GARAGES AVANT VOS GARAGES ! (ET LEUR NAME)
        
        Ped = {
            Model = "s_m_m_security_01", -- ped qui sera à la place du marker pour ouvrir le garage : https://wiki.rage.mp/wiki/Peds
            Heading = 0.0, -- position du ped 
            Animation = {
                Dict = "amb@world_human_clipboard@male@idle_a", -- animation du ped
                Name = "idle_c", -- animation du ped
                Flag = 49 -- animation du ped
            },
            Scenario = "WORLD_HUMAN_CLIPBOARD", -- scenario du ped
            Distance = 3.0 -- DISTANCE POUR OUVRIR LE GARAGE PAR RAPPORT AU PED
        },
        
        Markers = {
            Type = 36, -- TYPE DE MARKER : https://docs.fivem.net/docs/game-references/markers/
            Size = vector3(1.0, 1.0, 1.0), -- taille du marker
            Color = {r = 0, g = 100, b = 255, a = 100}, -- couleur du marker
            Height = 0.5, -- hauteur du marker
            DrawDistance = 30.0, -- distance de affichage du marker
            BobUpAndDown = false, -- si vous voulez que le marker bouge (animation tah les fous)
            FaceCamera = true, -- si vous voulez que le marker soit face à la caméra laissez true
            Rotate = false, -- si vous voulez que le marker tourne sur lui mettez true
            RotationSpeed = 0.0 -- vitesse de rotation du marker
        },
        
        StoreMarkers = {
            Type = 36, -- TYPE DE MARKER : https://docs.fivem.net/docs/game-references/markers/
            Size = vector3(1.0, 1.0, 1.0), -- taille du marker
            Color = {r = 255, g = 100, b = 0, a = 100}, -- couleur du marker
            Height = 0.5, -- hauteur du marker
            DrawDistance = 30.0, -- distance de affichage du marker
            BobUpAndDown = false, -- si vous voulez que le marker bouge (animation tah les fous)
            FaceCamera = true, -- si vous voulez que le marker soit face à la caméra laissez true
            Rotate = false, -- si vous voulez que le marker tourne sur lui mettez true
            RotationSpeed = 0.0 -- vitesse de rotation du marker
        },
        
        NotificationText = "Appuyez sur ~INPUT_CONTEXT~ pour accéder au garage", -- notification pour accéder au garage
        StoreNotificationText = "Appuyez sur ~INPUT_CONTEXT~ pour ranger le véhicule",

        Blips = {
            Show = true,
            Sprite = 50, -- icône garage
            Color = 3,
            Scale = 0.8,
            ShortRange = false
        }
    },

    Fourriere = {
        UsePed = false, -- si vous voulez mettre un ped à la place du marker pour ouvrir la fourrière ! 'true'
        
        Ped = {
            Model = "s_m_y_construct_01", -- model du ped pour ouvrir la fourrière : https://wiki.rage.mp/wiki/Peds
            Heading = 0.0, -- position du ped
            Animation = {
                Dict = "amb@world_human_clipboard@male@idle_a", -- animation du ped
                Name = "idle_c", -- animation du ped
                Flag = 49 -- animation du ped
            },
            Scenario = "WORLD_HUMAN_CLIPBOARD", -- scenario du ped
            Distance = 3.0 -- distance pour ouvrir la fourrière par rapport au ped
        },
        
        Markers = {
            Type = 36, -- type de marker : https://docs.fivem.net/docs/game-references/markers/
            Size = vector3(1.0, 1.0, 1.0), -- taille du marker
            Color = {r = 255, g = 0, b = 0, a = 100}, -- couleur du marker
            Height = 0.5, -- hauteur du marker
            DrawDistance = 30.0, -- distance de affichage du marker
            BobUpAndDown = false, -- si vous voulez que le marker bouge (animation tah les fous)
            FaceCamera = true, -- si vous voulez que le marker soit face à la caméra laissez true
            Rotate = false, -- si vous voulez que le marker tourne sur lui mettez true
            RotationSpeed = 0.0 -- vitesse de rotation du marker
        },
        
        RefreshInterval = 5, -- intervalle check des véhicules dehors pour la fourrière en minutes
        GroundAndPoundRKO = 30, -- temps en minutes après lequel un véhicule à l'extérieur est mis en fourrière
        NotificationText = "Appuyez sur ~INPUT_CONTEXT~ pour accéder à la fourrière", -- notification pour accéder à la fourrière

        Payment = {
            Method = 'cash' -- 'cash', 'bank', 'cash_first', 'bank_first'
        },

        PriceRules = {
            EnableDynamic = true, -- activer tarification dynamique
            StolenMultiplier = 2.0, -- multiplicateur si véhicule volé
            OrgDiscount = 0.85, -- remise si même job/org que le propriétaire
            HourlyIncrease = 25, -- frais additionnels par heure en fourrière
            MaxIncrease = 2500 -- plafond des frais additionnels
        },

        Blips = {
            Show = true,
            Sprite = 524, -- dépanneuse
            Color = 1,
            Scale = 0.8
        }
    },
}
