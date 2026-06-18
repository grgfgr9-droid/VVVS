Config = Config or {}

-- Paramètres généraux
Config.DrawDistance = Config.DrawDistance or 25.0
Config.MarkerType = Config.MarkerType or 25
Config.MarkerScale = Config.MarkerScale or { x = 0.7, y = 0.7, z = 0.4 }
Config.MarkerColor = Config.MarkerColor or { r = 0, g = 150, b = 255 }
Config.KeyOpen = Config.KeyOpen or 38 -- E
Config.MarkerZOffset = -1.0



Config.Jobs = {
    police = {
        { label = "Felon Police", model = "bcpd10",  image = "images/bcpd10.png" },
        { label = "Bufalo STX bannalisé",  model = "polbuffalop", image = "images/bufsxtrafpol.png" },
        { label = "Stanier Police",     model = "polstanierp", image = "images/polstanierp.png" },
        { label = "Fugitive Police",     model = "polfugitivep", image = "images/polfugitivep.png" },
        { label = "Moto Police",     model = "policebretro", image = "images/polbikeb.png" },
        { label = "Torence Police",     model = "poltorencep", image = "images/poltorencep.png" },
        { label = "Alamo SUV Police",     model = "polalamop2", image = "images/polalamop2.png" },
        { label = "Scout SUV Grader",     model = "polscoutp", image = "images/polscoutp.png" },


    },

    ambulance = {
        { label = "Ambulance",       model = "ambulance", image = "images/ambulance.png" },
        { label = "Ambulance 2",     model = "ambulance2", image = "images/ambulance2.png" },
        { label = "Ambulance 3",     model = "ambulance3", image = "images/ambulance3.png" }    
    },

    police_heli = {
        { label = "Police Maverick", model = "maverick2", image = "images/maverick2.png" }
    },
    ambulance_heli = {
        { label = "EMS Helicopter", model = "polmav", image = "images/polmav.png" }
    }
}

Config.Garages = {
    police = {
        {
            label = "Garage MRPD",
            menu = vector3(-1097.70, -828.38, 5.06),
            spawns = {
                vector4(-1090.945068, -827.485718, 4.493774, 218.267716),
                vector4(-1093.80, -829.72, 4.49, 221.10),
                vector4(-1097.10, -832.31, 4.49, 221.10),
                vector4(-1099.85, -834.40, 4.49, 221.10)
            },
            despawn = vector3(-1089.30, -849.50, 4.49)
        },
        {
            label = "Héliport LSPD",
            menu = vector3(449.48, -981.23, 43.69),
            spawns = {
                vector4(449.02, -981.81, 43.69, 90.0)
            },
            despawn = vector3(449.02, -981.81, 42.69),
            vehicles = {
                { label = "Police Maverick", model = "maverick2", image = "images/maverick2.png" }
            }
        }
    },
    ambulance = {
        {
            label = "Garage Hélico EMS",
            menu = vector3(-337.106262, -610.749450, 51.254970),
            spawns = {
                vector4(-344.684632, -613.248292, 51.254974, 224.626282),
            },
            despawn = vector3(-344.698090, -613.689454, 51.254974)
,
            vehicles = {
                { label = "polmav", model = "Hélico", image = "images/polmav.png" },
            }
        }
}
,
    ["mechanic"] = {
    
        {
            label = "Garage Mecano",
            menu = vector3(-353.319092, -120.701538, 39.435540),
            spawns = {
                vector4(-370.622100, -109.016762, 38.684040, 57.241154),
                vector4(-368.655518, -108.153176, 38.683784, 89.845856),
            },
            despawn = vector3(-360.487488, -122.330246, 38.699558)
,
            vehicles = {
                { label = "flatbed", model = "Plateau", image = "images/flatbed.png" },
            }
        }
}
}

-- Garages personnels (publics, pour owned_vehicles)
Config.PersonalGarages = Config.PersonalGarages or {
    {
        label = "Garage Public - Place Légion",
        menu = vector3(215.76, -809.98, 30.73),
        spawns = {
            vector4(228.55, -804.59, 30.57, 160.0),
            vector4(235.51, -798.54, 30.57, 160.0),
            vector4(242.37, -792.42, 30.57, 160.0)
        },
        despawn = vector3(222.57, -804.51, 30.57)
    }
}

-- Véhicules d’entreprise par job (utilisés par l’onglet "Entreprise")
Config.Jobs = Config.Jobs or {
    police = {
        { label = "Véhicule Police", model = "police", image = "images/police.png" },
        { label = "Véhicule Police 2", model = "police2", image = "images/police2.png" },
        { label = "Hélico Police", model = "polmav", image = "images/polmav.png" }
    },
    ambulance = {
        { label = "Hélico EMS", model = "polmav", image = "images/polmav.png" }
    }
}