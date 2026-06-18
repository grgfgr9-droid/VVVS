# Guide de Vérification d'Installation - u_dispatch

## ✅ Checklist de Vérification

### 1. Structure des Fichiers
- [ ] `fxmanifest.lua` présent
- [ ] `config.lua` présent et configuré
- [ ] `client.lua` présent
- [ ] `server.lua` présent
- [ ] Dossier `html/` avec tous les fichiers
- [ ] Dossier `stream/` avec les fichiers de bracelet
- [ ] Fichier `README.md` présent

### 2. Dépendances
- [ ] MySQL-Async ou oxmysql installé
- [ ] ESX Legacy ou QBCore installé
- [ ] Base de données MySQL configurée

### 3. Configuration
- [ ] Framework configuré dans `config.lua`
- [ ] Jobs configurés dans `Config.Jobs`
- [ ] Permissions configurées dans `Config.Permissions`
- [ ] Base de données activée dans `Config.Database.enabled`

### 4. Test de Fonctionnement

#### Test Client
1. Démarrer le script : `ensure u_dispatch`
2. Se connecter en tant que policier
3. Appuyer sur F6 pour ouvrir le dispatch
4. Vérifier que l'interface s'affiche correctement

#### Test Serveur
1. Vérifier les logs de démarrage
2. Tester la commande `/testalert`
3. Vérifier que les notifications apparaissent
4. Tester les commandes de backup

#### Test Base de Données
1. Vérifier que les tables sont créées automatiquement
2. Tester l'ajout d'un véhicule recherché
3. Tester l'ajout d'un citoyen
4. Tester l'ajout d'un bracelet

### 5. Fonctionnalités à Tester

#### Système de Notifications
- [ ] Notifications en temps réel
- [ ] Sons de notification
- [ ] Blips sur la carte
- [ ] Actions contextuelles

#### Gestion des Unités
- [ ] Création d'unité
- [ ] Drag & drop des joueurs
- [ ] Codes d'unité
- [ ] Positions en temps réel

#### Détection Automatique
- [ ] Détection des coups de feu
- [ ] Détection des vols de véhicules
- [ ] Anti-spam fonctionnel

#### Système de Renforts
- [ ] Commande `/backup1`
- [ ] Commande `/backup2`
- [ ] Commande `/backup3`
- [ ] Blips temporaires

### 6. Problèmes Courants

#### Le script ne démarre pas
```
Solution : Vérifiez que MySQL-Async ou oxmysql est démarré avant u_dispatch
```

#### Erreur de base de données
```
Solution : Vérifiez les permissions MySQL et la connexion
```

#### Interface ne s'affiche pas
```
Solution : Vérifiez que tous les fichiers HTML/CSS/JS sont présents
```

#### Notifications ne fonctionnent pas
```
Solution : Vérifiez les permissions dans Config.Permissions
```

### 7. Commandes de Test

```lua
-- Test des alertes
/testalert

-- Test GPS
/testalertgps

-- Test job spécifique
/testalertjob police "Test" "Description de test"

-- Test bracelet
/dispatch:testApplyBracelet [playerId]
```

### 8. Logs de Debug

Activez les logs de debug dans `config.lua` :
```lua
Config.Debug = true
```

### 9. Performance

Vérifiez les paramètres de performance dans `config.lua` :
```lua
Config.Performance = {
    max_notifications = 50,
    max_vehicles = 100,
    max_citizens = 100,
    max_bracelets = 50,
    cleanup_interval = 300000,
    refresh_rate = 1000,
    max_units = 50
}
```

### 10. Compatibilité

#### Frameworks Testés
- [ ] ESX Legacy
- [ ] QBCore
- [ ] Standalone

#### Scripts Compatibles
- [ ] illenium-appearance
- [ ] esx_skin
- [ ] Tous les scripts utilisant les exports

## 🎯 Statut Final

Si toutes les vérifications sont passées avec succès, votre script u_dispatch est prêt à être utilisé en production !

### Fonctionnalités Confirmées
- ✅ Système de dispatch complet
- ✅ Gestion des unités avec drag & drop
- ✅ Notifications en temps réel
- ✅ Détection automatique
- ✅ Système de renforts
- ✅ Base de données intégrée
- ✅ Bracelets électroniques
- ✅ Interface moderne
- ✅ Support multi-framework
- ✅ Exports pour intégration

---

**u_dispatch** - Prêt pour la production ! 🚀 