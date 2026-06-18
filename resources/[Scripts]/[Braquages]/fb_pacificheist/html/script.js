const hexChars = '0123456789ABCDEF';
let gameActive = false;
let currentSequence = [];
let currentStep = 0;
let timerInterval;
let timeLeft = 0;
let requiredSteps = 4; // Length of sequence

console.log("Hack UI Script Loaded");

window.addEventListener('message', function(event) {
    console.log("NUI Message received:", JSON.stringify(event.data));
    if (event.data.type === "open") {
        document.getElementById('game-container').style.display = 'flex';
        startGame(event.data.difficulty || 'medium');
    }
});

function generateRandomHex() {
    return hexChars[Math.floor(Math.random() * 16)] + hexChars[Math.floor(Math.random() * 16)];
}

function startGame(difficulty) {
    gameActive = true;
    currentStep = 0;
    currentSequence = [];
    
    // Config based on difficulty
    let time = 30;
    let sequenceLength = 4;
    
    if (difficulty === 'easy') {
        time = 45;
        sequenceLength = 3;
    } else if (difficulty === 'hard') {
        time = 20;
        sequenceLength = 5;
    }
    
    requiredSteps = sequenceLength;
    timeLeft = time;
    
    // Generate Sequence
    let htmlSequence = '';
    for(let i=0; i<sequenceLength; i++) {
        let code = generateRandomHex();
        currentSequence.push(code);
        htmlSequence += `<span class="seq-item" id="seq-${i}">${code}</span> `;
    }
    document.getElementById('target-code').innerHTML = htmlSequence;
    
    // Update Progress UI
    const stepsContainer = document.querySelector('.progress-steps');
    stepsContainer.innerHTML = '';
    for(let i=0; i<sequenceLength; i++) {
        let div = document.createElement('div');
        div.className = 'step';
        div.id = `step-indicator-${i}`;
        stepsContainer.appendChild(div);
    }

    generateGrid();
    startTimer();
    updateStatus("SEQUENCE REQUIRED", false);
}

function generateGrid() {
    const grid = document.getElementById('hack-grid');
    grid.innerHTML = '';
    
    let gridItems = [...currentSequence];
    // Fill the rest of the 36 slots (6x6) with random hex
    while(gridItems.length < 36) {
        gridItems.push(generateRandomHex());
    }
    
    // Shuffle
    gridItems.sort(() => Math.random() - 0.5);
    
    gridItems.forEach(code => {
        let div = document.createElement('div');
        div.className = 'grid-item';
        div.innerText = code;
        div.onclick = () => handleGridClick(code, div);
        grid.appendChild(div);
    });
}

function handleGridClick(code, element) {
    if (!gameActive) return;

    const targetCode = currentSequence[currentStep];
    
    if (code === targetCode) {
        // Correct click
        element.style.background = '#00ff00';
        element.style.color = '#000';
        element.style.pointerEvents = 'none'; // Prevent double clicking
        
        // Highlight sequence in top bar
        document.getElementById(`seq-${currentStep}`).style.color = '#00ff00';
        document.getElementById(`step-indicator-${currentStep}`).classList.add('active');
        
        currentStep++;
        
        if (currentStep >= requiredSteps) {
            endGame(true);
        }
    } else {
        // Wrong click
        element.style.background = '#ff0000';
        updateStatus("ERROR: INVALID SEQUENCE", true);
        setTimeout(() => endGame(false), 500);
    }
}

function startTimer() {
    clearInterval(timerInterval);
    const timerDisplay = document.querySelector('.timer');
    
    timerInterval = setInterval(() => {
        timeLeft--;
        let seconds = timeLeft < 10 ? `0${timeLeft}` : timeLeft;
        timerDisplay.innerText = `00:${seconds}`;
        
        if (timeLeft <= 5) {
            timerDisplay.style.color = '#ff0000';
        } else {
            timerDisplay.style.color = '#00ff00';
        }
        
        if (timeLeft <= 0) {
            endGame(false);
        }
    }, 1000);
}

function updateStatus(msg, isError) {
    const el = document.getElementById('status-message');
    el.innerText = msg;
    el.style.color = isError ? '#ff0000' : '#00ff00';
}

function endGame(success) {
    gameActive = false;
    clearInterval(timerInterval);
    
    if (success) {
        updateStatus("ACCESS GRANTED", false);
    } else {
        updateStatus("ACCESS DENIED", true);
    }
    
    setTimeout(() => {
        document.getElementById('game-container').style.display = 'none';
        
        // Get resource name safely
        const resourceName = window.GetParentResourceName ? window.GetParentResourceName() : 'fb_pacificheist';
        
        fetch(`https://${resourceName}/hackResult`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({
                success: success
            })
        }).catch(err => console.error("Fetch error:", err));
    }, 1500);
}
