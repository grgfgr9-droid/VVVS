Config = {}
Config.Debug = true
Config.MinPolice = 0 -- Minimum police required to start
Config.Cooldown = 30 -- Cooldown in minutes

Config.Minigames = {
    Hacking = {
        difficulty = {'easy', 'medium', 'hard'}, -- easy, medium, hard
        keys = {'w', 'a', 's', 'd'}
    },
    Thermite = {
        difficulty = {'hard', 'hard', 'hard', 'hard'},
        keys = {'e'}
    }
}

Config.Items = {
    Laptop = 'laptop_hacker',
    Bag = 'cloth_bags'
}

Config.Bank = {
    -- Keypad hacking location to access the vault corridor
    HackSpot = {
        pos = vector3(234.82, 221.29, 97.23),
        heading = 70.0,
        anim = { dict = 'anim@heists@ornate_bank@hack', clip = 'hack_loop' }
    },
    -- Laptop Steal Spot (Server/Office) - Gives laptop_hacker item
    LaptopSpot = {
        pos = vector3(239.46, 231.34, 98.38),
        heading = 160.0
    },
    -- The main vault door
    VaultDoor = {
        pos = vector3(253.58, 224.58, 101.88),
        model = 'v_ilev_bk_vaultdoor',
        heading_closed = 160.0,
        heading_open = 250.0
    },
    -- Electricity Cut Spot (Server Room or Outside)
    ElectricitySpot = {
        pos = vector3(241.48, 235.42, 98.39), -- Example coords, change as needed
        heading = 0.0
    },
    -- Blackout Zone settings
    Blackout = {
        pos = vector3(268.59, 231.10, 98.47), -- Center of the bank
        radius = 40.0 -- Radius to cover the whole building
    },
    -- Loot trolleys inside the vault
    LootSpots = {
        { pos = vector3(263.53, 213.99, 101.68), type = 'money' },
        { pos = vector3(265.53, 212.08, 101.68), type = 'gold' },
        { pos = vector3(262.24, 215.73, 101.68), type = 'money' },
        { pos = vector3(266.36, 215.35, 101.68), type = 'money' }
    }
}

Config.Rewards = {
    money = { min = 100000, max = 200000, account = 'black_money' },
    gold = { min = 20, max = 50, item = 'gold_bar' }
}

Config.Police = {
    AlertDistance = 20.0,
    Notification = {
        title = 'Centrale',
        subject = 'Braquage Pacific',
        msg = 'Alarme silencieuse d�clench�e � la Pacific Standard Bank !'
    }
}
