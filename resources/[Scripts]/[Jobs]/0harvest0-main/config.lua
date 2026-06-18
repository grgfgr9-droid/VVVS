Config = {}

--set to true if not using ESX Legacy | ???true??????ESX Legacy
Config.oldESX = true
--set to true if using ox_inventory | ???true????ox_inventory
Config.oxinv = true
--set to true if using weight inventory system | ???true????????
Config.weight = false

Config.Locale = 'fr'

Config.Webhook = 'https://discord.com/api/webhooks/'

--marker settings | ????
Config.DrawDistance = 20.0

Config.Marker = {type = 1, x = 4.0, y = 4.0, z = 0.5, r = 255, g = 255, b = 0}

Config.Safezone = 10.0


--key to trigger, index and name should match | ?????, index ? name ????
--refer to | ??? https://docs.fivem.net/docs/game-references/controls/
Config.Control = {index = 38, name = '~INPUT_PICKUP~'} 

Config.cd = 5   --time until next trigger can be done (in sec) | ????????????? (?)


--setting for harvest/processing spots | ??/?????
Config.Harvest = {
    {
        job = nil, --job required, put nil to disable | ????, ???nil???
        blip = {    --map blip, put nil to disable | ???, ???nil???
            sprite = 525,   --blip sprite | ?????
            color = 17,   --blip color | ?????
   
            label = 'Recolte Papier'
        },
        coords = vec3(712.50231933594,-959.45397949219,29.395332336426), --position of the spot | ??/?????

        label = 'R�colter Papier',   --hint in the help notification | ?????????
        material = nil, --item to be removed, can set multiple items, put nil to disable | ?????, ????????, ???nil???
        product = { --items to be given, can set multiple items | ?????, ????????
            --chance: when a random 0-100 number falls into the range, item will be given | chance: ??? 0-100 ??????????, ????
            {name = 'npaper', count = 1, chance = vec2(0, 100)} 
        },
        time = 5    --time interval for the harvest to happen (in sec.) | ????????? (?)
    },

    --orange juice ???
    {
        job = nil, --job required, put nil to disable | ????, ???nil???
        blip = {    --map blip, put nil to disable | ???, ???nil???
            sprite = 643,   --blip sprite | ?????
            color = 17,   --blip color | ?????
   
            label = 'Recolte Petrol'
        },
        coords = vec3(1231.8,-2429.46, 44.62), --position of the spot | ??/?????

        label = 'Recolter Petrol',   --hint in the help notification | ?????????
        material = nil, --item to be removed, can set multiple items, put nil to disable | ?????, ????????, ???nil???
        product = { --items to be given, can set multiple items | ?????, ????????
            --chance: when a random 0-100 number falls into the range, item will be given | chance: ??? 0-100 ??????????, ????
            {name = 'rawn_petrol', count = 1, chance = vec2(0, 100)} 
        },
        time = 5,    --time interval for the harvest to happen (in sec.) | ????????? (?)
        anim = { dict = 'amb@world_human_gardener_plant@female@base', name = 'base_female', flag = 1 }
    },


    {
        job = nil, --job required, put nil to disable | ????, ???nil???
        blip = {    --map blip, put nil to disable | ???, ???nil???
            sprite = 643,   --blip sprite | ?????
            color = 17,   --blip color | ?????
   
            label = 'Recolte Pierre'
        },
        coords = vec3(2978.3,2790.23,39.54), --position of the spot | ??/?????

        label = 'Recolter Pierre',   --hint in the help notification | ?????????
        material = nil, --item to be removed, can set multiple items, put nil to disable | ?????, ????????, ???nil???
        product = { --items to be given, can set multiple items | ?????, ????????
            --chance: when a random 0-100 number falls into the range, item will be given | chance: ??? 0-100 ??????????, ????
            {name = 'acier', count = 1, chance = vec2(0, 100)} 
        },
        time = 5,    --time interval for the harvest to happen (in sec.) | ????????? (?)
        anim = { dict = 'melee@large_wpn@streamed_core', name = 'ground_attack_on_spot', flag = 1 },
        prop = 'prop_tool_pickaxe'
    },
    
   
}

Config.Rental = {
    {
        job = nil,
        blip = {
            sprite = 225,
            color = 17,
            label = 'Location Vehicule'
        },
        coords = vec3(727.26, -980.71, 24.16),
        returnCoords = vec3(711.2, -980.78, 23.66),
        label = 'avoir un véhicule de location (caution)',
        vehicle = 'bison',
        deposit = 1000,
        spawn = vec3(701.21, -979.7, 23.66),
        heading = 226.0
    }
}

Config.Lumberjack = {
    blip = { sprite = 566, color = 25, label = 'Zone Bucheron' },
    zoneCenter = vec3(102.85, 6725.48, 44.55),
    radius = 30.0,
    maxTrees = 10,
    props = { 'prop_tree_pine_01' },
    chopTime = 5,
    reward = { item = 'wood', count = 1 }
}
