# u_dispatch - Système de Dispatch Avancé

## Description
Système de dispatch complet et professionnel pour FiveM, compatible avec ESX et QBCore. Gestion des unités, notifications, alertes automatiques, bracelets électroniques et plus encore.

## Fonctionnalités

### 🚔 Gestion des Unités
- Création et gestion d'unités de police/EMS/mécanique
- Codes d'unité configurables (CODE 6, CODE 7, 10-56, etc.)
- Système de drag & drop pour assigner les joueurs
- Gestion des positions en temps réel

### 📢 Système de Notifications
- Notifications en temps réel avec sons
- Alertes automatiques (coups de feu, vols de véhicules)
- Système de blips sur la carte
- Historique des notifications
- Actions contextuelles (prendre/refuser l'appel)

### 🔍 Base de Données
- Gestion des véhicules recherchés
- Base de données des citoyens
- Bracelets électroniques avec persistance
- Profils utilisateurs personnalisables

### 🎯 Détection Automatique
- Détection des coups de feu avec témoins
- Détection des vols de véhicules
- Système anti-spam intégré
- Configuration flexible des armes exclues

### 🆘 Système de Renforts
- 3 niveaux de renforts configurables
- Blips temporaires sur la carte
- Notifications automatiques
- Cooldown configurable

## Installation

### Prérequis
- FiveM Server
- ESX ou QBCore
- MySQL-Async ou oxmysql
- Base de données MySQL

### Étapes d'installation

1. **Télécharger le script**
   ```
   Placez le dossier u_dispatch dans votre dossier resources/
   ```

2. **Configurer la base de données**
   ```sql
   -- Les tables seront créées automatiquement au démarrage
   -- Aucune action manuelle requise
   ```

3. **Configurer le fxmanifest.lua**
   ```lua
   -- Modifiez la ligne 13 selon votre système de base de données :
   -- Pour MySQL-Async :
   '@mysql-async/lib/MySQL.lua'
   -- Pour oxmysql :
   '@oxmysql/lib/MySQL.lua'
   ```

4. **Démarrer le script**
   ```
   ensure u_dispatch
   ```

## Configuration

### Framework
```lua
Config.Framework = 'auto' -- 'auto', 'esx', 'qb-core', 'standalone'
```

### Jobs Supportés
```lua
Config.Jobs = {
    ['police'] = {
        label = 'SASP SUD',
        color = '#3498db',
        categories = {
            ['patrol'] = { label = 'Patrouille', icon = 'fas fa-car' },
            ['investigation'] = { label = 'Investigation', icon = 'fas fa-search' },
            -- ...
        }
    }
}
```

### Permissions
```lua
Config.Permissions = {
    ['police'] = {'police', 'sheriff'},
    ['ambulance'] = {'ambulance', 'doctor'},
    ['mechanic'] = {'mechanic'}
}
```

### Détection Automatique
```lua
Config.Detection = {
    gunshot = {
        enabled = true,
        delay_between_alerts = 10000,
        detection_range = 100.0,
        witness_required = true,
        police_jobs = {'police', 'sheriff'}
    }
}
```

## Utilisation

### Commandes
- `/dispatch` - Ouvrir/Fermer le dispatch (F6 par défaut)
- `/backup1` - Demander un renfort niveau 1
- `/backup2` - Demander un renfort niveau 2  
- `/backup3` - Demander un renfort niveau 3

### Raccourcis Clavier
- `F6` - Ouvrir/Fermer le dispatch
- `F7` - Prendre le premier appel
- `F8` - Refuser le premier appel

### Interface
- **Onglet Notifications** : Gestion des alertes et notifications
- **Onglet Unités** : Gestion des unités et joueurs
- **Onglet Recherche** : Base de données véhicules/citoyens
- **Onglet Bracelets** : Gestion des bracelets électroniques

## Exports

### Client
```lua
-- Envoyer une notification
exports['u_dispatch']:SendNotification(job, title, description, icon, color, coords)
```

### Serveur
```lua
-- Créer une notification
exports['u_dispatch']:CreateNotification(job, title, description, icon, color, coords, author)

-- Envoyer une alerte
exports['u_dispatch']:SendAlert(job, title, description, icon, color, coords, author)

-- Envoyer une alerte avec données structurées
exports['u_dispatch']:SendDispatchAlert(job, {
    title = "Titre",
    description = "Description", 
    icon = "fas fa-bell",
    color = "#e74c3c",
    coords = vector3(x, y, z),
    author = "Auteur"
})

EXEMPLE : 
-- Côté serveur
exports['u_dispatch']:SendDispatchAlert('police', {
    title = "🚨 BRAQUAGE EN COURS",
    description = "Un braquage a été signalé dans le secteur",
    icon = "fas fa-mask",
    color = "#e74c3c",
    coords = coords,
    author = "Système"
})

```

## Compatibilité

### Frameworks Supportés
- ✅ ESX Legacy
- ✅ QBCore
- ✅ Standalone (sans framework)

### Systèmes de Base de Données
- ✅ MySQL-Async
- ✅ oxmysql

### Scripts Compatibles
- ✅ illenium-appearance
- ✅ esx_skin
- ✅ Tous les scripts utilisant les exports

## Performance

### Optimisations Intégrées
- Nettoyage automatique des données
- Limitation du nombre d'éléments affichés
- Gestion intelligente de la mémoire
- Threads optimisés pour les détections

### Configuration Performance
```lua
Config.Performance = {
    max_notifications = 50,
    max_vehicles = 100,
    max_citizens = 100,
    max_bracelets = 50,
    cleanup_interval = 300000, -- 5 minutes
    refresh_rate = 1000, -- 1 seconde
    max_units = 50
}
```

## Support

### Problèmes Courants

**Le script ne démarre pas**
- Vérifiez que MySQL-Async ou oxmysql est démarré
- Vérifiez la configuration du framework dans config.lua

**Les notifications ne s'affichent pas**
- Vérifiez les permissions dans Config.Permissions
- Vérifiez que le job est correctement configuré

**La base de données ne se crée pas**
- Vérifiez les permissions MySQL
- Vérifiez la connexion à la base de données

### Logs de Debug
Activez les logs de debug dans config.lua :
```lua
Config.Debug = true
```

## Mise à Jour

### Version 1.0.0
- ✅ Système de dispatch complet
- ✅ Gestion des unités avec drag & drop
- ✅ Notifications en temps réel
- ✅ Détection automatique des coups de feu
- ✅ Système de renforts
- ✅ Base de données intégrée
- ✅ Bracelets électroniques
- ✅ Interface moderne et responsive
- ✅ Support multi-framework
- ✅ Exports pour intégration

## Licence
Ce script est propriétaire et ne peut être redistribué sans autorisation.

## Support Technique
Pour toute question ou problème, contactez le support technique.

---
**u_dispatch** - Système de Dispatch Professionnel pour FiveM 

## Nouveautés (v2)

- Catégories personnalisées par job (ex : ambulance = citoyens, rapports blessures, etc.)
- Ajout du job `lifeinvader` (journalistes)
- Police divisée en `police_sasp_sud` et `police_sasp_nord` (SASP Sud/Nord)
- Backup global police (pour les deux jobs SASP)
- Préparation pour la gestion SQL des jobs

### Exemple de Config.Jobs

```lua
Config.Jobs = {
    ['police_sasp_sud'] = { ... },
    ['police_sasp_nord'] = { ... },
    ['ambulance'] = { ... },
    ['mechanic'] = { ... },
    ['lifeinvader'] = { ... }
}
```

### Table SQL jobs à créer

```sql
CREATE TABLE IF NOT EXISTS jobs (
  name VARCHAR(50) PRIMARY KEY,
  label VARCHAR(100) NOT NULL,
  type VARCHAR(50) DEFAULT 'public',
  whitelisted BOOLEAN DEFAULT 0
);
```

- Adaptez les catégories dans `config.lua` pour chaque job selon vos besoins.
- Pour les ambulances, utilisez la catégorie `citoyens` et `rapports` pour les blessures, etc.
- Pour la police, utilisez `recherche` et `bracelets`.
- Pour les journalistes (lifeinvader), utilisez `reportage` et `citoyens`. 