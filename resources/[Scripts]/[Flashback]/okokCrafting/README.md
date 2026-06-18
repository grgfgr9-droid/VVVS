Hi, thank you for buying my script, I'm very grateful!

If you need help contact me on discord: okok#3488
Discord server: https://discord.gg/FauTgGRUku

You can find everything you need to set okokCrafting up in the config file.
You should add the item images inside the icons folder "okokCrafting/web/icons".
The images name should be EXACTLY the same that is in your server's database.
The images format MUST BE ".png", otherwise they won't show up.

[IMPORTANT]
The 'tableID' field on the config file is used to create the craft buttons, so make sure you ALWAYS set a different ID for each table.



# VOICI LES EXPORTS POUR CREER UNE TABLE DE CRAFT DANS VOS MENUS !

exports['okokCrafting']:CreateCraftingTable({
    coordinates = vector3(x, y, z),
    tableID = "craft_custom1",
    tableName = "Table Custom",
    marker = {
        type = 0,
        scale = {x = 0.5, y = 0.5, z = 0.5},
        color = {r = 255, g = 0, b = 0, a = 155}
    }
})

# Ajouter une recette
exports['okokCrafting']:AddCraftRecipe("craft_custom1", {
    item = "weapon_pistol",
    time = 60,
    successCraftPercentage = 100,
    amount = 1,
    recipe = {
        {'steel', 10, true},
        {'gunpowder', 5, true}
    }
})

# Ouvrir le menu depuis n'importe où
exports['okokCrafting']:OpenCraftingMenu("craft_custom1")