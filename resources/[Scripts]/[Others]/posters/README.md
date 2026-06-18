# Posters (FiveM NUI)

Un resource FiveM permettant aux joueurs de placer et supprimer des affiches (posters) via une interface NUI en Vue + Quasar.

## Architecture

- `fxmanifest.lua`
  - Déclare la page NUI (`web/dist/index.html`), les fichiers et les scripts client/serveur.
  - Inclut `data/posters.json` pour la persistance.
- `source/shared.lua`
  - Table `POSTERS` avec:
    - `CONFIG`: constantes de configuration (touches, distances, taille max).
    - `EVENTS`: noms d’événements standardisés (ajout/suppression, listing, item).
    - `FILES`: chemin du fichier de données.
- `source/client.lua`
  - Sélection de zone en 3D, ouverture de l’éditeur NUI, envoi/sauvegarde d’affiche, rendu DUI sur les surfaces.
  - Charge toutes les affiches persistées au démarrage (`REQUEST_ALL`).
  - Écoute: ajout/suppression/listing depuis le serveur.
- `source/server.lua`
  - Persistance JSON: charge au démarrage, sauvegarde à chaque ajout/suppression.
  - Listing au client sur demande (`REQUEST_ALL`).
  - Intégration item ox_inventory via export serveur (`usePosterRemover`).
- `web/`
  - Frontend Vue 3 + Quasar, Pinia pour la communication NUI.
  - `App.vue`, `components/Editor.vue`, `components/Poster.vue`, `stores/store.js`.

## Événements (POSTERS.EVENTS)

- `PLACE_IMAGE`: `posters:placeImage`
- `REMOVE_POSTER`: `posters:removePoster`
- `ADD_NEW_IMAGE`: `posters:addNewImage`
- `DELETE_IMAGE`: `posters:deleteImage`
- `CLIENT_DELETE_IMAGE`: `posters:deleteClientImage`
- `CLIENT_SEND_ADDED_IMAGE`: `posters:sendAddedImage`
- `REQUEST_ALL`: `posters:requestAllImages`
- `CLIENT_SEND_ALL`: `posters:sendAllImages`
- `USE_REMOVER_ITEM`: `posters:useRemoverItem` (pour ESX/QBCore)

## Configuration (POSTERS.CONFIG)

- `CONTROL_PLACE` (par défaut `38`): touche pour sélectionner/valider (E).
- `MAX_SIZE` (par défaut `50.0`): taille max d’un poster (distance entre points).
- `DELETE_DISTANCE` (par défaut `10.0`): distance max pour cibler un poster à supprimer.
- `DRAW_DISTANCE` (par défaut `50.0`): distance de rendu autour du joueur.

Modifiez `source/shared.lua` pour ajuster ces valeurs.

## Persistance JSON

- Fichier: `data/posters.json`.
- Sauvegarde automatique côté serveur après chaque ajout ou suppression.
- Chargement automatique au démarrage du resource.
- Les clients demandent la liste via `REQUEST_ALL` et reconstruisent les DUI correspondants.

## Suppression par item (ox_inventory)

La commande `removeposter` a été retirée. Avec ox_inventory, utilisez un item qui appelle l’export serveur.

1) Déclarez l’item dans `ox_inventory/data/items.lua`:
```lua
['poster_remover'] = {
  label = 'Outil de suppression d\'affiche',
  weight = 1,
  stack = true,
  close = true,
  consume = 1, -- consomme l\'item à l\'usage (adapter selon vos besoins)
  server = {
    export = 'posters.usePosterRemover',
  },
}
```
2) L’export serveur (déjà inclus dans ce resource) déclenchera `posters:removePoster` pour le joueur et ouvrira le mode suppression.

Alternative (ESX/QBCore):
- Utilisez l’événement `posters:useRemoverItem` depuis votre système d’items si vous ne souhaitez pas utiliser ox_inventory.

## Utilisation en jeu

- Placer un poster: commande `image`
  - Regardez une surface, appuyez sur `E` pour définir les deux points.
  - L’éditeur NUI s’ouvre, collez l’URL de l’image (HTTPS requis), enregistrez.
- Supprimer un poster: utiliser l’item ox_inventory
  - Utilisez l’item; regardez la zone et appuyez sur `E` pour cibler le poster le plus proche.
  - Suppression autorisée uniquement pour le propriétaire.

## Développement frontend

- `cd web` puis:
  - Démarrer le serveur de dev: `npm run dev`
  - Build de production: `npm run build` (génère `web/dist`)
  - Aperçu local: `npm run preview`
- Lint: `npm run lint`

Le `fxmanifest.lua` pointe vers `web/dist/index.html`. Après modifications UI, rebuilder (`npm run build`).

## Bonnes pratiques et pistes d’amélioration

- Standardiser les événements via `POSTERS.EVENTS` (déjà fait).
- Variables locales côté client pour éviter les globals (déjà fait).
- Vérification d’autorisation côté serveur lors de la suppression (déjà fait).
- Enrichir l’UX: loader Quasar pendant la suppression, modale de confirmation.
- Sécurité: utiliser un identifiant permanent (citizenid/licence) au lieu de `GetPlayerName` pour l’owner.
- Optimisation: culling des textures DUI hors portée; réutilisation de textures.