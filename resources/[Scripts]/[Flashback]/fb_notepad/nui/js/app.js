// Fonction pour fermer le bloc-notes
function closeNotepad(signedPressed) {
    // Récupère le texte du bloc-notes
    var text = document.getElementById("p1").value;

    // Masque l'interface du bloc-notes
    $("#main").fadeOut();
    $("#main").css('display', 'none');
    document.getElementById("p1").value = "";

    // Envoie les données au serveur
    fetch('https://fb_notepad/fermerUI', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ text: text }),
    });


    // $.post('http://fb_notepad/escape', JSON.stringify({ text: text, signed: signedPressed }));

    // Désactive le focus NUI
    fetch('https://fb_notepad/setNuiFocus', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ hasFocus: false, keepInput: false }),
    });
}

// Gestion des messages reçus depuis le client
window.addEventListener('message', function(event) {
    switch (event.data.action) {
        case 'openNotepad':
            // Ouvre le bloc-notes avec le texte spécifié
            document.getElementById("p1").value = event.data.text;

            // Active ou désactive l'édition du texte
            $("textarea").prop('disabled', event.data.blockEditing ? true : false);

            // Affiche l'interface du bloc-notes
            $("#main").fadeIn();
            $("#sign").fadeIn();
            $("#close").fadeIn();
            break;

        case 'closeNotepad':
            // Masque l'interface du bloc-notes
            $("#main").fadeOut();
            $("#main").css('display', 'none');
            document.getElementById("p1").value = "";

            // Désactive le focus NUI
            fetch('https://fb_notepad/setNuiFocus', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json; charset=UTF-8',
                },
                body: JSON.stringify({ hasFocus: false, keepInput: false }),
            });
            break;
    }
});

// Gestion de la touche Échap pour fermer le bloc-notes
document.onkeyup = function (event) {
    if (event.which == 27) {  // 27 = Touche Échap
        closeNotepad(false);  // Ferme le bloc-notes sans signer
    }
};