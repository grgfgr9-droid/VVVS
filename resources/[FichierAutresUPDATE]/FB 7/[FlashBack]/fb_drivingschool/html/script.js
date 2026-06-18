let questions = [
  { q: "Limite de vitesse en ville (agglomération) ?", options: ["30 km/h", "50 km/h", "80 km/h"], correct: 2 },
  { q: "Au feu rouge, que devez-vous faire ?", options: ["Ralentir", "S'arrêter", "Doubler"], correct: 1 },
  { q: "Téléphone au volant ?", options: ["Autorisé avec kit mains libres", "Toujours interdit", "Autorisé si à l'arrêt au feu"], correct: 0 },
  { q: "Priorité à droite signifie ?", options: ["Je suis prioritaire", "Je cède le passage à droite", "Personne n'est prioritaire"], correct: 1 },
  { q: "Port de la ceinture ?", options: ["Recommandé", "Obligatoire", "Inutile en ville"], correct: 1 },
  { q: "Interdistance sur route sèche à 90 km/h ?", options: ["1 seconde", "2 secondes", "3 secondes"], correct: 1 },
  { q: "Dépassement par la droite ?", options: ["Toujours interdit", "Autorisé sur autoroute", "Autorisé en ville"], correct: 0 },
  { q: "Allumage des feux la nuit ?", options: ["Position", "Croisement", "Brouillard avant uniquement"], correct: 1 },
  { q: "Alcool: taux légal maximal ?", options: ["0,2 g/L", "0,5 g/L", "0,8 g/L"], correct: 1 },
  { q: "Approche d'un passage piéton avec piéton engagé ?", options: ["Je continue", "Je klaxonne", "Je m'arrête"], correct: 2 }
];

let current = 0;
let score = 0;
let selected = null;     // index sélectionné pour la question courante
let validated = false;   // état: réponse validée

window.addEventListener("message", (event) => {
  const data = event.data;

  if(data.action === "openQuiz") {
    document.getElementById("quiz").classList.remove("hidden");
    loadQuestion();
  }
});

function loadQuestion() {
  const q = questions[current];
  document.getElementById("question").innerText = q.q;
  const answersDiv = document.getElementById("answers");
  answersDiv.innerHTML = "";

  // État initial
  selected = null;
  validated = false;

  // Mise à jour de la progression
  document.getElementById("progressText").innerText = `Question ${current + 1}/${questions.length}`;
  const progressPercent = (current / questions.length) * 100;
  document.getElementById("progressFill").style.width = `${progressPercent}%`;

  // Bouton suivant -> en phase de sélection, c'est "Valider"
  const nextBtn = document.getElementById('nextBtn');
  if (nextBtn) nextBtn.innerText = 'Valider';

  q.options.forEach((opt, i) => {
    const btn = document.createElement("button");
    btn.className = 'answer-btn';
    btn.innerHTML = opt;
    btn.addEventListener('click', () => selectAnswer(i));
    answersDiv.appendChild(btn);
  });
}

function selectAnswer(i) {
  if (validated) return; // impossible de changer après validation
  selected = i;
  const buttons = document.querySelectorAll('#answers .answer-btn');
  buttons.forEach((b, idx) => {
    if (idx === i) {
      b.classList.add('selected');
    } else {
      b.classList.remove('selected');
    }
  });
}

function validateOrNext() {
  const q = questions[current];
  const nextBtn = document.getElementById('nextBtn');
  const buttons = document.querySelectorAll('#answers .answer-btn');

  if (!validated) {
    if (selected === null) return; // rien à faire si aucune réponse

    // Coloration après validation
    buttons.forEach((b, idx) => {
      b.disabled = true;
      b.classList.remove('selected');
      if (idx === selected) {
        if (idx === q.correct) {
          b.classList.add('correct');
          score++;
        } else {
          b.classList.add('incorrect');
        }
      }
    });
    validated = true;
    if (nextBtn) nextBtn.innerText = 'Suivant';
  } else {
    // Aller à la question suivante
    current++;
    const progressPercent = (current / questions.length) * 100;
    document.getElementById("progressFill").style.width = `${progressPercent}%`;
    if (current < questions.length) {
      loadQuestion();
    } else {
      finishQuiz();
    }
  }
}

function finishQuiz() {
  document.getElementById("quiz").classList.add("hidden");
  let passed = score >= 1; // besoin d'au moins 1 bonne réponse
  fetch(`https://${GetParentResourceName()}/quizResult`, {
    method: "POST",
    headers: { "Content-Type": "application/json; charset=UTF-8" },
    body: JSON.stringify({ passed })
  });
  current = 0;
  score = 0;
}

function closeQuiz() {
  document.getElementById("quiz").classList.add("hidden");
  fetch(`https://${GetParentResourceName()}/closeQuiz`, {
    method: "POST",
    headers: { "Content-Type": "application/json; charset=UTF-8" },
    body: JSON.stringify({})
  });
  current = 0;
  score = 0;
}

// Gestion des événements
document.addEventListener('DOMContentLoaded', function() {
  // Bouton de fermeture
  const closeBtn = document.getElementById('closeQuiz');
  if (closeBtn) {
    closeBtn.addEventListener('click', closeQuiz);
  }
  
  // Bouton suivant/valider
  const nextBtn = document.getElementById('nextBtn');
  if (nextBtn) {
    nextBtn.addEventListener('click', validateOrNext);
  }

  // Touche Echap
  document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' && !document.getElementById("quiz").classList.contains("hidden")) {
      closeQuiz();
    }
  });
});
