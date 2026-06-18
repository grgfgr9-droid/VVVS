-- Inventory System
-- Comprehensive inventory UI management with item notifications and control handling

-- State variables
local isInventoryOpen = false
local isInventoryReady = false
local itemTypeData = nil
local notificationCounter = 1

-- Disabled controls when inventory is open
local DISABLED_CONTROLS = {
  "INPUT_LOOK_LR", "INPUT_LOOK_UD",
  "INPUT_WEAPON_WHEEL_UD", "INPUT_WEAPON_WHEEL_LR",
  "INPUT_WEAPON_WHEEL_NEXT", "INPUT_WEAPON_WHEEL_PREV",
  "INPUT_SELECT_NEXT_WEAPON", "INPUT_SELECT_PREV_WEAPON",
  "INPUT_SPRINT", "INPUT_JUMP", "INPUT_ENTER",
  "INPUT_ATTACK", "INPUT_AIM", "INPUT_DUCK",
  "INPUT_SELECT_WEAPON", "INPUT_PICKUP", "INPUT_COVER",
  "INPUT_RELOAD", "INPUT_DETONATE", "INPUT_ACCURATE_AIM",
  "INPUT_DIVE", "INPUT_VEH_ATTACK", "INPUT_VEH_NEXT_RADIO",
  "INPUT_VEH_PREV_RADIO", "INPUT_VEH_HORN"
}

-- Control input mapping
ControlsByInput = {
  INPUT_LOOK_LR = 1,
  INPUT_LOOK_UD = 2,
  INPUT_WEAPON_WHEEL_UD = 15,
  INPUT_WEAPON_WHEEL_LR = 14,
  INPUT_WEAPON_WHEEL_NEXT = 16,
  INPUT_WEAPON_WHEEL_PREV = 17,
  INPUT_SELECT_NEXT_WEAPON = 9,
  INPUT_SELECT_PREV_WEAPON = 10,
  INPUT_SPRINT = 21,
  INPUT_JUMP = 22,
  INPUT_ENTER = 23,
  INPUT_ATTACK = 24,
  INPUT_AIM = 25,
  INPUT_DUCK = 26,
  INPUT_SELECT_WEAPON = 37,
  INPUT_PICKUP = 38,
  INPUT_COVER = 44,
  INPUT_RELOAD = 45,
  INPUT_DETONATE = 47,
  INPUT_ACCURATE_AIM = 53,
  INPUT_DIVE = 54,
  INPUT_VEH_ATTACK = 69,
  INPUT_VEH_NEXT_RADIO = 82,
  INPUT_VEH_PREV_RADIO = 83,
  INPUT_VEH_HORN = 86
}

-- Register network event for item notifications
RegisterNetEvent("fb_ui:inventory:itemNotification")
AddEventHandler("fb_ui:inventory:itemNotification", function(itemName, displayName, quantity)
  -- Send notification to UI
  SendReactMessage("Inventory:AddItemNotif", {
    item = itemName,
    formatname = displayName,
    quantity = quantity,
    id = notificationCounter,
    time = 5000
  })
  
  -- Increment notification counter (0-255 wraparound)
  notificationCounter = (notificationCounter % 255) + 1
end)

-- NUI Callback: Inventory UI is ready
RegisterNUICallback("Inventory:Ready", function(data, cb)
  isInventoryReady = true
  cb("ok")
end)

-- Event: Set item types
AddEventHandler("fb_ui:inventory:itemTypes", function(itemTypes)
  itemTypeData = itemTypes
  
  -- Wait for inventory to be ready
  repeat
    Wait(0)
  until isInventoryReady
  
  if not itemTypeData then
    return
  end
  
  -- Send item types to UI
  SendReactMessage("Inventory:itemTypes", itemTypeData)
  itemTypeData = nil
end)

-- Trigger ready event
TriggerEvent("fb_ui:inventory:readyForItemTypes")

-- Export: Set inventory layout
exports("setInventoryLayout", function(layoutData)
  SendReactMessage("Inventory:UpdateInventory", layoutData)
end)

-- Export: Set inventory visibility
exports("setInventoryVisible", function(isVisible)
  assert(type(isVisible) == "boolean", "Visibility must be boolean")
  
  -- Don't toggle if already in that state
  if isInventoryOpen == isVisible then
    return
  end
  
  isInventoryOpen = isVisible
  
  -- Send visibility state to UI
  SendReactMessage("Inventory:SetVisibility", isVisible)
  
  if isVisible then
    -- Add NUI focus
    AddNuiFocus("inventory")
    AddNuiFocusKeepInput("inventory")
  else
    -- Remove NUI focus
    RemoveNuiFocus("inventory")
    RemoveNuiFocusKeepInput("inventory")
  end
  
  -- Start control disabling thread
  CreateThread(function()
    while isInventoryOpen do
      -- Disable all game controls while inventory is open
      for _, controlName in ipairs(DISABLED_CONTROLS) do
        local controlCode = ControlsByInput[controlName]
        if controlCode then
          DisableControlAction(0, controlCode, true)
        end
      end
      
      Wait(0)
    end
  end)
end)

-- Export: Add item to inventory
exports("addItemNotification", function(itemName, displayName, quantity)
  TriggerEvent("fb_ui:inventory:itemNotification", itemName, displayName, quantity)
end)

-- Export: Close inventory
exports("closeInventory", function()
  exports.fb_ui.setInventoryVisible(false)
end)

-- Export: Open inventory
exports("openInventory", function()
  exports.fb_ui.setInventoryVisible(true)
end)

-- NUI Callback: Inventory interaction
RegisterNUICallback("Inventory:ItemUse", function(data, cb)
  if data.action == "use" then
    TriggerEvent("fb_ui:inventory:useItem", data.item, data.metadata)
  elseif data.action == "drop" then
        exports['fb_ui']:displayPrompt("Inventaire", "Voulez-vous jeter cet item ?", false, {
            {
                text = 'Jeter',
                style = { color = 'green', active = true, icon = 'trash' },
                cb = function()
                    TriggerEvent("fb_ui:inventory:dropItem", data.item, data.quantity)
                end
            },
            {
                text = 'Annuler',
                style = { color = 'red', active = true, icon = 'close' },
                cb = function() end
            }
        })
    elseif data.action == "close" then
    exports.fb_ui.closeInventory()
  end
  cb("ok")
end)

-- Event: Use item
AddEventHandler("fb_ui:inventory:useItem", function(itemName, metadata)
  -- Placeholder for item use logic
  TriggerServerEvent("fb_ui:inventory:useItem", itemName, metadata)
end)

-- Event: Drop item
AddEventHandler("fb_ui:inventory:dropItem", function(itemName, quantity)
  -- Placeholder for item drop logic
  TriggerServerEvent("fb_ui:inventory:dropItem", itemName, quantity)
end)

-- Export: Update inventory display
exports("updateInventory", function(inventoryData)
  SendReactMessage("Inventory:UpdateDisplay", inventoryData)
end)

print("^2[Inventory]^7 System loaded successfully")