-- Register net event for receiving evidence.
RegisterNetEvent("nz:scientifique:catchevidence", function(evidenceData, evidenceId)
  local playerSource = source
  local evidenceDetails = evidenceData.data
  local evidenceType = evidenceDetails.type

  if evidenceType == "douille" then -- If the evidence type is a shell casing
    local inventory = exports.ox_inventory -- Get ox_inventory export
    inventory:AddItem(playerSource, "evidence_case", 1, {
      weaponId = evidenceDetails.weaponId,
      date = evidenceDetails.date,
      ammo = evidenceDetails.ammo,
      registered = evidenceDetails.registered
    })
  elseif evidenceType == "impact" then -- If the evidence type is an impact
    local inventory = exports.ox_inventory -- Get ox_inventory export
    inventory:AddItem(playerSource, "evidence_projectil", 1, {
      weaponId = evidenceDetails.weaponId,
      date = evidenceDetails.date,
      ammo = evidenceDetails.ammo,
      registered = evidenceDetails.registered
    })
  elseif evidenceType == "blood" then -- If the evidence type is blood
    local inventory = exports.ox_inventory -- Get ox_inventory export
    inventory:AddItem(playerSource, "evidence_blood", 1, {
      firstName = evidenceDetails.firstName,
      lastName = evidenceDetails.lastName,
      date = evidenceDetails.date
    })
  end

  TriggerEvent("nz:scientifique:removeEvidence", evidenceId) -- Remove the evidence after processing
end)

-- Register net event for giving an analysis result.
RegisterNetEvent("nz:scientifique:GiveAnnalyse", function(data)
  local source = source
  local metadata = {}
  metadata.type = data.type
  metadata.date = os.date("%Y-%m-%d %H:%M:%S")

  if data.type == "blood" then
    if data.result and data.result.data then
      metadata.firstName = data.result.data.firstName or "Inconnu"
      metadata.lastName = data.result.data.lastName or "Inconnu"
      metadata.bloodType = config.getBloodGrp(metadata.firstName, metadata.lastName)
    end
  else
    if data.result then
      metadata.diameter = data.result.diameter
      metadata.material = data.result.material
      metadata.weaponId = data.result.serialNumber
      metadata.registered = data.result.registered
    end
  end

  if exports.ox_inventory:CanCarryItem(source, "evidence_annalyse", 1) then
    exports.ox_inventory:AddItem(source, "evidence_annalyse", 1, metadata)
    TriggerClientEvent('esx:showNotification', source, "Vous avez reçu un rapport d'analyse")
  else
    TriggerClientEvent('esx:showNotification', source, "Vous n'avez pas assez de place")
  end
end)

-- Register net event for removing an item by slot.
RegisterNetEvent("nz:scientifique:RemoveItemBySlot", function(itemData, itemType)
  local playerSource = source
  local evidenceItem

  if itemType == "shell" then
    evidenceItem = "evidence_case"
  elseif itemType == "blood" then
    evidenceItem = "evidence_blood"
  elseif itemType == "bullet" then
    evidenceItem = "evidence_projectil"
  end

  local inventory = exports.ox_inventory -- Get ox_inventory export
  inventory:RemoveItem(playerSource, evidenceItem, 1, itemData.metadata, itemData.slot)
end)
