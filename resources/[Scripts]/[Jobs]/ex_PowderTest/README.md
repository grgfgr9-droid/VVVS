# 🔬 Système de Test de Poudre - Documentation

Merci d'avoir choisi le **Système de Test de Poudre** ! 🚨 Ce script vous permet de vérifier la composition des substances avec précision et réalisme.

---

## 🎯 Fonctionnalités
- **Détection précise** avec un taux de faux positifs **configurable** ⚙️.
- **Menu contextuel intuitif** pour un contrôle rapide.
- **Compatibilité totale** avec tout type d'inventaire (ESX, ox_inventory, AVP, etc.).
- **Enregistrement des tirs** pour une meilleure traçabilité des activités suspectes.

---

## 📦 Installation

1. **Téléchargez** le script et placez-le dans le dossier `resources` de votre serveur.
2. Ajoutez cette ligne à votre `server.cfg` :
```cfg
ensure ex_PowderTest
```

---

## 🚗 Utilisation

### 🧪 Effectuer un test de poudre sur une personne
```lua
TriggerServerEvent('gunpowder:performTest', targetId)
```

La notification du résultat sera envoyée directement à la personne qui effectue le test.

---

## 🛠️ Fonctionnement interne

### 🚨 Résultat du test de poudre
```lua
RegisterNetEvent('gunpowder:testResult')
AddEventHandler('gunpowder:testResult', function(isPositive)
    if isPositive then
        ESX.ShowNotification('Le test de poudre est ~r~POSITIF~s~.')
    else
        ESX.ShowNotification('Le test de poudre est ~g~NÉGATIF~s~.')
    end
end)
```

### 📋 Enregistrement des tirs
```lua
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if IsPedShooting(PlayerPedId()) then
            TriggerServerEvent('gunpowder:recordShot')
        end
    end
end)
```

---

### ❌ Faux Positif (Configuration Serveur)
Le pourcentage de faux positifs peut être ajusté dans la configuration :
```lua
Config.FalseNegativeChance = 10 -- 10% de chance d'avoir un faux positif
```

---

## 📞 Support et Assistance

📩 **Besoin d'aide ?** Rejoignez notre serveur Discord : [discord.gg/XysfCBDkZ4] 🚀

Merci pour votre confiance ! 🙌

