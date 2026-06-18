window.addEventListener("message", function (event) {
  if (event.data.type === "showUI") {
    const uiElement = document.querySelector(".UI-gofast");
    if (uiElement) {
      uiElement.style.display = "flex";
      document.getElementById('prixFacile').textContent = event.data.prixFacile + '$';
      document.getElementById('prixMoyen').textContent = event.data.prixMoyen + '$';
      document.getElementById('prixDifficile').textContent = event.data.prixDifficile + '$';
    }
  }
  if (event.data.type === "hideUI") {
    document.querySelector(".UI-gofast").style.display = "none";
  }
});

document.addEventListener("keydown", function (event) {
  if (event.key === "Escape") {
    document.querySelector(".UI-gofast").style.display = "none";
    fetch(`https://${GetParentResourceName()}/removeNuiFocus`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({ nuiFocus: false })
    });
  }
});