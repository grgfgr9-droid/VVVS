let currentMarkerId = null;
let currentLocker = null; // The locker object being interacted with
let lockersData = []; // Store lockers data
let currentMode = 'auto';
let hasMasterKey = false;
let isAddingLocker = false;

window.addEventListener('message', (event) => {
    const data = event.data;
    if (data.action === 'open') {
        currentMarkerId = data.markerId;
        lockersData = data.lockers;
        currentMode = data.mode;
        hasMasterKey = data.hasMasterKey;
        document.getElementById('ui-container').style.display = 'flex';
        renderLockers(lockersData);
    } else if (data.action === 'updateLockers') {
        lockersData = data.lockers;
        renderLockers(lockersData);
    } else if (data.action === 'close') {
        closeUI();
    } else if (data.action === 'incorrectCode') {
        const keypadInput = document.getElementById('keypad-code');
        keypadInput.style.border = '2px solid red';
        setTimeout(() => keypadInput.style.border = 'none', 1000);
        keypadInput.value = '';
    }
});

document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') {
        closeUI();
        fetch(`https://${GetParentResourceName()}/close`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({})
        });
    }
});

function closeUI() {
    document.getElementById('ui-container').style.display = 'none';
    document.getElementById('gestion-container').classList.add('hidden');
    document.getElementById('keypad-container').classList.add('hidden');
    currentLocker = null;
    isAddingLocker = false;
}

function renderLockers(lockers) {
    const frame = document.getElementById('frame');
    frame.innerHTML = '';

    lockers.forEach(locker => {
        const el = document.createElement('div');
        el.className = 'div'; 
        el.style.cursor = 'pointer';

        const iconContainer = document.createElement('div');
        iconContainer.className = 'div-2';
        
        const icon = document.createElement('img');
        icon.className = 'padlock';
        if (locker.claimed) {
            icon.src = 'img/Padlock.png';
        } else {
            icon.src = 'img/add.png'; 
        }
        
        iconContainer.appendChild(icon);

        const nameContainer = document.createElement('div');
        nameContainer.className = 'div-3';

        const name = document.createElement('div');
        name.className = 'text-wrapper';
        name.innerText = locker.claimed ? locker.name : 'Libre';

        nameContainer.appendChild(name);

        const idLabel = document.createElement('div');
        idLabel.innerText = locker.id;
        idLabel.style.position = 'absolute';
        idLabel.style.top = '10px';
        idLabel.style.left = '15px';
        idLabel.style.color = 'white';
        idLabel.style.fontWeight = 'bold';

        el.appendChild(idLabel);
        
        // Edit button for master key holders
        if (locker.claimed && hasMasterKey) {
            const editBtn = document.createElement('div');
            editBtn.innerHTML = '<i class="fas fa-cog"></i>';
            editBtn.style.position = 'absolute';
            editBtn.style.top = '10px';
            editBtn.style.right = '10px';
            editBtn.style.color = 'white';
            editBtn.style.zIndex = '10';
            editBtn.onclick = (e) => {
                e.stopPropagation();
                currentLocker = locker;
                isAddingLocker = false;
                openClaimForm();
            };
            el.appendChild(editBtn);
        }

        el.appendChild(iconContainer);
        el.appendChild(nameContainer);

        el.onclick = () => handleLockerClick(locker);
        frame.appendChild(el);
    });

    // Bouton ajouter si mode key et hasMasterKey
    if (currentMode === 'key' && hasMasterKey) {
        const el = document.createElement('div');
        el.className = 'div'; 
        el.style.cursor = 'pointer';
        el.style.backgroundColor = 'rgba(138, 43, 226, 0.6)'; // Highlight for add (Purple)

        const iconContainer = document.createElement('div');
        iconContainer.className = 'div-2';
        const icon = document.createElement('img');
        icon.className = 'padlock';
        icon.src = 'img/add.png';
        iconContainer.appendChild(icon);

        const nameContainer = document.createElement('div');
        nameContainer.className = 'div-3';
        const name = document.createElement('div');
        name.className = 'text-wrapper';
        name.innerText = 'Ajouter Casier';
        nameContainer.appendChild(name);

        el.appendChild(iconContainer);
        el.appendChild(nameContainer);

        el.onclick = () => {
            isAddingLocker = true;
            openClaimForm(); // Reuse claim form for adding
        };
        frame.appendChild(el);
    }
}

function handleLockerClick(locker) {
    currentLocker = locker;
    isAddingLocker = false;
    
    if (locker.claimed) {
        fetch(`https://${GetParentResourceName()}/hasKeyForMarker`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify({
                markerId: currentMarkerId,
                lockerId: locker.id
            })
        }).then(resp => resp.json()).then(resp => {
            // Always call openLocker, client will handle key check vs keypad
            fetch(`https://${GetParentResourceName()}/openLocker`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                body: JSON.stringify({
                    markerId: currentMarkerId,
                    lockerId: locker.id,
                    lockerCode: locker.code
                })
            });
            
            // If master key, open form for editing (maybe add a small delay or separate UI action?)
            // User wants to modify. Usually this is a separate button or action.
            // But since right click isn't standard in NUI, maybe we add an 'Edit' button in the locker grid or
            // show the form pre-filled when they click?
            // Wait, clicking opens the locker. 
            // If they want to modify, they might need a specific way.
            // Let's check if we can add a context menu or just a button in the UI.
            // For now, let's assume they can modify via a new button I'll add to the UI for admins.
        });
    } else {
        if (currentMode === 'auto') {
            openClaimForm();
        } else {
             openClaimForm();
        }
    }
}

function openClaimForm() {
    const container = document.getElementById('gestion-container');
    container.classList.remove('hidden');
    
    const validerBtn = document.getElementById('valider-btn');
    const editBtn = document.getElementById('edit-btn');
    
    // Si on modifie un casier existant (pas ajout, et locker sélectionné)
    if (!isAddingLocker && currentLocker && currentLocker.claimed) {
        document.getElementById('nom').value = currentLocker.name || '';
        document.getElementById('code').value = currentLocker.code || '';
        document.getElementById('note').value = currentLocker.note || '';
        
        // Show edit button or just use validate button?
        // Let's use validate button for simplicity but change text maybe?
        // Or if user wants to just modify, we can reuse the same button.
        // User asked "can modify".
        // Let's keep it simple: the same validate button submits changes.
        
        // However, if we want to be explicit, we can change the text.
        // But the HTML is static text.
    } else {
        document.getElementById('nom').value = '';
        document.getElementById('code').value = '';
        document.getElementById('note').value = '';
    }

    // Ensure click handler is attached (or re-attached)
    if (validerBtn) validerBtn.onclick = submitClaim;
    if (editBtn) editBtn.onclick = submitClaim; // If we use it

    const createKeyBtnText = document.getElementById('create-key-button');
    if (createKeyBtnText) {
        const createKeyBtn = createKeyBtnText.parentElement;
        createKeyBtn.style.cursor = 'pointer';
        
        // Show create key button only if we have master key and locker is claimed
        if (hasMasterKey && currentLocker && currentLocker.claimed) {
            createKeyBtn.style.display = 'flex'; // Hide/Show the wrapper
            createKeyBtn.onclick = createKey;
        } else {
            createKeyBtn.style.display = 'none';
        }
    }
}

function createKey() {
    if (!currentLocker || !currentLocker.claimed) return;

    fetch(`https://${GetParentResourceName()}/createKey`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({
            markerId: currentMarkerId,
            lockerId: currentLocker.id
        })
    }).then(() => {
        // Optional: close UI or show feedback
    });
}

function submitClaim() {
    const name = document.getElementById('nom').value;
    const code = document.getElementById('code').value;
    const note = document.getElementById('note').value;

    if (!name) return;

    // Code required unless mode is key AND we have master key
    // The user said: "when we create a multichest with master key AND we have the master key AND creating a locker"
    // So if currentMode == 'key' and hasMasterKey, code is optional.
    const isCodeOptional = (currentMode === 'key' && hasMasterKey);

    if (!isCodeOptional && (!code || code.length < 1)) {
        return;
    }

    if (isAddingLocker) {
        // Generate new ID
        let newId = 1;
        if (lockersData.length > 0) {
            newId = Math.max(...lockersData.map(l => l.id)) + 1;
        }

        const newLocker = {
            id: newId,
            claimed: true,
            name: name,
            code: code,
            note: note
        };

        fetch(`https://${GetParentResourceName()}/addLocker`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify({
                markerId: currentMarkerId,
                locker: newLocker
            })
        }).then(() => {
            document.getElementById('gestion-container').classList.add('hidden');
            isAddingLocker = false;
        });

    } else if (hasMasterKey && currentLocker.claimed) {
        // Edit existing locker with master key
        fetch(`https://${GetParentResourceName()}/editLocker`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify({
                markerId: currentMarkerId,
                lockerId: currentLocker.id,
                name: name,
                code: code,
                note: note
            })
        }).then(() => {
            document.getElementById('gestion-container').classList.add('hidden');
        });
    } else {
        // Normal claim (initial claim for empty locker)
        fetch(`https://${GetParentResourceName()}/claimLocker`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json; charset=UTF-8' },
            body: JSON.stringify({
                markerId: currentMarkerId,
                lockerId: currentLocker.id,
                name: name,
                code: code,
                note: note
            })
        }).then(() => {
            document.getElementById('gestion-container').classList.add('hidden');
        });
    }
}

function openKeypad() {
    const container = document.getElementById('keypad-container');
    container.classList.remove('hidden');
    document.getElementById('keypad-code').value = '';
}

// Keypad functions
window.enterKey = function(key) {
    const input = document.getElementById('keypad-code');
    if (input.value.length < 4) {
        input.value += key;
    }
}

window.clearKey = function() {
    document.getElementById('keypad-code').value = '';
}

window.submitKey = function() {
    const code = document.getElementById('keypad-code').value;
    
    // We should use `submitKeyPad` callback which expects:
    // enteredCode, lockerCode, markerId, lockerId
    
    fetch(`https://${GetParentResourceName()}/submitKeyPad`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({
            markerId: currentMarkerId,
            lockerId: currentLocker.id,
            lockerCode: currentLocker.code,
            enteredCode: code
        })
    }).then(resp => resp.json()).then(resp => {
        if (resp.success) {
            document.getElementById('keypad-container').classList.add('hidden');
            closeUI();
        } else {
            // Error handled by message listener 'incorrectCode' or we can do it here
        }
    });
}
