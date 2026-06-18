var count = 0;
var thisCount = 0;

// Sélection de l'audio
var audio = document.getElementById('background-music');
audio.volume = 0.5; // Volume initial à 50%

// Variable pour suivre si l'utilisateur a interagi
var isUserInteracted = false;

// Jouer automatiquement la musique au chargement de la page
audio.play().catch(error => {
    console.log('Lecture automatique bloquée par le navigateur. Interaction utilisateur requise.', error);
});

// Fonction pour relancer la musique si elle est mise en pause
function ensureMusicIsPlaying() {
    if (audio.paused && !isUserInteracted) {
        console.log('Relance automatique de la musique...');
        audio.play().catch(error => console.warn('Impossible de relancer la musique :', error));
    }
}

// Gestion de la touche Espace pour jouer ou mettre en pause la musique
function toggleMusic() {
    if (audio.paused) {
        audio.play().catch(error => {
            console.error('Impossible de lire la musique :', error);
        });
    } else {
        audio.pause();
    }
}

// Écoutez l'événement "espace" pour jouer ou mettre en pause la musique
document.addEventListener('keydown', function(event) {
    if (event.code === 'Space') {
        event.preventDefault(); // Empêche le défilement vers le bas sur la touche espace
        isUserInteracted = true; // Enregistre l'interaction de l'utilisateur
        toggleMusic();
    }
});

// Vérification périodique pour maintenir la musique active
setInterval(() => {
    ensureMusicIsPlaying();
}, 3000); // Toutes les 3 secondes

// Gestion de la barre de progression
const handlers = {
    startInitFunctionOrder(data) {
        count = data.count;
    },

    initFunctionInvoking(data) {
        document.querySelector('.progressBar').style.left = '0%';
        document.querySelector('.progressBar').style.width = ((data.idx / count) * 100) + '%';
    },

    startDataFileEntries(data) {
        count = data.count;
    },

    performMapLoadFunction(data) {
        ++thisCount;
        document.querySelector('.progressBar').style.left = '0%';
        document.querySelector('.progressBar').style.width = ((thisCount / count) * 100) + '%';

        // Relancer la musique en cas d'interruption pendant le chargement
        ensureMusicIsPlaying();
    },
};

// Gestion des messages
window.addEventListener('message', function (e) {
    (handlers[e.data.eventName] || function () { })(e.data);
});

// Debugging : afficher l'état de la musique
setInterval(() => {
    console.log(`Lecture : ${!audio.paused}, Temps actuel : ${audio.currentTime.toFixed(2)}s`);
}, 5000); // Affiche toutes les 5 secondes

// discord.gg/ownzshop