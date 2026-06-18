# DigitalID - Lecteur d'Empreinte

## 📜 Description  
Le script **DigitalID** permet aux joueurs d'utiliser un lecteur d'empreinte pour identifier d'autres joueurs en jeu. Lorsqu'un joueur est proche d'un autre joueur, il peut utiliser l'item `digitalid` pour obtenir des informations RP (prénom et nom) de la personne ciblée.  

Une marge d'erreur configurable permet d'afficher des identités fictives pour ajouter une touche de réalisme et d'incertitude.

---

## ✨ Fonctionnalités  
- **Utilisation d'un lecteur d'empreinte** pour identifier un joueur proche.  
- **Intégration complète** avec `ox_inventory`.  
- **Faux positifs configurables** avec une liste de noms et prénoms fictifs.  
- **Affichage des notifications** après utilisation pour plus d'immersion.

---

## ⚙️ Installation  

### 1. Ajouter l'Item dans Ox Inventory  
Ajoutez l'item `digitalid` dans le fichier suivant :  

📂 **ox_inventory > Data > Items**  

**Exemple d'ajout dans `items.lua` :**  
```lua
['digitalid'] = {
    label = 'Lecteur d\'Empreinte',
    weight = 500,
    stack = false,
    close = true, -- Ferme l'inventaire après utilisation
    description = 'Permet d\'identifier une personne via ses empreintes digitales',
    client = {
        export = 'ex_DigitalID.digitalID' -- Appelle une fonction côté client
    }
}

# 🛠️ Configuration

Config.MarkerFalsePositiveChance = 0.10 -- 10% de chance d'afficher une fausse identité
Config.FalseFirstNames = { "Thomas", "Alexandre", "Lucas" }
Config.FalseLastNames = { "Dubois", "Morel", "Leroy" }

# 🛠️ Utilisation

TriggerServerEvent('ex_digitalID:getRPInfo', targetId)

📞 Support et Assistance

# Si vous avez des questions ou rencontrez des problèmes, notre équipe est là pour vous aider ! 🚀

# 📩 Ouvrez un ticket de support sur notre Discord : discord.gg/XysfCBDkZ4

# 🛠️ Mises à jour régulières et support assuré.

# Merci encore pour votre confiance ! 🙌

