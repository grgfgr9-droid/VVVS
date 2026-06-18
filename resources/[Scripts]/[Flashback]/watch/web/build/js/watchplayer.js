let isWatching = false;

window.addEventListener('message', function (event) {
    const data = event.data;

    switch (data.type) {
        case 'startWatching':
            startWatching(data.targetId, data.targetName);
            break;
        case 'stopWatching':
            stopWatching();
            break;
        case 'updateScreenshot':
            updateScreenshot(data.data);
            break;
    }
});

function startWatching(targetId, targetName) {
    isWatching = true;

    const container = document.getElementById('screenwatch-container');
    container.classList.remove('hidden');

    const img = document.getElementById('screenshot-display');
    const loading = document.getElementById('loading');
    img.classList.remove('loaded');
    loading.style.display = 'block';
}

function stopWatching() {
    isWatching = false;
    const container = document.getElementById('screenwatch-container');
    container.classList.add('hidden');
}

function updateScreenshot(data) {
    if (!isWatching || !data) return;

    const img = document.getElementById('screenshot-display');
    const loading = document.getElementById('loading');

    img.onload = function () {
        img.classList.add('loaded');
        loading.style.display = 'none';
    };

    img.src = data;
}