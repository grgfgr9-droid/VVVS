let cameras = {};
let locales = {};
let inRecordingMenu = false;
let inMenu          = false;
// pendingRecordingsCameraId déjà déclaré ci-dessus
let directRecordingsMode = false; // true quand on ouvre directement les enregistrements d'une caméra ciblée
let pendingRecordingsCameraId = null;

// Utilitaire: définir l'image de fond de la tablette à partir du nom de fichier
function setBackground(bgName) {
    const defaultUrl = 'public/957583.jpg'
    const url = bgName ? `public/${bgName}` : defaultUrl
    // Appliquer immédiatement le fond; si l'image n'existe pas, revenir au défaut
    $('.bg').css('background-image', `url("${url}")`)
    if (bgName) {
        const img = new Image()
        img.onerror = () => {
            $('.bg').css('background-image', `url("${defaultUrl}")`)
        }
        img.src = url
    }
}

function setBackgroundFromCam(cam) {
    const camObj = cam && cam.cameras ? cam.cameras : cam
    if (camObj && camObj.background) {
        setBackground(camObj.background)
    }
}

$(document).ready(function () {
    window.addEventListener('message', function (event) {
        const data = event.data
        
        // Ne remplacer cameras/locales que si fournis dans le message
        if (typeof data.cameras !== 'undefined') {
            cameras = data.cameras
        }
        if (typeof data.locales !== 'undefined') {
            locales = data.locales
        }

        // Ouvrir le menu uniquement si on a une liste de caméras valide
        const hasCameraList = Array.isArray(cameras) && cameras.length > 0
        if (pendingRecordingsCameraId && hasCameraList) {
            // Ouvrir directement les enregistrements de la caméra ciblée
            try {
                let iFound = undefined
                for (const i in cameras) {
                    const camItem = cameras[i]
                    const camObj = camItem && camItem.cameras ? camItem.cameras : camItem
                    if (camObj && camObj.id === pendingRecordingsCameraId) {
                        iFound = parseInt(i)
                        break
                    }
                }
                if (iFound !== undefined) {
                    inMenu = true
                    $(document.body).fadeIn(125)
                    inRecordingMenu = true
                    directRecordingsMode = true
                    recordings(iFound)
                    $('.loader').css('display', 'none');
                    $('._X_').css('display', 'block');
                }
            } catch (e) {}
            pendingRecordingsCameraId = null
        } else if (hasCameraList && data.action !== 'openRecordings' && data.action !== 'prepareRecordings') {
            openMenu()
            $('.loader').css('display', 'none');
            $('._X_').css('display', 'block');
        } else if (!hasCameraList) {
            $('._X_').css('display', 'none');
            $('.loader').css('display', 'grid');
        }

        switch (data.action) {
            case 'open':
                $(document.body).fadeIn(125)
                inMenu = true;                
                break;
            case 'openRecordings':
                // Ouvrir directement l'onglet des enregistrements pour une caméra spécifique
                try {
                    const camId = data.cameraId
                    if (cameras && camId !== undefined && camId !== null) {
                        directRecordingsMode = true
                        let iFound = undefined
                        for (const i in cameras) {
                            const camItem = cameras[i]
                            const camObj = camItem && camItem.cameras ? camItem.cameras : camItem
                            if (camObj && camObj.id === camId) {
                                iFound = i
                                break
                            }
                        }
                        if (iFound !== undefined) {
                            inMenu = true
                            $(document.body).fadeIn(125)
                            inRecordingMenu = true
                            // Définir le fond de la caméra ciblée avant d'afficher la liste
                            setBackgroundFromCam(cameras[iFound])
                            recordings(parseInt(iFound))
                        }
                    }
                } catch (e) {
                    // silent
                }
                break;
            case 'prepareRecordings':
                // Indiquer au NUI qu'on doit ouvrir les enregistrements d'une caméra précise
                pendingRecordingsCameraId = data.cameraId
                directRecordingsMode = true
                break;
            case 'close':
                $(document.body).fadeOut(125)
                break;
        }
    });
});

    const openMenu = () => {
        // Mode menu général: on réinitialise le mode direct
        directRecordingsMode = false
        $('.container-camera-lists').empty();
        $('.container-header-top').text(locales[0]);
        $('.container-header-bottom').text(locales[1]);

        // Définir un fond par défaut basé sur la première caméra disponibles
        for (const i in cameras) {
            if (cameras[i]) { setBackgroundFromCam(cameras[i]); break }
        }

        for (const index in cameras) {
            const cam = cameras[index] && cameras[index].cameras ? cameras[index].cameras : cameras[index]
            if (!cam) continue
            const index_ = cam.id
            const videoCount = Array.isArray(cam.videos) ? cam.videos.length : 0
        let appendData = `
            <div class="camera-box">
                <div class="camera-description">
                    <p class="camera-description-top">${cam.title}</p>
                    <p class="camera-description-bottom">${cam.description}</p>
                </div>
                <div class="camera-position">
                    <p>${cam.location}</p>
                    <p>Videos: ${videoCount}</p>
                </div>
                <div class="camera-actions">
                    <button onclick=watchCam(${index_})>Regarder</button>
                    <button onclick=recordings(${index})>Enregistrements</button>
                </div>
            </div>
        `
        $('.container-camera-lists').append(appendData);
    }

    
}

const watchCam = (id) => {        
    post("watchCam", id)
    inMenu  = false;
    cameras = {};
    videos  = {}; 
    document.body.style.display = "none"
}

const watchRecording = (camera, video) => {        
    camera++;
    video++;
    const x = [camera, video]
    $.post(`https://${GetParentResourceName()}/watchRecording`, JSON.stringify(x), function (msg) {});
    cameras = {};
    videos  = {}; 
    inMenu  = false;
    inRecordingMenu = false
    document.body.style.display = "none"
}

const recordings = (i) => {

    inRecordingMenu = true;
    $('.container-camera-lists').empty();
    
    const camEntryItem = cameras[i]
    const camEntry = camEntryItem && camEntryItem.cameras ? camEntryItem.cameras : camEntryItem
    // Mettre à jour le fond pour la caméra sélectionnée
    if (camEntry) {
        setBackground(camEntry.background)
    }
    if (!camEntry || !Array.isArray(camEntry.videos)) return
    for (const index in camEntry.videos) {
        const formattedDate = camEntry.videos[index].replace(/(\d{2})\.(\d{2})\.(\d{4})_(\d{2})\.(\d{2})\.(\d{2})(?:\.json)?$/, '$3-$2-$1 $4:$5:$6');
        const index_ = camEntry.id - 1
        
        let appendData = `
            <div class="camera-box">
                <div class="camera-description">
                    <p class="camera-description-top">${formattedDate}</p>
                </div>
                <div class="camera-actions">
                    <button onclick=watchRecording(${[index_, index]})>Regarder la video</button>
                    <button onclick=deleteRecording(${[index_, index]})>Supprimer</button>
                </div>
            </div>
        `
        $('.container-camera-lists').append(appendData);
    }

}

const closeMenu = () => {   
    if (inRecordingMenu) {
        if (directRecordingsMode) {
            // Ouverture directe: on ferme complètement sans revenir au menu
            inRecordingMenu = false
            directRecordingsMode = false
            cameras = {}
            videos  = {}
            inMenu = false
            document.body.style.display = "none"
            post("close")
            return
        } else {
            // Ouverture depuis le menu: retour à la liste
            openMenu()
            inRecordingMenu = false
            return
        }
    }
    cameras = {};
    videos  = {}; 
    inMenu = false;    
    document.body.style.display = "none"
    post("close")    
}

document.addEventListener('keydown', function(event) {
    
    if (event.key === 'Escape' && inMenu) {                
        closeMenu()
    }

    if (event.key === 'Delete' && inMenu) {
        closeMenu()
    }

    if (event.key === 'Backspace' && inMenu) {
        closeMenu()
    }
});

const post = (point, ...data) => {
    $.post(`https://${GetParentResourceName()}/${point}`, JSON.stringify(...data), function (msg) {});
}

const deleteRecording = (camera, video) => {
    camera++;
    video++;
    const x = [camera, video]
    $.post(`https://${GetParentResourceName()}/deleteRecording`, JSON.stringify(x), function (msg) {});
}

// Rendre accessibles les fonctions utilisées par les attributs inline onclick
// pour garantir le fonctionnement du bouton de fermeture “X” et des actions.
window.closeMenu = closeMenu;
window.watchCam = watchCam;
window.recordings = recordings;
window.watchRecording = watchRecording;
window.deleteRecording = deleteRecording;