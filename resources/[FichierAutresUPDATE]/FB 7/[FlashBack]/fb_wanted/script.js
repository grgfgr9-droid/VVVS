let searchHistory = [];

document.addEventListener('DOMContentLoaded', function() {
    initializeInterface();
    setupEventListeners();
    loadHistory();
});

function initializeInterface() {
    const wantedInterface = document.getElementById('wantedInterface');
    if (wantedInterface) {
        wantedInterface.style.display = 'none';
    }
    
    const wantedPanel = document.getElementById('wantedPanel');
    if (wantedPanel) {
    }
    
    initializeSliders();
}

function setupEventListeners() {
    const closeBtn = document.getElementById('closeBtn');
    if (closeBtn) {
        closeBtn.addEventListener('click', closeInterface);
    }
    
    const validateBtn = document.getElementById('validateBtn');
    if (validateBtn) {
        validateBtn.addEventListener('click', validateSearch);
    }
    
    document.addEventListener('keydown', function(e) {
        if (e.key === 'Escape' || e.keyCode === 27) {
            const wantedInterface = document.getElementById('wantedInterface');
            if (wantedInterface && wantedInterface.style.display === 'flex') {
                closeInterface();
            }
        }
    });
    
    const postNameInput = document.getElementById('postNameInput');
    const reasonInput = document.getElementById('reasonInput');
    const photoInput = document.getElementById('photoInput');
    const descriptionInput = document.getElementById('descriptionInput');
    
    if (postNameInput) postNameInput.addEventListener('input', updatePostName);
    if (reasonInput) reasonInput.addEventListener('input', updateReason);
    if (photoInput) photoInput.addEventListener('input', updatePhoto);
    if (descriptionInput) descriptionInput.addEventListener('input', updateDescription);
    
    const policeBadgeCheckbox = document.getElementById('policeBadgeCheckbox');
    if (policeBadgeCheckbox) {
        policeBadgeCheckbox.addEventListener('change', updatePoliceBadge);
    }
    
    const textInputs = document.querySelectorAll('input[type="text"]');
    textInputs.forEach(input => {
        input.addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                validateSearch();
            }
        });
    });
}

function initializeSliders() {
    const heightSlider = document.getElementById('heightSlider');
    const heightCurrentValue = document.getElementById('heightCurrentValue');
    
    if (heightSlider && heightCurrentValue) {
        setupSliderWithArrows(heightSlider, heightCurrentValue, 'decrementHeight', 'incrementHeight', updatePanelHeight);
    }
    
    const widthSlider = document.getElementById('widthSlider');
    const widthCurrentValue = document.getElementById('widthCurrentValue');
    
    if (widthSlider && widthCurrentValue) {
        setupSliderWithArrows(widthSlider, widthCurrentValue, 'decrementWidth', 'incrementWidth', updatePanelWidth);
    }
}

function setupSliderWithArrows(slider, valueDisplay, decrementId, incrementId, updateCallback) {
    function updateValue() {
        valueDisplay.textContent = slider.value;
        if (updateCallback) updateCallback(slider.value);
    }
    
    slider.addEventListener('input', updateValue);
    
    const decrementBtn = document.getElementById(decrementId);
    if (decrementBtn) {
        decrementBtn.addEventListener('click', function() {
            const currentValue = parseInt(slider.value);
            const minValue = parseInt(slider.min);
            const step = parseInt(slider.step) || 1;
            slider.value = Math.max(minValue, currentValue - step);
            updateValue();
        });
    }
    
    const incrementBtn = document.getElementById(incrementId);
    if (incrementBtn) {
        incrementBtn.addEventListener('click', function() {
            const currentValue = parseInt(slider.value);
            const maxValue = parseInt(slider.max);
            const step = parseInt(slider.step) || 1;
            slider.value = Math.min(maxValue, currentValue + step);
            updateValue();
        });
    }
    
    updateValue();
}

function updatePostName() {
    const postNameInput = document.getElementById('postNameInput');
    const postNameDisplay = document.getElementById('postNameDisplay');
    
    if (postNameInput && postNameDisplay) {
        postNameDisplay.textContent = postNameInput.value || 'Nom du poste';
    }
}

function updateReason() {
    const reasonInput = document.getElementById('reasonInput');
    const reasonDisplay = document.getElementById('reasonDisplay');
    
    if (reasonInput && reasonDisplay) {
        reasonDisplay.textContent = reasonInput.value || 'RAISON DE LA RECHERCHE';
    }
}

function updatePhoto() {
    const photoInput = document.getElementById('photoInput');
    const imageContainer = document.getElementById('imageContainer');
    const questionMark = document.getElementById('questionMark');
    
    if (photoInput && imageContainer) {
        const photoUrl = photoInput.value.trim();
        
        if (photoUrl) {
            const img = document.createElement('img');
            img.src = photoUrl;
            img.alt = 'Photo';
            
            img.onerror = function() {
                imageContainer.innerHTML = '<i class="fas fa-question" id="questionMark">?</i>';
            };
            
            img.onload = function() {
                imageContainer.innerHTML = '';
                imageContainer.appendChild(img);
            };
        } else {
            imageContainer.innerHTML = '<i class="fas fa-question" id="questionMark">?</i>';
        }
    }
}

function updateDescription() {
    const descriptionInput = document.getElementById('descriptionInput');
    const descriptionDisplay = document.getElementById('descriptionDisplay');
    
    if (descriptionInput && descriptionDisplay) {
        descriptionDisplay.textContent = descriptionInput.value || 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.';
    }
}

function updatePanelHeight(height) {
    const wantedPanel = document.getElementById('wantedPanel');
    if (wantedPanel) {
        wantedPanel.style.height = height + 'px';
    }
}

function updatePanelWidth(width) {
    const wantedPanel = document.getElementById('wantedPanel');
    if (wantedPanel) {
        wantedPanel.style.width = width + 'px';
    }
}

function updatePoliceBadge() {
    const policeBadgeCheckbox = document.getElementById('policeBadgeCheckbox');
    const policeBadge = document.getElementById('policeBadge');
    
    if (policeBadgeCheckbox && policeBadge) {
        if (policeBadgeCheckbox.checked) {
            policeBadge.style.display = 'inline';
        } else {
            policeBadge.style.display = 'none';
        }
    }
}

function closeInterface() {
    const el = document.getElementById('wantedInterface');
    if (el) el.style.display = 'none';
    
    try {
        const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'fb_wanted';
        fetch(`https://${resource}/closeInterface`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify({})
        });
    } catch (e) {
        console.error('Failed to close interface:', e);
    }
}

function validateSearch() {
    const postNameInput = document.getElementById('postNameInput');
    const reasonInput = document.getElementById('reasonInput');
    const photoInput = document.getElementById('photoInput');
    const descriptionInput = document.getElementById('descriptionInput');
    const heightSlider = document.getElementById('heightSlider');
    const widthSlider = document.getElementById('widthSlider');
    const policeBadgeCheckbox = document.getElementById('policeBadgeCheckbox');
    
    if (!postNameInput || !postNameInput.value.trim()) {
        return;
    }
    
    const searchData = {
        postName: postNameInput.value.trim(),
        reason: reasonInput ? reasonInput.value.trim() : '',
        photo: photoInput ? photoInput.value.trim() : '',
        description: descriptionInput ? descriptionInput.value.trim() : '',
        height: heightSlider ? parseInt(heightSlider.value) : 400,
        width: widthSlider ? parseInt(widthSlider.value) : 300,
        showBadge: policeBadgeCheckbox ? !!policeBadgeCheckbox.checked : undefined,
        timestamp: new Date().toISOString()
    };
    
    addToHistory(searchData);
    
    try {
        const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'fb_wanted';
        fetch(`https://${resource}/validateSearch`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify(searchData)
        });
    } catch (e) {
        console.error('Failed to validate search:', e);
    }
}

function addToHistory(data) {
    searchHistory.unshift(data);
    if (searchHistory.length > 10) {
        searchHistory = searchHistory.slice(0, 10);
    }
    localStorage.setItem('searchHistory', JSON.stringify(searchHistory));
}

function loadHistory() {
    const saved = localStorage.getItem('searchHistory');
    if (saved) {
        searchHistory = JSON.parse(saved);
    }
}

// NUI Message handler
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch (data.type) {
        case 'showInterface':
            const wantedInterface = document.getElementById('wantedInterface');
            console.log('Showing interface');
            if (wantedInterface) {
                wantedInterface.style.display = 'flex';
                // Rétablir les panneaux pour l'édition
                const editor = document.getElementById('rightPanel');
                const left = document.querySelector('.left__side');
                if (editor) editor.style.display = 'flex';
                if (left) left.style.display = 'flex';
            }
            break;
            
        case 'hideInterface':
            const root = document.getElementById('wantedInterface');
            if (root) root.style.display = 'none';
            break;
            
        case 'updateSearchResults':
            break;
        
        case 'showPoster':
            console.log('showPoster received:', data.payload);
            renderPoster(data.payload);
            break;
    }
});

function renderPoster(payload) {
    try {
        const root = document.getElementById('wantedInterface');
        const editor = document.getElementById('rightPanel');
        const left = document.querySelector('.left__side');
        const poster = document.getElementById('wantedPanel');
        if (!root || !poster) return;
        root.style.display = 'flex';
        root.style.zIndex = '9999';
        if (editor) editor.style.display = 'none';
        if (left) left.style.display = 'none';
        poster.style.display = 'block';
        poster.style.zIndex = '9999';
        
        const postNameDisplay = document.getElementById('postNameDisplay');
        const reasonDisplay = document.getElementById('reasonDisplay');
        const descriptionDisplay = document.getElementById('descriptionDisplay');
        const imageContainer = document.getElementById('imageContainer');
        const badge = document.getElementById('policeBadge');
        
        if (postNameDisplay) postNameDisplay.textContent = payload?.postName || 'Nom du poste';
        if (reasonDisplay) reasonDisplay.textContent = payload?.reason || 'RAISON DE LA RECHERCHE';
        if (descriptionDisplay) descriptionDisplay.textContent = payload?.description || '';
        
        if (imageContainer) {
            const photoUrl = payload?.photo?.trim();
            if (photoUrl) {
                const img = document.createElement('img');
                img.src = photoUrl;
                img.alt = 'Photo';
                img.onerror = function() {
                    imageContainer.innerHTML = '<img id="questionMark" src="default.png" />';
                };
                img.onload = function() {
                    imageContainer.innerHTML = '';
                    imageContainer.appendChild(img);
                };
            } else {
                imageContainer.innerHTML = '<img id="questionMark" src="default.png" />';
            }
        }
        
        if (badge) {
            if (typeof payload?.showBadge === 'boolean') {
                badge.style.display = payload.showBadge ? 'inline' : 'none';
            }
        }
        
        const wantedPanel = document.getElementById('wantedPanel');
        if (wantedPanel) {
            if (payload?.height) wantedPanel.style.height = payload.height + 'px';
            if (payload?.width) wantedPanel.style.width = payload.width + 'px';
        }
    } catch (e) {
        console.error('Erreur d’affichage de l’affiche:', e);
    }
}