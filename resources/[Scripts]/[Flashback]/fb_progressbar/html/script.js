window.addEventListener('message', function(event) {
    const data = event.data;
    console.log('[FB Progressbar] Reçu NUI:', data.action);
    const container = document.getElementById('progress-container');
    const label = document.getElementById('progress-label');
    const bar = document.getElementById('progress-bar');

    if (data.action === 'start') {
        label.innerText = data.label;
        container.style.display = 'flex';
        bar.style.width = '0%';
        bar.style.transition = 'none';
        
        // Force reflow
        bar.offsetHeight; 
        
        // Start animation
        bar.style.transition = 'width ' + data.duration + 'ms linear';
        bar.style.width = '100%';

    } else if (data.action === 'stop') {
        container.style.display = 'none';
        bar.style.width = '0%';
        bar.style.transition = 'none';
    }
});
