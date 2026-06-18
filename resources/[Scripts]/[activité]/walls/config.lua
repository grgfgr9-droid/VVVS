Config = {}

Config.PlayCasinoAmbientNoise = true
Config.SetShowCarOnDisplay = true
Config.VehicleOnDisplay = `crownbp`


Config.SetAnimatedWalls = true
Config.AnimatedWallNormal = 'CASINO_DIA_PL'
Config.AnimatedWallWin = 'CASINO_WIN_PL'
-- WALLS 
-- CASINO_DIA_PL    - Falling Diamonds
-- CASINO_HLW_PL    - Falling Skulls
-- CASINO_SNWFLK_PL - Falling Snowflakes 
-- CASINO_WIN_PL    - Falling Confetti 

Config.SendWelcomeMail = false -- Sends a email to players phone on entering casino
Config.WelcomeMailsender = "Le Diamond Casino & Resort"
Config.WelcomeMailsubject ="Bienvenue !"
Config.WelcomeMailmessage = "Bienvenue au Diamond Casino & Resort, nous sommes ouverts 24/7 et n'acceptons que les transactions électroniques."

Config.payment = "cash" -- or "cash" -- Payment player will recieve by selling casino chips

Config.casinoChipPrice    = 100
Config.casinoMemberPrice  = 500
Config.casinoVIPPrice  = 5000

Config.CasinoShop = {
    [1] = { name = "casino_goldchip",   price = 100, amount = 1000, info = {}, type = "item", slot = 1 },
    [2] = { name = "zetony",     price = 50, amount = 50, info = {}, type = "item", slot = 2 },
    -- [3] = { name = "casino_vip",        price = 750, amount = 50, info = {}, type = "item", slot = 3 }
}  

Configk2rUI = {}

Config.Theme = {
    MainColor = "FF0A0DE4", -- Couleur principale
    TextColor = "#ffffff",  -- Couleur du texte
    BackgroundColor = "FFEEEEEE" -- Couleur de fond
}

Configk2rUI.Menu = {
    TitreMenu = "MannyDEV",
    CouleurBouton = { R = 173, G = 36, B = 36},
    DegraderBanniere = { R = 33, G = 67, B = 235}
}
