ESX = exports['es_extended']:getSharedObject()

-- Table des ventes en attente: clé = buyerId
local pendingSales = pendingSales or {}
local directPinAttempts = directPinAttempts or {}

local vehiclesForSale = {
    ["adder"] = { price = 400000, weight = 50, marginMin = 5, marginMax = 15 },
    ["cheetah"] = { price = 1000000, weight = 50, marginMin = 5, marginMax = 15 },
    ["entityxf"] = { price = 1500000, weight = 50, marginMin = 5, marginMax = 15 },
    ["infernus"] = { price = 650000, weight = 50, marginMin = 5, marginMax = 15 },
    ["turismor"] = { price = 700000, weight = 50, marginMin = 5, marginMax = 15 },
    ["vacca"] = { price = 450000, weight = 50, marginMin = 5, marginMax = 15 },
    ["zentorno"] = { price = 1500000, weight = 50, marginMin = 5, marginMax = 15 },
    ["autarch"] = { price = 400000, weight = 50, marginMin = 5, marginMax = 15 },
    ["bullet"] = { price = 250000, weight = 50, marginMin = 5, marginMax = 15 },
    ["champion"] = { price = 150000, weight = 50, marginMin = 5, marginMax = 15 },
    ["cyclone"] = { price = 300000, weight = 50, marginMin = 5, marginMax = 15 },
    ["deveste"] = { price = 375000, weight = 50, marginMin = 5, marginMax = 15 },
    ["emerus"] = { price = 300000, weight = 50, marginMin = 5, marginMax = 15 },
    ["entity2"] = { price = 250000, weight = 50, marginMin = 5, marginMax = 15 },
    ["entity3"] = { price = 400000, weight = 50, marginMin = 5, marginMax = 15 },
    ["entityxf"] = { price = 450000, weight = 50, marginMin = 5, marginMax = 15 },
    ["furia"] = { price = 433000, weight = 50, marginMin = 5, marginMax = 15 },
    ["ignis"] = { price = 550000, weight = 50, marginMin = 5, marginMax = 15 },
    ["infernus2"] = { price = 700000, weight = 50, marginMin = 5, marginMax = 15 },
    ["italigtb"] = { price = 455000, weight = 50, marginMin = 5, marginMax = 15 },
    ["italigtb2"] = { price = 555000, weight = 50, marginMin = 5, marginMax = 15 },
    ["jester"] = { price = 321000, weight = 50, marginMin = 5, marginMax = 15 },

    -- SUVs
    ["bison"] = { price = 40000, weight = 60, marginMin = 5, marginMax = 15 },
    ["dubsta"] = { price = 80000, weight = 70, marginMin = 5, marginMax = 15 },
    ["granger"] = { price = 45000, weight = 70, marginMin = 5, marginMax = 15 },
    ["huntley"] = { price = 195000, weight = 60, marginMin = 5, marginMax = 15 },
    ["landstalker"] = { price = 35000, weight = 65, marginMin = 5, marginMax = 15 },
    ["patriot"] = { price = 50000, weight = 70, marginMin = 5, marginMax = 15 },
    ["radi"] = { price = 17300, weight = 55, marginMin = 5, marginMax = 15 },
    ["aleutian"] = { price = 42000, weight = 50, marginMin = 5, marginMax = 15 },
    ["astron"] = { price = 86000, weight = 50, marginMin = 5, marginMax = 15 },
    ["baller"] = { price = 31200, weight = 50, marginMin = 5, marginMax = 15 },
    ["baller2"] = { price = 35300, weight = 50, marginMin = 5, marginMax = 15 },
    ["baller3"] = { price = 40200, weight = 50, marginMin = 5, marginMax = 15 },
    ["baller7"] = { price = 55000, weight = 50, marginMin = 5, marginMax = 15 },
    ["baller8"] = { price = 63300, weight = 50, marginMin = 5, marginMax = 15 },
    ["bjxl"] = { price = 18400, weight = 50, marginMin = 5, marginMax = 15 },
    ["cavalcade"] = { price = 30000, weight = 50, marginMin = 5, marginMax = 15 },
    ["cavalcade2"] = { price = 38000, weight = 50, marginMin = 5, marginMax = 15 },
    ["cavalcade3"] = { price = 50000, weight = 50, marginMin = 5, marginMax = 15 },
    ["dorado"] = { price = 34000, weight = 50, marginMin = 5, marginMax = 15 },
    ["fq2"] = { price = 66000, weight = 50, marginMin = 5, marginMax = 15 },
    ["granger2"] = { price = 70000, weight = 50, marginMin = 5, marginMax = 15 },
    ["gresley"] = { price = 75000, weight = 50, marginMin = 5, marginMax = 15 },
    ["habanero"] = { price = 35000, weight = 50, marginMin = 5, marginMax = 15 },
    ["issi8"] = { price = 99000, weight = 50, marginMin = 5, marginMax = 15 },
    ["jubilee"] = { price = 91000, weight = 50, marginMin = 5, marginMax = 15 },

    -- Sports cars
    ["alpha"] = { price = 80000, weight = 40, marginMin = 5, marginMax = 15 },
    ["banshee"] = { price = 80000, weight = 45, marginMin = 5, marginMax = 15 },
    ["banshee2"] = { price = 110000, weight = 50, marginMin = 5, marginMax = 15 },
    ["carbonizzare"] = { price = 195000, weight = 50, marginMin = 5, marginMax = 15 },
    ["elegy"] = { price = 65000, weight = 50, marginMin = 5, marginMax = 15 },
    ["elegy2"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["feltzer2"] = { price = 100000, weight = 50, marginMin = 5, marginMax = 15 },
    ["massacro"] = { price = 230000, weight = 50, marginMin = 5, marginMax = 15 },
    ["penumbra"] = { price = 30000, weight = 40, marginMin = 5, marginMax = 15 },
    ["sultan"] = { price = 45000, weight = 50, marginMin = 5, marginMax = 15 },
    ["surano"] = { price = 180000, weight = 50, marginMin = 5, marginMax = 15 },
    ["vstr"] = { price = 115000, weight = 50, marginMin = 5, marginMax = 15 },
    ["reaper"] = { price = 300500, weight = 50, marginMin = 5, marginMax = 15 },
    ["sentinel3"] = { price = 57000, weight = 50, marginMin = 5, marginMax = 15 },
    ["sentinel4"] = { price = 67000, weight = 50, marginMin = 5, marginMax = 15 },
    ["futo"] = { price = 32000, weight = 50, marginMin = 5, marginMax = 15 },
    ["futo2"] = { price = 42000, weight = 50, marginMin = 5, marginMax = 15 },
    ["bestiagts"] = { price = 175000, weight = 50, marginMin = 5, marginMax = 15 },
    ["argento"] = { price = 188000, weight = 50, marginMin = 5, marginMax = 15 },
    ["buffalo2"] = { price = 60000, weight = 50, marginMin = 5, marginMax = 15 },
    ["buffalo5"] = { price = 175000, weight = 50, marginMin = 5, marginMax = 15 },
    ["calico"] = { price = 60000, weight = 50, marginMin = 5, marginMax = 15 },
    ["comet2"] = { price = 55000, weight = 50, marginMin = 5, marginMax = 15 },
    ["comet3"] = { price = 90000, weight = 50, marginMin = 5, marginMax = 15 },
    ["comet4"] = { price = 92000, weight = 50, marginMin = 5, marginMax = 15 },
    ["comet5"] = { price = 110000, weight = 50, marginMin = 5, marginMax = 15 },
    ["comet6"] = { price = 130000, weight = 50, marginMin = 5, marginMax = 15 },
    ["comet7"] = { price = 140000, weight = 50, marginMin = 5, marginMax = 15 },
    ["coquette"] = { price = 125000, weight = 50, marginMin = 5, marginMax = 15 },
    ["coquette4"] = { price = 180000, weight = 50, marginMin = 5, marginMax = 15 },
    ["corsita"] = { price = 160000, weight = 50, marginMin = 5, marginMax = 15 },
    ["coureur"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["cypher"] = { price = 91000, weight = 50, marginMin = 5, marginMax = 15 },
    ["drafter"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["euros"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["flashgt"] = { price = 78000, weight = 50, marginMin = 5, marginMax = 15 },
    ["furoregt"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["fusilade"] = { price = 65000, weight = 50, marginMin = 5, marginMax = 15 },
    ["gb200"] = { price = 70000, weight = 50, marginMin = 5, marginMax = 15 },
    ["imorgon"] = { price = 79000, weight = 50, marginMin = 5, marginMax = 15 },
    ["issi7"] = { price = 49000, weight = 50, marginMin = 5, marginMax = 15 },
    ["italigto"] = { price = 455000, weight = 50, marginMin = 5, marginMax = 15 },
    ["italirsx"] = { price = 555000, weight = 50, marginMin = 5, marginMax = 15 },
    ["jester3"] = { price = 77000, weight = 50, marginMin = 5, marginMax = 15 },
    ["jester4"] = { price = 90100, weight = 50, marginMin = 5, marginMax = 15 },
    ["jugular"] = { price = 82000, weight = 50, marginMin = 5, marginMax = 15 },

    -- Sportives classique
    ["btype"] = { price = 75000, weight = 50, marginMin = 5, marginMax = 15 },
    ["btype3"] = { price = 100000, weight = 50, marginMin = 5, marginMax = 15 },
    ["casco"] = { price = 68000, weight = 50, marginMin = 5, marginMax = 15 },
    ["cheburek"] = { price = 40000, weight = 50, marginMin = 5, marginMax = 15 },
    ["cheetah2"] = { price = 91000, weight = 50, marginMin = 5, marginMax = 15 },
    ["coquette2"] = { price = 140000, weight = 50, marginMin = 5, marginMax = 15 },
    ["deluxo"] = { price = 185000, weight = 50, marginMin = 5, marginMax = 15 },
    ["dynasty"] = { price = 46000, weight = 50, marginMin = 5, marginMax = 15 },
    ["sagaloa"] = { price = 23000, weight = 50, marginMin = 5, marginMax = 15 },
    ["gt500"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["jb7002"] = { price = 33000, weight = 50, marginMin = 5, marginMax = 15 },

    -- Muscle cars
    ["dominator"] = { price = 30000, weight = 50, marginMin = 5, marginMax = 15 },
    ["gauntlet"] = { price = 36000, weight = 50, marginMin = 5, marginMax = 15 },
    ["picador"] = { price = 18000, weight = 45, marginMin = 5, marginMax = 15 },
    ["vigero"] = { price = 40000, weight = 50, marginMin = 5, marginMax = 15 },
    ["blade"] = { price = 31000, weight = 50, marginMin = 5, marginMax = 15 },
    ["buccaneer"] = { price = 28000, weight = 50, marginMin = 5, marginMax = 15 },
    ["buccaneer2"] = { price = 38000, weight = 50, marginMin = 5, marginMax = 15 },
    ["deviant"] = { price = 48000, weight = 50, marginMin = 5, marginMax = 15 },
    ["dominator3"] = { price = 70000, weight = 50, marginMin = 5, marginMax = 15 },
    ["dominator7"] = { price = 85000, weight = 50, marginMin = 5, marginMax = 15 },
    ["domninator8"] = { price = 70000, weight = 50, marginMin = 5, marginMax = 15 },
    ["domninator9"] = { price = 140000, weight = 50, marginMin = 5, marginMax = 15 },
    ["dukes"] = { price = 28000, weight = 50, marginMin = 5, marginMax = 15 },
    ["dukes3"] = { price = 22000, weight = 50, marginMin = 5, marginMax = 15 },
    ["ellie"] = { price = 28000, weight = 50, marginMin = 5, marginMax = 15 },
    ["faction"] = { price = 32000, weight = 50, marginMin = 5, marginMax = 15 },
    ["faction2"] = { price = 40000, weight = 50, marginMin = 5, marginMax = 15 },
    ["faction3"] = { price = 42000, weight = 50, marginMin = 5, marginMax = 15 },
    ["gauntlet3"] = { price = 43000, weight = 50, marginMin = 5, marginMax = 15 },
    ["gauntlet4"] = { price = 70000, weight = 50, marginMin = 5, marginMax = 15 },
    ["greenwood"] = { price = 35000, weight = 50, marginMin = 5, marginMax = 15 },
    ["impaler"] = { price = 23000, weight = 50, marginMin = 5, marginMax = 15 },
    ["impaler6"] = { price = 45000, weight = 50, marginMin = 5, marginMax = 15 },

    -- Coupes
    ["f620"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["jackal"] = { price = 60000, weight = 50, marginMin = 5, marginMax = 15 },
    ["oracle"] = { price = 60000, weight = 50, marginMin = 5, marginMax = 15 },
    ["sentinel"] = { price = 50000, weight = 50, marginMin = 5, marginMax = 15 },
    ["tailgater"] = { price = 45000, weight = 50, marginMin = 5, marginMax = 15 },
    ["tailgater2"] = { price = 76000, weight = 50, marginMin = 5, marginMax = 15 },
    ["oracle2"] = { price = 38000, weight = 50, marginMin = 5, marginMax = 15 },
    ["cogcabrio"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["exemplar"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["felon"] = { price = 51000, weight = 50, marginMin = 5, marginMax = 15 },
    ["felon2"] = { price = 55000, weight = 50, marginMin = 5, marginMax = 15 },

    -- Sedans
    ["buffalo"] = { price = 38000, weight = 40, marginMin = 5, marginMax = 15 },
    ["kuruma"] = { price = 80000, weight = 50, marginMin = 5, marginMax = 15 },
    ["schafter2"] = { price = 37000, weight = 50, marginMin = 5, marginMax = 15 },
    ["superd"] = { price = 183000, weight = 60, marginMin = 5, marginMax = 15 },

    -- Imports
    ["saxovts"] = { price = 100000000, weight = 50, marginMin = 5, marginMax = 15 },
    ["c63a"] = { price = 100035000, weight = 50, marginMin = 5, marginMax = 15 },
    ["m5"] = { price = 100000000, weight = 50, marginMin = 5, marginMax = 15 },

    -- Compacts
    ["panto"] = { price = 4500, weight = 50, marginMin = 5, marginMax = 15 },
    ["blista"] = { price = 8600, weight = 50, marginMin = 5, marginMax = 15 },
    ["asbo"] = { price = 7600, weight = 50, marginMin = 5, marginMax = 15 },
    ["brioso"] = { price = 24000, weight = 50, marginMin = 5, marginMax = 15 },
    ["brioso2"] = { price = 18000, weight = 50, marginMin = 5, marginMax = 15 },
    ["brioso3"] = { price = 20000, weight = 50, marginMin = 5, marginMax = 15 },
    ["club"] = { price = 18000, weight = 50, marginMin = 5, marginMax = 15 },
    ["delittante"] = { price = 24000, weight = 50, marginMin = 5, marginMax = 15 },
    ["issi2"] = { price = 30000, weight = 50, marginMin = 5, marginMax = 15 },
    ["issi3"] = { price = 36000, weight = 50, marginMin = 5, marginMax = 15 },

     -- Berlines
     ["asea"] = { price = 16000, weight = 50, marginMin = 5, marginMax = 15 },
     ["asterope"] = { price = 23000, weight = 50, marginMin = 5, marginMax = 15 },
     ["asterope2"] = { price = 31000, weight = 50, marginMin = 5, marginMax = 15 },
     ["cinquemilla"] = { price = 96000, weight = 50, marginMin = 5, marginMax = 15 },
     ["cog55"] = { price = 90000, weight = 50, marginMin = 5, marginMax = 15 },
     ["cognoscenti"] = { price = 70000, weight = 50, marginMin = 5, marginMax = 15 },
     ["deity"] = { price = 69000, weight = 50, marginMin = 5, marginMax = 15 },
     ["emperor"] = { price = 21000, weight = 50, marginMin = 5, marginMax = 15 },
     ["fugitive"] = { price = 43000, weight = 50, marginMin = 5, marginMax = 15 },
     ["glendale"] = { price = 34000, weight = 50, marginMin = 5, marginMax = 15 },
     ["glendale2"] = { price = 44000, weight = 50, marginMin = 5, marginMax = 15 },
     ["impaler5"] = { price = 57500, weight = 50, marginMin = 5, marginMax = 15 },
     ["ingot"] = { price = 26000, weight = 50, marginMin = 5, marginMax = 15 },
     ["intruder"] = { price = 43200, weight = 50, marginMin = 5, marginMax = 15 },

     -- Camionettes
     ["burrito3"] = { price = 13000, weight = 50, marginMin = 5, marginMax = 15 },
     ["camper"] = { price = 25000, weight = 50, marginMin = 5, marginMax = 15 },
     ["gburrito2"] = { price = 70000, weight = 50, marginMin = 5, marginMax = 15 },
     ["journey"] = { price = 6000, weight = 50, marginMin = 5, marginMax = 15 },
     ["journey2"] = { price = 11000, weight = 50, marginMin = 5, marginMax = 15 },

     -- Tout terrain
     ["bfinjection"] = { price = 8000, weight = 50, marginMin = 5, marginMax = 15 },
     ["bifta"] = { price = 23000, weight = 50, marginMin = 5, marginMax = 15 },
     ["blazer"] = { price = 7300, weight = 50, marginMin = 5, marginMax = 15 },
     ["bobcatxl"] = { price = 25000, weight = 50, marginMin = 5, marginMax = 15 },
     ["bohdi2"] = { price = 18000, weight = 50, marginMin = 5, marginMax = 15 },
     ["boor"] = { price = 27000, weight = 50, marginMin = 5, marginMax = 15 },
     ["brawler"] = { price = 42000, weight = 50, marginMin = 5, marginMax = 15 },
     ["draugur"] = { price = 60000, weight = 50, marginMin = 5, marginMax = 15 },
     ["dubsta3"] = { price = 60000, weight = 50, marginMin = 5, marginMax = 15 },
     ["everon"] = { price = 40000, weight = 50, marginMin = 5, marginMax = 15 },
     ["helion"] = { price = 56000, weight = 50, marginMin = 5, marginMax = 15 },

    -- Nouveaux véhicules
   -- ["asteropers"] = { price = 300000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["callista"] = { price = 400000, weight = 50, marginMin = 5, marginMax = 15 },
    ["caracara2"] = { price = 96000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["ccadefxt"] = { price = 250000, weight = 50, marginMin = 5, marginMax = 15 },
 --   ["coquette4c"] = { price = 900000, weight = 50, marginMin = 5, marginMax = 15 },
   -- ["domc"] = { price = 220000, weight = 50, marginMin = 5, marginMax = 15 },
    ["dubsta2"] = { price = 86000, weight = 70, marginMin = 5, marginMax = 15 },
  --  ["estancia"] = { price = 60000, weight = 60, marginMin = 5, marginMax = 15 },
 --   ["fmx"] = { price = 50000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["gauntletc"] = { price = 30000, weight = 50, marginMin = 5, marginMax = 15 },
   -- ["hachura"] = { price = 150000, weight = 50, marginMin = 5, marginMax = 15 },
 --   ["huntley2"] = { price = 195000, weight = 60, marginMin = 5, marginMax = 15 },
   -- ["kunoichi"] = { price = 350000, weight = 50, marginMin = 5, marginMax = 15 },
 --   ["kusa"] = { price = 450000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["navarra"] = { price = 60000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["nexus"] = { price = 550000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["nriata"] = { price = 120000, weight = 50, marginMin = 5, marginMax = 15 },
   -- ["nriata2"] = { price = 130000, weight = 50, marginMin = 5, marginMax = 15 },
   -- ["nscout"] = { price = 400000, weight = 50, marginMin = 5, marginMax = 15 },
    ["primo"] = { price = 22000, weight = 50, marginMin = 5, marginMax = 15 },
    ["primo2"] = { price = 33000, weight = 50, marginMin = 5, marginMax = 15 },
    ["warrener"] = { price = 18000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["remustwo"] = { price = 200000, weight = 50, marginMin = 5, marginMax = 15 },
 --   ["roxanne"] = { price = 250000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["schlagenstr"] = { price = 900000, weight = 50, marginMin = 5, marginMax = 15 },
   -- ["seraph10"] = { price = 700000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["seraph3"] = { price = 650000, weight = 50, marginMin = 5, marginMax = 15 },
   -- ["severo"] = { price = 90000, weight = 50, marginMin = 5, marginMax = 15 },
    ["spritzer"] = { price = 87000, weight = 50, marginMin = 5, marginMax = 15 },
    ["sultan2"] = { price = 59000, weight = 50, marginMin = 5, marginMax = 15 },
    ["sultan3"] = { price = 44000, weight = 50, marginMin = 5, marginMax = 15 },
 --   ["streiter2"] = { price = 85000, weight = 50, marginMin = 5, marginMax = 15 },
   -- ["windsor2c"] = { price = 600000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["sultan2c"] = { price = 600000, weight = 50, marginMin = 5, marginMax = 15 },
  --  ["sentinelsg4"] = { price = 47500, weight = 50, marginMin = 5, marginMax = 15 },
    ["chino"] = { price = 35000, weight = 50, marginMin = 5, marginMax = 15 },
    ["chino2"] = { price = 45000, weight = 50, marginMin = 5, marginMax = 15 },
    ["clique"] = { price = 38000, weight = 50, marginMin = 5, marginMax = 15 },
    ["clique2"] = { price = 42000, weight = 50, marginMin = 5, marginMax = 15 },
    ["coquette3"] = { price = 103000, weight = 50, marginMin = 5, marginMax = 15 },
    ["eudora"] = { price = 22000, weight = 50, marginMin = 5, marginMax = 15 },
    ["hustler"] = { price = 41000, weight = 50, marginMin = 5, marginMax = 15 },

    -- Motos
    ["akuma"] = { price = 18400, weight = 50, marginMin = 5, marginMax = 15 },
    ["bati"] = { price = 33600, weight = 50, marginMin = 5, marginMax = 15 },
    ["bati2"] = { price = 46400, weight = 50, marginMin = 5, marginMax = 15 },
    ["bf400"] = { price = 13000, weight = 50, marginMin = 5, marginMax = 15 },
    ["chimera"] = { price = 37000, weight = 50, marginMin = 5, marginMax = 15 },
    ["cliffhanger"] = { price = 18700, weight = 50, marginMin = 5, marginMax = 15 },
    ["daemon"] = { price = 19300, weight = 50, marginMin = 5, marginMax = 15 },
    ["daemon2"] = { price = 21200, weight = 50, marginMin = 5, marginMax = 15 },
    ["enduro"] = { price = 14600, weight = 50, marginMin = 5, marginMax = 15 },
    ["faggio"] = { price = 3000, weight = 50, marginMin = 5, marginMax = 15 },
    ["faggio2"] = { price = 4000, weight = 50, marginMin = 5, marginMax = 15 },
    ["faggio3"] = { price = 5000, weight = 50, marginMin = 5, marginMax = 15 },
    ["gargoyle"] = { price = 21300, weight = 50, marginMin = 5, marginMax = 15 },
    ["hakuchou"] = { price = 40000, weight = 50, marginMin = 5, marginMax = 15 },
    ["hakuchou2"] = { price = 58800, weight = 50, marginMin = 5, marginMax = 15 },
    ["lectro"] = { price = 23400, weight = 50, marginMin = 5, marginMax = 15 },
    ["manchez"] = { price = 13200, weight = 50, marginMin = 5, marginMax = 15 },
    ["manchez2"] = { price = 15400, weight = 50, marginMin = 5, marginMax = 15 },
    ["nemesis"] = { price = 25000, weight = 50, marginMin = 5, marginMax = 15 },
    ["ratbike"] = { price = 8650, weight = 50, marginMin = 5, marginMax = 15 },
    ["sanchez"] = { price = 7900, weight = 50, marginMin = 5, marginMax = 15 },
    ["sanchez2"] = { price = 10000, weight = 50, marginMin = 5, marginMax = 15 },
    ["thrust"] = { price = 29000, weight = 50, marginMin = 5, marginMax = 15 },
    ["vortex"] = { price = 42000, weight = 50, marginMin = 5, marginMax = 15 },
    ["bagger"] = { price = 22200, weight = 50, marginMin = 5, marginMax = 15 },
    ["carbonrs"] = { price = 25000, weight = 50, marginMin = 5, marginMax = 15 },
    ["defiler"] = { price = 32000, weight = 50, marginMin = 5, marginMax = 15 },
    ["diablous"] = { price = 32000, weight = 50, marginMin = 5, marginMax = 15 },
    ["double"] = { price = 38000, weight = 50, marginMin = 5, marginMax = 15 },
    ["esskey"] = { price = 22000, weight = 50, marginMin = 5, marginMax = 15 },
    ["innovation"] = { price = 37000, weight = 50, marginMin = 5, marginMax = 15 }
}


RegisterServerEvent('fb:vehicle:shop:test')
AddEventHandler('fb:vehicle:shop:test', function(isTesting)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    if isTesting then
        TriggerClientEvent('esx:showNotification', _source, 'Vous avez ~g~15 secondes~w~ pour tester le véhicule.')
    end
end)

function GeneratePlate()
    local plate = string.upper(GetRandomLetter(5) .. '' .. GetRandomNumber(3))
    return plate
end

function GetRandomLetter(length)
    local chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
    local randomString = ''
    math.randomseed(GetGameTimer())

    for i = 1, length do
        local rand = math.random(#chars)
        randomString = randomString .. chars:sub(rand, rand)
    end

    return randomString
end

function GetRandomNumber(length)
    local nums = '0123456789'
    local randomString = ''
    math.randomseed(GetGameTimer())

    for i = 1, length do
        local rand = math.random(#nums)
        randomString = randomString .. nums:sub(rand, rand)
    end

    return randomString
end

RegisterServerEvent('fb:vehicle:shop:buy')
AddEventHandler('fb:vehicle:shop:buy', function(targetId, model, marginMin, colorHex)
    local _source = source -- vendeur (cardealer)
    local xDealer = ESX.GetPlayerFromId(_source)
    if not xDealer or not xDealer.job or xDealer.job.name ~= 'cardealer' then
        TriggerClientEvent('esx:showNotification', _source, '~r~Seul le concessionnaire peut effectuer un achat.')
        return
    end

    local xBuyer = ESX.GetPlayerFromId(targetId)
    if not xBuyer then
        TriggerClientEvent('esx:showNotification', _source, '~r~Aucun client valide sélectionné.')
        return
    end

    local vehicleData = vehiclesForSale[model]
    if not vehicleData then
        TriggerClientEvent('esx:showNotification', _source, "~r~Ce véhicule n'est pas en vente.")
        return
    end

    local price = vehicleData.price

    -- Enregistrer une vente en attente et envoyer le choix au client
    pendingSales[targetId] = {
        dealerId = _source,
        model = model,
        price = price,
        colorHex = colorHex,
        createdAt = os.time(),
        expiresAt = os.time() + 60, -- 60s pour répondre
    }

    TriggerClientEvent('fb:vehicle:shop:cashorbank', targetId, price, model, _source, colorHex)
    TriggerClientEvent('esx:showNotification', _source, '~b~Demande de paiement envoyée au client. En attente de sa réponse...')
end)

-- Paiement décidé par le client: espèces
RegisterServerEvent('fb:vehicle:shop:buyerPayMoney')
AddEventHandler('fb:vehicle:shop:buyerPayMoney', function(amount, model, dealerId, colorHex)
    local buyerId = source
    local sale = pendingSales[buyerId]
    if not sale or sale.model ~= model or sale.price ~= amount or sale.dealerId ~= dealerId then
        TriggerClientEvent('esx:showNotification', buyerId, '~r~Aucune vente en attente ou données invalides.')
        return
    end
    if sale.expiresAt and os.time() > sale.expiresAt then
        pendingSales[buyerId] = nil
        TriggerClientEvent('esx:showNotification', buyerId, '~r~La demande a expiré.')
        TriggerClientEvent('esx:showNotification', dealerId, '~r~La demande du client a expiré.')
        return
    end

    local xDealer = ESX.GetPlayerFromId(dealerId)
    if not xDealer or not xDealer.job or xDealer.job.name ~= 'cardealer' then
        pendingSales[buyerId] = nil
        TriggerClientEvent('esx:showNotification', buyerId, '~r~Vendeur invalide.')
        return
    end

    local xBuyer = ESX.GetPlayerFromId(buyerId)
    if not xBuyer then
        pendingSales[buyerId] = nil
        TriggerClientEvent('esx:showNotification', dealerId, '~r~Client introuvable.')
        return
    end

    -- Vérifier que le modèle est toujours en vente
    local vehicleData = vehiclesForSale[model]
    if not vehicleData or vehicleData.price ~= amount then
        pendingSales[buyerId] = nil
        TriggerClientEvent('esx:showNotification', buyerId, "~r~Le véhicule n'est plus disponible.")
        TriggerClientEvent('esx:showNotification', dealerId, "~r~Le véhicule n'est plus disponible.")
        return
    end

    -- Vérifier l'argent liquide du client
    local items = exports.ox_inventory:Search(buyerId, 'count', 'money')
    local count = 0
    if items then
        if type(items) == 'number' then
            count = items
        elseif type(items) == 'table' then
            for _, item in pairs(items) do
                if item.name == 'money' and item.count then
                    count = item.count
                    break
                end
            end
        end
    end

    if count < amount then
        TriggerClientEvent('fb_ui:vehicleshop:notif:notenough', buyerId)
        return
    end

    exports.ox_inventory:RemoveItem(buyerId, 'money', amount)

    -- Enregistrer et spawn pour le client
    local plate = GeneratePlate()
    local identifier = xBuyer.identifier
    MySQL.Async.execute('INSERT INTO owned_vehicles (owner, plate, vehicle) VALUES (@owner, @plate, @vehicle)', {
        ['@owner'] = identifier,
        ['@plate'] = plate,
        ['@vehicle'] = json.encode({ model = GetHashKey(model), plate = plate })
    }, function(rowsChanged)
        if rowsChanged and rowsChanged > 0 then
            local vehicleSpawnCoords = { x = -46.2, y = -1082.08, z = 26.16, w = 35.81 }
            TriggerClientEvent('fb:vehicle:shop:spawnVehicle', buyerId, model, plate, vehicleSpawnCoords, colorHex)
            TriggerClientEvent('_CH:_CH_CREATE_GREY_CARD', buyerId, plate, { owner = identifier, model = model, plate = plate })
            exports['ox_inventory']:AddItem(buyerId, 'carkeys', 1, { label = 'Clé du véhicule ' .. plate, plate = plate })
            TriggerClientEvent('fb_ui:vehicleshop:notif:youbought', buyerId, model, amount)
            TriggerClientEvent('fb_bankv2:refresh', buyerId)
            TriggerClientEvent('esx:showNotification', buyerId, ("~g~Vous avez acheté: ~b~%s~w~ Plaque: ~b~%s~w~ Prix: ~g~%s$"):format(model, plate, amount))
            pendingSales[buyerId] = nil
        else
            TriggerClientEvent('esx:showNotification', buyerId, "~r~Erreur lors de l'enregistrement du véhicule.")
        end
    end)
end)

-- Paiement décidé par le client: carte bancaire
RegisterServerEvent('fb:vehicle:shop:buyerPayWithCb')
AddEventHandler('fb:vehicle:shop:buyerPayWithCb', function(price, model, dealerId, colorHex, pin)
    local buyerId = source
    local sale = pendingSales[buyerId]
    if not sale or sale.model ~= model or sale.price ~= price or sale.dealerId ~= dealerId then
        TriggerClientEvent('esx:showNotification', buyerId, '~r~Aucune vente en attente ou données invalides.')
        return
    end
    if sale.expiresAt and os.time() > sale.expiresAt then
        pendingSales[buyerId] = nil
        TriggerClientEvent('esx:showNotification', buyerId, '~r~La demande a expiré.')
        TriggerClientEvent('esx:showNotification', dealerId, '~r~La demande du client a expiré.')
        return
    end

    local xDealer = ESX.GetPlayerFromId(dealerId)
    if not xDealer or not xDealer.job or xDealer.job.name ~= 'cardealer' then
        pendingSales[buyerId] = nil
        TriggerClientEvent('esx:showNotification', buyerId, '~r~Vendeur invalide.')
        return
    end

    local xBuyer = ESX.GetPlayerFromId(buyerId)
    if not xBuyer then
        pendingSales[buyerId] = nil
        TriggerClientEvent('esx:showNotification', dealerId, '~r~Client introuvable.')
        return
    end

    local cards = exports.ox_inventory:Search(buyerId, 'slots', 'cb')
    if not cards or #cards == 0 then
        TriggerClientEvent('fb_ui:vehicleshop:notif:notcb', buyerId, "Vous n'avez pas de carte bancaire.")
        return
    end

    local priceNum = tonumber(price)
    if not priceNum then
        TriggerClientEvent('fb_ui:vehicleshop:notif:noterreur', buyerId, 'Erreur de données.')
        return
    end

    if type(pin) ~= 'string' or #pin ~= 4 or not tonumber(pin) then
        sale.pinAttempts = (sale.pinAttempts or 0) + 1
        local remaining = 3 - sale.pinAttempts
        TriggerClientEvent('esx:showNotification', buyerId, ('~r~Code PIN invalide. Tentatives restantes: %d'):format(math.max(0, remaining)))
        TriggerClientEvent('fb_ui:vehicleshop:pinbad', buyerId, 'fb:vehicle:shop:buyerPayWithCb', remaining, { price = price, model = model, dealerId = dealerId, color = colorHex })
        if sale.pinAttempts >= 3 then
            pendingSales[buyerId] = nil
            TriggerClientEvent('esx:showNotification', buyerId, '~r~Achat annulé.')
            TriggerClientEvent('esx:showNotification', dealerId, '~r~Achat annulé par mauvais code.')
        end
        return
    end

    local chosenCard = nil
    for _, c in ipairs(cards) do
        local md = c.metadata or {}
        if md.pin == pin then
            chosenCard = md
            break
        end
    end
    if not chosenCard or not chosenCard.iban or chosenCard.iban == '' then
        sale.pinAttempts = (sale.pinAttempts or 0) + 1
        local remaining = 3 - sale.pinAttempts
        TriggerClientEvent('esx:showNotification', buyerId, ('~r~Code PIN incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
        TriggerClientEvent('fb_ui:vehicleshop:pinbad', buyerId, 'fb:vehicle:shop:buyerPayWithCb', remaining, { price = price, model = model, dealerId = dealerId, color = colorHex })
        if sale.pinAttempts >= 3 then
            pendingSales[buyerId] = nil
            TriggerClientEvent('esx:showNotification', buyerId, '~r~Achat annulé.')
            TriggerClientEvent('esx:showNotification', dealerId, '~r~Achat annulé par mauvais code.')
        end
        return
    end

    local function finalizePurchase(accountId)
        local plate = GeneratePlate()
        local identifier = xBuyer.identifier
        MySQL.Async.execute('INSERT INTO owned_vehicles (owner, plate, vehicle) VALUES (@owner, @plate, @vehicle)', {
            ['@owner'] = identifier,
            ['@plate'] = plate,
            ['@vehicle'] = json.encode({ model = GetHashKey(model), plate = plate })
        }, function(rowsChanged)
            if rowsChanged and rowsChanged > 0 then
                local vehicleSpawnCoords = { x = -46.2, y = -1082.08, z = 26.16, w = 35.81 }
                TriggerClientEvent('fb:vehicle:shop:spawnVehicle', buyerId, model, plate, vehicleSpawnCoords, colorHex)
                TriggerClientEvent('_CH:_CH_CREATE_GREY_CARD', buyerId, plate, { owner = identifier, model = model, plate = plate })
                exports['ox_inventory']:AddItem(buyerId, 'carkeys', 1, { label = 'Clé du véhicule ' .. plate, plate = plate })
                TriggerClientEvent('fb_ui:vehicleshop:notif:youbought', buyerId, model, priceNum)
                TriggerClientEvent('fb_bankv2:refresh', buyerId)
                TriggerClientEvent('esx:showNotification', buyerId, ('~g~Vous avez acheté: ~b~%s~w~ Plaque: ~b~%s~w~ Prix: ~g~%s$'):format(model, plate, priceNum))
                pendingSales[buyerId] = nil
            else
                TriggerClientEvent('esx:showNotification', buyerId, "~r~Erreur lors de l'enregistrement du véhicule.")
            end
        end)
    end

    local iban = chosenCard.iban
    MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = @iban AND owner = @owner', {
        ['@iban'] = iban,
        ['@owner'] = xBuyer.identifier
    }, function(r1)
        local row = r1 and r1[1] or nil
        local function fallback()
            MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = @iban', {
                ['@iban'] = iban
            }, function(r2)
                row = r2 and r2[1] or nil
                proceed()
            end)
        end
        local function proceed()
            if not row then
                sale.pinAttempts = (sale.pinAttempts or 0) + 1
                local remaining = 3 - sale.pinAttempts
                TriggerClientEvent('esx:showNotification', buyerId, ('~r~Compte introuvable ou code incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
                TriggerClientEvent('fb_ui:vehicleshop:pinbad', buyerId, 'fb:vehicle:shop:buyerPayWithCb', remaining, { price = price, model = model, dealerId = dealerId, color = colorHex })
                if sale.pinAttempts >= 3 then
                    pendingSales[buyerId] = nil
                    TriggerClientEvent('esx:showNotification', buyerId, '~r~Achat annulé.')
                    TriggerClientEvent('esx:showNotification', dealerId, '~r~Achat annulé par mauvais code.')
                end
                return
            end
            if tostring(row.pin) ~= tostring(pin) then
                sale.pinAttempts = (sale.pinAttempts or 0) + 1
                local remaining = 3 - sale.pinAttempts
                TriggerClientEvent('esx:showNotification', buyerId, ('~r~Code PIN incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
                TriggerClientEvent('fb_ui:vehicleshop:pinbad', buyerId, 'fb:vehicle:shop:buyerPayWithCb', remaining, { price = price, model = model, dealerId = dealerId, color = colorHex })
                if sale.pinAttempts >= 3 then
                    pendingSales[buyerId] = nil
                    TriggerClientEvent('esx:showNotification', buyerId, '~r~Achat annulé.')
                    TriggerClientEvent('esx:showNotification', dealerId, '~r~Achat annulé par mauvais code.')
                end
                return
            end
            TriggerClientEvent('fb_ui:keypad:close', buyerId)
            local accountId = row.id
            local balanceNum = tonumber(row.balance) or 0
            if balanceNum < priceNum then
                TriggerClientEvent('fb_ui:vehicleshop:notif:notfound', buyerId)
                return
            end
            MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE id = @id AND balance >= @amount', {
                ['@amount'] = priceNum,
                ['@id'] = accountId
            }, function(rowsChanged)
                if not rowsChanged or rowsChanged == 0 then
                    TriggerClientEvent('fb_ui:vehicleshop:notif:notenough', buyerId, 'Erreur lors du débit.')
                    return
                end
                MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (@accountId, @reason, @montant, @type, NOW())', {
                    ['@accountId'] = accountId,
                    ['@reason'] = 'Achat véhicule',
                    ['@montant'] = priceNum,
                    ['@type'] = 'withdraw'
                })
                MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE accountId = @accountId AND date = CURDATE()', {
                    ['@accountId'] = tostring(accountId)
                }, function(ds)
                    if ds and ds[1] then
                        MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + @amount WHERE accountId = @accountId AND date = CURDATE()', {
                            ['@amount'] = priceNum,
                            ['@accountId'] = tostring(accountId)
                        })
                    else
                        MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @accountId)', {
                            ['@revenus'] = 0,
                            ['@depenses'] = priceNum,
                            ['@accountId'] = tostring(accountId)
                        })
                    end
                    finalizePurchase(accountId)
                end)
            end)
        end
        if not row then fallback() else proceed() end
    end)
end)

-- Helper: check if any cardealer is online
local function IsAnyDealerOnline()
    local players = ESX.GetPlayers()
    if not players or #players == 0 then return false end
    for _, id in ipairs(players) do
        local xP = ESX.GetPlayerFromId(id)
        if xP and xP.job and xP.job.name == 'cardealer' then
            return true
        end
    end
    return false
end

-- Reply to dealer online status requests
RegisterServerEvent('fb:vehicle:shop:requestDealerOnline')
AddEventHandler('fb:vehicle:shop:requestDealerOnline', function()
    local src = source
    local online = IsAnyDealerOnline()
    TriggerClientEvent('fb:vehicle:shop:replyDealerOnline', src, online)
end)

-- Direct buy (cash) when no dealer online
RegisterServerEvent('fb:vehicle:shop:directBuyMoney')
AddEventHandler('fb:vehicle:shop:directBuyMoney', function(model, colorHex)
    local buyerId = source
    if IsAnyDealerOnline() then
        TriggerClientEvent('esx:showNotification', buyerId, '~r~Un concessionnaire est en ville, passez par lui pour acheter.')
        return
    end

    local xBuyer = ESX.GetPlayerFromId(buyerId)
    if not xBuyer then return end

    local vehicleData = vehiclesForSale[model]
    if not vehicleData then
        TriggerClientEvent('esx:showNotification', buyerId, "~r~Ce véhicule n'est pas en vente.")
        return
    end

    local amount = tonumber(vehicleData.price)
    if not amount then
        TriggerClientEvent('fb_ui:vehicleshop:notif:noterreur', buyerId, 'Erreur de données.')
        return
    end

    local items = exports.ox_inventory:Search(buyerId, 'count', 'money')
    local count = 0
    if items then
        if type(items) == 'number' then
            count = items
        elseif type(items) == 'table' then
            for _, item in pairs(items) do
                if item.name == 'money' and item.count then
                    count = item.count
                    break
                end
            end
        end
    end

    if count < amount then
        TriggerClientEvent('fb_ui:vehicleshop:notif:notenough', buyerId)
        return
    end

    exports.ox_inventory:RemoveItem(buyerId, 'money', amount)

    local plate = GeneratePlate()
    local identifier = xBuyer.identifier
    MySQL.Async.execute('INSERT INTO owned_vehicles (owner, plate, vehicle) VALUES (@owner, @plate, @vehicle)', {
        ['@owner'] = identifier,
        ['@plate'] = plate,
        ['@vehicle'] = json.encode({ model = GetHashKey(model), plate = plate })
    }, function(rowsChanged)
        if rowsChanged and rowsChanged > 0 then
            local vehicleSpawnCoords = { x = -46.2, y = -1082.08, z = 26.16, w = 35.81 }
            TriggerClientEvent('fb:vehicle:shop:spawnVehicle', buyerId, model, plate, vehicleSpawnCoords, colorHex)
            TriggerClientEvent('_CH:_CH_CREATE_GREY_CARD', buyerId, plate, { owner = identifier, model = model, plate = plate })
            exports['ox_inventory']:AddItem(buyerId, 'carkeys', 1, { label = 'Clé du véhicule ' .. plate, plate = plate })
            TriggerClientEvent('fb_ui:vehicleshop:notif:youbought', buyerId, model, amount)
            TriggerClientEvent('esx:showNotification', buyerId, ('~g~Vous avez acheté: ~b~%s~w~ Plaque: ~b~%s~w~ Prix: ~g~%s$'):format(model, plate, amount))
            pendingSales[buyerId] = nil
        else
            TriggerClientEvent('esx:showNotification', buyerId, "~r~Erreur lors de l'enregistrement du véhicule.")
        end
    end)
end)

-- Direct buy (card) when no dealer online
RegisterServerEvent('fb:vehicle:shop:directBuyWithCb')
AddEventHandler('fb:vehicle:shop:directBuyWithCb', function(model, colorHex, pin)
    local buyerId = source
    if IsAnyDealerOnline() then
        TriggerClientEvent('esx:showNotification', buyerId, '~r~Un concessionnaire est en ville, passez par lui pour acheter.')
        return
    end

    local xBuyer = ESX.GetPlayerFromId(buyerId)
    if not xBuyer then return end

    local vehicleData = vehiclesForSale[model]
    if not vehicleData then
        TriggerClientEvent('esx:showNotification', buyerId, "~r~Ce véhicule n'est pas en vente.")
        return
    end

    local priceNum = tonumber(vehicleData.price)
    if not priceNum then
        TriggerClientEvent('fb_ui:vehicleshop:notif:noterreur', buyerId, 'Erreur de données.')
        return
    end

    local cards = exports.ox_inventory:Search(buyerId, 'slots', 'cb')
    if not cards or #cards == 0 then
        TriggerClientEvent('fb_ui:vehicleshop:notif:notcb', buyerId, "Vous n'avez pas de carte bancaire.")
        return
    end

    if type(pin) ~= 'string' or #pin ~= 4 or not tonumber(pin) then
        directPinAttempts[buyerId] = (directPinAttempts[buyerId] or 0) + 1
        local remaining = 3 - directPinAttempts[buyerId]
        TriggerClientEvent('esx:showNotification', buyerId, ('~r~Code PIN invalide. Tentatives restantes: %d'):format(math.max(0, remaining)))
        TriggerClientEvent('fb_ui:vehicleshop:pinbad', buyerId, 'fb:vehicle:shop:directBuyWithCb', remaining, { model = model, color = colorHex })
        if directPinAttempts[buyerId] >= 3 then
            directPinAttempts[buyerId] = nil
            TriggerClientEvent('esx:showNotification', buyerId, '~r~Achat annulé.')
        end
        return
    end

    local function finalizePurchase()
        local plate = GeneratePlate()
        local identifier = xBuyer.identifier
        MySQL.Async.execute('INSERT INTO owned_vehicles (owner, plate, vehicle) VALUES (@owner, @plate, @vehicle)', {
            ['@owner'] = identifier,
            ['@plate'] = plate,
            ['@vehicle'] = json.encode({ model = GetHashKey(model), plate = plate })
        }, function(rowsChanged)
            if rowsChanged and rowsChanged > 0 then
                local vehicleSpawnCoords = { x = -46.2, y = -1082.08, z = 26.16, w = 35.81 }
                TriggerClientEvent('fb:vehicle:shop:spawnVehicle', buyerId, model, plate, vehicleSpawnCoords, colorHex)
                TriggerClientEvent('_CH:_CH_CREATE_GREY_CARD', buyerId, plate, { owner = identifier, model = model, plate = plate })
                exports['ox_inventory']:AddItem(buyerId, 'carkeys', 1, { label = 'Clé du véhicule ' .. plate, plate = plate })
                TriggerClientEvent('fb_ui:vehicleshop:notif:youbought', buyerId, model, priceNum)
                TriggerClientEvent('fb_bankv2:refresh', buyerId)
                TriggerClientEvent('esx:showNotification', buyerId, ('~g~Vous avez acheté: ~b~%s~w~ Plaque: ~b~%s~w~ Prix: ~g~%s$'):format(model, plate, priceNum))
            else
                TriggerClientEvent('esx:showNotification', buyerId, "~r~Erreur lors de l'enregistrement du véhicule.")
            end
        end)
    end

    local chosenCard = nil
    for _, c in ipairs(cards) do
        local md = c.metadata or {}
        if md.pin == pin then
            chosenCard = md
            break
        end
    end
    if not chosenCard or not chosenCard.iban or chosenCard.iban == '' then
        directPinAttempts[buyerId] = (directPinAttempts[buyerId] or 0) + 1
        local remaining = 3 - directPinAttempts[buyerId]
        TriggerClientEvent('esx:showNotification', buyerId, ('~r~Code PIN incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
        TriggerClientEvent('fb_ui:vehicleshop:pinbad', buyerId, 'fb:vehicle:shop:directBuyWithCb', remaining, { model = model, color = colorHex })
        if directPinAttempts[buyerId] >= 3 then
            directPinAttempts[buyerId] = nil
            TriggerClientEvent('esx:showNotification', buyerId, '~r~Achat annulé.')
        end
        return
    end

    local function finalizePurchase()
        local plate = GeneratePlate()
        local identifier = xBuyer.identifier
        MySQL.Async.execute('INSERT INTO owned_vehicles (owner, plate, vehicle) VALUES (@owner, @plate, @vehicle)', {
            ['@owner'] = identifier,
            ['@plate'] = plate,
            ['@vehicle'] = json.encode({ model = GetHashKey(model), plate = plate })
        }, function(rowsChanged)
            if rowsChanged and rowsChanged > 0 then
                local vehicleSpawnCoords = { x = -46.2, y = -1082.08, z = 26.16, w = 35.81 }
                TriggerClientEvent('fb:vehicle:shop:spawnVehicle', buyerId, model, plate, vehicleSpawnCoords, colorHex)
                TriggerClientEvent('_CH:_CH_CREATE_GREY_CARD', buyerId, plate, { owner = identifier, model = model, plate = plate })
                exports['ox_inventory']:AddItem(buyerId, 'carkeys', 1, { label = 'Clé du véhicule ' .. plate, plate = plate })
                TriggerClientEvent('fb_ui:vehicleshop:notif:youbought', buyerId, model, priceNum)
                TriggerClientEvent('fb_bankv2:refresh', buyerId)
                TriggerClientEvent('esx:showNotification', buyerId, ('~g~Vous avez acheté: ~b~%s~w~ Plaque: ~b~%s~w~ Prix: ~g~%s$'):format(model, plate, priceNum))
                directPinAttempts[buyerId] = nil
            else
                TriggerClientEvent('esx:showNotification', buyerId, "~r~Erreur lors de l'enregistrement du véhicule.")
            end
        end)
    end

    local iban = chosenCard.iban
    MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = @iban AND owner = @owner', {
        ['@iban'] = iban,
        ['@owner'] = xBuyer.identifier
    }, function(r1)
        local row = r1 and r1[1] or nil
        local function fallback()
            MySQL.Async.fetchAll('SELECT id, balance, pin FROM bank_accounts WHERE iban = @iban', {
                ['@iban'] = iban
            }, function(r2)
                row = r2 and r2[1] or nil
                proceed()
            end)
        end
        local function proceed()
            if not row then
                directPinAttempts[buyerId] = (directPinAttempts[buyerId] or 0) + 1
                local remaining = 3 - directPinAttempts[buyerId]
                TriggerClientEvent('esx:showNotification', buyerId, ('~r~Compte introuvable ou code incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
                TriggerClientEvent('fb_ui:vehicleshop:pinbad', buyerId, 'fb:vehicle:shop:directBuyWithCb', remaining, { model = model, color = colorHex })
                if directPinAttempts[buyerId] >= 3 then
                    directPinAttempts[buyerId] = nil
                    TriggerClientEvent('esx:showNotification', buyerId, '~r~Achat annulé.')
                end
                return
            end
            if tostring(row.pin) ~= tostring(pin) then
                directPinAttempts[buyerId] = (directPinAttempts[buyerId] or 0) + 1
                local remaining = 3 - directPinAttempts[buyerId]
                TriggerClientEvent('esx:showNotification', buyerId, ('~r~Code PIN incorrect. Tentatives restantes: %d'):format(math.max(0, remaining)))
                TriggerClientEvent('fb_ui:vehicleshop:pinbad', buyerId, 'fb:vehicle:shop:directBuyWithCb', remaining, { model = model, color = colorHex })
                if directPinAttempts[buyerId] >= 3 then
                    directPinAttempts[buyerId] = nil
                    TriggerClientEvent('esx:showNotification', buyerId, '~r~Achat annulé.')
                end
                return
            end
            TriggerClientEvent('fb_ui:keypad:close', buyerId)
            local accountId = row.id
            local balanceNum = tonumber(row.balance) or 0
            if balanceNum < priceNum then
                TriggerClientEvent('fb_ui:vehicleshop:notif:notfound', buyerId)
                return
            end
            MySQL.Async.execute('UPDATE bank_accounts SET balance = balance - @amount WHERE id = @id AND balance >= @amount', {
                ['@amount'] = priceNum,
                ['@id'] = accountId
            }, function(rowsChanged)
                if not rowsChanged or rowsChanged == 0 then
                    TriggerClientEvent('fb_ui:vehicleshop:notif:notenough', buyerId, 'Erreur lors du débit.')
                    return
                end
                MySQL.Async.execute('INSERT INTO bank_transactions (accountId, reason, montant, type, date) VALUES (@accountId, @reason, @montant, @type, NOW())', {
                    ['@accountId'] = accountId,
                    ['@reason'] = 'Achat véhicule',
                    ['@montant'] = priceNum,
                    ['@type'] = 'withdraw'
                })
                MySQL.Async.fetchAll('SELECT id FROM bank_datas WHERE accountId = @accountId AND date = CURDATE()', {
                    ['@accountId'] = tostring(accountId)
                }, function(ds)
                    if ds and ds[1] then
                        MySQL.Async.execute('UPDATE bank_datas SET depenses = depenses + @amount WHERE accountId = @accountId AND date = CURDATE()', {
                            ['@amount'] = priceNum,
                            ['@accountId'] = tostring(accountId)
                        })
                    else
                        MySQL.Async.execute('INSERT INTO bank_datas (revenus, depenses, date, accountId) VALUES (@revenus, @depenses, CURDATE(), @accountId)', {
                            ['@revenus'] = 0,
                            ['@depenses'] = priceNum,
                            ['@accountId'] = tostring(accountId)
                        })
                    end
                    finalizePurchase()
                end)
            end)
        end
        if not row then fallback() else proceed() end
    end)
end)
