// Get main elements
const garageDiv = document.getElementById("garage");
const container = document.getElementById("vehicules");
const searchInput = document.getElementById("searchInput");

// Modal elements
const detailsOverlay = document.getElementById("detailsOverlay");
const detailsModal = document.getElementById("detailsModal");
const detailsClose = document.getElementById("detailsClose");
const detailsTitle = document.getElementById("detailsTitle");
const detailsModel = document.getElementById("detailsModel");
const detailsImage = document.getElementById("detailsImage");
const detailsSpawn = document.getElementById("detailsSpawn");

let allVehicles = [];

function renderVehicles(list) {
    container.innerHTML = "";
    list.forEach(v => {
        const card = document.createElement("div");
        card.classList.add("card");
        card.innerHTML = `
            <div class="card-header">
                <h3>${v.label}</h3>
                <div class="subtitle">${v.model}</div>
            </div>
            <div class="image-wrap">
                <img src="${v.image}" alt="${v.label}">
            </div>
            <div class="card-footer">
                <button class="details">Détails</button>
                <button class="spawn">Sortir le Véhicule</button>
            </div>
        `;

        // Détails -> ouvre le modal
        card.querySelector(".details").addEventListener("click", () => {
            openDetails(v);
        });

        // Spawn direct + fermer automatiquement le menu
        card.querySelector(".spawn").addEventListener("click", () => {
            fetch(`https://${GetParentResourceName()}/spawnVehicle`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify(v)
            }).then(() => {
                // Informer le script client.lua de fermer (enlève le focus)
                fetch(`https://${GetParentResourceName()}/close`, { method: "POST" });
            }).catch(() => {
                // Même en cas d'erreur, tenter de fermer côté client
                fetch(`https://${GetParentResourceName()}/close`, { method: "POST" });
            });
            // Fermer immédiatement l'UI côté NUI
            garageDiv.style.display = "none";
            closeDetails();
        });

        container.appendChild(card);
    });
}

function openDetails(v) {
    detailsTitle.textContent = v.label || "";
    detailsModel.textContent = v.model || "";
    detailsImage.src = v.image || "";

    // Binder le bouton spawn du modal
    detailsSpawn.onclick = () => {
        fetch(`https://${GetParentResourceName()}/spawnVehicle`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(v)
        }).then(() => {
            fetch(`https://${GetParentResourceName()}/close`, { method: "POST" });
        }).catch(() => {
            fetch(`https://${GetParentResourceName()}/close`, { method: "POST" });
        });
        // Fermer immédiatement l'UI côté NUI
        garageDiv.style.display = "none";
        closeDetails();
    };

    detailsOverlay.style.display = "flex";
}

function closeDetails() {
    detailsOverlay.style.display = "none";
}

if (detailsClose) {
    detailsClose.addEventListener("click", closeDetails);
}

if (detailsOverlay) {
    detailsOverlay.addEventListener("click", (e) => {
        if (e.target === detailsOverlay) closeDetails();
    });
}

// Recherche live
if (searchInput) {
    searchInput.addEventListener("input", () => {
        const q = searchInput.value.trim().toLowerCase();
        if (!q) {
            renderVehicles(allVehicles);
            return;
        }
        const filtered = allVehicles.filter(v =>
            (v.label && v.label.toLowerCase().includes(q)) ||
            (v.model && v.model.toLowerCase().includes(q))
        );
        renderVehicles(filtered);
    });
}

// Écoute NUI
window.addEventListener('message', function(event) {
    if (event.data.action === "open") {
        garageDiv.style.display = "block";
        allVehicles = event.data.vehicles || [];
        renderVehicles(allVehicles);

        // Listener Échap
        document.onkeydown = function(e) {
            if (e.key === "Escape") {
                fetch(`https://${GetParentResourceName()}/close`, { method: "POST" });
                garageDiv.style.display = "none";
                closeDetails();
            }
        };
    }
});

// Bouton close
const closeBtn = document.getElementById("close");
if (closeBtn) {
    closeBtn.addEventListener("click", () => {
        fetch(`https://${GetParentResourceName()}/close`, { method: "POST" });
        garageDiv.style.display = "none";
        closeDetails();
    });
}
