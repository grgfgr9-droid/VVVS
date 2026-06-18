let currentSampleType = '';
let selectedItems = [];
let samples = {
    blood: [],
    shell: [],
    bullet: []
};
let analysisTime = {
    blood: 60000,    
    shell: 30000,    
    bullet: 45000    
};
let completedAnalyses = [];

function init() {
    document.getElementById('analysisDate').textContent = new Date().toLocaleString('fr-FR');
    updateStats();
    updateDisplayedTimes();
}

function updateDisplayedTimes() {
    const bloodTimeElement = document.querySelector('.sample-section:nth-child(3) .sample-time');
    const shellTimeElement = document.querySelector('.sample-section:nth-child(1) .sample-time');
    const bulletTimeElement = document.querySelector('.sample-section:nth-child(2) .sample-time');
    
    if (bloodTimeElement) {
        bloodTimeElement.textContent = `${Math.round(analysisTime.blood / 1000)}s`;
    }
    if (shellTimeElement) {
        shellTimeElement.textContent = `${Math.round(analysisTime.shell / 1000)}s`;
    }
    if (bulletTimeElement) {
        bulletTimeElement.textContent = `${Math.round(analysisTime.bullet / 1000)}s`;
    }
}

function showDocument(data) {
    if (data) {
        document.getElementById('annalyse-title').textContent = data.annalyse_title || 'Rapport d\'Analyse de Douille';

        document.getElementById('diameter-txt').textContent = data.diameter_txt || 'Mesure de diamètre:';
        document.getElementById('diameter').textContent = data.diameter || 'Non identifié';

        document.getElementById('depth-txt').textContent = data.depth_txt || 'Profondeur de marquage:';
        document.getElementById('depth').textContent = data.depth || 'Non identifié';

        document.getElementById('material-txt').textContent = data.material_txt || 'Matériau:';
        document.getElementById('material').textContent = data.material || 'Non identifié';

        document.getElementById('serialNumber-txt').textContent = data.serialNumber_txt || 'Numéro de série retourné:';
        document.getElementById('serialNumber').textContent = data.serialNumber || 'Non identifié';

        document.getElementById('analysisDate-txt').textContent = data.analysisDate_txt || 'Date d\'analyse:';
        document.getElementById('analysisDate').textContent = data.analysisDate || 'Non identifié';

        document.getElementById('weaponType-txt').textContent = data.weaponType_txt || 'Arme identifiée:';
        document.getElementById('weaponType').textContent = data.weaponType || 'Non identifiée'; 
    }
    document.getElementById('documentContainer').style.display = 'block';
}

function hideDocument() {
    document.getElementById('documentContainer').style.display = 'none'; 
    sendNUIMessage('hideDocument');
}

function showApp() {
    document.getElementById('mainInterface').style.display = 'block';
}

function closeApp() {
    document.getElementById('mainInterface').style.display = 'none';
    sendNUIMessage('closeApp');
}

function addSample(type) {
    if (samples[type].length >= 10) return;
    
    currentSampleType = type;
    sendNUIMessage('getItems', { type: type });
}

function showItemSelection(items, type) {
    selectedItems = [];
    const overlay = document.getElementById('overlay');
    const itemList = document.getElementById('itemList');
    const title = document.getElementById('overlayTitle');
    
    const typeNames = {
        blood: 'échantillons de sang',
        shell: 'douilles',
        bullet: 'balles'
    };
    
    title.textContent = `Sélectionner les ${typeNames[type]}`;
    itemList.innerHTML = '';
    
    items.forEach((item, index) => {
        const row = document.createElement('div');
        row.className = 'item-row';
        row.onclick = () => toggleItemSelection(index, row);
        
        row.innerHTML = `
            <input type="checkbox" class="item-checkbox" />
            <div class="item-info">
                <div class="item-name">${item.label}</div>
                <div class="item-details">
                    ${item.metadata ? `Série: ${item.metadata.weaponId || 'N/A'} | Date: ${item.metadata.date || 'N/A'}` : 'Aucune métadonnée'}
                </div>
            </div>
        `;
        
        itemList.appendChild(row);
    });
    
    overlay.style.display = 'flex';
}

function toggleItemSelection(index, row) {
    const checkbox = row.querySelector('.item-checkbox');
    
    if (selectedItems.includes(index)) {
        selectedItems = selectedItems.filter(i => i !== index);
        row.classList.remove('selected');
        checkbox.checked = false;
    } else {
        selectedItems.push(index);
        row.classList.add('selected');
        checkbox.checked = true;
    }
}

function confirmSelection() {
    if (selectedItems.length === 0) return;
    
    sendNUIMessage('confirmItemSelection', {
        type: currentSampleType,
        selectedItems: selectedItems
    });
    
    cancelSelection();
}

function cancelSelection() {
    document.getElementById('overlay').style.display = 'none';
    selectedItems = [];
    currentSampleType = '';
}

function addSampleToGrid(type, sampleData) {
    const sample = {
        id: Date.now(),
        data: sampleData,
        startTime: Date.now(),
        status: 'analyzing'
    };
    
    samples[type].push(sample);
    updateSampleDisplay(type);
    updateStats();
    startAnalysis(type, sample);
}

function updateSampleDisplay(type) {
    const content = document.getElementById(type + 'Content');
    const count = document.getElementById(type + 'Count');
    const addBtn = document.getElementById('add' + type.charAt(0).toUpperCase() + type.slice(1) + 'Btn');
    
    count.textContent = samples[type].length;
    addBtn.disabled = samples[type].length >= 10;
    
    if (samples[type].length === 0) {
        content.innerHTML = '<div>Aucun échantillon en attente</div>';
    } else {
        content.innerHTML = '';
        samples[type].forEach((sample, index) => {
            const slot = document.createElement('div');
            slot.className = `sample-slot ${sample.status}`;
            slot.onclick = () => removeSample(type, sample.id);
            
            let text = '';
            switch(sample.status) {
                case 'analyzing':
                    text = 'Analyse...';
                    break;
                case 'completed':
                    text = 'Terminé';
                    break;
                default:
                    text = 'En attente';
            }
            
            slot.textContent = text;
            content.appendChild(slot);
        });
    }
}

function startAnalysis(type, sample) {
    const duration = analysisTime[type];
    
    setTimeout(() => {
        sample.status = 'completed';
        updateSampleDisplay(type);
        
        completedAnalyses.push({
            type: type,
            data: sample.data,
            completedAt: Date.now()
        });
        
        updateStats();
    }, duration);
}

function removeSample(type, sampleId) {
    const sampleToRemove = samples[type].find(s => s.id === sampleId);
    
    if (sampleToRemove && sampleToRemove.status === 'completed') {
        const analysisIndex = completedAnalyses.findIndex(
            analysis => analysis.data === sampleToRemove.data
        );
        
        if (analysisIndex !== -1) {
            const analysis = completedAnalyses[analysisIndex]; 
            if (analysis.type === 'blood') {
                data = analysis; 
            } else {
                data = {
                    diameter: analysis.type === 'shell' ? '9.00 mm' : 'N/A',
                    depth: analysis.type === 'shell' ? '1.2 mm' : 'N/A',
                    material: 'Acier inoxydable',
                    serialNumber: analysis.data.weaponId || 'Non identifié',
                    weaponType: getWeaponType(analysis.data.weaponId),
                    registered: analysis.data.registered || false
                };
            }
            
            sendNUIMessage('analysisResultCallback', {
                type: analysis.type,
                result: data
            });
            
            completedAnalyses.splice(analysisIndex, 1);
        }
    }
    
    samples[type] = samples[type].filter(s => s.id !== sampleId);
    updateSampleDisplay(type);
    updateStats();
}

function updateStats() {
    let ongoingCount = 0;
    let readyCount = completedAnalyses.length;
    
    Object.values(samples).forEach(typesamples => {
        ongoingCount += typesamples.filter(s => s.status === 'analyzing').length;
    });
    
    document.getElementById('ongoingCount').textContent = ongoingCount;
    document.getElementById('readyCount').textContent = readyCount;
    document.getElementById('retrieveCount').textContent = readyCount;
}

function retrieveResults() {
    if (completedAnalyses.length === 0) return;
    
    while (completedAnalyses.length > 0) {
        const analysis = completedAnalyses[0];
        
        let data;
        
        if (analysis.type === 'blood') {
            data = analysis; 
        } else {
            data = {
                diameter: analysis.type === 'shell' ? '9.00 mm' : 'N/A',
                depth: analysis.type === 'shell' ? '1.2 mm' : 'N/A',
                material: 'Acier inoxydable',
                serialNumber: analysis.data.weaponId || 'Non identifié',
                weaponType: getWeaponType(analysis.data.weaponId),
                registered: analysis.data.registered || false
            };
        }
        
        completedAnalyses.shift();
        
        sendNUIMessage('analysisResultCallback', {
            type: analysis.type,
            result: data
        });
    }
    
    Object.keys(samples).forEach(type => {
        samples[type] = samples[type].filter(sample => sample.status !== 'completed');
        updateSampleDisplay(type);
    });
    
    updateStats();
}

function clearAll() {
    samples = { blood: [], shell: [], bullet: [] };
    completedAnalyses = [];
    
    updateSampleDisplay('blood');
    updateSampleDisplay('shell');
    updateSampleDisplay('bullet');
    updateStats();
}

function getWeaponType(weaponId) {
    if (!weaponId) return 'Non identifiée';
    
    const weaponTypes = {
        'WEAPON_PISTOL': 'Pistolet',
        'WEAPON_SMG': 'Mitraillette',
        'WEAPON_ASSAULTRIFLE': 'Fusil d\'assaut',
        'WEAPON_SNIPER': 'Fusil de précision'
    };
    
    return weaponTypes[weaponId] || 'Arme inconnue';
}

function updateanalysisTime(config) {
    analysisTime = { ...analysisTime, ...config };
    updateDisplayedTimes();
}

function sendNUIMessage(action, data = {}) {
    const resourceName = window.GetParentResourceName ? window.GetParentResourceName() : 'nz_scientifique';
    fetch(`https://${resourceName}/${action}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8'
        },
        body: JSON.stringify(data)
    }).catch(error => {
        // Suppressed error logging
    });
}

window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'showDocument':
            showDocument(data.data);
            break;
        case 'hideDocument':
            hideDocument();
            break;
        case 'showApp':
            showApp();
            break;
        case 'closeApp':
            closeApp();
            break;
        case 'showItemSelection':
            showItemSelection(data.items, data.type);
            break;
        case 'addSample':
            addSampleToGrid(data.type, data.data);
            break;
        case 'updateConfig':
            updateanalysisTime(data.config);
            break;
    }
});

document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        if (document.getElementById('overlay').style.display === 'flex') {
            cancelSelection();
        } else if (document.getElementById('documentContainer').style.display === 'block') {
            hideDocument();
        } else if (document.getElementById('mainInterface').style.display === 'block') {
            closeApp();
        }
    }
});

init();