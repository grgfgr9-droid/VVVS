Config = {
    esxversion = "new", -- ( old or new)
    Marker = 23, ------ Type de marker
    LargeurX = 0.6, ------ épaisseur du marker x = largeur
    LargeurY = 0.6, ------ épaisseur du marker y = longueur
    LargeurZ = 0.6, ------ épaisseur du marker y = hauteur
    colorR = 250, ------ Couleur du marker (rouge)
    colorG = 250, ------ Couleur du marker (vert)
    colorB = 250, ------ Couleur du marker (bleu)
    Opacity = 150, ------ Opacité du marker
}

shop = {}

Config = {
   esxversion = "new", -- ( old or new)
}

shop.Shops = {
    ['Shop'] = {
        name = "Superette",
        showBlip = true,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 52,
        items = {
            { itemPrice = 3, item = "bread", itemName = "Pain", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "water", itemName = "Eau", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 50, item = "key_chain", itemName = "Porte Cléfs", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },
            { itemPrice = 50, item = "wallet", itemName = "Portefeuille", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },
        },
        position = vec3(-3244.33, 1001.7, 12.83)
    },

    ['Shop3'] = {
        name = "Magasin de Téléphone",
        showBlip = true,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 52,
        items = {
            { itemPrice = 100, item = "phone", itemName = "Téléphone", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },
            { itemPrice = 10, item = "sdcard", itemName = "Carte SD", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },
            { itemPrice = 50, item = "camera", itemName = "Appareil Photo", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },

        },
        position = vec3(277.18, 138.51, 104.42)
    },
    ['Shop2'] = {
        name = "Magasin Accesoires",
        showBlip = true,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 52,
        items = {
            { itemPrice = 10, item = "fertilizer", itemName = "Fertilisant", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },
            { itemPrice = 100, item = "purplelight", itemName = "Lumière violette", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },
            { itemPrice = 10, item = "flowerpot", itemName = "pot à fleurs", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },
            { itemPrice = 5, item = "trombone", itemName = "Trombone", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },
            { itemPrice = 100, item = "lockpick", itemName = "Kit de Crochetage", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Utilitaires" },

        },
        position = vec3(2737.77, 3463.74, 55.7)
    },
    ------------------------------------------------------------------------------------------------------
    ['Shop17'] = {
        name = "ShopMethCoke",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "ShopMethCoke",
        blipSprite = 59,
        items = {
            { itemPrice = 200, item = "tablevide_coke", itemName = "Table Coke", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
            { itemPrice = 500, item = "machinecoke", itemName = "Cookies", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
            { itemPrice = 20, item = "methylamine_coke", itemName = "Capri-Sun", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
            { itemPrice = 20, item = "amoniaque_coke", itemName = "Eau", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
            { itemPrice = 50, item = "batterie_coke", itemName = "Sandwich", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
            { itemPrice = 300, item = "tablevide", itemName = "Sandwich", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
            { itemPrice = 750, item = "machinemeth", itemName = "Sandwich", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
            { itemPrice = 20, item = "methylamine", itemName = "Sandwich", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
            { itemPrice = 20, item = "amoniaque", itemName = "Sandwich", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
            { itemPrice = 50, item = "batterie", itemName = "Sandwich", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Ingredient" },
        },
        position = vector3(1391.611572, 3604.733643, 34.980885)
    },
    ['Shop18'] = {
        name = "PHARMACY",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "PHARMACY",
        blipSprite = 59,
        items = {
            { itemPrice = 50, item = "medicinepremeth", itemName = "Médicament", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 25, item = "defibrilateur", itemName = "Défibrilateur", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 20, item = "bandage", itemName = "Bandage", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Nourriture" }
        },
        position = vector3(-309.69, -589.43, 32.78)
    },
    ['Shop19'] = {
        name = "Boucherie",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "Boucherie",
        blipSprite = 59,
        items = {
            { itemPrice = 7, item = "steak", itemName = "steak", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Nourriture" },
        },
        position = vec3(928.63891601562, -1829.9921875, 30.773195266724)
    },
    --------- Arumurerie ---
    ['Armurie'] = {
        name = "Armurie",
        showBlip = true,
        Taille = 0.7,
        Color = 2,
        shopType = "Armurie",  
        blipSprite = 110,
        items = {
            { itemPrice = 3000, item = "weapon_bat", itemName = "Batte", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            { itemPrice = 10000, item = "weapon_knife", itemName = "Couteau", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            --{ itemPrice = 10000, item = "weapon_knife", itemName = "Couteau", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            { itemPrice = 2000, item = "ammo_pistol_box", itemName = "Munition 9mm", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Accesoires", requiredItem = "ppa" },

            { itemPrice = 25000, item = "weapon_pistol", itemName = "Pistolet", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes", requiredItem = "ppa" },
            { itemPrice = 35000, item = "weapon_combatpistol", itemName = "Pistolet de combat", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes", requiredItem = "ppa" },
            { itemPrice = 40000, item = "weapon_pistol_mk2", itemName = "Pistolet MK2", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes", requiredItem = "ppa" },
        },
        position = vector3(14.15178, -1105.21, 29.10924) 
    },
    --------- Shop Entreprises -----                                      
    ['Stock'] = {
        name = "Stock Entreprises",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 59,
        items = {
            
            { itemPrice = 2, item = "bouteillevide", itemName = "Bouteille Vide", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
        },
        position = vector3(1137.784, -981.5304, 45.4158) 
    },


    ['shopbahamas'] = {
        name = "Bahamas Bar",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 59,
        items = {
            
            { itemPrice = 2, item = "2mogumogucitron", itemName = "Mogu mogu Citron", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "3danette", itemName = "Danette Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "4hawaiorange", itemName = "Hawai Orange", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "5icecafeeoreo", itemName = "Cafee Oreo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "6lipton", itemName = "Lipton", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "7milshakechocolat", itemName = "Milshake Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "8mirinda", itemName = "Mirinda", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "9monster", itemName = "Monster", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "10oasis", itemName = "Oasis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "11orangina", itemName = "Orangina", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "12pepsi", itemName = "Pepsi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "13perrier", itemName = "Perrier", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "14primerasperry", itemName = "Prime Rasberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "15redbull", itemName = "RedBull", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "16scheppespomme", itemName = "Scheppes Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "17sprite", itemName = "Sprite", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "18tropicana", itemName = "Tropicana", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "19trpoico", itemName = "Tropico", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "20yop", itemName = "Yop Yaourt", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "21poliakov", itemName = "Poliakov", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "22smirnoff", itemName = "Smirnoff", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "23desperados", itemName = "Desperados", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "24pacificpastis", itemName = "Pacific Pastis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "25absolutvodka", itemName = "Absolut Vodka", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "26jackdaniels", itemName = "Jack Daniels", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "27jackdanielsappple", itemName = "Jack Daniels Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "28jackdanielshonney", itemName = "Jack Daniels Honney", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "29vin", itemName = "Vin", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "30malibustrswberry", itemName = "Malibu Strawberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "31absinthesauvage", itemName = "Absinthe Sauvage", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "32heineken", itemName = "Heineken", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "33budweiser", itemName = "Budweiser", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "34guiness", itemName = "Guiness", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "35corona", itemName = "Corona", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "36jonnywalker", itemName = "Jonny Walker", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "37macallan", itemName = "Macallan", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "38greygoose", itemName = "GreyGoose", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "39belvedere", itemName = "Belvedere", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "40bacardi", itemName = "Bacardi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "41havanaclub", itemName = "HavanaClub", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42mountgay", itemName = "Mountgay", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42patrontequila", itemName = "Patron Tequila", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "43donjulio", itemName = "Don Julio", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "44joseguervo", itemName = "Jose Guervo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "45tanqueray", itemName = "Tanqueray", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "46bombaysapphire", itemName = "Bombay Sapphire", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
        },
        position = vector3(1137.784, -981.5304, 45.4158) 
    },

    ['shoptequilala'] = {
        name = "Tequilala Bar",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 59,
        items = {
            
            { itemPrice = 2, item = "2mogumogucitron", itemName = "Mogu mogu Citron", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "3danette", itemName = "Danette Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "4hawaiorange", itemName = "Hawai Orange", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "5icecafeeoreo", itemName = "Cafee Oreo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "6lipton", itemName = "Lipton", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "7milshakechocolat", itemName = "Milshake Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "8mirinda", itemName = "Mirinda", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "9monster", itemName = "Monster", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "10oasis", itemName = "Oasis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "11orangina", itemName = "Orangina", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "12pepsi", itemName = "Pepsi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "13perrier", itemName = "Perrier", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "14primerasperry", itemName = "Prime Rasberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "15redbull", itemName = "RedBull", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "16scheppespomme", itemName = "Scheppes Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "17sprite", itemName = "Sprite", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "18tropicana", itemName = "Tropicana", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "19tropico", itemName = "Tropico", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "20yop", itemName = "Yop Yaourt", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "21poliakov", itemName = "Poliakov", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "22smirnoff", itemName = "Smirnoff", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "23desperados", itemName = "Desperados", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "24pacificpastis", itemName = "Pacific Pastis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "25absolutvodka", itemName = "Absolut Vodka", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "26jackdaniels", itemName = "Jack Daniels", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "27jackdanielsappple", itemName = "Jack Daniels Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "28jackdanielshonney", itemName = "Jack Daniels Honney", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "29vin", itemName = "Vin", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "30malibustrswberry", itemName = "Malibu Strawberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "31absinthesauvage", itemName = "Absinthe Sauvage", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "32heineken", itemName = "Heineken", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "33budweiser", itemName = "Budweiser", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "34guiness", itemName = "Guiness", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "35corona", itemName = "Corona", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "36jonnywalker", itemName = "Jonny Walker", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "37macallan", itemName = "Macallan", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "38greygoose", itemName = "GreyGoose", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "39belvedere", itemName = "Belvedere", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "40bacardi", itemName = "Bacardi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "41havanaclub", itemName = "HavanaClub", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42mountgay", itemName = "Mountgay", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42patrontequila", itemName = "Patron Tequila", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "43donjulio", itemName = "Don Julio", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "44joseguervo", itemName = "Jose Guervo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "45tanqueray", itemName = "Tanqueray", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "46bombaysapphire", itemName = "Bombay Sapphire", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
        },
        position = vector3(1137.784, -981.5304, 45.4158) 
    },

    ['shopjellowjack'] = {
        name = "YellowJack Bar",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 59,
        items = {
            
            { itemPrice = 2, item = "2mogumogucitron", itemName = "Mogu mogu Citron", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "3danette", itemName = "Danette Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "4hawaiorange", itemName = "Hawai Orange", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "5icecafeeoreo", itemName = "Cafee Oreo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "6lipton", itemName = "Lipton", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "7milshakechocolat", itemName = "Milshake Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "8mirinda", itemName = "Mirinda", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "9monster", itemName = "Monster", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "10oasis", itemName = "Oasis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "11orangina", itemName = "Orangina", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "12pepsi", itemName = "Pepsi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "13perrier", itemName = "Perrier", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "14primerasperry", itemName = "Prime Rasberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "15redbull", itemName = "RedBull", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "16scheppespomme", itemName = "Scheppes Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "17sprite", itemName = "Sprite", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "18tropicana", itemName = "Tropicana", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "19tropico", itemName = "Tropico", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "20yop", itemName = "Yop Yaourt", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "21poliakov", itemName = "Poliakov", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "22smirnoff", itemName = "Smirnoff", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "23desperados", itemName = "Desperados", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "24pacificpastis", itemName = "Pacific Pastis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "25absolutvodka", itemName = "Absolut Vodka", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "26jackdaniels", itemName = "Jack Daniels", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "27jackdanielsappple", itemName = "Jack Daniels Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "28jackdanielshonney", itemName = "Jack Daniels Honney", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "29vin", itemName = "Vin", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "30malibustrswberry", itemName = "Malibu Strawberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "31absinthesauvage", itemName = "Absinthe Sauvage", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "32heineken", itemName = "Heineken", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "33budweiser", itemName = "Budweiser", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "34guiness", itemName = "Guiness", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "35corona", itemName = "Corona", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "36jonnywalker", itemName = "Jonny Walker", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "37macallan", itemName = "Macallan", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "38greygoose", itemName = "GreyGoose", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "39belvedere", itemName = "Belvedere", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "40bacardi", itemName = "Bacardi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "41havanaclub", itemName = "HavanaClub", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42mountgay", itemName = "Mountgay", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42patrontequila", itemName = "Patron Tequila", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "43donjulio", itemName = "Don Julio", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "44joseguervo", itemName = "Jose Guervo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "45tanqueray", itemName = "Tanqueray", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "46bombaysapphire", itemName = "Bombay Sapphire", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
        },
        position = vector3(1137.784, -981.5304, 45.4158) 
    },

    ['shopdiners'] = {
        name = "Diners Bar",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 59,
        items = {
            
            { itemPrice = 2, item = "2mogumogucitron", itemName = "Mogu mogu Citron", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "3danette", itemName = "Danette Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "4hawaiorange", itemName = "Hawai Orange", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "5icecafeeoreo", itemName = "Cafee Oreo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "6lipton", itemName = "Lipton", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "7milshakechocolat", itemName = "Milshake Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "8mirinda", itemName = "Mirinda", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "9monster", itemName = "Monster", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "10oasis", itemName = "Oasis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "11orangina", itemName = "Orangina", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "12pepsi", itemName = "Pepsi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "13perrier", itemName = "Perrier", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "14primerasperry", itemName = "Prime Rasberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "15redbull", itemName = "RedBull", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "16scheppespomme", itemName = "Scheppes Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "17sprite", itemName = "Sprite", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "18tropicana", itemName = "Tropicana", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "19tropico", itemName = "Tropico", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "20yop", itemName = "Yop Yaourt", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "21poliakov", itemName = "Poliakov", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "22smirnoff", itemName = "Smirnoff", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "23desperados", itemName = "Desperados", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "24pacificpastis", itemName = "Pacific Pastis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "25absolutvodka", itemName = "Absolut Vodka", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "26jackdaniels", itemName = "Jack Daniels", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "27jackdanielsappple", itemName = "Jack Daniels Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "28jackdanielshonney", itemName = "Jack Daniels Honney", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "29vin", itemName = "Vin", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "30malibustrswberry", itemName = "Malibu Strawberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "31absinthesauvage", itemName = "Absinthe Sauvage", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "32heineken", itemName = "Heineken", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "33budweiser", itemName = "Budweiser", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "34guiness", itemName = "Guiness", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "35corona", itemName = "Corona", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "36jonnywalker", itemName = "Jonny Walker", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "37macallan", itemName = "Macallan", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "38greygoose", itemName = "GreyGoose", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "39belvedere", itemName = "Belvedere", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "40bacardi", itemName = "Bacardi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "41havanaclub", itemName = "HavanaClub", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42mountgay", itemName = "Mountgay", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42patrontequila", itemName = "Patron Tequila", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "43donjulio", itemName = "Don Julio", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "44joseguervo", itemName = "Jose Guervo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "45tanqueray", itemName = "Tanqueray", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "46bombaysapphire", itemName = "Bombay Sapphire", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
        },
        position = vector3(1137.784, -981.5304, 45.4158) 
    },


    ['ArmurieSASPSUD'] = {
        name = "Armurie LSPD",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 59,
        allowedJob = "police",
        items = {     
            { itemPrice = 1, item = "weapon_stungun", itemName = "Tazer", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            { itemPrice = 1, item = "weapon_nightstick", itemName = "Matraque", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            { itemPrice = 1, item = "weapon_flashlight", itemName = "Lampe Torche", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            { itemPrice = 1000, item = "weapon_combatpistol", itemName = "Pistolet de Combat", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            { itemPrice = 1000, item = "weapon_smg", itemName = "SMG", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            { itemPrice = 10000, item = "weapon_shotgun", itemName = "Fusil A Pompe", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            { itemPrice = 10000, item = "weapon_carbinerifle", itemName = "Fusil D'assault", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Armes" },
            { itemPrice = 10, item = "ammo_pistol_box", itemName = "Boite de Pistolet", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Accesoires" },
            { itemPrice = 100, item = "ammo_smg_box", itemName = "Boite de SMG", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Accesoires" },
            { itemPrice = 100, item = "ammo_rifle_box", itemName = "Boite de Fusil D'assault", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Accesoires" },
            { itemPrice = 100, item = "ammo_shotgun_box", itemName = "Boite de Fusil A Pompe", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Accesoires" },
            { itemPrice = 500, item = "armour", itemName = "Gillet Par Balle", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Accesoires" },
            { itemPrice = 50, item = "sabot_vehicule", itemName = "Gillet Par Balle", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Accesoires" },
            { itemPrice = 20, item = "cle_sabot", itemName = "Gillet Par Balle", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Accesoires" },
            { itemPrice = 100, item = "mdt", itemName = "Tablette LSPD", moneyType = "$", tradeType = "buy", itemAmount = 1, category = "Accesoires" },
        },
        position = vector3(1137.784, -981.5304, 45.4158) 
    },

    ['shopclub77'] = {
        name = "Mecano",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 59,
        allowedJob = "mechanic",
        items = {
            
            { itemPrice = 2, item = "carotool", itemName = "Outil de réparation de carrosserie", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Divers" },
            { itemPrice = 2, item = "fixtool", itemName = "Outil de réparation", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Divers" },
        },
        position = vector3(-1603.41, -829.83, 10.06) 
    }, 

    ['shopwuchang'] = {
        name = "Wu Chang Bar",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 59,
        allowedJob = "police",
        items = {
            
            { itemPrice = 2, item = "2mogumogucitron", itemName = "Mogu mogu Citron", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "3danette", itemName = "Danette Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "4hawaiorange", itemName = "Hawai Orange", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "5icecafeeoreo", itemName = "Cafee Oreo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "6lipton", itemName = "Lipton", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "7milshakechocolat", itemName = "Milshake Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "8mirinda", itemName = "Mirinda", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "9monster", itemName = "Monster", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "10oasis", itemName = "Oasis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "11orangina", itemName = "Orangina", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "12pepsi", itemName = "Pepsi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "13perrier", itemName = "Perrier", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "14primerasperry", itemName = "Prime Rasberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "15redbull", itemName = "RedBull", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "16scheppespomme", itemName = "Scheppes Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "17sprite", itemName = "Sprite", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "18tropicana", itemName = "Tropicana", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "19tropico", itemName = "Tropico", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "20yop", itemName = "Yop Yaourt", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "21poliakov", itemName = "Poliakov", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "22smirnoff", itemName = "Smirnoff", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "23desperados", itemName = "Desperados", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "24pacificpastis", itemName = "Pacific Pastis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "25absolutvodka", itemName = "Absolut Vodka", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "26jackdaniels", itemName = "Jack Daniels", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "27jackdanielsappple", itemName = "Jack Daniels Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "28jackdanielshonney", itemName = "Jack Daniels Honney", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "29vin", itemName = "Vin", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "30malibustrswberry", itemName = "Malibu Strawberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "31absinthesauvage", itemName = "Absinthe Sauvage", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "32heineken", itemName = "Heineken", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "33budweiser", itemName = "Budweiser", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "34guiness", itemName = "Guiness", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "35corona", itemName = "Corona", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "36jonnywalker", itemName = "Jonny Walker", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "37macallan", itemName = "Macallan", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "38greygoose", itemName = "GreyGoose", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "39belvedere", itemName = "Belvedere", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "40bacardi", itemName = "Bacardi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "41havanaclub", itemName = "HavanaClub", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42mountgay", itemName = "Mountgay", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42patrontequila", itemName = "Patron Tequila", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "43donjulio", itemName = "Don Julio", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "44joseguervo", itemName = "Jose Guervo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "45tanqueray", itemName = "Tanqueray", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "46bombaysapphire", itemName = "Bombay Sapphire", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
        },
        position = vector3(1137.784, -981.5304, 45.4158) 
    },

    ['shopunicorn'] = {
        name = "Unicorn Bar",
        showBlip = false,
        Taille = 0.5,
        Color = 2,
        shopType = "24/7",
        blipSprite = 59,
        allowedJob = "police",
        items = {
            
            { itemPrice = 2, item = "2mogumogucitron", itemName = "Mogu mogu Citron", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "3danette", itemName = "Danette Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "4hawaiorange", itemName = "Hawai Orange", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "5icecafeeoreo", itemName = "Cafee Oreo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "6lipton", itemName = "Lipton", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "7milshakechocolat", itemName = "Milshake Chocolat", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "8mirinda", itemName = "Mirinda", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "9monster", itemName = "Monster", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "10oasis", itemName = "Oasis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "11orangina", itemName = "Orangina", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "12pepsi", itemName = "Pepsi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "13perrier", itemName = "Perrier", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "14primerasperry", itemName = "Prime Rasberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "15redbull", itemName = "RedBull", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "16scheppespomme", itemName = "Scheppes Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "17sprite", itemName = "Sprite", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "18tropicana", itemName = "Tropicana", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "19tropico", itemName = "Tropico", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 2, item = "20yop", itemName = "Yop Yaourt", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "21poliakov", itemName = "Poliakov", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "22smirnoff", itemName = "Smirnoff", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "23desperados", itemName = "Desperados", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "24pacificpastis", itemName = "Pacific Pastis", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "25absolutvodka", itemName = "Absolut Vodka", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "26jackdaniels", itemName = "Jack Daniels", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "27jackdanielsappple", itemName = "Jack Daniels Pomme", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "28jackdanielshonney", itemName = "Jack Daniels Honney", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "29vin", itemName = "Vin", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "30malibustrswberry", itemName = "Malibu Strawberry", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "31absinthesauvage", itemName = "Absinthe Sauvage", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "32heineken", itemName = "Heineken", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "33budweiser", itemName = "Budweiser", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "34guiness", itemName = "Guiness", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "35corona", itemName = "Corona", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "36jonnywalker", itemName = "Jonny Walker", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "37macallan", itemName = "Macallan", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "38greygoose", itemName = "GreyGoose", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "39belvedere", itemName = "Belvedere", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "40bacardi", itemName = "Bacardi", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "41havanaclub", itemName = "HavanaClub", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42mountgay", itemName = "Mountgay", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "42patrontequila", itemName = "Patron Tequila", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "43donjulio", itemName = "Don Julio", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "44joseguervo", itemName = "Jose Guervo", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "45tanqueray", itemName = "Tanqueray", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
            { itemPrice = 5, item = "46bombaysapphire", itemName = "Bombay Sapphire", moneyType = "$", tradeType = "sell", itemAmount = 1, category = "Nourriture" },
        },
        position = vector3(1137.784, -981.5304, 45.4158) 
    },
--     }
}


shop.MarkerType = 0  
shop.MarkerColor = { r = 198, g = 255, b = 57}  
shop.MarkerSize = { x = 0.4, y = 0.4, z = 0.4}  
shop.DrawDistance = 5.0  
shop.InteractionDistance = 2.0  
shop.KeyToOpenShop = 38  


Config.VehicleShopMarker = {
    type = 25,          
    x = -70.0,    
    y = -1089.52,    
    z = 26.68,  
    scale = 0.65,       
    color = {r = 125, g = 35, b = 185},
    notificationText = "Appuyez sur ~INPUT_PICKUP~ pour ouvrir la boutique de véhicules"
}

Config.OtherSettings = {
    taxRate = 0.2,          
    discountRate = 0.05,    
}

-- ID CARD

Config._CH_CARTE_COORDS = {
    { 
        coords = vector3(-555.5207, -603.1056, 33.6823), 
        notification = "Appuyez sur ~INPUT_CONTEXT~ pour créer une carte d'identité", 
        itemName = "id_card",
        RequiredJob = nil 
    },
    {
        coords = vector3(456.6, -994.99, 30.71 -1),
        notification = "Appuyez sur ~INPUT_CONTEXT~ pour créer votre carte CPD", 
        itemName = "cpd_card",
        RequiredJob = "police"
    },
    {
        coords = vector3(-40.11, -1093.24, 26.44 -1),
        notification = "Appuyez sur ~INPUT_CONTEXT~ pour créer votre carte Cardealer", 
        itemName = "cpd_card",
        RequiredJob = "cardealer"
    },
    {
        coords = vector3(-560.4, -595.7, 33.68),
        notification = "Appuyez sur ~INPUT_CONTEXT~ pour créer votre permis de conduire",
        itemName = "driver_license",
        RequiredJob = nil -- ou un métier spécifique, si nécessaire
    },
    { 
        coords = vector3(-568.72, 5258.16, 70.47 -1), 
        notification = "Appuyez sur ~INPUT_CONTEXT~ pour créer votre Permis Chasse", 
        itemName = "card_hunter",
        RequiredJob = nil 
    },
    {
        coords = vector3(-327.94, -586.43, 32.78), 
        notification = "Appuyez sur ~INPUT_CONTEXT~ pour créer votre carte SAMC", 
        itemName = "id_samc",
        RequiredJob = "ambulance"
    }
}

Config._CH_CARTE = {
    id_card = {
        title = "Carte d'Identité",
        subtitle = "Mairie de Los Angeles",
        color = "green"
    },
    vehicle_card = {
        title = "Carte Grise",
        subtitle = "Mairie de Los Angeles",
        color = "green"
    },
    driver_license = {
        title = "PERMIS DE CONDUIRE",
        subtitle = "Département des Transports",
        color = "red"
    },
    card_hunter = {
        title = "Permis de Chasse",
        subtitle = "Département des Transports",
        color = "yellow"
    },
    cpd_card = {
        title = "S.A.S.P.",
        subtitle = "SASP",
        color = "blue"
    },

    ppa = {
        title = "Permis Port d'arme",
        subtitle = "Mairie de Los Angeles",
        color = "red"
    },
    id_samc = {
        title = "Med. Hospital",
        subtitle = "Mairie de Los Angeles",
        color = "green"
    },
}

Config._CH_ITEM_CARTE_GRISE = 'vehicle_card'
Config._CH_INVENTAIRE = 'ox_inventory' -- ox_inventory / avp_inv_4 / esx

Config._CH_NOM_FRAMEWORK = 'es_extended' -- Nom du Framework
Config._CH_VERSION_ESX = 'new' -- Old ou New

Config._CH_RESSOURCE_NAME_SCREEN = 'chScreen'


--========================================
-- Headbag (wx) Configuration
--========================================
Config.wx = {
    useTarget = true,
    removeHeadbagOnRespawn = true,
    Locale = {
        HeadbagTarget = "Use Headbag",
        ContextTitle = "Headbag Menu",
        ContextPutOn = "Put on headbag",
        ContextDescPutOn = "Use your headbag to put it on another player",
        ContextTakeOff = "Take off headbag",
        ContextDescTakeOff = "Take off headbag from the closest player",
        NotifyTitle = "Headbag",
        NotifyPutOn = "You put a headbag on a player",
        NotifyTookOff = "Someone took off your headbag",
        NotifyAlreadyOn = "This player already has a headbag!",
        NotifyNoOneNearby = "No one is nearby",
        NotifyNoHeadbag = "You don't have any headbags",
        Unpacking = "Unpacking headbag..."
    }
}