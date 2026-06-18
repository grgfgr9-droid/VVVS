```lua
	['evidence_case'] = {
        label = 'echantillon de douille',
        weight = 500,
        stack = false, 
    },
	['evidence_projectil'] = {
        label = 'Projectile de balle',
        weight = 500,
        stack = false, 
    },
	['evidence_blood'] = {
        label = 'echantillon de sang',
        weight = 500,
        stack = false, 
    },
	['evidence_annalyse'] = {	
        label = 'Raport d\'analyse',
        weight = 500,
        stack = false, 
		client = {  
			export = 'nz_scientifique.showAnnalyse'
		}
    }, 
```

et à mettre dans les armes de l'ox_inventory

```lua
		['WEAPON_POCKETLIGHT'] = {
			label = 'lumiere uv',
			weight = 3300,
			-- durability = 0.03, 
		},