Script by nzdeveloppement !! 

https://discord.gg/FJ2ce2kdsY

-------------------------------------

item a mettre dans votre ox_inventory : 

ox_inventory/data/items.lua

-------------------------------------

```lua
	['stethoscope'] = {	
        label = 'stethoscope',
        weight = 500,
        stack = true,
		client = {
			export = 'nz_medic.OpenMedicOnClosestPlayer'
		}  
    },