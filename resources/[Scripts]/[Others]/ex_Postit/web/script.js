const colors = ["#ffeb3b", "#ff9f43", "#74b9ff", "#55efc4", "#fd79a8"];
let currentColorIndex = 0;

// Change la couleur du post-it
function changePostItColor() {
    currentColorIndex = (currentColorIndex + 1) % colors.length;
    document.getElementById('postit').style.backgroundColor = colors[currentColorIndex];
}

// Ferme le post-it avec la touche Échap
document.addEventListener('keydown', function(event) {
    if (event.key === "Escape") {
        closePostit();
    }
});

// Fonction pour fermer le post-it et sauvegarder le texte
function closePostit() {
    let contentDiv = document.getElementById('postit-content');
    let lines = contentDiv.querySelectorAll('.line');
    let text = Array.from(lines).map(line => line.textContent).join("\n");

    document.getElementById('postit').style.display = 'none';

    fetch(`https://${GetParentResourceName()}/postitClose`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ content: text })
    });
}

// Lorsqu'un post-it est ouvert
window.addEventListener('message', function(event) {
    if (event.data.type === "openPostit") {
        let text = event.data.content || "";
        let contentDiv = document.getElementById('postit-content');
        contentDiv.innerHTML = ""; 

        let lines = text.split("\n");

        if (lines.length === 0 || (lines.length === 1 && lines[0] === "")) {
            for (let i = 0; i < 5; i++) {
                lines.push(""); 
            }
        }

        lines.forEach(l => {
            let lineDiv = document.createElement("div");
            lineDiv.className = "line";
            lineDiv.contentEditable = "true"; 
            lineDiv.textContent = l;
            contentDiv.appendChild(lineDiv);
        });

        document.getElementById('postit').style.display = 'flex';
    }
});
