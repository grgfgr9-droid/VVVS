# Ox_Inventory

ox_inventory --> modules --> items --> client.lua

```lua
Item('notepad', function(data, slot)
    exports.ox_inventory:useItem(data, function(data)

        local text = (data.metadata and data.metadata.text) and data.metadata.text or " "

        TriggerServerEvent('removeUsedNotepad', slot, data.metadata)

        TriggerEvent('nui:fb_notepad:open', text, false)
    end)
end)
```