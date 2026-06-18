window.addEventListener('message', function(event) {
    const item = event.data;
    // Le client.lua envoie parfois {type: "updatePot", ...} ou directement l'objet
    // On s'adapte pour gérer les deux cas si nécessaire, mais le client.lua actuel envoie un JSON stringifié via SendDuiMessage
    // Cependant, SendDuiMessage arrive généralement comme un objet direct dans event.data
    
    // Vérifions la structure. Si c'est un message NUI standard, c'est souvent event.data.action
    // Pour DUI, c'est tout le payload.
    
    // Adaptation pour le format envoyé par client.lua:
    /*
    local message = {
        type = "updatePot",
        visible = true,
        title = title,
        subtitle = subtitle,
        icon = icon,
        evolution = growthValue,
        water = ...,
        light = ...,
        fertilizer = ...
    }
    */

    if (item.type === 'updatePot') {
        updatePotDisplay(item);
    }
});

function updatePotDisplay(data) {
    const container = document.querySelector('.container');
    
    if (data.visible) {
        container.style.display = 'flex';
        
        // Mise à jour du Titre (Nom)
        const nameEl = document.querySelector('.animal-name');
        if (nameEl) nameEl.textContent = data.title;
        
        // Mise à jour du Sous-titre
        const subtitleEl = document.querySelector('.phone-number');
        if (subtitleEl) subtitleEl.textContent = data.subtitle;
        
        // Mise à jour de l'icône principale
        const iconEl = document.querySelector('.bone-icon');
        if (iconEl) {
            if (data.icon) {
                iconEl.src = 'icons/' + data.icon;
                iconEl.style.display = 'block';
            } else {
                iconEl.style.display = 'none';
            }
        }

        // Mise à jour de la barre d'évolution principale
        const evolutionBar = document.querySelector('.main-progress-value');
        if (evolutionBar) {
            evolutionBar.style.width = (data.evolution || 0) + '%';
        }

        // Mise à jour des Stats
        // Eau -> ID thirst-bar
        updateBar('thirst-bar', data.water);
        
        // Lumière -> ID hunger-bar
        updateBar('hunger-bar', data.light);
        
        // Fertilisant -> ID energy-bar
        updateBar('energy-bar', data.fertilizer);

    } else {
        container.style.display = 'none';
    }
}

function updateBar(elementId, value) {
    const bar = document.getElementById(elementId);
    if (bar) {
        // S'assurer que la valeur est entre 0 et 100
        let percent = parseFloat(value) || 0;
        if (percent < 0) percent = 0;
        if (percent > 100) percent = 100;
        
        bar.style.width = percent + '%';
    }
}
