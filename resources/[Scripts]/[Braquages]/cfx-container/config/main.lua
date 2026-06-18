--[[

  This file is part of gunware.

  Copyright (c) gunware - All Rights Reserved

  Unauthorized using, copying, modifying and/or distributing of this file,
  via any medium is strictly prohibited. This code is confidential.

]]

ESX = exports["es_extended"]:getSharedObject()

Config = {}

Config.Conteneur = {
    Spawn_zones = {
        ["1"] = {
            id = 1,
            pos = vector4(957.8347, -3090.764, 5.900766,270.552),
            last = 0,
        },
        ["2"] = {
            id = 2,
            pos = vector4(957.6513, -3095.999, 5.900763,270.795),
            last = 0,
        },
        ['3'] = {
            id = 3,
            pos = vector4(984.75, -2876.18, 19.01, 270.43),
            last = 0,
        },
        ['4'] = {
            id = 4,
            pos = vector4(1085.60, -3257.44, 5.29, 268.98),
            last = 0,
        },
        ['5'] = {
            id = 5,
            pos = vector4(1147.98, -3245.13, 5.89, 0.82),
            last = 0,
        },
        ['6'] = {
            id = 6,
            pos = vector4(1274.62, -3240.41, 5.86, 268.20),
            last = 0,
        },
        ['7'] = {
            id = 7,
            pos = vector4(1274.84, -3099.74, 5.86, 265.55),
            last = 0,
        },
        ['8'] = {
            id = 8,
            pos = vector4(1215.75, -3013.96, 5.86, 270.60),
            last = 0,
        },
        ['9'] = {
            id = 9,
            pos = vector4(835.26, -2920.67, 5.88, 87.93),
            last = 0,
        },
        ['10'] = {
            id = 10,
            pos = vector4(997.52, -3036.84, 5.90, 268.07),
            last = 0,
        },
        ['11'] = {
            id = 11,
            pos = vector4(798.46, -3201.12, 5.90, 333.94),
            last = 0,
        },
        ['12'] = {
            id = 12,
            pos = vector4(1242.07, -3019.62, 13.73, 271.18),
            last = 0,
        },
        ['13'] = {
            id = 13,
            pos = vector4(1233.94, -2964.34, 12.15, 180.42),
            last = 0,
        },
        ['14'] = {
            id = 14,
            pos = vector4(1044.83, -2916.83, 5.89, 2.51),
            last = 0,
        },
        ['15'] = {
            id = 15,
            pos = vector4(1044.37, -2878.64, 19.00, 90.0),
            last = 0,
        },
        ['16'] = {
            id = 16,
            pos = vector4(998.33, -2978.94, 14.32, 89.99),
            last = 0,
        },
        ['17'] = {
            id = 17,
            pos = vector4(1040.52, -3031.46, 5.89, 90.22),
            last = 0,
        },
        ['18'] = {
            id = 18,
            pos = vector4(930.90, -3077.46, 11.50, 89.99),
            last = 0,
        },
        ['19'] = {
            id = 19,
            pos = vector4(851.15, -3265.99, 5.89, 272.32),
            last = 0,
        },
        ['20'] = {
            id = 20,
            pos = vector4(1244.13, -3329.40, 6.02, 359.77),
            last = 0,
        },
    }
}

Config.Markers = {
    Type = 25,
    Size = {x = 0.5, y = 0.5, z = 0.5},
    Color = {r = 255, g = 244, b = 255},
    DrawDistance = 100.0,
    Visible = true,
}

Config.Chance = {1, 10} --chance de cassé la disqeuce (1/10)

Config.Interval = 300  --- interval de temps entre chaque casse de contenair

Config.Items = {
    ["cash"] = {
        ["cash"] = {
            {min = 10000, max = 30000},
        },
    },
    ["item"] = {
        ["epique"] = {
            ["item"] = {
                {label = "Montre en Or", item = "goldwatch", min = 1, max = 3},
                {label = "Or", item = "gold", min = 1, max = 5},
            },
        },
        ['rare'] = {
            ["item"] = {
                {label = "Pepite d'or", item = "petitegold", min = 10, max = 15},
                {label = "Argent", item = "argent", min = 10, max = 30},
            },
        },
        ['common'] = {
            ["item"] = {
                {label = "Cuivre", item = "cuivre", min = 1, max = 20},
                {label = "Fonte", item = "fonte", min = 1, max = 30},
                {label = "Fer", item = "fer", min = 1, max = 40},
            },
        },
    }
}