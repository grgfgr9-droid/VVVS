Config = {}

Config.PlayerPed = {
    Animation = {
        PlayAnimation = true,
        dict = 'anim@amb@nightclub@peds@',
        anim = "rcmme_amanda1_stand_loop_cop",
    },
    ClothsSpawn = {
        male = {
            pants = 14,
            arms = 15,
            torse = 15,
            hands = 0,
            shoes = 34,
            accessories = 15,
            hair = -1
        },
        female = {
            pants = 15,
            arms = 15,
            torse = 15,
            hands = 0,
            shoes = 35,
            accessories = 15,
            hair = -1
        }
    }
}

Config.Utils = { -- https://forum.cfx.re/t/instructional-buttons/53283 (pour récupéré les numéros des touches)
    Scaleforms = {
        UseScaleForm = true,
        scaleforms = {
            -- { -- Futur maj
            --     controls = { 188, 187 },
            --     message = "Changer de caméra"
            -- },
            {
                controls = { 198, 225 },
                message = "Zoomer la caméra"
            },
            {
                controls = { 239, 225 },
                message = "Tourner le personnage"
            },
        }
    },
    Coords = vec4(-811.846130, 175.147247, 75.728882, 104.881889)
}

Config.UI = { -- Ne pas toucher pour ne rien cassé
    Fathers = {
        { name = "Benjamin", value = "benjamin" },
        { name = "Daniel",   value = "daniel" },
        { name = "Joshua",   value = "joshua" },
        { name = "Noah",     value = "noah" },
        { name = "Andrew",   value = "andrew" },
        { name = "Joan",     value = "joan" },
        { name = "Alex",     value = "alex" },
        { name = "Isaac",    value = "isaac" },
        { name = "Evan",     value = "evan" },
        { name = "Ethan",    value = "ethan" },
        { name = "Vincent",  value = "vincent" },
        { name = "Angel",    value = "angel" },
        { name = "Diego",    value = "diego" },
        { name = "Adrian",   value = "adrian" },
        { name = "Gabriel",  value = "gabriel" },
        { name = "Michael",  value = "michael" },
        { name = "Santiago", value = "santiago" },
        { name = "Kevin",    value = "kevin" },
        { name = "Louis",    value = "louis" },
        { name = "Samuel",   value = "samuel" },
        { name = "Anthony",  value = "anthony" },
        { name = "John",     value = "john" },
        { name = "Niko",     value = "niko" },
        { name = "Claude",   value = "claude" }
    },
    Mothers = {
        { name = "Hannah",    value = "hannah" },
        { name = "Audrey",    value = "audrey" },
        { name = "Jasmine",   value = "jasmine" },
        { name = "Giselle",   value = "giselle" },
        { name = "Amelia",    value = "amelia" },
        { name = "Isabella",  value = "isabella" },
        { name = "Zoe",       value = "zoe" },
        { name = "Ava",       value = "ava" },
        { name = "Camilla",   value = "camilla" },
        { name = "Violet",    value = "violet" },
        { name = "Sophia",    value = "sophia" },
        { name = "Eveline",   value = "eveline" },
        { name = "Nicole",    value = "nicole" },
        { name = "Ashley",    value = "ashley" },
        { name = "Grace",     value = "grace" },
        { name = "Brianna",   value = "brianna" },
        { name = "Natalie",   value = "natalie" },
        { name = "Olivia",    value = "olivia" },
        { name = "Elizabeth", value = "elizabeth" },
        { name = "Charlotte", value = "charlotte" },
        { name = "Emma",      value = "emma" },
        { name = "Misty",     value = "misty" }
    },
    Cloths = {
        male = {
            {
                name = "Homme 1",
                top = 21,
                torso = 23,
                arms = 4,
                pants = 13,
                shoes = 10
            },
            {
                name = "Homme 2",
                top = 15,
                torso = 273,
                arms = 0,
                pants = 12,
                shoes = 16
            }
        },
        female = {
            {
                name = "Femme 1",
                top = 10,
                pants = 10,
                shoes = 10
            },
            {
                name = "Femme 2",
                top = 11,
                pants = 11,
                shoes = 11
            }
        }
    }
}
