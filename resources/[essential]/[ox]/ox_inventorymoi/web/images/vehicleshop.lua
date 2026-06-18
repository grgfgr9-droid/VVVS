ESX = exports['es_extended']:getSharedObject()

local vehiclesTable = {}
local onlyToSelf = false
local isS4NACardealerOpened = false
local s4naDealerOnline = nil -- inconnue au démarrage
local dealerStatusReceived = false

-- Initialisation prudente du PlayerData si disponible
Citizen.CreateThread(function()
    if ESX and ESX.GetPlayerData then
        local pd = ESX.GetPlayerData()
        if pd and pd.job then
            ESX.PlayerData = pd
        end
    end
end)

-- Réception de l'état en ligne des concessionnaires
-- (This block replaces prior handler to add a received flag)
local dealerStatusReceived = false
RegisterNetEvent('fb:vehicle:shop:replyDealerOnline')
AddEventHandler('fb:vehicle:shop:replyDealerOnline', function(isOnline)
    s4naDealerOnline = (isOnline == true)
    dealerStatusReceived = true
    if isS4NACardealerOpened then
        local job = ESX.PlayerData and ESX.PlayerData.job or nil
        local allow = (s4naDealerOnline and job and job.name == 'cardealer') or (not s4naDealerOnline)
        SendReactMessage('VehicleShop:SetAllowBuying', allow)
    end
end)

-- At top-level variable definition, set s4naDealerOnline to nil instead of false

-- Mise à jour du PlayerData à l’arrivée du joueur
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
    if isS4NACardealerOpened then
        local job = xPlayer.job
        local allow = (s4naDealerOnline and job and job.name == 'cardealer') or (not s4naDealerOnline)
        SendReactMessage("VehicleShop:SetAllowBuying", allow)
    end
end)

-- Mise à jour du job à chaud
RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData = ESX.PlayerData or {}
    ESX.PlayerData.job = job
    if isS4NACardealerOpened then
        local allow = (s4naDealerOnline and job and job.name == 'cardealer') or (not s4naDealerOnline)
        SendReactMessage("VehicleShop:SetAllowBuying", allow)
    end
end)

local coordsTest = vector3(-2126.072265625, 1106.0412597656, -27.366662979126)
local headingTest = 266.5611267089844

local s4nashop = {
    { blip = 523, blipColor = 77, blipScale = 0.5, x = -57.42, y = -1097.25, z = 26.42, blipText = "Concessionaire", S4NACardealerDistance = 3 },
}

local s4nashopmarker = {
    Size  = { x = 0.8, y = 0.8, z = 0.8 },
    Color = { r = 0, g = 0, b = 0 },
    Type  = 6,
}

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


Citizen.CreateThread(function()
    for k, v in ipairs(s4nashop) do
        local blip = AddBlipForCoord(v.x, v.y, v.z)
        SetBlipSprite(blip, v.blip)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, v.blipScale)
        SetBlipColour(blip, v.blipColor)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(v.blipText)
        EndTextCommandSetBlipName(blip)
    end
end)

function NearS4NACardealer()
    local pos = GetEntityCoords(GetPlayerPed(-1))

    for k, v in pairs(s4nashop) do
        local dist = GetDistanceBetweenCoords(v.x, v.y, v.z, pos.x, pos.y, pos.z, true)

        if dist <= v.S4NACardealerDistance then
            return true
        elseif dist <= v.S4NACardealerDistance + 5 then
            return "update"
        end
    end
end

Citizen.CreateThread(function()
    local inRange = false
    local shown = false

    while true do
        inRange = false
        Citizen.Wait(0)
        if NearS4NACardealer() and not isS4NACardealerOpened and NearS4NACardealer() ~= "update" then
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_PICKUP~ pour accéder au catalogue")
            if IsControlJustReleased(0, 38) then
                -- Demander au serveur si un concessionnaire est en ligne
                dealerStatusReceived = false
                TriggerServerEvent('fb:vehicle:shop:requestDealerOnline')
                local started = GetGameTimer()
                while not dealerStatusReceived and GetGameTimer() - started < 1500 do
                    Citizen.Wait(0)
                end

                local jobName = ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name or nil
                local allowBuying
                if dealerStatusReceived then
                    allowBuying = (s4naDealerOnline and jobName == 'cardealer') or (not s4naDealerOnline)
                else
                    -- si non reçu, par sécurité exiger le concessionnaire
                    allowBuying = (jobName == 'cardealer')
                end
                local allowTesting = true
                local displayPrices = true
                local onlyToSelf = false
                isS4NACardealerOpened = true
                TriggerEvent('fb_ui:vehicleshop:open', vehiclesForSale, allowBuying, allowTesting, displayPrices, onlyToSelf)
            end
        elseif NearS4NACardealer() == "update" then
            Citizen.Wait(300)
        else
            Citizen.Wait(1000)
        end

        if inRange and not shown then
            shown = true
            exports['okokTextUI']:Open('[E] Pour ouvrir le concessionaire', 'darkblue', 'left')
        elseif not inRange and shown then
            shown = false
            exports['okokTextUI']:Close()
        end
    end
end)

RegisterNetEvent('fb:vehicle:shop:spawnVehicle')
AddEventHandler('fb:vehicle:shop:spawnVehicle', function(model, plate, coords, colorHex)
    local modelHash = GetHashKey(model)

    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do
        Wait(0)
    end

    local vehicle = CreateVehicle(modelHash, coords.x, coords.y, coords.z, coords.w, true, false)

    -- Apply custom color if provided
    if type(colorHex) == 'string' then
        local hex = colorHex:gsub('#','')
        if #hex == 6 then
            local r = tonumber(hex:sub(1, 2), 16) or 0
            local g = tonumber(hex:sub(3, 4), 16) or 0
            local b = tonumber(hex:sub(5, 6), 16) or 0
            SetVehicleCustomPrimaryColour(vehicle, r, g, b)
            SetVehicleCustomSecondaryColour(vehicle, r, g, b)
        end
    end

    SetVehicleNumberPlateText(vehicle, plate)

    TaskWarpPedIntoVehicle(PlayerPedId(), vehicle, -1)

    SetModelAsNoLongerNeeded(modelHash)

    -- TriggerEvent('esx:showNotification', '~g~Votre véhicule a été livré !')
end)

RegisterNetEvent('fb:vehicle:shop:spawnVehicle2')
AddEventHandler('fb:vehicle:shop:spawnVehicle2', function(model, plate, coords, colorHex)
    local modelHash = GetHashKey(model)

    RequestModel(modelHash)
    while not HasModelLoaded(modelHash) do
        Wait(0)
    end

    local vehicle = CreateVehicle(modelHash, coords.x, coords.y, coords.z, coords.w, true, false)

    -- Apply custom color if provided
    if type(colorHex) == 'string' then
        local hex = colorHex:gsub('#','')
        if #hex == 6 then
            local r = tonumber(hex:sub(1, 2), 16) or 0
            local g = tonumber(hex:sub(3, 4), 16) or 0
            local b = tonumber(hex:sub(5, 6), 16) or 0
            SetVehicleCustomPrimaryColour(vehicle, r, g, b)
            SetVehicleCustomSecondaryColour(vehicle, r, g, b)
        end
    end

    SetVehicleNumberPlateText(vehicle, plate)

    SetModelAsNoLongerNeeded(modelHash)

    -- TriggerEvent('esx:showNotification', '~g~Votre véhicule a été livré !')
end)

RegisterNetEvent('fb_ui:vehicleshop:open',
    function(rawVehicleTable, allowBuying, allowTesting, displayPrices, _onlyToSelf)
        onlyToSelf = _onlyToSelf

        for model, data in pairs(rawVehicleTable) do
            local modelHash = GetHashKey(model)
            local class = GetVehicleClassFromName and GetVehicleClassFromName(modelHash) or 0

            local name = '?'
            if GetLabelText(model) == "NULL" then
                name = model:gsub("^%l", string.upper)
            else
                name = GetLabelText(model)
            end

            local maxSpeed = (GetVehicleModelEstimatedMaxSpeed and GetVehicleModelEstimatedMaxSpeed(modelHash) or 0) *
                1.25
            local acceleration = (GetVehicleModelAcceleration and GetVehicleModelAcceleration(modelHash) or 0) * 200
            local braking = (GetVehicleModelMaxBraking and GetVehicleModelMaxBraking(modelHash) or 0) * 100
            local agility = (GetVehicleModelMaxTraction and GetVehicleModelMaxTraction(modelHash) or 0) * 25

            if IsModelValid(GetHashKey(model)) then
                table.insert(vehiclesTable, {
                    price = data.price,
                    weight = data.weight,
                    marginMax = data.marginMax,
                    marginMin = data.marginMin,
                    class = class,
                    model = model,
                    name = name,
                    link = ((GetLabelText(model) == "NULL") and ('assets/vehicleshop/' .. model .. '.png') or ('https://docs.fivem.net/vehicles/' .. model .. '.webp')),
                    seats = GetVehicleModelNumberOfSeats(modelHash),
                    maxSpeed = maxSpeed,
                    acceleration = acceleration,
                    braking = braking,
                    agility = agility,
                })
            end
        end

        AddNuiFocus('vehicleshop')
        SendReactMessage("VehicleShop:SetVehicles", vehiclesTable)
        SendReactMessage("VehicleShop:SetAllowBuying", allowBuying)
        SendReactMessage("VehicleShop:SetAllowTesting", allowTesting)
        SendReactMessage("VehicleShop:SetDisplayPrices", displayPrices)
    end)

local testDriveEntity = nil
local testDriveTimeout = 15000

RegisterNUICallback('VehicleShop:Test', function(data, cb)
    cb('ok')
    if IS_RDR2 then return end
    local hash = GetHashKey(data.model)
    local lastPlayerCoords = GetEntityCoords(PlayerPedId())

    TriggerServerEvent('fb:vehicle:shop:test', true)
    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(0)
    end

    RequestCollisionAtCoord(coordsTest.x, coordsTest.y, coordsTest.z)
    SetEntityCoords(PlayerPedId(), coordsTest.x, coordsTest.y, coordsTest.z)
    repeat Wait(0) until GetGlobalWaterType() == 0
    RemoveNuiFocus('vehicleshop')
    SendReactMessage("VehicleShop:SetVehicles", nil)

    testDriveEntity = CreateVehicle(hash, coordsTest.x, coordsTest.y, coordsTest.z, headingTest, false, true)
    Entity(testDriveEntity).state.hotwired = true

    -- Apply selected color for test drive if provided by UI
    if data and type(data.color) == 'string' then
        local hex = data.color:gsub('#','')
        if #hex == 6 then
            local r = tonumber(hex:sub(1, 2), 16) or 0
            local g = tonumber(hex:sub(3, 4), 16) or 0
            local b = tonumber(hex:sub(5, 6), 16) or 0
            SetVehicleCustomPrimaryColour(testDriveEntity, r, g, b)
            SetVehicleCustomSecondaryColour(testDriveEntity, r, g, b)
        end
    end

    SetVehicleNumberPlateText(testDriveEntity, "  TEST  ")

    local timeout = GetGameTimer()
    repeat
        SetPedIntoVehicle(PlayerPedId(), testDriveEntity, -1)
        Wait(0)
    until GetVehiclePedIsIn(PlayerPedId()) == testDriveEntity or GetGameTimer() - timeout > 5000
    if GetGameTimer() - timeout > 5000 then testDriveEntity = nil end
    SetEntityCoords(testDriveEntity, coordsTest.x, coordsTest.y, coordsTest.z)

    Citizen.CreateThread(function()
        Wait(testDriveTimeout)
        if testDriveEntity then
            DeleteEntity(testDriveEntity)
            testDriveEntity = nil
            SetEntityCoords(PlayerPedId(), lastPlayerCoords.x, lastPlayerCoords.y, lastPlayerCoords.z)
            TriggerServerEvent('fb:vehicle:shop:test', false)
            AddNuiFocus('vehicleshop')
            SendReactMessage("VehicleShop:SetVehicles", vehiclesTable)
        end
    end)
end)

RegisterNetEvent('fb_ui:vehicleshop:close', function()
    RemoveNuiFocus('vehicleshop')
    SendReactMessage("VehicleShop:SetVehicles", nil)
    vehiclesTable = {}
    isS4NACardealerOpened = false
end)

RegisterNUICallback('VehicleShop:Close', function(data, cb)
    RemoveNuiFocus('vehicleshop')
    SendReactMessage("VehicleShop:SetVehicles", nil)
    vehiclesTable = {}
    isS4NACardealerOpened = false
    cb('ok')
end)

RegisterNUICallback('VehicleShop:Buy', function(data, cb)
    local vehicleColor = (data and data.color) or "#000000"

    -- Vérifie job côté client et présence concessionnaire
    local jobName = ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name or nil
    if jobName ~= 'cardealer' then
        if (s4naDealerOnline == nil) or s4naDealerOnline == true then
            ESX.ShowNotification('~r~Un concessionnaire est en ville, vous devez passer par lui pour acheter.')
            cb('ok')
            return
        end
        -- Achat direct autorisé (aucun concessionnaire en ligne)
        RemoveNuiFocus('vehicleshop')
        SendReactMessage('VehicleShop:SetVehicles', nil)
        vehiclesTable = {}
        isS4NACardealerOpened = false

        local model = data.selectedVehicle and data.selectedVehicle.model
        if not model then
            ESX.ShowNotification('~r~Modèle invalide.')
            cb('ok')
            return
        end

        exports['fb_ui']:displayPrompt('Achat véhicule', 'Choisissez votre moyen de paiement', false, {
            {
                text = 'Payer en espèces',
                style = { color = 'green', active = true, icon = 'money' },
                cb = function()
                    TriggerServerEvent('fb:vehicle:shop:directBuyMoney', model, vehicleColor)
                end
            },
            {
                text = 'Payer par carte bancaire',
                style = { color = 'blue', active = true, icon = 'credit_card' },
                cb = function()
                    local ctxEvent = 'fb:vehicle:shop:directBuyWithCb'
                    local args1, args2 = model, vehicleColor
                    local attempts = 0
                    local function askPin()
                        attempts = attempts + 1
                        exports['fb_ui']:OpenKeypad(function(pin)
                            if not pin or type(pin) ~= 'string' then return end
                            TriggerServerEvent(ctxEvent, args1, args2, pin)
                        end, 'Entrez le code de la carte')
                    end
                    askPin()
                end
            },
            {
                text = 'Annuler',
                style = { color = 'red', active = true, icon = 'cancel' },
                cb = function() end
            }
        })
        cb('ok')
        return
    end

    -- Flux de vente concessionnaire (sélection d'un client)
    -- Vérifier la présence de joueurs proches AVANT de fermer le menu
    local nearbyPlayers = GetNearbyPlayers(5.0)
    if #nearbyPlayers == 0 then
        ESX.ShowNotification('~r~Aucun joueur à proximité. Approchez-vous du client pour finaliser la vente.')
        -- Laisser le menu ouvert
        cb('ok')
        return
    end

    -- On peut fermer le menu ici, car une sélection client va suivre
    RemoveNuiFocus('vehicleshop')
    SendReactMessage("VehicleShop:SetVehicles", nil)
    vehiclesTable = {}

    local options = {}
    for _, p in ipairs(nearbyPlayers) do
        table.insert(options, {
            text = ("Vendre à [%d] %s (%.1fm)"):format(p.serverId, p.name, p.distance),
            style = { color = "blue", active = true, icon = "person" },
            cb = function()
                isS4NACardealerOpened = false
                TriggerServerEvent('fb:vehicle:shop:buy', p.serverId, data.selectedVehicle.model, data.selectedVehicle.marginMin or 0, vehicleColor)
            end
        })
    end

    table.insert(options, {
        text = "Annuler",
        style = { color = "red", active = true, icon = "cancel" },
        cb = function()
            isS4NACardealerOpened = false
        end
    })

    exports['fb_ui']:displayPrompt('Concessionaire', 'Sélectionnez le client pour la vente', false, options)

    cb('ok')
end)

RegisterNUICallback('VehicleShop:SelectVehicle', function(data, cb)
    cb('ok')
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

-- Ajout: utilitaire pour lister les joueurs proches
function GetNearbyPlayers(maxDistance)
    local players = {}
    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)

    for _, player in ipairs(GetActivePlayers()) do
        if player ~= PlayerId() then
            local ped = GetPlayerPed(player)
            if DoesEntityExist(ped) then
                local coords = GetEntityCoords(ped)
                local dist = #(myCoords - coords)
                if not maxDistance or dist <= maxDistance then
                    local sid = GetPlayerServerId(player)
                    local name = GetPlayerName(player) or ('ID ' .. tostring(sid))
                    table.insert(players, { player = player, serverId = sid, name = name, distance = dist })
                end
            end
        end
    end

    table.sort(players, function(a, b) return a.distance < b.distance end)
    return players
end

RegisterNetEvent('fb:vehicle:shop:cashorbank')
AddEventHandler('fb:vehicle:shop:cashorbank', function(price, model, dealerId, color)
    local priceTxt = tostring(price)
    exports['fb_ui']:displayPrompt('Achat véhicule', 'Choisissez votre moyen de paiement pour ' .. priceTxt .. ' $', false, {
        {
            text = "Payer en espèces",
            style = { color = "green", active = true, icon = "money" },
            cb = function()
                isS4NACardealerOpened = false
                TriggerServerEvent('fb:vehicle:shop:buyerPayMoney', price, model, dealerId, color)
            end
        },
        {
            text = "Payer par carte bancaire",
            style = { color = "blue", active = true, icon = "credit_card" },
            cb = function()
                isS4NACardealerOpened = false
                local ctxEvent = 'fb:vehicle:shop:buyerPayWithCb'
                local a1,a2,a3,a4 = price, model, dealerId, color
                local attempts = 0
                local function askPin()
                    attempts = attempts + 1
                    exports['fb_ui']:OpenKeypad(function(pin)
                        if not pin or type(pin) ~= 'string' then return end
                        TriggerServerEvent(ctxEvent, a1, a2, a3, a4, pin)
                    end, 'Entrez le code de la carte')
                end
                askPin()
            end
        },
        {
            text = "Annuler",
            style = { color = "red", active = true, icon = "cancel" },
            cb = function()
                isS4NACardealerOpened = false
            end
        }
    })
end)

RegisterNetEvent('fb_ui:vehicleshop:pinbad')
AddEventHandler('fb_ui:vehicleshop:pinbad', function(eventName, remaining, payload)
    if type(eventName) ~= 'string' then return end
    if remaining and remaining <= 0 then return end
    if eventName == 'fb:vehicle:shop:buyerPayWithCb' then
        local price, model, dealerId, color = payload.price, payload.model, payload.dealerId, payload.color
        exports['fb_ui']:OpenKeypad(function(pin)
            if not pin or type(pin) ~= 'string' then return end
            TriggerServerEvent(eventName, price, model, dealerId, color, pin)
        end, 'Entrez le code de la carte')
    elseif eventName == 'fb:vehicle:shop:directBuyWithCb' then
        local model, color = payload.model, payload.color
        exports['fb_ui']:OpenKeypad(function(pin)
            if not pin or type(pin) ~= 'string' then return end
            TriggerServerEvent(eventName, model, color, pin)
        end, 'Entrez le code de la carte')
    end
end)

RegisterNetEvent('fb_ui:vehicleshop:notif:notenough')
AddEventHandler('fb_ui:vehicleshop:notif:notenough', function()
    ESX.ShowNotification("~r~Vous n'avez pas assez d'argent.")
end)

RegisterNetEvent('fb_ui:vehicleshop:notif:notcb')
AddEventHandler('fb_ui:vehicleshop:notif:notcb', function()
    ESX.ShowNotification("~r~Vous n'avez pas de CB.")
end)


RegisterNetEvent('fb_ui:vehicleshop:notif:notcompte')
AddEventHandler('fb_ui:vehicleshop:notif:notcompte', function()
    ESX.ShowNotification("~r~Compte bancaire introuvable.")
end)

RegisterNetEvent('fb_ui:vehicleshop:notif:noterreur')
AddEventHandler('fb_ui:vehicleshop:notif:noterreur', function()
    ESX.ShowNotification("~r~Erreur de données.")
end)

RegisterNetEvent('fb_ui:vehicleshop:notif:notfound')
AddEventHandler('fb_ui:vehicleshop:notif:notfound', function()
    ESX.ShowNotification("~r~Fonds insuffisants.")
end)

RegisterNetEvent('fb_ui:vehicleshop:notif:youbought')
AddEventHandler('fb_ui:vehicleshop:notif:youbought', function(model, price)
    ESX.ShowNotification(('~g~Vente finalisée !\n\n~w~Modèle : ~b~%s~w~\nPrix : ~g~%s$'):format(model, price))
end)

local function drawFlatMarker(marker)
    DrawMarker(
        marker.Type,
        marker.x, marker.y, marker.z - 1.0,
        0.0, 0.0, 0.0,
        -90.0, 0.0, 0.0,
        marker.Size.x, marker.Size.y, marker.Size.z,
        marker.Color.r, marker.Color.g, marker.Color.b,
        100,
        false,
        true,
        2,
        nil,
        nil,
        false
    )
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local playerCoords = GetEntityCoords(PlayerPedId())

        for _, shop in pairs(s4nashop) do
            local distance = #(playerCoords - vector3(shop.x, shop.y, shop.z))
            if distance < shop.S4NACardealerDistance then
                drawFlatMarker({
                    Type = s4nashopmarker.Type,
                    x = shop.x,
                    y = shop.y,
                    z = shop.z,
                    Size = s4nashopmarker.Size,
                    Color = s4nashopmarker.Color
                })
            end
        end
    end
end)

function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())

    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end
