Config = {}

Config.Debug = false
Config.LockpickItem = 'lockpickhouse'
Config.PoliceAlertChance = 50
Config.RequiredCops = 0
Config.NoiseThreshold = 100 -- Niveau de bruit max avant alerte

-- Heures de braquage (Format 24h)
Config.EnableTimeRestriction = false
Config.RobberyHours = {min = 21, max = 6} -- Entre 22h et 6h du matin

-- Configuration des intrieurs
Config.Interiors = {
    ['Tier1'] = { -- Low End / Motel
        spawn = vector3(151.45, -1007.57, -99.0),
        exit = vector3(151.45, -1007.57, -99.0),
        sleeper = {
            model = 'a_f_y_hipster_01',
            coords = vector4(150.841, -1004.293, -98.765, 0.0),
            anim = {dict = 'timetable@tracy@sleep@', name = 'idle_c'}
        },
        searchSpots = {
            { coords = vector3(151.3, -1003.0, -99.0), label = 'Fouiller le meuble', lootTier = 1 },
            { coords = vector3(152.0, -1000.0, -99.0), label = 'Fouiller l\'armoire', lootTier = 1 },
            { coords = vector3(154.059, -1004.815, -99.414), label = 'Regarder sous le lit', lootTier = 1 },
        }
    },
    ['Tier2'] = { -- Mid Tier House
        spawn = vector3(266.0, -1007.0, -101.0),
        exit = vector3(266.0, -1007.0, -101.0),
        sleeper = {
            model = 'a_m_y_latino_01',
            coords = vector4(262.79, -1004.38, -98.30, 180.0),
            anim = {dict = 'timetable@tracy@sleep@', name = 'idle_c'}
        },
        searchSpots = {
            { coords = vector3(265.5, -1005.0, -101.0), label = 'Fouiller le salon ', lootTier = 2 },
            { coords = vector3(259.629, -1004.312, -98.529), label = 'Fouiller la chambre', lootTier = 2 },
            { coords = vector3(266.046, -997.614, -98.630), label = 'Fouiller la cuisine', lootTier = 2 },
        }
    },
    ['Tier3'] = { -- High End Apartment
        spawn = vector3(346.0, -1012.0, -99.2),
        exit = vector3(346.0, -1012.0, -99.2),
        sleeper = {
            model = 'a_f_y_bevhills_01',
            coords = vector4(349.946, -996.461, -99.535, 356.0),
            anim = {dict = 'timetable@tracy@sleep@', name = 'idle_c'}
        },
        searchSpots = {
            { coords = vector3(350.732, -999.562, -99.404), label = 'Fouiller le bureau', lootTier = 3 },
            { coords = vector3(351.336, -993.245, -98.858), label = 'Fouiller le dressing', lootTier = 3 },
            { coords = vector3(337.860, -995.289, -98.902), label = 'Fouiller le meuble TV', lootTier = 3 },
        }
    },
    ['Tier4'] = { -- Luxury Penthouse
        spawn = vector3(-786.86, 315.76, 217.63),
        exit = vector3(-786.86, 315.76, 217.63),
        sleeper = {
            model = 'a_m_y_business_02',
            coords = vector4(-795.0, 325.0, 217.6, 270.0),
            anim = {dict = 'timetable@tracy@sleep@', name = 'idle_c'}
        },
        searchSpots = {
            { coords = vector3(-785.0, 320.0, 217.6), label = 'Fouiller le coffre-fort', lootTier = 4 },
            { coords = vector3(-790.0, 310.0, 217.6), label = 'Fouiller la table basse', lootTier = 4 },
            { coords = vector3(-780.0, 315.0, 217.6), label = 'Fouiller la bibliothque', lootTier = 4 },
        }
    },
    ['Tier5'] = { -- Franklin's Aunt Style (Open Interior)
        spawn = vector3(-14.2, -1441.3, 31.1),
        exit = vector3(-14.2, -1441.3, 31.1),
        sleeper = {
            model = 'a_f_o_soucent_01',
            coords = vector4(-10.0, -1430.0, 31.1, 0.0),
            anim = {dict = 'timetable@tracy@sleep@', name = 'idle_c'}
        },
        searchSpots = {
            { coords = vector3(-12.0, -1440.0, 31.1), label = 'Fouiller le salon', lootTier = 2 },
            { coords = vector3(-10.0, -1435.0, 31.1), label = 'Fouiller la cuisine', lootTier = 2 },
        }
    }
}

Config.Houses = {
    [1] = { coords = vector3(118.4, 563.8, 184.3), interior = 'Tier1', difficulty = 'easy', locked = true },
    [2] = { coords = vector3(-1486.55, -655.53, 29.58), interior = 'Tier2', difficulty = 'medium', locked = true },
    [3] = { coords = vector3(-459.06, 537.81, 121.45), interior = 'Tier3', difficulty = 'hard', locked = true },
    [4] = { coords = vector3(-600.0, 30.0, 40.0), interior = 'Tier4', difficulty = 'hard', locked = true },
    [5] = { coords = vector3(-14.9, -1441.5, 31.1), interior = 'Tier5', difficulty = 'medium', locked = true },
}

Config.Loot = {
    [1] = { -- Tier 1 (Pauvre)
        { item = 'money', count = {100, 500}, chance = 100 },
        { item = 'jewels', count = {1, 2}, chance = 30 },
    },
    [2] = { -- Tier 2 (Moyen)
        { item = 'money', count = {500, 1500}, chance = 100 },
        { item = 'goldwatch', count = {2, 4}, chance = 50 },
        { item = 'microwave', count = {1, 1}, chance = 40, isLarge = true },
        { item = 'boombox', count = {1, 1}, chance = 30, isLarge = true },
    },
    [3] = { -- Tier 3 (Riche)
        { item = 'money', count = {1500, 3000}, chance = 100 },
        { item = 'goldwatch', count = {1, 2}, chance = 60 },
        { item = 'painting', count = {1, 1}, chance = 50, isLarge = true },
        { item = 'tv', count = {1, 1}, chance = 30, isLarge = true },
    },
    [4] = { -- Tier 4 (Luxe)
        { item = 'money', count = {5000, 10000}, chance = 100 },
        { item = 'diamond', count = {1, 3}, chance = 70 },
        { item = 'painting', count = {1, 2}, chance = 60, isLarge = true },
    }
}


Config.LargeItems = {
    ['tv'] = { model = 'prop_tv_flat_01', bone = 60309, offset = vector3(0.0, 0.25, 0.05), rot = vector3(0.0, 0.0, 0.0) },
    ['art'] = { model = 'prop_sculpt_fix_01', bone = 60309, offset = vector3(0.0, 0.25, 0.05), rot = vector3(0.0, 0.0, 0.0) },
    ['microwave'] = { model = 'prop_microwave_01', bone = 60309, offset = vector3(0.0, 0.25, 0.05), rot = vector3(0.0, 0.0, 0.0) },
    ['boombox'] = { model = 'prop_boombox_01', bone = 60309, offset = vector3(0.0, 0.25, 0.05), rot = vector3(0.0, 0.0, 0.0) },
}
