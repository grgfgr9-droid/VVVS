Config = {}

-- Coffre pour la cuisine
Config.MeatChest = {
  enabled = true,
  usePed = false, -- Utiliser un ped (true) ou un marker (false)
  pedModel = 's_m_m_linecook', -- modèle PED (ou false)
  pedScenario = 'PROP_HUMAN_BBQ', -- Animation du ped
  coords = vector3(230.1685333252, -1069.8004150391, 29.150539398193), -- Position du coffre
  heading = 35.0, -- Vers ou le ped regarde
  drawDistance = 5.0, -- Distance d'affichage du marker
  interactDistance = 2.0, -- Distance d'intéraction
  jobWhitelist = { 'police', 'hornys' }, -- Laisser vide {} pour tous jobs
  stashId = 'fastfood_meat_stock', -- Id du coffre
  stashLabel = 'Stock Viandes', -- Label du coffre
  stashSlots = 50, -- Nombre de slot
  stashMaxWeight = 100000, -- Poids max en grammes 
  requiredItem = 'viande_1', -- l’item qui représente une viande crue en stock (adapté)
  retrieveConsumes = 1, -- nombre retiré par récupération
  debug = false, -- active les logs détaillés serveur pour diagnostic (désactiver en prod)
  marker = {
    type = 20, -- Changed to 20 for visible marker if 0 is invisible
    scale = vec3(0.5,0.5,0.5),
    color = {r=255,g=255,b=255,a=140}
  },
  blip = {
    enabled = false,
    sprite = 52,
    color = 48,
    scale = 0.6,
    label = 'Stock Viandes'
  },
  openKey = 38 -- E pour ouvrir
}

-- =============================
-- CONFIG CUISSON BURGER / VIANDE
-- =============================
Config.Cooking = Config.Cooking or {}


Config.Cooking.orangeTime = 13000   -- 13s -> mi-cuisson
Config.Cooking.redTime = 90000  -- Temps jusqu'à ce qu'il crame
Config.Cooking.progressOffsetZ =  0.35 -- Hauteur de la barre au-dessus du sol (Ajuster si trop haut/bas)
Config.Cooking.progressScale =  0.4 -- Taille visuelle de la barre
Config.Cooking.progressLabel = '' -- Label de la bar

-- =============================
-- ZONES DE CUISINE & INTERACTION
-- =============================
Config.Zones = {
    Fridge = {
        coords = vector3(234.3, -1071.6, 29.2), -- Exemple (A ajuster)
        radius = 0.8,
        label = "Frigo"
    },
    Fryer = {
        coords = vector3(-1186.464, -902.382, 14.244), -- Exemple (A ajuster)
        radius = 0.6,
        label = "Friteuse"
    },
    Stove = {
        coords = vector3(-1186.535, -902.399, 14.240), -- Exemple (A ajuster)
        radius = 0.6,
        label = "Plaque de cuisson"
    },
    Assembly = {
        coords = vector3(-1183.92, -898.24, 14.38), -- Exemple (A ajuster)
        radius = 0.8,
        label = "Plan de travail"
    }
}

-- Items (Doivent exister dans ox_inventory)
Config.Items = {
    raw_fries = 'patate',
    cooked_fries = 'frites',
    raw_patty = 'viande_1',
    cooked_patty = 'steak',
   -- burger = 'burger_classic',
   -- bun = 'bun',
   -- cheese = 'fromage',
   -- lettuce = 'salade',
   -- tomato = 'tomate'
}

Config.Cooking.colors = Config.Cooking.colors or {
  raw = 'rgb(32,202,38)',      -- vert
  orange = 'rgb(250, 114, 2)',   -- orange
  red = 'rgb(200,30,30)'       -- rouge
}

Config.Cooking.burnTime = 30000  -- Temps en ms avant suppression auto de la viande brûlée (30s)
Config.Cooking.fireFX = {
  enabled = true,              -- Activer les effets de flammes
  asset = "core",              -- Asset contenant l'effet ("core" est toujours chargé)
  effect = "fire_wrecked_plane_cockpit", -- Effet fallback
  thinEffect = "core",         -- Asset pour l'effet fin
  thinName = "ent_amb_torch_fire", 
  useThin = true,             
  scale = 0.7,                -- Taille de l'effet
  offset = vector3(0.0, 0.0, 0.0), -- Position par rapport au steak
  attach = true,               -- Attacher à l'entité
  duration = 30000             -- Durée des flammes max (aligné burnTime)
}

if Config.Cooking.redTime <= (Config.Cooking.orangeTime + 1000) then
  Config.Cooking.redTime = Config.Cooking.orangeTime + 1000
end


Config.refusalChance = Config.refusalChance or 30
Config.minDistance = Config.minDistance or 5.0
Config.policeAlertChance = Config.policeAlertChance or 100

Config.Burger = Config.Burger or {}
Config.Burger.Durations = Config.Burger.Durations or {}
Config.Burger.Durations.AddIngredient = Config.Burger.Durations.AddIngredient or 1000
Config.Burger.Durations.RetrieveIncomplete = Config.Burger.Durations.Retrieve or Incomplete or 2000
Config.Burger.Durations.RetrieveComplete = Config.Burger.Durations.RetrieveComplete or 2000
Config.Burger.Durations.ClearTray = Config.Burger.Durations.ClearTray or 2000

-- Items nécessaires pour faire un burger (doivent exister dans votre ox_inventory)
Config.Burger.Items = {
  cheese = 'cheese',    -- Fromage 
  salad = 'salad',      -- Salade 
  tomato = 'tomato',    -- Tomate
  bunTop = 'buns',   -- Pain
  bunBottom = 'buns' -- Pain
}

Config.Burger.StashId = 'fastfood_meat_stock' -- NE SURTOUT PAS TOUCHER
Config.FastFoodProps = {
    enabled = true, -- Activer/désactiver le système de props
    -- Props qui apparaissent quand on prend la spatule
    props = {
        box = { 
            model = "pain_bas_props", 
            position = vector3(-273.839813,299.800354,104.893051), 
            rotation = vector3(0,0,89), 
            heading = 211,
            noCollision = true 
        },
        box2 = { 
            model = "bzzz_prop_fastfood_box_b", 
            position = vector3(-273.630371,299.790375,104.893051), 
            rotation = vector3(0,0,89), 
            heading = 211,
            noCollision = true
        },
        box3 = { 
            model = "bzzz_prop_fastfood_box_b", 
            position = vector3(-273.426270,299.784973,104.893051), 
            rotation = vector3(0,0,89), 
            heading = 216,
            noCollision = true
        },
        salad = { 
            model = "salade_props", 
            position = vector3(-273.839813,299.800354,104.893051), 
            rotation = vector3(0, 0, 0), 
            heading = 211 
        },
        cheese = { 
            model = "cheese_props", 
            position = vector3(-273.426270,299.784973,104.893051), 
            rotation = vector3(7, 0, 124), 
            heading = 124 
        },
        tomato = { 
            model = "tomate_props", 
            position = vector3(-273.630371,299.790375,104.893051), 
            rotation = vector3(0, 0, 0), 
            heading = 216 
        },
        bun = { 
            model = "burger_props", 
            position = vector3(-273.160919,299.808350,104.906471), 
            rotation = vector3(0, 0, 0), 
            heading = 216 
        },
        tray = { 
            model = "steak_cuit_props", 
            position = vector3(-273.493195,299.458527,104.893051), 
            rotation = vector3(0,0,0), 
            heading = 0 
        }
    },
    stacks = {
        cheese = {
            enabled = true,
            count = 5, -- Nombre de fromages empilés
            baseItem = 'cheese' 
        },
        salad = {
            enabled = true,
            count = 6, -- Nombre de salades empilées
            baseItem = 'salad'
        },
        tomato = {
            enabled = true,
            count = 25, -- Nombre de tomates empilées
            baseItem = 'tomato'
        }
    }
}
