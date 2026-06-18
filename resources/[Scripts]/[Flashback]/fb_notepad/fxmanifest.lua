fx_version 'cerulean'  -- Version de FiveM (cerulean est une version moderne)
game 'gta5'            -- Jeu cible (GTA V)

-- Scripts côté client
client_scripts {
    'client.lua',    -- Fichier client principal
}

-- Scripts côté serveur
server_scripts {
    'server.lua',    -- Fichier serveur principal
}

-- Interface utilisateur (NUI)
ui_page {
    'nui/ui.html',   -- Page HTML principale
}

-- Fichiers NUI (HTML, CSS, JS, images, polices)
files {
    'nui/ui.html',          -- Fichier HTML de l'interface
    'nui/css/*.css',        -- Fichiers CSS
    'nui/js/*.js'
}

-- Exportations (si vous avez des fonctions exportées)

