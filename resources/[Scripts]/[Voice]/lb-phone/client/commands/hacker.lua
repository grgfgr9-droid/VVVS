-- Commande /hacker pour ouvrir/fermer l’overlay indépendant
-- Respecte l’architecture ESX : logique côté client, overlay via ressource lb-hacker

HACKER_OVERLAY_FORCED = false

RegisterCommand('hacker', function()
  -- Ouvre le téléphone si possible, pour cohérence UX
  if type(CanOpenPhone) == 'function' and CanOpenPhone() then
    ToggleOpen(true)
  end

  -- Désactive tout overlay indépendant et ouvre simplement le téléphone
  pcall(function() exports['lb-hacker']:CloseOverlay() end)
end, false)

-- Optionnel: suggestion dans le chat (si chat standard)
-- TriggerEvent('chat:addSuggestion', '/hacker', 'Ouvrir/fermer l’overlay Hacker')