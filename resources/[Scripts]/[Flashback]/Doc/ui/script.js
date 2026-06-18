let isUIOpen = false;
let patients = [];
let playerMoney = 0;
let revivePrice = 5000;
let isReviving = false; // Nouveau: empêcher les clics multiples

// Écouter les messages depuis FiveM
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.type) {
        case 'showUI':
            showUI(data.patients, data.playerMoney, data.price);
            break;
        case 'hideUI':
            hideUI();
            break;
        case 'updatePatients':
            updatePatients(data.patients);
            break;
        case 'updateMoney':
            updateMoney(data.playerMoney);
            break;
        case 'refreshComplete':
            updateData(data.patients, data.playerMoney, data.price);
            break;
    }
});

// Afficher l'interface
function showUI(patientsData, money, price) {
    patients = patientsData || [];
    playerMoney = money || 0;
    revivePrice = price || 5000;
    
    document.getElementById('doctorUI').style.display = 'block';
    document.getElementById('priceAmount').textContent = `${revivePrice}$`;
    document.getElementById('playerMoney').textContent = `${playerMoney}$`;
    
    updatePatients(patients);
    isUIOpen = true;
}

// Masquer l'interface
function hideUI() {
    document.getElementById('doctorUI').style.display = 'none';
    isUIOpen = false;
    
    // Notifier FiveM que l'UI est fermée - approche simplifiée et robuste
    fetch(`https://${GetParentResourceName()}/closeUI`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({})
    }).then(() => {
        // Success
    }).catch(() => {
        // Si le fetch échoue, essayer une fois de plus
        setTimeout(() => {
            fetch(`https://${GetParentResourceName()}/closeUI`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json; charset=UTF-8',
                },
                body: JSON.stringify({})
            }).catch(() => {
                // Ignorer les erreurs définitives
            });
        }, 100);
    });
}

// Mettre à jour la liste des patients
function updatePatients(patientsData) {
    patients = patientsData || [];
    const patientsList = document.getElementById('patientsList');
    const noPatients = document.getElementById('noPatients');
    
    // Animation de fade out avant le changement
    patientsList.style.opacity = '0';
    patientsList.style.transform = 'translateY(-10px)';
    
    setTimeout(() => {
        patientsList.innerHTML = '';
        
        if (patients.length === 0) {
            patientsList.style.display = 'none';
            noPatients.style.display = 'block';
            // Animation fade in pour "no patients"
            noPatients.style.opacity = '0';
            noPatients.style.transform = 'translateY(10px)';
            setTimeout(() => {
                noPatients.style.transition = 'all 0.3s ease-out';
                noPatients.style.opacity = '1';
                noPatients.style.transform = 'translateY(0)';
            }, 50);
        } else {
            patientsList.style.display = 'block';
            noPatients.style.display = 'none';
            
            patients.forEach((patient, index) => {
                const patientElement = createPatientElement(patient);
                // Ajouter un délai progressif pour l'animation
                patientElement.style.animationDelay = `${0.1 + (index * 0.1)}s`;
                patientsList.appendChild(patientElement);
            });
            
            // Animation fade in pour la liste
            setTimeout(() => {
                patientsList.style.transition = 'all 0.3s ease-out';
                patientsList.style.opacity = '1';
                patientsList.style.transform = 'translateY(0)';
            }, 50);
        }
    }, 150); // Petit délai pour l'animation de fade out
}

// Créer un élément patient
function createPatientElement(patient) {
    const div = document.createElement('div');
    div.className = 'patient-item';
    
    const canAfford = playerMoney >= revivePrice;
    
    div.innerHTML = `
        <div class="patient-avatar">
            <img src="${patient.avatar}" alt="Avatar de ${patient.name}" class="avatar-img" onerror="this.src='https://ui-avatars.com/api/?name=${encodeURIComponent(patient.name)}&background=ff4757&color=fff&size=64&font-size=0.6'">
            <div class="status-indicator dead"></div>
        </div>
        <div class="patient-info">
            <div class="patient-name">${patient.name}</div>
            <div class="patient-id">ID: ${patient.id}</div>
            <div class="patient-distance">${patient.distance.toFixed(1)}m de distance</div>
        </div>
        <button class="revive-btn" ${!canAfford ? 'disabled' : ''} onclick="revivePlayer(${patient.id})">
            <i class="fas fa-heart-pulse"></i>
            ${canAfford ? 'Réanimer' : 'Pas assez d\'argent'}
        </button>
    `;
    
    return div;
}

// Ranimer un joueur
function revivePlayer(playerId) {
    if (playerMoney < revivePrice) {
        console.log('Pas assez d\'argent pour la réanimation');
        return;
    }
    
    if (isReviving) {
        console.log('Réanimation déjà en cours...');
        return;
    }
    
    isReviving = true;
    
    // Trouver le bouton qui a été cliqué
    const clickedButton = event.target.closest('.revive-btn');
    if (clickedButton) {
        // Animation du bouton - État de chargement
        clickedButton.classList.add('reviving');
        clickedButton.disabled = true;
        
        // Changer le contenu du bouton
        const originalContent = clickedButton.innerHTML;
        clickedButton.innerHTML = `
            <i class="fas fa-spinner fa-spin"></i>
            Réanimation en cours...
        `;
        
        // Animation de pulsation sur tout le patient item
        const patientItem = clickedButton.closest('.patient-item');
        if (patientItem) {
            patientItem.classList.add('reviving-patient');
        }
        
        // Réinitialiser après 3 secondes même si la requête échoue
        setTimeout(() => {
            isReviving = false;
            if (clickedButton) {
                clickedButton.classList.remove('reviving');
                clickedButton.disabled = false;
                clickedButton.innerHTML = originalContent;
            }
            if (patientItem) {
                patientItem.classList.remove('reviving-patient');
            }
        }, 8000); // 8 secondes pour laisser le temps à l'animation côté serveur
    }
    
    console.log('Tentative de réanimation du joueur:', playerId);
    
    fetch(`https://${GetParentResourceName()}/revivePlayer`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({
            playerId: playerId
        })
    }).then(response => {
        console.log('Réponse de réanimation reçue');
        // Le serveur va fermer l'UI automatiquement
    }).catch(error => {
        console.error('Erreur lors de la réanimation:', error);
        // Envoyer l'erreur au client
        fetch(`https://${GetParentResourceName()}/error`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({
                message: 'Erreur lors de la réanimation: ' + error.message
            })
        }).catch(() => {});
    });
}

// Fonction pour mettre à jour toutes les données (nouveau)
function updateData(patientsData, money, price) {
    patients = patientsData || [];
    playerMoney = money || 0;
    revivePrice = price || 5000;
    
    document.getElementById('priceAmount').textContent = `${revivePrice}$`;
    document.getElementById('playerMoney').textContent = `${playerMoney}$`;
    
    updatePatients(patients);
}

// Actualiser les données
function refreshData() {
    const refreshBtn = document.getElementById('refreshBtn');
    const refreshIcon = refreshBtn.querySelector('i');
    const refreshText = refreshBtn.querySelector('.refresh-text');
    
    // Éviter les clics multiples
    if (refreshBtn.disabled) return;
    
    // Désactiver le bouton et ajouter l'animation
    refreshBtn.disabled = true;
    refreshBtn.classList.add('loading');
    
    // Changer l'icône et le texte avec animation
    if (refreshText) {
        refreshText.style.opacity = '0';
        setTimeout(() => {
            refreshText.textContent = 'Actualisation...';
            refreshText.style.opacity = '1';
        }, 150);
    }
    
    // Effet visuel sur le container pendant l'actualisation
    const doctorContainer = document.querySelector('.doctor-container');
    doctorContainer.style.filter = 'brightness(0.9)';
    
    fetch(`https://${GetParentResourceName()}/refreshData`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({})
    }).catch(() => {
        // Gestion d'erreur silencieuse
    }).finally(() => {
        // Réactiver le bouton après un délai minimum pour que l'animation soit visible
        setTimeout(() => {
            refreshBtn.disabled = false;
            refreshBtn.classList.remove('loading');
            
            // Restaurer l'effet visuel
            doctorContainer.style.filter = 'brightness(1)';
            
            if (refreshText) {
                refreshText.style.opacity = '0';
                setTimeout(() => {
                    refreshText.textContent = 'Actualiser';
                    refreshText.style.opacity = '1';
                }, 150);
            }
            
            // Petit effet de "succès" sur le bouton
            refreshBtn.style.transform = 'scale(1.05)';
            setTimeout(() => {
                refreshBtn.style.transform = 'scale(1)';
            }, 200);
            
        }, 1000); // Délai minimum de 1s pour l'animation
    });
}

// Mettre à jour l'argent du joueur
function updateMoney(money) {
    playerMoney = money;
    document.getElementById('playerMoney').textContent = `${playerMoney}$`;
    
    // Mettre à jour les boutons de revive
    updatePatients(patients);
}

// Event listeners
document.addEventListener('DOMContentLoaded', function() {
    // Bouton fermer
    document.getElementById('closeBtn').addEventListener('click', function() {
        hideUI();
    });
    
    // Bouton actualiser
    document.getElementById('refreshBtn').addEventListener('click', refreshData);
    
    // Fermer avec Échap
    document.addEventListener('keydown', function(event) {
        if (event.key === 'Escape' && isUIOpen) {
            hideUI();
        }
        // Fermer avec F1 aussi (touche d'urgence)
        if (event.key === 'F1' && isUIOpen) {
            event.preventDefault();
            hideUI();
        }
    });
    
    // Empêcher le clic droit
    document.addEventListener('contextmenu', function(e) {
        e.preventDefault();
    });
    
    // Masquer l'UI au démarrage
    document.getElementById('doctorUI').style.display = 'none';
});

// Obtenir le nom de la ressource parente
function GetParentResourceName() {
    try {
        // Méthode plus robuste pour obtenir le nom de la ressource
        const hostname = window.location.hostname;
        if (hostname && hostname.includes('.')) {
            return hostname.split('.')[0];
        }
        // Fallback si la méthode standard ne fonctionne pas
        return 'Doc'; // Nom de notre ressource par défaut
    } catch (error) {
        console.error('Erreur lors de l\'obtention du nom de la ressource:', error);
        return 'Doc'; // Fallback en cas d'erreur
    }
}
