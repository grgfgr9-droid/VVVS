// Script pour l'API YouTube IFrame
var player;

function onYouTubeIframeAPIReady() {
    console.log("YouTube API Ready");
    player = new YT.Player('player', {
        height: '100%',
        width: '100%',
        videoId: Config.videoId,
        playerVars: {
            'playsinline': 1,
            'controls': 0,     // Pas de contrôles
            'rel': 0,          // Pas de vidéos suggérées à la fin
            'showinfo': 0,     // Pas d'info
            'autoplay': 1,     // Autoplay
            'mute': 0,         // Son activé (peut être bloqué par le navigateur sans interaction)
            'loop': 1,         // Boucle
            'playlist': Config.videoId, // Nécessaire pour la boucle
            'modestbranding': 1
        },
        events: {
            'onReady': onPlayerReady,
            'onError': onPlayerError
        }
    });
}

function onPlayerReady(event) {
    console.log("Player Ready");
    event.target.setVolume(Config.volume);
    event.target.playVideo();
}

function onPlayerError(event) {
    console.error("YouTube Player Error:", event.data);
}

// Gestion des messages NUI si nécessaire (pas vraiment utilisé en loading screen pur)
window.addEventListener('message', function(event) {
    if (event.data.type === "volume") {
        if (player && player.setVolume) {
            player.setVolume(event.data.volume);
        }
    }
});
