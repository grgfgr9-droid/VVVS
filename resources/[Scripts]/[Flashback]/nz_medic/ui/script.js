document.addEventListener("DOMContentLoaded", function () {
  const humanButton = document.getElementById("humanButton");
  const skeletonButton = document.getElementById("skeletonButton");
  const skeletonImage = document.getElementById("skeletonImage");
  const generalInfo = document.querySelector('.general-info');
  const medicUI = document.querySelector('.medic-layout');
  const playerInfoDiv = document.querySelector('.player-info');
  const skeletonSvg = document.querySelector('#skeletonImageElement svg');
  
  let currentModel = 'skeleton';  
  let currentPlayerData = null;
  
  medicUI.style.display = "none";
  
  document.addEventListener("keydown", function(event) {
    if (event.key === "Backspace" || event.key === "Escape") {
      closeUI();
    }
  });

  function closeUI() {
    fetch(`https://${GetParentResourceName()}/closeUI`, {
      method: 'POST',
      body: JSON.stringify({})
    });
    medicUI.style.display = "none"; 
  }

  function updateModel(newModel) {
    if (newModel !== currentModel) {
      fetch(`https://${GetParentResourceName()}/setPedModel`, {
        method: 'POST',
        body: JSON.stringify({ model: newModel })
      });
      currentModel = newModel;
      
      updateSkeletonColor(newModel);
    }
  }

  function updateSkeletonColor(model) {
    if (skeletonSvg) {
      const paths = skeletonSvg.querySelectorAll('path, circle, rect, line, polygon, polyline');
      
      if (model === 'human') {

        paths.forEach(path => {
          path.style.fill = '#00000000';
          path.style.stroke = '#00000000';
        });
      } else {
        
        paths.forEach(path => {
          path.style.fill = '';
          path.style.stroke = '';
        });
      }
    }
  }

  humanButton.addEventListener("click", function() {
    updateModel("human");
    skeletonImage.style.display = "block";
    setActiveButton(humanButton, skeletonButton);
    generalInfo.style.display = "flex";
  });

  skeletonButton.addEventListener("click", function() {
    updateModel("skeleton");
    skeletonImage.style.display = "block";
    setActiveButton(skeletonButton, humanButton);
    generalInfo.style.display = "flex";
  });

  function setActiveButton(activeButton, inactiveButton) {
    activeButton.classList.add("active");
    inactiveButton.classList.remove("active");
  }

  function addHealingClickEvents() {
    const bodyParts = [
      { selector: '.head', name: 'head', displayName: 'Tête' },
      { selector: '.torso', name: 'thorax', displayName: 'Thorax' },
      { selector: '.abdomen', name: 'abdomen', displayName: 'Abdomen' },
      { selector: '.left-arm', name: 'left_arm', displayName: 'Bras gauche' },
      { selector: '.right-arm', name: 'right_arm', displayName: 'Bras droit' },
      { selector: '.left-leg', name: 'left_leg', displayName: 'Jambe gauche' },
      { selector: '.right-leg', name: 'right_leg', displayName: 'Jambe droite' }
    ];

    bodyParts.forEach(part => {
      const element = document.querySelector(part.selector);
      if (element) {
        element.style.cursor = 'pointer';
        element.title = `Cliquer pour soigner: ${part.displayName}`;
        
        element.addEventListener('click', function() {
          healBodyPart(part.name, part.displayName);
        });

        element.addEventListener('mouseenter', function() {
          element.style.opacity = '0.8';
        });

        element.addEventListener('mouseleave', function() {
          element.style.opacity = '1';
        });
      }
    });
  }

  // Ajout: mapping correct DOM pour chaque partie (thorax -> .torso)
  function selectorForBodyPart(bodyPart) {
    switch (bodyPart) {
      case 'thorax': return '.torso';
      case 'head': return '.head';
      case 'abdomen': return '.abdomen';
      case 'left_arm': return '.left-arm';
      case 'right_arm': return '.right-arm';
      case 'left_leg': return '.left-leg';
      case 'right_leg': return '.right-leg';
      default: return `.${bodyPart.replace('_','-')}`;
    }
  }

  function healBodyPart(bodyPart, displayName) {
    console.log(`Soignant ${displayName}...`);
    
    fetch(`https://${GetParentResourceName()}/healBodyPart`, {
      method: 'POST',
      body: JSON.stringify({ bodyPart: bodyPart })
    });

    if (currentPlayerData && currentPlayerData.injuries[bodyPart] !== undefined) {
      const selector = selectorForBodyPart(bodyPart);
      const element = document.querySelector(selector);
      
      if (element) {
        element.style.transform = 'scale(1.05)';
        element.style.transition = 'transform 0.2s ease';
        
        setTimeout(() => {
          element.style.transform = 'scale(1)';
        }, 200);
      }
      
      currentPlayerData.injuries[bodyPart] = Math.min(100, currentPlayerData.injuries[bodyPart] + 20);
      updateProgress(element, currentPlayerData.injuries[bodyPart], 100);
    }
  }
  
window.addEventListener('message', function(event) {
  const data = event.data;
  
  switch(data.action) {
    case "hideSkeleton":
      skeletonImage.style.display = "none";
      break;
      
    case "showSkeleton":
      skeletonImage.style.display = "block";
      break;
      
    case "showUI":
      medicUI.style.display = "flex";
      addHealingClickEvents();
      
      updateModel("skeleton");
      skeletonImage.style.display = "block";
      setActiveButton(skeletonButton, humanButton);
      generalInfo.style.display = "flex";
      
      updateSkeletonColor(currentModel);
      break;
      
    case "hideUI":
      medicUI.style.display = "none";
      break;
      
    case "updateInjuries":
      updateInjuries(data.injuries);
      break;
      
    case "updateUI":
      updateNeeds(data.needs);
      break;
      
    case "updatePlayerInfo":
      updatePlayerInfo(data.playerInfo);
      break;
  }
});

  function updateInjuries(injuries) {
    currentPlayerData = currentPlayerData || {};
    currentPlayerData.injuries = injuries;

    updateProgress(document.querySelector('.head'), injuries.head, 100);
    updateProgress(document.querySelector('.torso'), injuries.thorax, 100);
    updateProgress(document.querySelector('.abdomen'), injuries.abdomen, 100);
    updateProgress(document.querySelector('.left-arm'), injuries.left_arm, 100);
    updateProgress(document.querySelector('.right-arm'), injuries.right_arm, 100);
    updateProgress(document.querySelector('.left-leg'), injuries.left_leg, 100);
    updateProgress(document.querySelector('.right-leg'), injuries.right_leg, 100);

    const tempElement = document.querySelector('.info.temperature .value');
    if (tempElement) {
      tempElement.innerText = `${injuries.temperature.toFixed(1)}°C`;
      
      if (injuries.temperature < 36) {
        tempElement.style.color = '#3498db'; 
      } else if (injuries.temperature > 38) {
        tempElement.style.color = '#e74c3c';
      } else {
        tempElement.style.color = '#2ecc71'; 
      }
    }
  }

  function updateNeeds(needs) {
    currentPlayerData = currentPlayerData || {};
    currentPlayerData.needs = needs;

    const healthElement = document.querySelector('.info.health .value');
    if (healthElement) {
      healthElement.innerText = needs.health;
      healthElement.style.color = getHealthColor(needs.health);
    }

    const healthMax = document.querySelector('.info.health .max');
    if (healthMax) healthMax.innerText = '/100';

    const foodElement = document.querySelector('.info.food .value');
    if (foodElement) {
      foodElement.innerText = needs.hunger;
      foodElement.style.color = getHealthColor(needs.hunger);
    }

    const foodMax = document.querySelector('.info.food .max');
    if (foodMax) foodMax.innerText = '/100';

    const hydrationElement = document.querySelector('.info.hydration .value');
    if (hydrationElement) {
      hydrationElement.innerText = needs.thirst;
      hydrationElement.style.color = getHealthColor(needs.thirst);
    }

    const hydrationMax = document.querySelector('.info.hydration .max');
    if (hydrationMax) hydrationMax.innerText = '/100';

    const tempElement = document.querySelector('.info.temperature .value');
    if (tempElement) {
      tempElement.innerText = `${needs.temperature.toFixed(1)}°C`;
    }
  }

  function updatePlayerInfo(playerInfo) {
    if (!playerInfoDiv) return;
    
    const examType = playerInfo.isSelfExam ? "Auto-examen médical" : "Examen du patient";
    const nameLabel = playerInfo.isSelfExam ? "Votre nom" : "Nom du patient";
    
    playerInfoDiv.innerHTML = `
      <div class="player-details">
        <h3>${examType}</h3>
        <p><strong>${nameLabel}:</strong> ${playerInfo.name}</p>
        <p><strong>ID:</strong> ${playerInfo.id}</p>
        <p><strong>Métier:</strong> ${playerInfo.job}</p>
        ${playerInfo.isSelfExam ? '<p class="self-exam-note">💡 Vous effectuez un auto-diagnostic</p>' : ''}
      </div>
    `;
  }

  function getHealthColor(value) {
    if (value <= 25) return '#e74c3c';
    if (value <= 50) return '#f39c12';
    if (value <= 75) return '#f1c40f'; 
    return '#2ecc71'; 
  }

  function updateProgress(part, value, max) {
    if (!part) return;
    
    const progressBar = part.querySelector('.progress-bar');
    const progressText = part.querySelector('.progress-text');
    
    if (!progressBar || !progressText) return;
    
    const percentage = Math.max(0, Math.min(100, (value / max) * 100));
    progressBar.style.width = `${percentage}%`;
    progressText.textContent = `${Math.round(value)}/${max}`;
    
    progressBar.style.transition = 'width 0.5s ease-in-out, background-color 0.3s ease';
    
    if (value <= 10) {
      progressBar.classList.remove('orange', 'green');
      progressBar.classList.add('red');
      progressBar.style.backgroundColor = '#e74c3c';  
    } else if (value <= 29) {
      progressBar.classList.remove('red', 'green');
      progressBar.classList.add('orange');
      progressBar.style.backgroundColor = '#f39c12'; 
    } else if (value >= 30) {
      progressBar.classList.remove('red', 'orange');
      progressBar.classList.add('green');
      progressBar.style.backgroundColor = '#2ecc71'; 
    }

    if (value <= 10) {
      progressBar.style.animation = 'pulse 1s infinite';
    } else {
      progressBar.style.animation = 'none';
    }
  }

  function initializeProgressBars() {
    const bodyParts = ['.head', '.left-arm', '.right-arm', '.torso', '.abdomen', '.left-leg', '.right-leg'];
    
    bodyParts.forEach(part => {
      updateProgress(document.querySelector(part), 100, 100);
    });
  }

  const style = document.createElement('style');
  style.textContent = `
    @keyframes pulse {
      0% { opacity: 1; }
      50% { opacity: 0.6; }
      100% { opacity: 1; }
    }
    
    .player-details {
      background: rgba(0,0,0,0.8);
      padding: 15px;
      border-radius: 8px;
      margin: 10px 0;
      color: white;
    }
    
    .player-details h3 {
      margin: 0 0 10px 0;
      color: #3498db;
    }
    
    .player-details p {
      margin: 5px 0;
      font-size: 14px;
    }
    
    .self-exam-note {
      background: rgba(52, 152, 219, 0.2);
      padding: 8px;
      border-radius: 4px;
      border-left: 3px solid #3498db;
      margin-top: 10px !important;
      font-style: italic;
    }
    
    /* Transition douce pour le changement de couleur du SVG */
    #skeletonImageElement svg path,
    #skeletonImageElement svg circle,
    #skeletonImageElement svg rect,
    #skeletonImageElement svg line,
    #skeletonImageElement svg polygon,
    #skeletonImageElement svg polyline {
      transition: fill 0.3s ease, stroke 0.3s ease;
    }
  `;
  document.head.appendChild(style);

  initializeProgressBars();
});