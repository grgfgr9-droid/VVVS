let intervalId = null;

window.addEventListener('message', function(event) {
    const data = event.data;
    console.log('[FB Progressbar] Reçu NUI:', data.action);
    const container = document.getElementById('progress-container');
    const label = document.getElementById('progress-label');
    const timer = document.getElementById('progress-timer');
    const bar = document.getElementById('progress-bar');

    if (data.action === 'start') {
        if (intervalId) clearInterval(intervalId);

        label.innerText = data.label;
        container.style.display = 'flex';
        bar.style.width = '0%';
        bar.style.transition = 'none';
        
        // Initial timer display
        let timeLeft = data.duration;
        timer.innerText = (timeLeft / 1000).toFixed(1) + 's';
        
        // Force reflow
        bar.offsetHeight; 
        
        // Start animation
        bar.style.transition = 'width ' + data.duration + 'ms linear';
        bar.style.width = '100%';

        // Start timer countdown
        const startTime = Date.now();
        const endTime = startTime + data.duration;

        intervalId = setInterval(() => {
            const now = Date.now();
            const remaining = Math.max(0, endTime - now);
            timer.innerText = (remaining / 1000).toFixed(1) + 's';

            if (remaining <= 0) {
                clearInterval(intervalId);
                intervalId = null;
            }
        }, 50);

    } else if (data.action === 'stop') {
        if (intervalId) {
            clearInterval(intervalId);
            intervalId = null;
        }
        container.style.display = 'none';
        bar.style.width = '0%';
        bar.style.transition = 'none';
    }
});