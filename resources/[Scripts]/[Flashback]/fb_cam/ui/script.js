let images = [];
let currentIndex = 0;
let isLoading = true;

function initializeWithSDCardData(sdCardImages) {
    images = sdCardImages || [];
    isLoading = false;
    
    if (images.length === 0) {
        showNoImages();
    } else {
        createImageSlides();
        showFirstImage();
    }
    
    updateUI();
}

function createImageSlides() {
    const slider = document.getElementById('imageSlider');
    slider.innerHTML = '';
    
    images.forEach((imageSrc, index) => {
        const slide = document.createElement('div');
        slide.className = 'image-slide';
        
        const img = document.createElement('img');
        img.className = 'image-display';
        img.src = imageSrc;
        img.alt = `Image ${index + 1}`;
        
        slide.appendChild(img);
        slider.appendChild(slide);
    });
}

function showNoImages() {
    document.getElementById('loading').style.display = 'none';
    document.getElementById('noImages').style.display = 'block';
    document.getElementById('imageSlider').style.display = 'none';
}

function showFirstImage() {
    document.getElementById('loading').style.display = 'none';
    document.getElementById('noImages').style.display = 'none';
    document.getElementById('imageSlider').style.display = 'flex';
    updateSliderPosition();
}

function showPrompt() {
    const overlay = document.getElementById('overlay');
    const prompt = document.getElementById('prompt');
    
    overlay.style.display = 'block';
    prompt.style.display = 'block';
}

function hidePrompt() {
    const overlay = document.getElementById('overlay');
    const prompt = document.getElementById('prompt');
    
    overlay.style.display = 'none';
    prompt.style.display = 'none';
}

function updateSliderPosition() {
    const slider = document.getElementById('imageSlider');
    const translateX = -currentIndex * 100;
    slider.style.transform = `translateX(${translateX}%)`;
}

function nextImage() {
    if (images.length === 0) return;
    currentIndex = (currentIndex + 1) % images.length;
    updateSliderPosition();
    updateUI();
}

function previousImage() {
    if (images.length === 0) return;
    currentIndex = currentIndex === 0 ? images.length - 1 : currentIndex - 1;
    updateSliderPosition();
    updateUI();
}

function updateUI() {
    const counter = document.getElementById('counter');
    const imageCount = document.getElementById('imageCount');
    
    if (images.length > 0) {
        counter.textContent = `${currentIndex + 1} / ${images.length}`;
        if (imageCount) imageCount.textContent = `${currentIndex + 1}/${images.length}`;
    } else {
        counter.textContent = '0 / 0';
        if (imageCount) imageCount.textContent = '0/0';
    }
    
    const progress = images.length > 0 ? ((currentIndex + 1) / images.length) * 100 : 0;
    const progressElement = document.getElementById('timelineProgress');
    if (progressElement) progressElement.style.width = progress + '%';
    
    const currentTime = Math.floor((currentIndex + 1) * 2);
    const totalTime = images.length * 2;
    const timeDisplay = document.getElementById('timeDisplay');
    const totalTimeDisplay = document.getElementById('totalTime');
    if (timeDisplay) timeDisplay.textContent = formatTime(currentTime);
    if (totalTimeDisplay) totalTimeDisplay.textContent = formatTime(totalTime);
}

function formatTime(seconds) {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
}

async function copyImage() {
    if (images.length > 0) {
        const currentImageUrl = images[currentIndex];
        const btn = event.target.closest('.control-btn');
        const originalContent = btn.innerHTML;
        
        try {
            await navigator.clipboard.writeText(currentImageUrl);
            
            btn.innerHTML = `
                <svg class="icon" version="1.1" id="icons_1_" xmlns="http://www.w3.org/2000/svg" x="0" y="0"
                    viewBox="0 0 128 128" style="enable-background:new 0 0 128 128" xml:space="preserve">
                <style>
                    .st0 { display: none }
                    .st1 { display: inline }
                    .st2 { fill: white }
                </style>
                <g id="row1_1_">
                    <g id="_x35__2_">
                    <path class="st2" d="M64 .3C28.7.3 0 28.8 0 64s28.7 63.7 64 63.7 64-28.5 64-63.7S99.3.3 64 .3zm0 121C32.2 121.3 6.4 95.7 6.4 64 6.4 32.3 32.2 6.7 64 6.7s57.6 25.7 57.6 57.3c0 31.7-25.8 57.3-57.6 57.3zm23.2-76.8c-.9-.9-2.3-.9-3.2 0L55.2 73.2 41.4 59.5c-.9-.9-2.3-.9-3.2 0l-4.8 4.8c-.9.9-.9 2.3 0 3.2l15.3 15.3 3.3 3.3.8.8.7.7c.9.9 2.3.9 3.2 0L92 52.5c.9-.9.9-2.3 0-3.2l-4.8-4.8z"
                    id="error_transparent_copy"/>
                    </g>
                </g>
                </svg> 
                Copié
            `;
            btn.style.background = '#27ae6099';
             
            
        } catch (err) {
            console.error('Erreur lors de la copie (https://discord.gg/Hu9DGYcsvM pour obtenir de l\'aide):', err);
            
            const textarea = document.createElement('textarea');
            textarea.value = currentImageUrl;
            document.body.appendChild(textarea);
            textarea.select();
            document.execCommand('copy');
            document.body.removeChild(textarea);
            
            btn.innerHTML = `
                <svg class="icon" version="1.1" id="icons_1_" xmlns="http://www.w3.org/2000/svg" x="0" y="0"
                    viewBox="0 0 128 128" style="enable-background:new 0 0 128 128" xml:space="preserve">
                <style>
                    .st2 { fill: white }
                </style>
                <g id="row1_1_">
                    <g id="_x35__2_">
                    <path class="st2" d="M64 .3C28.7.3 0 28.8 0 64s28.7 63.7 64 63.7 64-28.5 64-63.7S99.3.3 64 .3zm0 121C32.2 121.3 6.4 95.7 6.4 64 6.4 32.3 32.2 6.7 64 6.7s57.6 25.7 57.6 57.3c0 31.7-25.8 57.3-57.6 57.3zm23.2-76.8c-.9-.9-2.3-.9-3.2 0L55.2 73.2 41.4 59.5c-.9-.9-2.3-.9-3.2 0l-4.8 4.8c-.9.9-.9 2.3 0 3.2l15.3 15.3 3.3 3.3.8.8.7.7c.9.9 2.3.9 3.2 0L92 52.5c.9-.9.9-2.3 0-3.2l-4.8-4.8z"
                    id="error_transparent_copy"/>
                    </g>
                </g>
                </svg> 
                Copié
            `;
            btn.style.background = '#27ae6099';
             
        }
        
        setTimeout(() => {
            btn.innerHTML = originalContent;
            btn.style.background = '#014f2580';
        }, 1500);
    }
}

function deleteImage() {
    if (images.length > 0) {
        showPrompt();
    }
}

function confirmDelete() {
    if (images.length > 0) {
        fetch(`https://${GetParentResourceName()}/deleteImage`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({
                imageIndex: currentIndex + 1,
                imageUrl: images[currentIndex]
            })
        });
        
        hidePrompt();
    }
}

function handleImageDeleted(imageIndex, newImagesList) {
    images = newImagesList;
    
    if (currentIndex >= images.length && images.length > 0) {
        currentIndex = images.length - 1;
    } else if (images.length === 0) {
        currentIndex = 0;
    }
    
    if (images.length === 0) {
        showNoImages();
    } else {
        createImageSlides();
        updateSliderPosition();
    }
    
    updateUI();
     
}

function seekTimeline(event) {
    if (images.length === 0) return;
    
    const timeline = event.currentTarget;
    const rect = timeline.getBoundingClientRect();
    const clickX = event.clientX - rect.left;
    const percentage = clickX / rect.width;
    const newIndex = Math.floor(percentage * images.length);
    
    currentIndex = Math.max(0, Math.min(newIndex, images.length - 1));
    updateSliderPosition();
    updateUI();
}

function closeUI() {
    fetch(`https://${GetParentResourceName()}/closeui`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({})
    });
}

document.addEventListener('keydown', (event) => {
    switch(event.key) {
        case 'ArrowLeft':
            previousImage();
            break;
        case 'ArrowRight':
            nextImage();
            break;
        case 'Escape':
            if (document.getElementById('prompt').style.display === 'block') {
                hidePrompt();
            } else {
                closeUI();
            }
            break;
        case 'Delete':
            deleteImage();
            break;
    }
});

window.addEventListener('message', (event) => {
    const data = event.data;
    
    switch(data.type) {
        case 'openSDCard':
            initializeWithSDCardData(data.images);
            document.body.style.display = 'flex';
            break;
        case 'closeInterface':
            document.body.style.display = 'none';
            break;
        case 'imageDeleted':
            handleImageDeleted(data.imageIndex, data.images);
            break;
    }
});