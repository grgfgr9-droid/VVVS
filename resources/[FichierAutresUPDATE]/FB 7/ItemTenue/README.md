# READ-ME 

Une fois le script installé et lancé sur votre serveur, vous devrez allez dans la partie ox_inventory

# Repère :

ox_inventory -> modules -> items -> client.lua :

```lua

Item('outfit_cloth', function(data, slot)
    exports.ox_inventory:useItem(data, function(data)
        local ped = PlayerPedId()
        local clothes = data.metadata

        if type(clothes) == 'table' and next(clothes) ~= nil then
            local animDict = "clothingtie"
            local animName = "try_tie_neutral_b"

            RequestAnimDict(animDict)
            while not HasAnimDictLoaded(animDict) do
                Wait(10)
            end

            TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, 2000, 0, 0, false, false, false)

            exports.rprogress:Start(' ', 750)

            SetPedComponentVariation(ped, 3, clothes.Arms.drawable or 0, clothes.Arms.texture or 0, 0)
            SetPedComponentVariation(ped, 4, clothes.Pants.drawable or 0, clothes.Pants.texture or 0, 0)
            SetPedComponentVariation(ped, 6, clothes.Shoes.drawable or 0, clothes.Shoes.texture or 0, 0)
            SetPedComponentVariation(ped, 7, clothes.Accessories.drawable or 0, clothes.Accessories.texture or 0, 0)
            SetPedComponentVariation(ped, 8, clothes.Undershirt.drawable or 0, clothes.Undershirt.texture or 0, 0)
            SetPedComponentVariation(ped, 10, clothes.Decals.drawable or 0, clothes.Decals.texture or 0, 0)
            SetPedComponentVariation(ped, 11, clothes.Torso.drawable or 0, clothes.Torso.texture or 0, 0)
			
            ClearPedTasks(ped)
			TriggerEvent('rcore_clothing:saveCurrentSkin')
        else
            ESX.ShowNotification("❌ Impossible d'appliquer la tenue. (--> /Report ou Ticket !)")
        end
    end)
end)

```

# ATTENTION !!

La ligne suivante est la ligne utilisée pour sauvegarder l'apparence de mon personnage, avec le scritp de RCORE ! Il est possible que la votre soit différente selon le script que vous utilisé.
Il faudra la trouver dans la documentation (ou faire sans) !

```lua 
	TriggerEvent('rcore_clothing:saveCurrentSkin')
```


# Event pour achat 

L'event à réaliser pour acheter une tenue est : (client)

```lua
TriggerEvent('Kazuya:client:BuyClothes') 
```

Vous pouvez faire une commande, un marker, une intéraction ContextMenu ou autre. Il faudra juste utiliser cet event.