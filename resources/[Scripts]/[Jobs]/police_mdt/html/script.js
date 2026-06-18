let currentPage = 'home';
let currentUserRank = 'officer';
let currentUsername = '';

function formatDateFR(dateInput) {
    if (!dateInput) return 'Date invalide';
    if (typeof dateInput === 'string' && /^\d{2}\/\d{2}\/\d{4}/.test(dateInput)) {
        return dateInput;
    }
    const d = new Date(dateInput);
    if (isNaN(d.getTime())) return dateInput;
    const day = String(d.getDate()).padStart(2, '0');
    const month = String(d.getMonth() + 1).padStart(2, '0');
    const year = d.getFullYear();
    const hours = String(d.getHours()).padStart(2, '0');
    const minutes = String(d.getMinutes()).padStart(2, '0');
    return `${day}/${month}/${year} ${hours}:${minutes}`;
}

const TRAFFIC_CHARGES = [
    { label: "Excès de vitesse < 20km/h", type: "Contravention", amount: 150, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Excès de vitesse 20-50km/h", type: "Contravention", amount: 350, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Excès de vitesse > 50km/h", type: "Contravention", amount: 750, instruction: "Ticket routier + retrait du permis", jail: "00:00:00" },
    { label: "Conduite dangereuse majeur", type: "Contravention", amount: 500, instruction: "Ticket routier + retrait du permis + Blocage du véhicule", jail: "00:00:00" },
    { label: "Conduite dangereuse mineur", type: "Contravention", amount: 35, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Non respect d'un stop", type: "Contravention", amount: 150, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Non respect d'un feu rouge", type: "Contravention", amount: 200, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Stationnement gênant", type: "Contravention", amount: 100, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Delit de fuite", type: "Délit", amount: 1500, instruction: "Arrestation + Saisie du véhicule", jail: "00:15:00" },
    { label: "Conduite sans permis", type: "Délit", amount: 1500, instruction: "Arrestation + Saisie du véhicule", jail: "00:10:00" },
    { label: "Vehicule non assure", type: "Contravention", amount: 1000, instruction: "Ticket routier + Immobilisation", jail: "00:00:00" },
    { label: "Usage du telephone au volant", type: "Contravention", amount: 250, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Conduite en contre-sens", type: "Contravention", amount: 135, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Conduite sans port de casque", type: "Contravention", amount: 135, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Dimanche vert", type: "Contravention", amount: 100, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Dissimulation du visage", type: "Contravention", amount: 130, instruction: "Rappel", jail: "00:00:00" },
    { label: "Emploie non déclaré", type: "Contravention", amount: 200, instruction: "x par employer non déclaré", jail: "00:00:00" },
    { label: "Excès de vitesse 1-10km/h", type: "Contravention", amount: 35, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Atteinte à la pudeur", type: "Contravention", amount: 200, instruction: "Inscription sur casier", jail: "00:00:00" },
    { label: "Diffusion de contenu offensant sur les réseaux sociaux", type: "Contravention", amount: 125, instruction: "x le nombre de post / x le nombre de plainte", jail: "00:00:00" },
    { label: "Non respect des distances de sécurité", type: "Contravention", amount: 90, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Stationnement sur place handicapé", type: "Contravention", amount: 150, instruction: "Ticket routier + Fourrière", jail: "00:00:00" },
    { label: "Conduite hors route (Off-road)", type: "Contravention", amount: 250, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Usage abusif du klaxon", type: "Contravention", amount: 50, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Plaques illisibles ou absentes", type: "Contravention", amount: 150, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Véhicule endommagé sur la voie publique", type: "Contravention", amount: 100, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Refus de priorité", type: "Contravention", amount: 135, instruction: "Ticket routier", jail: "00:00:00" },
    { label: "Demi-tour interdit", type: "Contravention", amount: 90, instruction: "Ticket routier", jail: "00:00:00" }
];

const CRIMINAL_CHARGES = [
    { label: "Possession de stupéfiants (Faible qté)", type: "Délit", amount: 500, instruction: "Saisie", jail: "00:10:00" },
    { label: "Possession de stupéfiants (Grande qté)", type: "Crime", amount: 1500, instruction: "Saisie + GAV", jail: "00:20:00" },
    { label: "Possession de Cannabis (+5g)", type: "Délit", amount: 600, instruction: "Saisie", jail: "00:10:00" },
    { label: "Possession de Cocaïne", type: "Crime", amount: 1500, instruction: "Saisie + GAV", jail: "00:25:00" },
    { label: "Possession de Méthamphétamine", type: "Crime", amount: 1500, instruction: "Saisie + GAV", jail: "00:25:00" },
    { label: "Possession d'arme sans PPA", type: "Délit", amount: 5000, instruction: "Saisie arme", jail: "00:30:00" },
    { label: "Possession d'arme illégale", type: "Crime", amount: 10000, instruction: "Saisie arme + GAV", jail: "00:45:00" },
    { label: "Vol de véhicule", type: "Délit", amount: 2500, instruction: "Restitution + GAV", jail: "00:20:00" },
    { label: "Vol de véhicule de fonction", type: "Crime", amount: 5000, instruction: "Restitution + GAV", jail: "00:40:00" },
    { label: "Outrage à agent", type: "Délit", amount: 500, instruction: "GAV", jail: "00:15:00" },
    { label: "Refus d'obtempérer", type: "Délit", amount: 1500, instruction: "GAV", jail: "00:20:00" },
    { label: "Menace de mort", type: "Crime", amount: 3000, instruction: "GAV", jail: "00:30:00" },
    { label: "Coups et blessures", type: "Délit", amount: 2000, instruction: "GAV", jail: "00:25:00" },
    { label: "Tentative de meurtre sur civil", type: "Crime", amount: 15000, instruction: "GAV prolongée", jail: "01:00:00" },
    { label: "Tentative de meurtre sur agent de l'état", type: "Crime", amount: 45000, instruction: "Prison fédérale", jail: "01:30:00" },
    { label: "Tentative de meurtre sur gouvernement", type: "Crime", amount: 70000, instruction: "Prison fédérale", jail: "02:00:00" },
    { label: "Meurtre", type: "Crime", amount: 150000, instruction: "Prison fédérale", jail: "03:00:00" },
    { label: "Braquage de supérette", type: "Crime", amount: 5000, instruction: "GAV", jail: "00:40:00" },
    { label: "Braquage de fleeca", type: "Crime", amount: 15000, instruction: "Prison fédérale", jail: "01:00:00" },
    { label: "Braquage de Pacific", type: "Crime", amount: 50000, instruction: "Prison fédérale", jail: "02:00:00" },
    { label: "Prise d'otage", type: "Crime", amount: 10000, instruction: "GAV", jail: "01:00:00" },
    { label: "Corruption", type: "Crime", amount: 10000, instruction: "Licenciement + GAV", jail: "01:00:00" },
    { label: "Blanchiment d'argent", type: "Crime", amount: 7500, instruction: "Saisie + GAV", jail: "00:50:00" },
    { label: "Intrusion zone interdite (LSPD/EMS/Gouv)", type: "Délit", amount: 1500, instruction: "GAV", jail: "00:15:00" },
    { label: "Usurpation d'identité", type: "Délit", amount: 2000, instruction: "GAV", jail: "00:20:00" },
    { label: "Faux témoignage", type: "Délit", amount: 2500, instruction: "GAV", jail: "00:25:00" },
    { label: "Entrave à la justice", type: "Délit", amount: 3000, instruction: "GAV", jail: "00:30:00" },
    { label: "Vente de stupéfiants", type: "Crime", amount: 2500, instruction: "Saisie + GAV", jail: "00:30:00" },
    { label: "Fabrication de stupéfiants", type: "Crime", amount: 5000, instruction: "Saisie + GAV", jail: "00:45:00" },
    { label: "Kidnapping", type: "Crime", amount: 10000, instruction: "GAV", jail: "01:00:00" },
    { label: "Evasion de prison", type: "Crime", amount: 15000, instruction: "Prison fédérale", jail: "01:30:00" },
    { label: "Association de malfaiteurs", type: "Crime", amount: 5000, instruction: "GAV", jail: "00:40:00" },
    { label: "Possession d'argent sale (> 10k)", type: "Crime", amount: 5000, instruction: "Saisie + GAV", jail: "00:30:00" },
    { label: "Vandalisme / Dégradation", type: "Délit", amount: 1000, instruction: "GAV + Réparation", jail: "00:15:00" },
    { label: "Harcèlement", type: "Délit", amount: 1500, instruction: "GAV", jail: "00:20:00" }
];

window.addEventListener('message', function(event) {
    if (event.data.action === 'open') {
        const container = document.getElementById('mdt-container');
        container.style.display = 'flex';
        
        // Apply theme
        if (event.data.style === 'paper') {
            document.body.classList.add('paper-theme');
            
            // If opening a specific report from an item
                if (event.data.reportData) {
                    document.body.classList.add('paper-item-mode');
                    document.getElementById('login-page').style.display = 'none';
                    document.getElementById('dashboard-page').style.display = 'none';
                    
                    // Hide the main MDT container so only the paper/modal is visible
                    container.style.display = 'none';
                    
                    // Fetch and show report
                    const rd = event.data.reportData;
                    if (rd.type === 'ticket') {
                        fetchTicketAndShow(rd.id);
                    } else if (rd.type === 'criminal_record') {
                        fetchCriminalRecordAndShow(rd.id);
                    } else {
                        fetchReportAndShow(rd.id);
                    }
                } else {
                document.getElementById('login-page').style.display = 'flex';
                document.getElementById('dashboard-page').style.display = 'none';
            }
        } else {
            document.body.classList.remove('paper-theme');
            document.getElementById('login-page').style.display = 'flex';
            document.getElementById('dashboard-page').style.display = 'none';
        }
    } else if (event.data.action === 'close') {
        document.getElementById('mdt-container').style.display = 'none';
        document.body.classList.remove('paper-theme'); // Reset on close
        document.body.classList.remove('paper-item-mode');
        document.getElementById('ticket-details-modal').style.display = 'none'; // Close modal if open
    }
});

function fetchTicketAndShow(id) {
    fetch(`https://${GetParentResourceName()}/getTicket`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ id: id })
    }).then(resp => resp.json()).then(ticket => {
        if (ticket) {
            openTicketDetails(ticket);
            // Hide the "Dupliquer" button if in read-only item mode?
            // The user wants to see "exactement la même chose".
            // Maybe we can keep it, allowing them to duplicate a duplicate (copy of a copy).
        }
    });
}

function fetchReportAndShow(id) {
    console.log("DEBUG: fetchReportAndShow called with id:", id);
    fetch(`https://${GetParentResourceName()}/getReport`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ id: id })
    }).then(resp => resp.json()).then(report => {
        console.log("DEBUG: Received report data:", JSON.stringify(report));
        if (report) {
            // We need to put this report into currentReportsData so openArrestReportDetails works
            if (!window.currentReportsData) window.currentReportsData = {};
            window.currentReportsData[report.id] = report;
            try {
                openArrestReportDetails(report.id);
            } catch (e) {
                console.error("DEBUG: Error in openArrestReportDetails:", e);
            }
        } else {
            console.error("DEBUG: Report is null or undefined");
        }
    }).catch(err => {
        console.error("DEBUG: Fetch error in fetchReportAndShow:", err);
    });
}

function duplicateReportItem(type, id, title) {
    fetch(`https://${GetParentResourceName()}/duplicateReport`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ type: type, id: id, title: title })
    });
}

function duplicateCriminalRecord() {
    if (!currentPersonIdentifier) return;
    const name = currentPersonName || 'Inconnu';
    duplicateReportItem('criminal_record', currentPersonIdentifier, name);
}

function fetchCriminalRecordAndShow(identifier) {
    // First fetch citizen basic data to get the name
    fetch(`https://${GetParentResourceName()}/getCitizenData`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ identifier: identifier })
    }).then(resp => resp.json()).then(data => {
        if (data) {
            currentPersonIdentifier = identifier;
            currentPersonName = data.firstname + ' ' + data.lastname;
            openConvictionModal();
            
            // Hide the duplicate button if we are viewing the duplicated item itself (optional, but good UX)
            // But user might want to duplicate the duplicate.
        } else {
            console.error("Citizen data not found for criminal record");
        }
    }).catch(err => {
        console.error("Error fetching citizen data:", err);
    });
}


document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        const ticketModal = document.getElementById('ticket-details-modal');
        if (ticketModal && ticketModal.style.display !== 'none') {
            closeModal('ticket-details-modal');
        }
    }
});

function login() {
    const username = document.getElementById('username').value;
    const password = document.getElementById('password').value;

    fetch(`https://${GetParentResourceName()}/login`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({
            username: username,
            password: password
        })
    }).then(resp => resp.json()).then(resp => {
        if (resp.status === 'ok') {
            document.getElementById('login-page').style.display = 'none';
            document.getElementById('dashboard-page').style.display = 'flex';
            document.getElementById('header-officer-name').innerText = resp.name;
            document.getElementById('header-officer-rank').innerText = resp.rank;
            currentUsername = resp.name;
            currentUserRank = resp.rank || 'officer';
            showPage('home');
        } else {
            document.getElementById('login-error').innerText = resp.message;
        }
    });
}

function logout() {
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        }
    });
    document.getElementById('mdt-container').style.display = 'none';
}

function toggleSubmenu(submenuId) {
    const submenu = document.getElementById(submenuId);
    if (submenu) {
        if (submenu.style.display === 'block') {
            submenu.style.display = 'none';
        } else {
            submenu.style.display = 'block';
        }
        
        const btn = document.querySelector(`button[onclick="toggleSubmenu('${submenuId}')"]`);
        if (btn) {
            const icon = btn.querySelector('.fa-chevron-down, .fa-chevron-up');
            if (icon) {
                icon.className = submenu.style.display === 'block' ? 'fas fa-chevron-up' : 'fas fa-chevron-down';
                icon.style.float = 'right';
                icon.style.marginTop = '4px';
            }
        }
    }
}

function showPage(pageId) {
    const sections = document.querySelectorAll('.page-section');
    sections.forEach(s => s.style.display = 'none');
    
    let sectionId = pageId;
    if (pageId === 'reports-operation' || pageId === 'reports-incident') {
        sectionId = 'reports';
    }

    const target = document.getElementById(`${sectionId}-section`);
    if (target) {
        target.style.display = 'block';
    }

    const navButtons = document.querySelectorAll('.sidebar nav button');
    navButtons.forEach(btn => btn.classList.remove('active'));
    const activeBtn = Array.from(navButtons).find(b => b.getAttribute('onclick').includes(pageId));
    if (activeBtn) activeBtn.classList.add('active');

    const titleEl = document.getElementById('reports-page-title');
    const actionsEl = document.getElementById('report-actions-container');

    if (pageId === 'reports-operation') {
        currentReportTypeFilter = 'operation';
        if(titleEl) titleEl.innerText = "Rapports d'Opération";
        if(actionsEl) actionsEl.innerHTML = `<button class="action-btn" onclick="openNewReportModal('operation')" style="margin: 0;">+ Créer Rapport Opération</button>`;
    } else if (pageId === 'reports-incident') {
        currentReportTypeFilter = 'incident';
        if(titleEl) titleEl.innerText = "Rapports d'Incident";
        if(actionsEl) actionsEl.innerHTML = `<button class="action-btn" onclick="openNewReportModal('incident')" style="margin: 0;">+ Créer Rapport Incident</button>`;
    } else if (pageId === 'reports') {
        currentReportTypeFilter = null;
        if(titleEl) titleEl.innerText = "Rapports & Plaintes";
        if(actionsEl) actionsEl.innerHTML = `
            <button class="action-btn" onclick="openNewReportModal('arrest')" style="margin: 0;">+ Nouveau Rapport</button>
            <button class="action-btn" onclick="openNewReportModal('plainte')" style="margin: 0;">+ Créer Plainte</button>
            <button class="action-btn" onclick="openNewReportModal('deposition')" style="margin: 0;">+ Créer Déposition</button>
        `;
    }

    if (pageId === 'home') loadHomeData();
    if (sectionId === 'reports') loadReports();
    if (pageId === 'warrants') loadWarrants();
    if (pageId === 'police-force') loadPoliceForce();
    if (pageId === 'registre-armes') loadWeaponsRegistry();
    if (pageId === 'registre-delits') loadPenalCode();
    if (pageId === 'search-person') {
        const input = document.getElementById('search-person-input');
        if(input) input.value = '';
        searchPerson();
    }
    if (pageId === 'search-plate') {
        const input = document.getElementById('search-plate-input');
        if(input) input.value = '';
        searchPlate();
    }
}

function searchPerson() {
    const query = document.getElementById('search-person-input').value;
    fetch(`https://${GetParentResourceName()}/searchPerson`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ query: query })
    }).then(resp => resp.json()).then(data => {
        const container = document.getElementById('person-results');
        container.innerHTML = '';
        if (data.length === 0) {
            container.innerHTML = '<p>Aucun resultat.</p>';
            return;
        }
        data.forEach(p => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.cursor = 'pointer';
            div.innerHTML = `
                <div style="display: flex; align-items: center; gap: 15px;">
                    <img src="${p.mugshot_url || 'https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png'}" style="width: 60px; height: 60px; border-radius: 50%; object-fit: cover; border: 2px solid #4c566a;">
                    <div>
                        <h4 style="margin: 0 0 5px 0;">${p.firstname} ${p.lastname}</h4>
                        <p style="margin: 0; font-size: 0.9em; color: #d8dee9;">Ne(e) le: ${p.dateofbirth}</p>
                        <p style="margin: 0; font-size: 0.9em; color: #d8dee9;">Sexe: ${p.sex}</p>
                    </div>
                </div>
            `;
            div.onclick = () => openCitizenProfile(p);
            container.appendChild(div);
        });
    });
}

    let currentPersonIdentifier = null;
    let currentPersonName = null;
    let currentPersonPhone = null;

    function openCitizenProfile(person) {
    currentPersonIdentifier = person.identifier;
    currentPersonName = `${person.firstname} ${person.lastname}`;
    showPage('citizen-profile');
    document.getElementById('profile-name').innerText = currentPersonName;
        
        document.getElementById('conviction-target-id').value = person.identifier;
        
        document.getElementById('profile-details').innerHTML = '<p>Chargement des donnees...</p>';

        Promise.all([
            fetch(`https://${GetParentResourceName()}/getCitizenData`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json; charset=UTF-8',
                },
                body: JSON.stringify({ identifier: person.identifier })
            }).then(r => r.json()),
            fetch(`https://${GetParentResourceName()}/getAdditionalCitizenData`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json; charset=UTF-8',
                },
                body: JSON.stringify({ identifier: person.identifier })
            }).then(r => r.json())
        ]).then(([basicData, extraData]) => {
            currentPersonPhone = basicData.phone_number || "Non renseigné";
            const mugshot = basicData.mugshot_url || 'assets/default_avatar.png';
            const notes = basicData.notes || '';
            
            const licensesHtml = (basicData.mdt_licenses && basicData.mdt_licenses.length > 0) 
                ? basicData.mdt_licenses 
                : 'Aucun';
    
            let editBtn = '';
            if (true || currentUserRank === 'etatmajor') {
                const escape = (str) => (str || '').toString().replace(/'/g, "\\'").replace(/"/g, "&quot;").replace(/\n/g, " ").replace(/\r/g, "");
                const weight = escape(basicData.weight || '');
                const address = escape(basicData.address || '');
                const ethnicity = escape(basicData.ethnicity || '');
                const hair = escape(basicData.hair_color || '');
                const eye = escape(basicData.eye_color || '');
                const affiliation = escape(basicData.affiliation || '');
                const isDead = basicData.is_dead === true || basicData.is_dead === 1;
                const isWanted = basicData.is_wanted === true || basicData.is_wanted === 1;
                const jobVal = escape(basicData.mdt_job || basicData.esx_job || '');

                editBtn = `<button class="action-btn" style="width: 100%; margin-top: 5px; font-size: 0.8em; padding: 5px; background-color: #d08770;" onclick="editCitizenProfile('${person.identifier}', '${escape(person.firstname)}', '${escape(person.lastname)}', '${person.dateofbirth}', '${person.sex}', '${person.height}', '${escape(basicData.phone_number)}', '${jobVal}', '${escape(licensesHtml)}', '${escape(mugshot)}', '${weight}', '${address}', '${ethnicity}', '${hair}', '${eye}', '${affiliation}', ${isDead}, ${isWanted})">Modifier Fiche</button>`;
            }

            const hasPPA = licensesHtml.toLowerCase().includes('weapon') || licensesHtml.toLowerCase().includes('arme');
            const ppaStatusHtml = hasPPA 
                ? `<span class="status-indicator status-green"></span>`
                : `<span class="status-indicator status-red"></span>`;
    
            const isWanted = basicData.is_wanted;
            const wantedStatusHtml = isWanted
                ? `<span class="status-indicator status-green"></span>`
                : `<span class="status-indicator status-red"></span>`;
    
            const isDead = basicData.is_dead === true || basicData.is_dead === 1;
            const deadStatusHtml = isDead
                ? `<span class="status-indicator status-green"></span>`
                : `<span class="status-indicator status-red"></span>`;
    
            document.getElementById('profile-details').innerHTML = `
                <div class="profile-header-container">
                    <div class="profile-avatar-section">
                        <div class="profile-avatar-circle" style="cursor: pointer; position: relative;" onclick="updateMugshot('${person.identifier}')" title="Cliquez pour modifier la photo">
                            <img src="${mugshot}" onerror="this.src='https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png'" style="transition: opacity 0.3s;">
                            <div class="avatar-hover-overlay" style="position: absolute; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); border-radius: 50%; display: flex; align-items: center; justify-content: center; opacity: 0; transition: opacity 0.3s;">
                                <i class="fas fa-camera" style="color: white; font-size: 2em;"></i>
                            </div>
                        </div>
                        <style>
                            .profile-avatar-circle:hover .avatar-hover-overlay { opacity: 1 !important; }
                        </style>
                    </div>
                    
                    <div class="profile-info-grid">
                        <div class="info-item">
                            <span class="info-label">Poids</span>
                            <span class="info-value">${basicData.weight || 'Non renseigne'}</span>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Taille</span>
                            <span class="info-value">${person.height} cm</span>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Numéro de téléphone</span>
                            <span class="info-value">${currentPersonPhone}</span>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Sexe</span>
                            <span class="info-value">${person.sex === 'm' ? 'Homme' : 'Femme'}</span>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Adresse</span>
                            <span class="info-value">${basicData.address || 'Non renseigne'}</span>
                            <div class="info-separator"></div>
                        </div>
                        
                        <div class="info-item">
                            <span class="info-label">Ethnie</span>
                            <span class="info-value">${basicData.ethnicity || 'Non renseigne'}</span>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Couleur de cheveux</span>
                            <span class="info-value">${basicData.hair_color || 'Non renseigne'}</span>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Couleur des yeux</span>
                            <span class="info-value">${basicData.eye_color || 'Non renseigne'}</span>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Appartenance</span>
                            <span class="info-value">${basicData.affiliation || 'Aucune'}</span>
                            <div class="info-separator"></div>
                        </div>
    
                        <div class="info-item">
                            <span class="info-label">Emploi</span>
                            <span class="info-value">${basicData.mdt_job || basicData.esx_job || 'Chomeur'}</span>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Permis de conduire</span>
                            <span class="info-value">${licensesHtml}</span>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Decede</span>
                            <div class="info-value-indicator">${deadStatusHtml}</div>
                            <div class="info-separator"></div>
                        </div>
                        <div class="info-item">
                            <span class="info-label">Wanted</span>
                            <div class="info-value-indicator">${wantedStatusHtml}</div>
                            <div class="info-separator"></div>
                        </div>
    
                        <div class="info-item">
                            <span class="info-label">PPA civil</span>
                            <div class="info-value-indicator">${ppaStatusHtml}</div>
                            <div class="info-separator"></div>
                        </div>
                         <!-- Empty slots to fill grid if needed -->
                    </div>
                </div>
    
                <div class="profile-actions-container">
                    <div class="profile-sidebar">
                        <div style="margin-bottom: 10px;">
                            ${editBtn}
                        </div>
                        <button class="profile-action-btn blue-btn" onclick="openConvictionModal()">Extrait de casier judiciaire</button>
                        <button class="profile-action-btn blue-btn" onclick="openTrafficTicketModal()">Ecrire un ticket routier</button>
                        <button class="profile-action-btn blue-btn" onclick="openNewReportModal('arrest')">Ecrire un rapport d'arrestation</button>
                    <button class="profile-action-btn blue-btn" onclick="openNewReportModal('dossier')">Ecrire un dossier d'arrestation (Delit Majeur)</button>
                        <button class="profile-action-btn blue-btn" onclick="openNewReportModal('plainte')">Encoder une plainte</button>
                        <button class="profile-action-btn blue-btn" onclick="openNewReportModal('deposition')">Encoder une déposition</button>
                    </div>
    
                    <div class="profile-content-area">
                        <div class="profile-tabs">
                            <div class="profile-tab active" onclick="switchProfileTab(this, 'tab-tickets')">Ticket Routier</div>
                            <div class="profile-tab" onclick="switchProfileTab(this, 'tab-reports')">Rapport d'Arrestation</div>
                            <div class="profile-tab" onclick="switchProfileTab(this, 'tab-dossiers')">Dossier d'Arrestation</div>
                            <div class="profile-tab" onclick="switchProfileTab(this, 'tab-plaintes')">Plaintes</div>
                            <div class="profile-tab" onclick="switchProfileTab(this, 'tab-deposition')">Deposition ></div>
                        </div>
                        
                        <div id="tab-tickets" class="profile-tab-content active">
                            <!-- Content loaded by JS -->
                            <p style="padding: 20px; color: #8891a0;">Chargement...</p>
                        </div>
    
                        <div id="tab-reports" class="profile-tab-content">
                            <div style="padding: 20px;">
                                <p style="color: #666;">Aucun rapport d'arrestation.</p>
                            </div>
                        </div>
    
                        <div id="tab-dossiers" class="profile-tab-content">
                            <div style="padding: 20px;">
                                <p style="color: #666;">Aucun dossier d'arrestation.</p>
                            </div>
                        </div>
                         
                        <div id="tab-plaintes" class="profile-tab-content">
                            <div style="padding: 20px;">
                                 <p style="color: #666;">Aucune plainte.</p>
                            </div>
                        </div>
    
                        <div id="tab-deposition" class="profile-tab-content">
                            <div style="padding: 20px;">
                                 <p style="color: #666;">Aucune deposition.</p>
                            </div>
                        </div>
    
                    </div>
                </div>
            `;
            
            loadTickets(person.identifier);
            loadArrestReports(person.identifier);
            loadArrestDossiers(person.identifier);
            loadArrestPlaintes(person.identifier);
            loadArrestDepositions(person.identifier);
        });
    }

function loadArrestReports(identifier) {
    const container = document.getElementById('tab-reports');
    container.innerHTML = '<div style="padding: 20px;"><p style="color: #8891a0;">Chargement...</p></div>';

    fetch(`https://${GetParentResourceName()}/getArrestReports`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ identifier: identifier })
    }).then(resp => resp.text()).then(text => {
        const data = text ? JSON.parse(text) : [];
        container.innerHTML = '';
        const wrapper = document.createElement('div');
        wrapper.style.padding = '20px';
        
        if (data.length === 0) {
            wrapper.innerHTML = '<p style="color: #666;">Aucun rapport d\'arrestation.</p>';
            container.appendChild(wrapper);
            return;
        }

        data.forEach(r => {
            let isDossier = false;
            let isPlainte = false;
            let isDeposition = false;
            try {
                const check = JSON.parse(r.description);
                if (check.type === 'dossier') isDossier = true;
                if (check.type === 'plainte') isPlainte = true;
                if (check.type === 'deposition') isDeposition = true;
            } catch(e) {}
            
            if (isDossier || isPlainte || isDeposition) return; 

            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.marginBottom = '10px';
            
            let reportContent = r.description;
            let dateStr = formatDateFR(r.created_at);
            
            try {
                const jsonDesc = JSON.parse(r.description);
                if (jsonDesc.type === 'arrest' || jsonDesc.type === 'operation' || jsonDesc.type === 'incident') {
                    const chargesCount = jsonDesc.charges ? jsonDesc.charges.length : 0;
                    const sentence = jsonDesc.sentence || 'N/A'; 
                    reportContent = `
                        <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 5px;">
                            <span class="tag">Charges: ${chargesCount}</span>
                            <span class="tag">Officiers: ${(jsonDesc.officers || []).length}</span>
                        </div>
                        <div style="font-size: 0.9em; color: #d8dee9;">${(jsonDesc.content || '').replace(/<[^>]*>/g, '').substring(0, 100)}...</div>
                    `;
                }
            } catch (e) {
                reportContent = r.description.substring(0, 100) + '...';
            }

            div.innerHTML = `
                 <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                     <h4 style="margin: 0 0 5px 0; color: #eceff4;">${r.title}</h4>
                     <button class="action-btn small-btn" style="background-color: #bf616a; padding: 2px 6px; font-size: 0.8em;" onclick="event.stopPropagation(); deleteReport('${r.id}')">Supprimer</button>
                 </div>
                 <p style="margin: 5px 0 0 0; color: #d8dee9;">Ecrit par : <span style="color: #88c0d0;">${r.author}</span></p>
                 <p style="margin: 2px 0 5px 0; color: #8891a0; font-size: 0.9em;">Le ${dateStr}</p>
                 <div style="color: #d8dee9; font-size: 0.9em;">${reportContent}</div>
             `;
             div.style.cursor = 'pointer';
             div.onclick = () => openArrestReportDetails(r.id);
             wrapper.appendChild(div);
             
             currentReportsData[r.id] = r;
        });
        
        container.appendChild(wrapper);
    });
}

function loadArrestDossiers(identifier) {
    const container = document.getElementById('tab-dossiers');
    container.innerHTML = '<div style="padding: 20px;"><p style="color: #8891a0;">Chargement...</p></div>';

    fetch(`https://${GetParentResourceName()}/getArrestReports`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ identifier: identifier })
    }).then(resp => resp.text()).then(text => {
        const data = text ? JSON.parse(text) : [];
        container.innerHTML = '';
        const wrapper = document.createElement('div');
        wrapper.style.padding = '20px';
        
        const dossiers = data.filter(r => {
            try {
                const desc = JSON.parse(r.description);
                return desc.type === 'dossier';
            } catch(e) {
                return false;
            }
        });

        if (dossiers.length === 0) {
            wrapper.innerHTML = '<p style="color: #666;">Aucun dossier d\'arrestation.</p>';
            container.appendChild(wrapper);
            return;
        }

        dossiers.forEach(r => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.marginBottom = '10px';
            
            let reportContent = r.description;
            let dateStr = formatDateFR(r.created_at);
            let jsonDesc = {};

            try {
                jsonDesc = JSON.parse(r.description);
                const chargesCount = jsonDesc.charges ? jsonDesc.charges.length : 0;
                reportContent = `
                    <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 5px;">
                        <span class="tag">Charges: ${chargesCount}</span>
                        <span class="tag">Officiers: ${(jsonDesc.officers || []).length}</span>
                    </div>
                    <div style="font-size: 0.9em; color: #d8dee9;">${(jsonDesc.content || '').replace(/<[^>]*>/g, '').substring(0, 100)}...</div>
                `;
            } catch (e) {
            }

            div.innerHTML = `
                 <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                     <h4 style="margin: 0 0 5px 0; color: #eceff4;">${r.title}</h4>
                     <button class="action-btn small-btn" style="background-color: #bf616a; padding: 2px 6px; font-size: 0.8em;" onclick="event.stopPropagation(); deleteReport('${r.id}')">Supprimer</button>
                 </div>
                 <p style="margin: 5px 0 0 0; color: #d8dee9;">Ecrit par : <span style="color: #88c0d0;">${r.author}</span></p>
                 <p style="margin: 2px 0 5px 0; color: #8891a0; font-size: 0.9em;">Le ${dateStr}</p>
                 <div style="color: #d8dee9; font-size: 0.9em;">${reportContent}</div>
             `;
             div.style.cursor = 'pointer';
             div.onclick = () => openArrestReportDetails(r.id);
            
            currentReportsData[r.id] = r;
            
            wrapper.appendChild(div);
        });
        
        container.appendChild(wrapper);

    }).catch(err => {
        console.error("Erreur chargement dossiers:", err);
        container.innerHTML = '<div style="padding: 20px;"><p style="color: #bf616a;">Erreur de chargement.</p></div>';
    });
}

function loadArrestPlaintes(identifier) {
    const container = document.getElementById('tab-plaintes');
    container.innerHTML = '<div style="padding: 20px;"><p style="color: #8891a0;">Chargement...</p></div>';

    fetch(`https://${GetParentResourceName()}/getArrestReports`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ identifier: identifier })
    }).then(resp => resp.text()).then(text => {
        const data = text ? JSON.parse(text) : [];
        container.innerHTML = '';
        const wrapper = document.createElement('div');
        wrapper.style.padding = '20px';
        
        const plaintes = data.filter(r => {
            try {
                const desc = JSON.parse(r.description);
                return desc.type === 'plainte';
            } catch(e) {
                return false;
            }
        });

        if (plaintes.length === 0) {
            wrapper.innerHTML = '<p style="color: #666;">Aucune plainte.</p>';
            container.appendChild(wrapper);
            return;
        }

        plaintes.forEach(r => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.marginBottom = '10px';
            
            let reportContent = r.description;
            let dateStr = formatDateFR(r.created_at);
            let jsonDesc = {};

            try {
                jsonDesc = JSON.parse(r.description); 
                const status = jsonDesc.plainteStatus || 'Non commencée';
                const reason = jsonDesc.plainteReason || 'Raison non spécifiée';
                const target = jsonDesc.plainteTarget || 'Inconnu';
                
                let statusColor = '#d08770'; // Orange
                if(status === 'Terminée') statusColor = '#a3be8c'; // Green
                if(status === 'En cours') statusColor = '#ebcb8b'; // Yellow

                reportContent = `
                    <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 5px;">
                        <span class="tag" style="background-color: ${statusColor}; color: #2e3440;">${status}</span>
                        <span class="tag">Contre: ${target}</span>
                    </div>
                    <div style="font-size: 0.9em; color: #d8dee9;">Raison: ${reason}</div>
                    <div style="font-size: 0.9em; color: #d8dee9;">${(jsonDesc.content || '').replace(/<[^>]*>/g, '').substring(0, 100)}...</div>
                `;
            } catch (e) {
                // Fallback
            }

            div.innerHTML = `
                 <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                     <h4 style="margin: 0 0 5px 0; color: #eceff4;">${r.title}</h4>
                     <button class="action-btn small-btn" style="background-color: #bf616a; padding: 2px 6px; font-size: 0.8em;" onclick="event.stopPropagation(); deleteReport('${r.id}')">Supprimer</button>
                 </div>
                 <p style="margin: 5px 0 0 0; color: #d8dee9;">Ecrit par : <span style="color: #88c0d0;">${r.author}</span></p>
                 <p style="margin: 2px 0 5px 0; color: #8891a0; font-size: 0.9em;">Le ${dateStr}</p>
                 <div style="color: #d8dee9; font-size: 0.9em;">${reportContent}</div>
             `;
             div.style.cursor = 'pointer';
             div.onclick = () => openArrestReportDetails(r.id);
            
            currentReportsData[r.id] = r;
            
            wrapper.appendChild(div);
        });
        
        container.appendChild(wrapper);

    }).catch(err => {
        console.error("Erreur chargement plaintes:", err);
        container.innerHTML = '<div style="padding: 20px;"><p style="color: #bf616a;">Erreur de chargement.</p></div>';
    });
}

function loadArrestDepositions(identifier) {
    const container = document.getElementById('tab-deposition');
    container.innerHTML = '<div style="padding: 20px;"><p style="color: #8891a0;">Chargement...</p></div>';

    fetch(`https://${GetParentResourceName()}/getArrestReports`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ identifier: identifier })
    }).then(resp => resp.text()).then(text => {
        const data = text ? JSON.parse(text) : [];
        container.innerHTML = '';
        const wrapper = document.createElement('div');
        wrapper.style.padding = '20px';

        const depositions = data.filter(r => {
            try {
                const desc = JSON.parse(r.description);
                return desc.type === 'deposition';
            } catch(e) {
                return false;
            }
        });

        if (depositions.length === 0) {
            wrapper.innerHTML = '<p style="color: #666;">Aucune déposition.</p>';
            container.appendChild(wrapper);
            return;
        }

        depositions.forEach(r => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.marginBottom = '10px';
            
            let reportContent = r.description;
            let dateStr = formatDateFR(r.created_at);
            let jsonDesc = {};

            try {
                jsonDesc = JSON.parse(r.description);
                const reason = jsonDesc.depositionReason || 'Raison non spécifiée';
                const station = jsonDesc.station || 'Poste non spécifié';
                
                reportContent = `
                    <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 5px;">
                        <span class="tag" style="background-color: #5e81ac;">Poste : ${station}</span>
                    </div>
                    <div style="font-size: 0.9em; color: #d8dee9;">Raison : ${reason}</div>
                    <div style="font-size: 0.9em; color: #d8dee9;">${(jsonDesc.content || '').replace(/<[^>]*>/g, '').substring(0, 100)}...</div>
                `;
            } catch (e) {
            }

            div.innerHTML = `
                 <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                     <h4 style="margin: 0 0 5px 0; color: #eceff4;">${r.title}</h4>
                     <button class="action-btn small-btn" style="background-color: #bf616a; padding: 2px 6px; font-size: 0.8em;" onclick="event.stopPropagation(); deleteReport('${r.id}')">Supprimer</button>
                 </div>
                 <p style="margin: 5px 0 0 0; color: #d8dee9;">Ecrit par : <span style="color: #88c0d0;">${r.author}</span></p>
                 <p style="margin: 2px 0 5px 0; color: #8891a0; font-size: 0.9em;">Le ${dateStr}</p>
                 <div style="color: #d8dee9; font-size: 0.9em;">${reportContent}</div>
             `;
             div.style.cursor = 'pointer';
             div.onclick = () => openArrestReportDetails(r.id);
            
            currentReportsData[r.id] = r;
            
            wrapper.appendChild(div);
        });
        
        container.appendChild(wrapper);

    }).catch(err => {
        console.error("Erreur chargement dépositions:", err);
        container.innerHTML = '<div style="padding: 20px;"><p style="color: #bf616a;">Erreur de chargement.</p></div>';
    });
}

function switchProfileTab(tabElement, contentId) {
    document.querySelectorAll('.profile-tab').forEach(t => t.classList.remove('active'));
    tabElement.classList.add('active');

    document.querySelectorAll('.profile-tab-content').forEach(c => c.classList.remove('active'));
    document.getElementById(contentId).classList.add('active');
}

function openConvictionModal() {
    const identifier = currentPersonIdentifier;
    if(!identifier) return;
    
    // Set Header Info
    const nameHeader = document.getElementById('record-name-header');
    if(nameHeader) nameHeader.innerText = currentPersonName || 'Inconnu';
    
    const nameBody = document.getElementById('record-name-body');
    if(nameBody) nameBody.innerText = currentPersonName || 'Inconnu';
    
    const dateNow = document.getElementById('record-date-now');
    if(dateNow) dateNow.innerText = formatDateFR(new Date());
    
    const signature = document.getElementById('record-signature');
    if(signature) signature.innerText = currentUsername || 'Officier';

    // Show Modal
    document.getElementById('criminal-record-modal').style.display = 'flex';
    
    // Load Data
    loadConvictions(identifier);
}

function editCitizenProfile(identifier, firstname, lastname, dob, sex, height, phone, job, licenses, mugshot, weight, address, ethnicity, hair, eye, affiliation, isDead, isWanted) {
    document.getElementById('edit-citizen-identifier').value = identifier;
    document.getElementById('edit-citizen-photo').value = mugshot || 'assets/default_avatar.png';
    document.getElementById('edit-citizen-firstname').value = firstname;
    document.getElementById('edit-citizen-lastname').value = lastname;
    document.getElementById('edit-citizen-dob').value = dob;
    document.getElementById('edit-citizen-sex').value = sex;
    document.getElementById('edit-citizen-height').value = height;
    document.getElementById('edit-citizen-phone').value = phone;
    document.getElementById('edit-citizen-job').value = job;
    document.getElementById('edit-citizen-licenses').value = licenses === 'Aucun' ? '' : licenses;
    
    // New fields
    document.getElementById('edit-citizen-weight').value = weight || '';
    document.getElementById('edit-citizen-address').value = address || '';
    document.getElementById('edit-citizen-ethnicity').value = ethnicity || '';
    document.getElementById('edit-citizen-hair-color').value = hair || '';
    document.getElementById('edit-citizen-eye-color').value = eye || '';
    document.getElementById('edit-citizen-affiliation').value = affiliation || '';
    document.getElementById('edit-citizen-is-dead').checked = isDead;
    document.getElementById('edit-citizen-is-wanted').checked = isWanted;

    // Handle PPA Checkbox
    const hasPPA = (licenses || '').toLowerCase().includes('weapon') || (licenses || '').toLowerCase().includes('arme');
    document.getElementById('edit-citizen-ppa').checked = hasPPA;

    document.getElementById('citizen-edit-modal').style.display = 'flex';
}

function submitCitizenEdit() {
    const identifier = document.getElementById('edit-citizen-identifier').value;
    const photo = document.getElementById('edit-citizen-photo').value;
    const firstname = document.getElementById('edit-citizen-firstname').value;
    const lastname = document.getElementById('edit-citizen-lastname').value;
    const dob = document.getElementById('edit-citizen-dob').value;
    const sex = document.getElementById('edit-citizen-sex').value;
    const height = document.getElementById('edit-citizen-height').value;
    const phone = document.getElementById('edit-citizen-phone').value;
    const job = document.getElementById('edit-citizen-job').value;
    const licenses = document.getElementById('edit-citizen-licenses').value;

    // New fields
    const weight = document.getElementById('edit-citizen-weight').value;
    const address = document.getElementById('edit-citizen-address').value;
    const ethnicity = document.getElementById('edit-citizen-ethnicity').value;
    const hair = document.getElementById('edit-citizen-hair-color').value;
    const eye = document.getElementById('edit-citizen-eye-color').value;
    const affiliation = document.getElementById('edit-citizen-affiliation').value;
    const isDead = document.getElementById('edit-citizen-is-dead').checked;
    const isWanted = document.getElementById('edit-citizen-is-wanted').checked;
    const ppaChecked = document.getElementById('edit-citizen-ppa').checked;

    // Handle Licenses Update for PPA
    let currentLicenses = licenses;
    const hasWeapon = currentLicenses.toLowerCase().includes('weapon') || currentLicenses.toLowerCase().includes('arme');
    
    if (ppaChecked && !hasWeapon) {
        if (currentLicenses.length > 0 && currentLicenses !== 'Aucun') {
            currentLicenses += ', weapon';
        } else {
            currentLicenses = 'weapon';
        }
    } else if (!ppaChecked && hasWeapon) {
        // Remove weapon/arme (case insensitive replace might be tricky with commas)
        // Simple regex replace for common patterns
        currentLicenses = currentLicenses.replace(/,?\s*weapon\s*,?/gi, '').replace(/,?\s*arme\s*,?/gi, '');
        // Clean up trailing/leading commas
        currentLicenses = currentLicenses.replace(/^, /, '').replace(/, $/, '');
        if (currentLicenses.trim() === '') currentLicenses = 'Aucun';
    }

    const btn = document.querySelector('#citizen-edit-modal button');
    if(btn) btn.disabled = true;

    fetch(`https://${GetParentResourceName()}/registerCitizen`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({
            identifier: identifier,
            url: photo,
            firstname: firstname,
            lastname: lastname,
            dob: dob,
            sex: sex,
            height: height,
            phone: phone,
            job: job,
            licenses: currentLicenses,
            weight: weight,
            address: address,
            ethnicity: ethnicity,
            hair_color: hair,
            eye_color: eye,
            affiliation: affiliation,
            is_dead: isDead,
            is_wanted: isWanted
        })
    }).then(resp => resp.json()).then(success => {
        if(btn) btn.disabled = false;
        if (success) {
            closeModal('citizen-edit-modal');
            // Refresh profile
             openCitizenProfile({
                identifier: identifier,
                firstname: firstname,
                lastname: lastname,
                dateofbirth: dob,
                sex: sex,
                height: height
            });
        } else {
            console.error("Erreur lors de la modification.");
        }
    }).catch(err => {
        console.error(err);
        if(btn) btn.disabled = false;
    });
}

function searchUnregistered() {
    const query = document.getElementById('register-search-input').value;
    console.log("Searching for unregistered: " + query);
    
    // Clear previous results and show loading
    document.getElementById('register-results').innerHTML = '<p style="text-align: center; color: #666;">Recherche en cours...</p>';

    // Timeout safety
    const timeout = new Promise((_, reject) =>
        setTimeout(() => reject(new Error("Request timed out")), 5000)
    );

    Promise.race([
        fetch(`https://${GetParentResourceName()}/searchUnregisteredPerson`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ query: query })
    }),
    timeout
]).then(resp => {
    if (!resp.ok) {
        throw new Error(`Server returned ${resp.status}`);
    }
    return resp.json();
}).then(data => {
    console.log("Search results:", data);
    const container = document.getElementById('register-results');
    container.innerHTML = '';
    // Fix: check for data and ensure it's an array
    if (!data || !Array.isArray(data) || data.length === 0) {
        container.innerHTML = '<p>Aucun resultat ou citoyen dejà recense.</p>';
        return;
    }
    data.forEach(p => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.cursor = 'pointer';
            div.innerHTML = `<h4>${p.firstname} ${p.lastname}</h4><p>Ne le: ${p.dateofbirth}</p><small>Cliquez pour selectionner</small>`;
            div.onclick = () => selectUnregisteredPerson(p);
            container.appendChild(div);
        });
    }).catch(err => {
        console.error("Search error:", err);
        document.getElementById('register-results').innerHTML = `<p style="color: #bf616a;">Erreur: ${err.message}</p>`;
    });
}

// Add Enter key support
document.addEventListener('DOMContentLoaded', function() {
    const input = document.getElementById('register-search-input');
    if (input) {
        input.addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                searchUnregistered();
            }
        });
    }

    const searchPersonInput = document.getElementById('search-person-input');
    if (searchPersonInput) {
        searchPersonInput.addEventListener('keypress', function(e) {
            if (e.key === 'Enter') {
                searchPerson();
            }
        });
    }
});

function selectUnregisteredPerson(person) {
    // Show form
    document.getElementById('register-form-container').style.display = 'flex';
    document.getElementById('register-form-placeholder').style.display = 'none';
    
    // Fill known data
    document.getElementById('reg-identifier').value = person.identifier;
    document.getElementById('reg-firstname').value = person.firstname;
    document.getElementById('reg-lastname').value = person.lastname;
    document.getElementById('reg-dob').value = person.dateofbirth;
    document.getElementById('reg-sex').value = person.sex;
    document.getElementById('reg-height').value = person.height || '';
    document.getElementById('reg-photo-url').value = '';
    document.getElementById('reg-preview-img').src = 'assets/default_avatar.png';
    document.getElementById('reg-phone').value = 'Chargement...';
    document.getElementById('reg-job').value = 'Chargement...';
    document.getElementById('reg-licenses').value = 'Chargement...';

    // Fetch phone number, job, licenses
    fetch(`https://${GetParentResourceName()}/getAdditionalCitizenData`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ identifier: person.identifier })
    }).then(r => r.json()).then(extraData => {
        document.getElementById('reg-phone').value = extraData.phone_number || 'Non attribue';
        document.getElementById('reg-job').value = extraData.job || 'Chômeur';
        document.getElementById('reg-licenses').value = extraData.licenses || 'Aucun';
    });
}

function updateRegPreview(url) {
    const img = document.getElementById('reg-preview-img');
    if (url) {
        img.src = url;
    } else {
        img.src = 'assets/default_avatar.png';
    }
}

function submitFullRegistration() {
    const identifier = document.getElementById('reg-identifier').value;
    const url = document.getElementById('reg-photo-url').value;
    const firstname = document.getElementById('reg-firstname').value;
    const lastname = document.getElementById('reg-lastname').value;
    const dob = document.getElementById('reg-dob').value;
    const sex = document.getElementById('reg-sex').value;
    const phone = document.getElementById('reg-phone').value;
    const height = document.getElementById('reg-height').value;
    const job = document.getElementById('reg-job').value;
    const licenses = document.getElementById('reg-licenses').value;
    
    if (!identifier) return;

    fetch(`https://${GetParentResourceName()}/registerCitizen`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ 
            identifier: identifier, 
            url: url,
            firstname: firstname,
            lastname: lastname,
            dob: dob,
            sex: sex,
            phone: phone,
            height: height,
            job: job,
            licenses: licenses
        })
    }).then(resp => resp.json()).then(success => {
        showPage('search-person');
        searchPerson(); 
        // Reset form for next time
        document.getElementById('register-form-container').style.display = 'none';
        document.getElementById('register-form-placeholder').style.display = 'flex';
        document.getElementById('register-results').innerHTML = "<p style='text-align: center; color: #666;'>Les resultats s'afficheront ici.</p>";
        document.getElementById('register-search-input').value = '';
        
        console.log("Citoyen recense (et mis à jour) avec succès.");
    });
}

let currentMugshotIdentifier = null;

function updateMugshot(identifier) {
    currentMugshotIdentifier = identifier;
    
    // Try to get current image
    const img = document.querySelector('.profile-avatar-circle img');
    let currentUrl = '';
    if (img && img.src && !img.src.includes('default_avatar') && !img.src.includes('placeholder')) {
        currentUrl = img.src;
    }

    const input = document.getElementById('mugshot-url-input');
    input.value = currentUrl;
    updateMugshotPreview(currentUrl);
    
    document.getElementById('mugshot-update-modal').style.display = 'flex';
    // Small timeout to ensure modal is visible before focusing
    setTimeout(() => {
        input.focus();
        input.select();
    }, 100);
}

function updateMugshotPreview(url) {
    const img = document.getElementById('mugshot-preview');
    if (url && url.length > 5) {
        img.src = url;
        img.style.display = 'block';
        img.onerror = () => { img.style.display = 'none'; };
    } else {
        img.style.display = 'none';
    }
}

function submitMugshotUpdate() {
    const url = document.getElementById('mugshot-url-input').value;
    if (!currentMugshotIdentifier) return;

    const btn = document.querySelector('#mugshot-update-modal button');
    btn.disabled = true;

    fetch(`https://${GetParentResourceName()}/updateMugshot`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ identifier: currentMugshotIdentifier, url: url })
    }).then(resp => resp.json()).then(success => {
        btn.disabled = false;
        if (success) {
            closeModal('mugshot-update-modal');
            
            // Refresh profile image in view immediately
            const profileImg = document.querySelector('.profile-avatar-circle img');
            if (profileImg) {
                profileImg.src = url || 'assets/default_avatar.png';
            }
        }
    }).catch(err => {
        console.error(err);
        btn.disabled = false;
    });
}

function loadConvictions(identifier) {
    fetch(`https://${GetParentResourceName()}/getConvictions`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ identifier: identifier })
    }).then(resp => resp.json()).then(data => {
        const container = document.getElementById('convictions-list');
        container.innerHTML = '';
        if (data.length === 0) {
            container.innerHTML = '<p style="color: #666; font-style: italic;">Aucune mention au casier judiciaire.</p>';
            return;
        }

        // Sort by date desc
        data.sort((a, b) => new Date(b.created_at) - new Date(a.created_at));

        data.forEach(c => {
            const div = document.createElement('div');
            // Paper style item
            div.style.border = '1px dotted #ccc'; 
            div.style.padding = '15px';
            div.style.marginBottom = '15px';
            div.style.borderRadius = '4px';
            div.style.position = 'relative';

            const dateStr = formatDateFR(c.created_at);
            
            div.innerHTML = `
                <p style="font-weight: bold; margin: 0 0 10px 0; color: #000;">Le ${dateStr}</p>
                <ul style="padding-left: 20px; margin: 0; color: #333; list-style-type: disc;">
                    <li><span style="font-weight: 500;">${c.offense}</span> <span style="color: #666; font-size: 0.9em;">(${c.sentence})</span></li>
                </ul>
            `;
            container.appendChild(div);
        });
    });
}

function deleteConviction(id, identifier) {
    // Prompt removed
    
    fetch(`https://${GetParentResourceName()}/deleteConviction`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ id: id, username: currentUsername })
    }).then(resp => resp.json()).then(success => {
        if (success) {
            loadConvictions(identifier);
        } else {
            console.error("Erreur: Impossible de supprimer (Permission manquante ?)");
        }
    });
}

function searchPlate() {
    const query = document.getElementById('search-plate-input').value;
    fetch(`https://${GetParentResourceName()}/searchPlate`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ query: query })
    }).then(resp => resp.text()).then(text => {
        let data = text ? JSON.parse(text) : [];
        // Ensure data is an array (handle {} from empty Lua tables)
        if (!Array.isArray(data)) {
            data = [];
        }
        const container = document.getElementById('plate-results');
        container.innerHTML = '';
        if (data.length === 0) {
            container.innerHTML = '<p>Aucun resultat.</p>';
            return;
        }
        data.forEach(v => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.borderLeft = '4px solid #a3be8c';
            div.style.cursor = 'pointer';
            const ownerName = (v.firstname && v.lastname) ? `${v.firstname} ${v.lastname}` : 'Inconnu';
            
            div.innerHTML = `
                <div style="display: flex; justify-content: space-between; align-items: center;">
                    <div>
                        <h4 style="margin: 0 0 2px 0; color: #a3be8c;"><i class="fas fa-car"></i> ${v.plate}</h4>
                        <p style="margin: 0; font-size: 0.9em; color: #d8dee9;"><i class="fas fa-user"></i> ${ownerName}</p>
                    </div>
                    <i class="fas fa-chevron-right" style="color: #4c566a;"></i>
                </div>
            `;
            div.addEventListener('click', function() {
                console.log('Opening vehicle details for:', v.plate);
                openVehicleDetails(v.plate);
            });
            container.appendChild(div);
        });
    });
}

function loadHomeData() {
    // loadReports('recent-reports-list', 5); // Removed as requested
    loadDispatchBolos();
    loadWarrants('active-warrants-list', 5);
    loadOfficerProfile();
}

function loadDispatchBolos() {
    fetch(`https://${GetParentResourceName()}/getDispatchBolos`, {
        method: 'POST',
        body: JSON.stringify({})
    }).then(resp => resp.json()).then(data => {
        const container = document.getElementById('dispatch-bolos-list');
        if(!container) return;
        container.innerHTML = '';

        if ((!data.citizens || data.citizens.length === 0) && (!data.vehicles || data.vehicles.length === 0)) {
            container.style.display = 'none';
            return;
        }
        
        container.style.display = 'block';

        // Citizens
        if (data.citizens && data.citizens.length > 0) {
            data.citizens.forEach(c => {
                const div = document.createElement('div');
                div.className = 'result-item';
                div.style.borderLeft = '4px solid #e74c3c'; // Red for citizen
                div.style.marginBottom = '5px';
                div.innerHTML = `
                    <div style="display: flex; justify-content: space-between;">
                        <h4 style="margin:0; color: #e74c3c;"><i class="fas fa-user"></i> ${c.first_name} ${c.last_name}</h4>
                        <span style="font-size: 0.8em; color: #888;">${c.author || 'Inconnu'}</span>
                    </div>
                    <p style="margin: 2px 0; font-size: 0.9em;">${c.reason}</p>
                    ${c.description ? `<p style="margin: 0; font-size: 0.8em; color: #aaa;">${c.description}</p>` : ''}
                `;
                container.appendChild(div);
            });
        }

        // Vehicles
        if (data.vehicles && data.vehicles.length > 0) {
            data.vehicles.forEach(v => {
                const div = document.createElement('div');
                div.className = 'result-item';
                div.style.borderLeft = '4px solid #3498db'; // Blue for vehicle
                div.style.marginBottom = '5px';
                div.innerHTML = `
                    <div style="display: flex; justify-content: space-between;">
                        <h4 style="margin:0; color: #3498db;"><i class="fas fa-car"></i> ${v.plate} (${v.model})</h4>
                        <span style="font-size: 0.8em; color: #888;">${v.author || 'Inconnu'}</span>
                    </div>
                    <p style="margin: 2px 0; font-size: 0.9em;">${v.reason}</p>
                    ${v.location ? `<p style="margin: 0; font-size: 0.8em; color: #aaa;">Loc: ${v.location}</p>` : ''}
                `;
                container.appendChild(div);
            });
        }
    });
}

function loadOfficerProfile() {
    fetch(`https://${GetParentResourceName()}/getOfficerProfile`, {
        method: 'POST',
        body: JSON.stringify({})
    }).then(resp => resp.json()).then(data => {
        if (!data || Object.keys(data).length === 0) return;
        
        // Populate Home Display
        document.getElementById('home-matricule').innerText = data.matricule || 'N/A';
        document.getElementById('home-firstname').innerText = data.firstname || 'N/A';
        document.getElementById('home-lastname').innerText = data.lastname || 'N/A';
        document.getElementById('home-dob').innerText = data.dob || 'N/A';
        document.getElementById('home-phone').innerText = data.phone || 'N/A';
        document.getElementById('home-email').innerText = data.email || 'N/A';
        
        // Populate Personal Note
        const noteArea = document.getElementById('officer-personal-note');
        if (noteArea) {
            noteArea.value = data.note || '';
        }
    });
}

function saveOfficerNote() {
    const note = document.getElementById('officer-personal-note').value;
    const btn = document.querySelector('button[onclick="saveOfficerNote()"]');
    
    if (btn) {
        const originalText = btn.innerText;
        btn.innerText = "Sauvegarde...";
        btn.disabled = true;
        
        fetch(`https://${GetParentResourceName()}/saveOfficerNote`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify(note)
        }).then(resp => resp.json()).then(success => {
            btn.disabled = false;
            if (success) {
                btn.innerText = "Sauvegarde !";
                setTimeout(() => btn.innerText = originalText, 2000);
            } else {
                btn.innerText = "Erreur";
                setTimeout(() => btn.innerText = originalText, 2000);
            }
        });
    }
}

function openOfficerProfileModal() {
    // Fetch fresh data to populate edit form
    fetch(`https://${GetParentResourceName()}/getOfficerProfile`, {
        method: 'POST',
        body: JSON.stringify({})
    }).then(resp => resp.json()).then(data => {
        if (!data) return;
        
        document.getElementById('edit-matricule').value = data.matricule || '';
        document.getElementById('edit-firstname').value = data.firstname || '';
        document.getElementById('edit-lastname').value = data.lastname || '';
        document.getElementById('edit-dob').value = data.dob || '';
        document.getElementById('edit-phone').value = data.phone || '';
        document.getElementById('edit-email').value = data.email || '';
        
        document.getElementById('officer-profile-modal').style.display = 'flex';
    });
}

function submitOfficerProfile() {
    const matricule = document.getElementById('edit-matricule').value;
    const firstname = document.getElementById('edit-firstname').value;
    const lastname = document.getElementById('edit-lastname').value;
    const dob = document.getElementById('edit-dob').value;
    const phone = document.getElementById('edit-phone').value;
    
    // Disable button to prevent double clicks
    const btn = document.querySelector('#officer-profile-modal button');
    if(btn) btn.disabled = true;

    fetch(`https://${GetParentResourceName()}/updateOfficerProfile`, {
        method: 'POST',
        body: JSON.stringify({
            matricule: matricule,
            firstname: firstname,
            lastname: lastname,
            dob: dob,
            phone: phone
        })
    })
    .then(resp => resp.json())
    .then(success => {
        if(btn) btn.disabled = false;
        if (success) {
            closeModal('officer-profile-modal');
            loadOfficerProfile(); // Refresh display
        } else {
            console.error("Erreur lors de la mise à jour.");
        }
    })
    .catch(err => {
        if(btn) btn.disabled = false;
        console.error("Error submitting profile:", err);
    });
}

let currentReportsData = {};
let allReports = [];
let currentReportTypeFilter = null;

function loadReports(targetId = 'reports-list-full', limit = 100) {
    fetch(`https://${GetParentResourceName()}/getReports`, {
        method: 'POST',
        body: JSON.stringify({ limit: limit })
    }).then(resp => {
        if (!resp.ok) return [];
        return resp.json();
    }).then(data => {
        if (!data || !Array.isArray(data)) data = [];
        allReports = data;
        currentReportsData = {}; // Reset
        
        data.forEach(r => {
            currentReportsData[r.id] = r;
        });
        
        filterReports(); // Apply filters (search + type)
    });
}

function renderReports(reports, targetId = 'reports-list-full') {
    const container = document.getElementById(targetId);
    container.innerHTML = '';
    
    if (reports.length === 0) {
        container.innerHTML = '<p>Aucun rapport trouve.</p>';
        return;
    }
    
    reports.forEach(r => {
        let displayType = "Rapport";
        let jsonData = null;
        try {
            jsonData = JSON.parse(r.description);
            if (jsonData.type) {
                if (jsonData.type === 'operation') displayType = jsonData.opIncidentType || 'Opération';
                else if (jsonData.type === 'incident') displayType = jsonData.opIncidentType || 'Incident';
                else if (jsonData.type === 'arrest') displayType = 'Arrestation';
                else if (jsonData.type === 'plainte') displayType = 'Plainte';
                else if (jsonData.type === 'deposition') displayType = 'Déposition';
                else if (jsonData.type === 'dossier') displayType = 'Dossier Criminel';
                else displayType = jsonData.type;
            }
        } catch (e) {
            displayType = r.title.split('-')[0].trim();
        }

        const div = document.createElement('div');
        div.className = 'result-item';
        div.style.borderLeft = '4px solid #5e81ac';
        div.style.cursor = 'pointer';
        div.onclick = () => openArrestReportDetails(r.id);
        
        div.innerHTML = `
            <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                <div style="flex-grow: 1;">
                    <div style="display: flex; align-items: center; gap: 10px; margin-bottom: 4px;">
                        <span style="background: #4c566a; color: white; padding: 2px 6px; border-radius: 4px; font-size: 0.75em;">#${r.id}</span>
                        <h4 style="margin: 0; color: #eceff4;">${displayType}</h4>
                    </div>
                    <div style="font-size: 0.85em; color: #d8dee9; display: flex; gap: 15px;">
                        <span><i class="fas fa-user-edit"></i> ${r.author}</span>
                        <span><i class="far fa-clock"></i> ${formatDateFR(r.created_at)}</span>
                    </div>
                </div>
                <div style="display: flex; gap: 5px;">
                    <button class="action-btn small-btn" onclick="event.stopPropagation(); openEditReportModal(${r.id})" style="background: #4c566a; width: 30px; height: 30px; display: flex; align-items: center; justify-content: center; border-radius: 4px;" title="Modifier"><i class="fas fa-edit" style="color: #d08770;"></i></button>
                    <button class="action-btn small-btn" onclick="event.stopPropagation(); deleteReport(${r.id})" style="background: #4c566a; width: 30px; height: 30px; display: flex; align-items: center; justify-content: center; border-radius: 4px;" title="Supprimer"><i class="fas fa-trash" style="color: #bf616a;"></i></button>
                </div>
            </div>
        `;
        container.appendChild(div);
    });
}

function filterReports() {
    const query = document.getElementById('report-search-input').value.toLowerCase();
    
    const filtered = allReports.filter(r => {
        let rType = null;
        let rDesc = r.description;
        
        // Try to parse type from description
        try {
            const data = JSON.parse(r.description);
            if (data.type) rType = data.type;
            if (data.description) rDesc = data.description;
        } catch (e) {}

        // 1. Check Type Filter
        if (currentReportTypeFilter) {
            if (rType !== currentReportTypeFilter) return false;
        }

        // RESTRICTION: Incident Reports
        // Only 'etatmajor' can see all incident reports. Others only see their own.
        if (rType === 'incident') {
            if (currentUserRank !== 'etatmajor') {
                if (r.author !== currentUsername) {
                    return false;
                }
            }
        }

        // 2. Check Search Query
        return (r.title && r.title.toLowerCase().includes(query)) || 
               (rDesc && rDesc.toLowerCase().includes(query)) ||
               (r.author && r.author.toLowerCase().includes(query));
    });
    
    renderReports(filtered);
}

function deleteReport(id) {
    console.log("Attempting to delete report with ID:", id);
    // Prompt removed
    
    fetch(`https://${GetParentResourceName()}/deleteReport`, {
        method: 'POST',
        body: JSON.stringify({ id: id })
    }).then(resp => {
        console.log("Delete response status:", resp.status);
        if (!resp.ok) return {};
        return resp.text().then(text => text ? JSON.parse(text) : {});
    }).then(resp => {
        console.log("Delete success:", resp);
        loadReports();
        if (currentPersonIdentifier) {
            loadArrestReports(currentPersonIdentifier);
            loadArrestDossiers(currentPersonIdentifier);
            loadArrestPlaintes(currentPersonIdentifier);
        }
    }).catch(err => {
        console.error("Erreur suppression:", err);
        loadReports();
        if (currentPersonIdentifier) {
            loadArrestReports(currentPersonIdentifier);
            loadArrestDossiers(currentPersonIdentifier);
            loadArrestPlaintes(currentPersonIdentifier);
        }
    });
}

function deleteTicket(id) {
    console.log("Attempting to delete ticket with ID:", id);
    // Confirmation removed
    
    fetch(`https://${GetParentResourceName()}/deleteTicket`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ id: id })
    }).then(resp => {
        if (!resp.ok) return {};
        return resp.text().then(text => text ? JSON.parse(text) : {});
    }).then(resp => {
        console.log("Delete ticket success:", resp);
        if (currentPersonIdentifier) {
            loadTickets(currentPersonIdentifier);
        }
    }).catch(err => {
        console.error("Erreur suppression ticket:", err);
    });
}

function loadWarrants(targetId = 'warrants-list-full', limit = 100) {
    fetch(`https://${GetParentResourceName()}/getWarrants`, {
        method: 'POST',
        body: JSON.stringify({ limit: limit })
    }).then(resp => {
        if (!resp.ok) return [];
        return resp.json();
    }).then(data => {
        if (!data || !Array.isArray(data)) data = [];
        const container = document.getElementById(targetId);
        container.innerHTML = '';
        if (data.length === 0) {
            container.innerHTML = '<p>Aucun mandat actif.</p>';
            return;
        }
        data.forEach(w => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.borderLeft = '4px solid #bf616a'; // Red for warrant
            
            div.innerHTML = `
                <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 5px;">
                    <h4 style="margin: 0; color: #bf616a;"><i class="fas fa-gavel"></i> ${w.target_name}</h4>
                    <span style="font-size: 0.8em; color: #8891a0;">${formatDateFR(w.created_at)}</span>
                </div>
                <p style="margin: 0; font-size: 0.9em; color: #d8dee9;">${w.reason}</p>
            `;
            container.appendChild(div);
        });
    });
}

// Arrest Report Variables
let currentArrestOfficers = [];
let currentLegalPersons = [];
let currentArrestCharges = [];
let currentArrestVehicles = [];
let currentArrestWeapons = [];
let currentArrestPhotos = [];
let currentOperationHostages = [];

function updateReportModalLayout(type) {
    console.log("updateReportModalLayout called with type:", type);
    
    // Update Modal Title
    const titleEl = document.getElementById('arrest-modal-title');
    if (titleEl) {
        let title = "Rapport d'Arrestation";
        if (type === 'dossier') title = "Dossier d'Arrestation (Délit Majeur)";
        else if (type === 'plainte') title = "Encoder une plainte";
        else if (type === 'deposition') title = "Encoder une deposition";
        else if (type === 'operation') title = "Créer un rapport d'opération";
        else if (type === 'incident') title = "Rapport d'Incident";
        titleEl.innerText = title;
    }

    // Elements
    const groupDateDossier = document.getElementById('group-date-dossier');
    const rowForce = document.getElementById('row-force');
    const rowPossession = document.getElementById('row-possession');
    const rowOfficers = document.getElementById('row-officers');
    const groupAgentsDossier = document.getElementById('group-agents-dossier');
    const groupStation = document.getElementById('group-station');
    const rowVehiclesWeapons = document.getElementById('row-vehicles-weapons');
    const rowLegal = document.getElementById('row-legal');
    const rowPlainteReason = document.getElementById('row-plainte-reason');
    const rowPlainteStatus = document.getElementById('row-plainte-status');
    const rowDepositionReason = document.getElementById('row-deposition-reason');
    const groupDateRights = document.getElementById('group-date-rights');
    const rowPhotos = document.getElementById('row-photos');
    const rowCharges = document.getElementById('row-charges');
    const rowReport = document.getElementById('row-report');
    
    // Operation specific elements
    const groupIncidentType = document.getElementById('group-incident-type');
    const rowHostages = document.getElementById('row-hostages');
    const groupOperationLocation = document.getElementById('group-operation-location');
    const groupOperationDemands = document.getElementById('group-operation-demands');
    const rowOperationLeads = document.getElementById('row-operation-leads');

    // Default: Reset ALL optional display styles to NONE
    if(groupDateDossier) groupDateDossier.style.display = 'none';
    if(rowForce) rowForce.style.display = 'none';
    if(rowPossession) rowPossession.style.display = 'none';
    if(groupStation) groupStation.style.display = 'none';
    if(groupAgentsDossier) groupAgentsDossier.style.display = 'none';
    if(rowVehiclesWeapons) rowVehiclesWeapons.style.display = 'none';
    if(rowLegal) rowLegal.style.display = 'none';
    if(rowPlainteReason) rowPlainteReason.style.display = 'none';
    if(rowPlainteStatus) rowPlainteStatus.style.display = 'none';
    if(rowDepositionReason) rowDepositionReason.style.display = 'none';
    if(rowCharges) rowCharges.style.display = 'none';
    
    // Operation Reset
    if(groupIncidentType) groupIncidentType.style.display = 'none';
    if(rowHostages) rowHostages.style.display = 'none';
    if(groupOperationLocation) groupOperationLocation.style.display = 'none';
    if(groupOperationDemands) groupOperationDemands.style.display = 'none';
    if(rowOperationLeads) rowOperationLeads.style.display = 'none';

    // Reset Labels to Default (Arrest)
    if(groupDateRights) {
        const label = groupDateRights.querySelector('label');
        if(label) label.innerText = "Date et heure lecture des droits *";
    }
    if(rowOfficers) {
        const label = rowOfficers.querySelector('label');
        if(label) label.innerText = "Agent impliquée :";
        if(rowOfficers.style) rowOfficers.style.display = 'block';
        
        // Reset position to before rowLegal (standard spot)
        if(rowLegal && rowLegal.parentNode) {
             rowLegal.parentNode.insertBefore(rowOfficers, rowLegal);
        }
    }
    if(rowPhotos) {
        const label = rowPhotos.querySelector('label');
        if(label) label.innerText = "Dossier Photo :";
    }
    if(rowReport) {
        const label = rowReport.querySelector('label');
        if(label) label.innerText = "Rapport :";
    }

    if (type === 'dossier') {
        // Dossier Layout (Detailed)
        if(groupDateDossier) groupDateDossier.style.display = 'block';
        if(rowForce) rowForce.style.display = 'block';
        
        if(groupStation) groupStation.style.display = 'block';
        if(groupAgentsDossier) groupAgentsDossier.style.display = 'block';
        if(rowVehiclesWeapons) rowVehiclesWeapons.style.display = 'flex';
        if(rowLegal) rowLegal.style.display = 'block';
        if(rowCharges) rowCharges.style.display = 'block';
        
        // Move Officers to Row 2 Right (inside group-agents-dossier)
        if(rowOfficers && groupAgentsDossier) {
             groupAgentsDossier.appendChild(rowOfficers);
             const label = rowOfficers.querySelector('label');
             if(label) label.innerText = "Agents impliqués :";
        }

    } else if (type === 'arrest') {
        // Arrest Report Layout (Simplified)
        if(rowPossession) rowPossession.style.display = 'block';
        if(groupStation) groupStation.style.display = 'block';
        if(rowVehiclesWeapons) rowVehiclesWeapons.style.display = 'flex';
        if(rowLegal) rowLegal.style.display = 'block';
        if(rowCharges) rowCharges.style.display = 'block';

    } else if (type === 'plainte') {
         // Plainte Layout
         if(rowPlainteReason) rowPlainteReason.style.display = 'flex';
         if(rowPlainteStatus) rowPlainteStatus.style.display = 'block';

         // Update Labels
         if(groupDateRights) {
            const label = groupDateRights.querySelector('label');
            if(label) label.innerText = "Date et heure";
         }
         if(rowOfficers) {
             const label = rowOfficers.querySelector('label');
             if(label) label.innerText = "Officiers en charge";
         }
         if(rowPhotos) {
             const label = rowPhotos.querySelector('label');
             if(label) label.innerText = "Photos preuves :";
         }
         if(rowReport) {
             const label = rowReport.querySelector('label');
             if(label) label.innerText = "Description de la plainte :";
         }
    } else if (type === 'incident') {
         // Incident Layout
         if(groupIncidentType) groupIncidentType.style.display = 'block';
         
         // Hide unnecessary
         if(rowPossession) rowPossession.style.display = 'none';
         if(rowLegal) rowLegal.style.display = 'none';
         if(rowCharges) rowCharges.style.display = 'none';
         if(rowVehiclesWeapons) rowVehiclesWeapons.style.display = 'none';
         if(groupStation) groupStation.style.display = 'none';

         // Update Labels
         if(groupDateRights) {
            const label = groupDateRights.querySelector('label');
            if(label) label.innerText = "Date et heure";
         }
         if(rowReport) {
             const label = rowReport.querySelector('label');
             if(label) label.innerText = "Rapport complet *";
         }
         if(rowPhotos) {
            const label = rowPhotos.querySelector('label');
            if(label) label.innerText = "Photos";
         }
    } else if (type === 'deposition') {
        // Deposition Layout
        if(groupStation) groupStation.style.display = 'block'; // Show station
        if(rowDepositionReason) rowDepositionReason.style.display = 'block';

        // Update Labels
        if(groupDateRights) {
           const label = groupDateRights.querySelector('label');
           if(label) label.innerText = "Date et heure *";
        }
        if(rowPhotos) {
            const label = rowPhotos.querySelector('label');
            if(label) label.innerText = "Photos preuves :";
        }
        if(rowReport) {
             const label = rowReport.querySelector('label');
             if(label) label.innerText = "Corps de la deposition *";
        }
        if(rowOfficers) rowOfficers.style.display = 'none'; 
   } else if (type === 'operation') {
        // Operation Layout
        if(groupDateRights) {
            const label = groupDateRights.querySelector('label');
            if(label) label.innerText = "Date et heure";
        }
        if(groupIncidentType) groupIncidentType.style.display = 'block';
        if(rowHostages) rowHostages.style.display = 'block';
        if(groupOperationLocation) groupOperationLocation.style.display = 'block';
        if(groupOperationDemands) groupOperationDemands.style.display = 'block';
        if(rowOperationLeads) rowOperationLeads.style.display = 'flex';
        
        if(rowOfficers) {
              const label = rowOfficers.querySelector('label');
              if(label) label.innerText = "Officiers impliqués";
              // Move before Hostages for Operation
              if(rowHostages && rowHostages.parentNode) {
                 rowHostages.parentNode.insertBefore(rowOfficers, rowHostages);
              }
         }
         
         if(rowReport) {
             const label = rowReport.querySelector('label');
             if(label) label.innerText = "Rapport complet *";
        }
        if(rowPhotos) {
            const label = rowPhotos.querySelector('label');
            if(label) label.innerText = "Photos";
        }
   }
}

let currentReportType = 'arrest';

function switchModalTab(tabId) {
    // Hide all tab contents
    document.querySelectorAll('.modal-tab-content').forEach(el => el.style.display = 'none');
    // Remove active class from all tabs
    document.querySelectorAll('.modal-tab').forEach(el => el.classList.remove('active'));

    // Show selected tab content
    const content = document.getElementById(tabId);
    if (content) content.style.display = 'block';
    
    // Add active class to clicked tab
    const btn = document.querySelector(`.modal-tab[onclick="switchModalTab('${tabId}')"]`);
    if(btn) btn.classList.add('active');
}

function openNewReportModal(type = 'arrest') {
    console.log("openNewReportModal called with type:", type);
    currentReportType = type;
    
    updateReportModalLayout(type);
    
    // Reset to first tab
    setTimeout(() => {
        if(document.querySelector('.modal-tab')) {
            switchModalTab('tab-info');
        }
    }, 100);

    try {
        // Reset all arrays
        currentArrestOfficers = [];
        currentLegalPersons = [];
        currentArrestCharges = [];
        currentArrestVehicles = [];
        currentArrestWeapons = [];
        currentArrestPhotos = [];
        currentOperationHostages = [];
        
        // Reset form fields
        const reportIdInput = document.getElementById('arrest-report-id');
        if(reportIdInput) reportIdInput.value = '';
        
        const now = new Date();
        const dateStr = formatDateFR(now);
        const dateInput = document.getElementById('arrest-date');
        if(dateInput) dateInput.value = dateStr;

        const possessionInput = document.getElementById('arrest-possession');
        if(possessionInput) possessionInput.value = '';

        const stationInput = document.getElementById('arrest-station');
        if(stationInput) stationInput.value = '';
        
        const officersSelect = document.getElementById('arrest-officers-select');
        if(officersSelect) officersSelect.innerHTML = '<option value="">Selectionnez les agents...</option>';
        
        const negoSelect = document.getElementById('operation-lead-nego');
        if(negoSelect) negoSelect.innerHTML = '<option value="">Ajoutez le lead négociateur</option>';
        
        const terrainSelect = document.getElementById('operation-lead-terrain');
        if(terrainSelect) terrainSelect.innerHTML = '<option value="">Ajoutez le lead terrain</option>';

        // Populate officers
        const resourceName = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'police_mdt';
        fetch(`https://${resourceName}/getPoliceForce`, {
            method: 'POST',
            body: JSON.stringify({})
        }).then(resp => resp.json()).then(data => {
            const select = document.getElementById('arrest-officers-select');
            const nego = document.getElementById('operation-lead-nego');
            const terrain = document.getElementById('operation-lead-terrain');
            
            if(data) {
                data.forEach(officer => {
                    const opt = `<option value="${officer.firstname} ${officer.lastname}">${officer.grade_label} ${officer.firstname} ${officer.lastname}</option>`;
                    if(select) select.innerHTML += opt;
                    if(nego) nego.innerHTML += opt;
                    if(terrain) terrain.innerHTML += opt;
                });
            }
        }).catch(err => console.error("Error fetching police force:", err));

        const officersList = document.getElementById('arrest-officers-list');
        if(officersList) officersList.innerHTML = '';
        
        const legalName = document.getElementById('legal-name');
        if(legalName) legalName.value = '';
        const legalRole = document.getElementById('legal-role');
        if(legalRole) legalRole.value = '';
        const legalList = document.getElementById('legal-persons-list');
        if(legalList) legalList.innerHTML = '';
        
        const reportContent = document.getElementById('arrest-report-content');
        if(reportContent) reportContent.innerHTML = '';
        
        const photoArea = document.getElementById('arrest-photo-area');
        if(photoArea) photoArea.innerHTML = 'Coller des images (CTRL + V)';
        const photoPreview = document.getElementById('arrest-photos-preview');
        if(photoPreview) photoPreview.innerHTML = '';
        
        const chargesSelect = document.getElementById('arrest-charges-select');
        if (chargesSelect) {
            chargesSelect.innerHTML = '<option value="">Selectionnez les charges...</option>';
            
            // Combine both lists
            const allCharges = [...TRAFFIC_CHARGES, ...CRIMINAL_CHARGES];
            
            if (typeof allCharges !== 'undefined') {
                allCharges.forEach((charge, index) => {
                    chargesSelect.innerHTML += `<option value="${index}">${charge.label} (${charge.amount}$)</option>`;
                });
            } else {
                console.error("Charges are undefined");
            }
        }
        const chargesList = document.getElementById('arrest-charges-list');
        if(chargesList) chargesList.innerHTML = '';
        
        const fineScale = document.getElementById('arrest-fine-scale');
        if(fineScale) fineScale.value = 'nominal';
        
        const vehicleInput = document.getElementById('arrest-vehicle');
        if(vehicleInput) vehicleInput.value = '';
        const vehiclesList = document.getElementById('arrest-vehicles-list');
        if(vehiclesList) vehiclesList.innerHTML = '';
        
        const weaponInput = document.getElementById('arrest-weapon');
        if(weaponInput) weaponInput.value = '';
        const weaponsList = document.getElementById('arrest-weapons-list');
        if(weaponsList) weaponsList.innerHTML = '';

        // Reset new dossier fields
        const dateDossierInput = document.getElementById('arrest-date-dossier');
        if (dateDossierInput) dateDossierInput.value = formatDateFR(new Date());
        
        const forceCheckbox = document.getElementById('arrest-force-used');
        if (forceCheckbox) forceCheckbox.checked = false;

        // Reset Plainte fields
        const plainteReason = document.getElementById('plainte-reason');
        if(plainteReason) plainteReason.value = '';
        const plainteTarget = document.getElementById('plainte-target');
        if(plainteTarget) plainteTarget.value = '';
        const plainteStatus = document.getElementById('plainte-status');
        if(plainteStatus) plainteStatus.value = 'Non commencée';

        // Reset Deposition fields
        const depositionReason = document.getElementById('deposition-reason');
        if(depositionReason) depositionReason.value = '';

        // Reset Operation fields
        const opIncidentType = document.getElementById('operation-incident-type');
        if(opIncidentType) opIncidentType.value = '';
        const opHostagesInput = document.getElementById('operation-hostages-input');
        if(opHostagesInput) opHostagesInput.value = '';
        const opHostagesList = document.getElementById('operation-hostages-list');
        if(opHostagesList) opHostagesList.innerHTML = '';
        const opLocation = document.getElementById('operation-location');
        if(opLocation) opLocation.value = '';
        const opDemands = document.getElementById('operation-demands');
        if(opDemands) opDemands.value = '';
        const opLeadNego = document.getElementById('operation-lead-nego');
        if(opLeadNego) opLeadNego.value = '';
        const opLeadTerrain = document.getElementById('operation-lead-terrain');
        if(opLeadTerrain) opLeadTerrain.value = '';

        // Reset Evidence Locker for New Report
        const evLockerRow = document.getElementById('row-evidence-locker');
        if (evLockerRow) {
            evLockerRow.style.display = 'block';
            const evMsg = document.getElementById('evidence-locker-message');
            if (evMsg) evMsg.style.display = 'block';
            const evContainer = document.getElementById('evidence-locker-container');
            if (evContainer) evContainer.style.display = 'none';
        }

        updateArrestTotals();

        const modal = document.getElementById('arrest-report-modal');
        if(modal) {
            modal.style.display = 'flex';
            console.log("Modal displayed");
        } else {
            console.error("Modal element 'arrest-report-modal' not found");
        }
    } catch (e) {
        console.error("Error in openNewReportModal:", e);
    }
}
window.openNewReportModal = openNewReportModal;

function execCmd(command) {
    document.execCommand(command, false, null);
    document.getElementById('arrest-report-content').focus();
}

function addArrestOfficer() {
    const select = document.getElementById('arrest-officers-select');
    const value = select.value;
    if (value && !currentArrestOfficers.includes(value)) {
        currentArrestOfficers.push(value);
        renderTags('arrest-officers-list', currentArrestOfficers, 'removeArrestOfficer');
    }
    select.value = '';
}

function removeArrestOfficer(index) {
    currentArrestOfficers.splice(index, 1);
    renderTags('arrest-officers-list', currentArrestOfficers, 'removeArrestOfficer');
}

function addLegalPerson() {
    const name = document.getElementById('legal-name').value;
    const role = document.getElementById('legal-role').value;
    if (name && role) {
        currentLegalPersons.push({ name, role });
        renderLegalPersons();
        document.getElementById('legal-name').value = '';
        document.getElementById('legal-role').value = '';
    }
}

function removeLegalPerson(index) {
    currentLegalPersons.splice(index, 1);
    renderLegalPersons();
}

function renderLegalPersons() {
    const container = document.getElementById('legal-persons-list');
    container.innerHTML = '';
    currentLegalPersons.forEach((person, index) => {
        const div = document.createElement('div');
        div.className = 'list-item';
        div.innerHTML = `
            <div>
                <strong>${person.name}</strong>
                <div style="font-size: 0.8em; color: #88c0d0;">${person.role}</div>
            </div>
            <span class="remove-tag" onclick="removeLegalPerson(${index})">×</span>
        `;
        container.appendChild(div);
    });
}

function handleArrestPhotoPaste(e) {
    e.preventDefault();
    const items = (e.clipboardData || e.originalEvent.clipboardData).items;
    for (let index in items) {
        const item = items[index];
        if (item.kind === 'file') {
            const blob = item.getAsFile();
            const reader = new FileReader();
            reader.onload = function(event) {
                currentArrestPhotos.push(event.target.result);
                renderArrestPhotos();
            };
            reader.readAsDataURL(blob);
        } else if (item.kind === 'string' && item.type.match('^text/plain')) {
             item.getAsString(function(s){
                 if (s.match(/\.(jpeg|jpg|gif|png)$/) != null || s.startsWith('http')) {
                     currentArrestPhotos.push(s);
                     renderArrestPhotos();
                 }
            });
        }
    }
}

function renderArrestPhotos() {
    const container = document.getElementById('arrest-photos-preview');
    container.innerHTML = '';
    currentArrestPhotos.forEach((url, index) => {
        const div = document.createElement('div');
        div.className = 'photo-preview-item';
        div.style.backgroundImage = `url('${url}')`;
        div.onclick = () => removeArrestPhoto(index);
        container.appendChild(div);
    });
}

function removeArrestPhoto(index) {
    currentArrestPhotos.splice(index, 1);
    renderArrestPhotos();
}

function updateArrestTotals() {
    let totalFine = 0;
    let totalJailMinutes = 0;

    // Get Scale
    const scaleEl = document.getElementById('arrest-fine-scale');
    const scale = scaleEl ? scaleEl.value : 'nominal';
    
    let multiplier = 1;
    if (scale === 'max') multiplier = 3;
    else if (scale === 'min') multiplier = 0.5;

    if (currentArrestCharges) {
        currentArrestCharges.forEach(c => {
            totalFine += c.amount || 0;
            // Parse jail time HH:MM:SS
            if (c.jail && c.jail !== '00:00:00') {
                const parts = c.jail.split(':');
                if (parts.length === 3) {
                    totalJailMinutes += (parseInt(parts[0]) * 60) + parseInt(parts[1]);
                }
            }
        });
    }

    // Apply multiplier
    totalFine = Math.round(totalFine * multiplier);
    totalJailMinutes = Math.round(totalJailMinutes * multiplier);

    const fineEl = document.getElementById('arrest-total-fine');
    const jailEl = document.getElementById('arrest-total-jail');
    
    if (fineEl) fineEl.innerText = `${totalFine} $`;
    if (jailEl) jailEl.innerText = `${totalJailMinutes} mois`;
}

function addArrestCharge(index) {
    if (index === "") return;
    const allCharges = [...TRAFFIC_CHARGES, ...CRIMINAL_CHARGES];
    const charge = allCharges[index];
    currentArrestCharges.push(charge);
    renderTags('arrest-charges-list', currentArrestCharges.map(c => c.label), 'removeArrestCharge');
    document.getElementById('arrest-charges-select').value = '';
    updateArrestTotals();
}

function removeArrestCharge(index) {
    currentArrestCharges.splice(index, 1);
    renderTags('arrest-charges-list', currentArrestCharges.map(c => c.label), 'removeArrestCharge');
    updateArrestTotals();
}

function addOperationHostage() {
    const val = document.getElementById('operation-hostages-input').value;
    if(val) {
        currentOperationHostages.push(val);
        renderTags('operation-hostages-list', currentOperationHostages, 'removeOperationHostage');
        document.getElementById('operation-hostages-input').value = '';
    }
}

function removeOperationHostage(index) {
    currentOperationHostages.splice(index, 1);
    renderTags('operation-hostages-list', currentOperationHostages, 'removeOperationHostage');
}

function addArrestVehicle() {
    const val = document.getElementById('arrest-vehicle').value;
    if(val) {
        currentArrestVehicles.push(val);
        renderTags('arrest-vehicles-list', currentArrestVehicles, 'removeArrestVehicle');
        document.getElementById('arrest-vehicle').value = '';
    }
}

function removeArrestVehicle(index) {
    currentArrestVehicles.splice(index, 1);
    renderTags('arrest-vehicles-list', currentArrestVehicles, 'removeArrestVehicle');
}

function addArrestWeapon() {
    const val = document.getElementById('arrest-weapon').value;
    if(val) {
        currentArrestWeapons.push(val);
        renderTags('arrest-weapons-list', currentArrestWeapons, 'removeArrestWeapon');
        document.getElementById('arrest-weapon').value = '';
    }
}

function removeArrestWeapon(index) {
    currentArrestWeapons.splice(index, 1);
    renderTags('arrest-weapons-list', currentArrestWeapons, 'removeArrestWeapon');
}

function renderTags(containerId, items, removeFnName) {
    const container = document.getElementById(containerId);
    container.innerHTML = '';
    items.forEach((item, index) => {
        const div = document.createElement('div');
        div.className = 'tag-item';
        div.innerHTML = `
            <span>${item}</span>
            <span class="remove-tag" onclick="${removeFnName}(${index})">×</span>
        `;
        container.appendChild(div);
    });
}

function submitArrestReport() {
    try {
        const id = document.getElementById('arrest-report-id').value;
        console.log("Submitting Arrest Report. ID:", id);
        
        // Helper to safely get value
        const getVal = (id) => {
            const el = document.getElementById(id);
            return el ? el.value : '';
        };
        const getChecked = (id) => {
            const el = document.getElementById(id);
            return el ? el.checked : false;
        };

        const date = getVal('arrest-date');
        const dateDossier = getVal('arrest-date-dossier');
        const forceUsed = getChecked('arrest-force-used');
        const plainteReason = getVal('plainte-reason');
        const plainteTarget = getVal('plainte-target');
        const plainteStatus = getVal('plainte-status');
        const depositionReason = getVal('deposition-reason');
        const possession = getVal('arrest-possession');
        const station = getVal('arrest-station');
        const legalName = getVal('legal-name');
        
        // Operation fields
        const opIncidentType = getVal('operation-incident-type');
        const opLocation = getVal('operation-location');
        const opDemands = getVal('operation-demands');
        const opLeadNego = getVal('operation-lead-nego');
        const opLeadTerrain = getVal('operation-lead-terrain');

        const content = document.getElementById('arrest-report-content') ? document.getElementById('arrest-report-content').innerHTML : '';
        const fineScale = getVal('arrest-fine-scale') || 'nominal';
        
        // Construct structured data
        const reportData = {
            type: currentReportType,
            date: date,
            dateDossier: dateDossier,
            forceUsed: forceUsed,
            plainteReason: plainteReason,
            plainteTarget: plainteTarget,
            plainteStatus: plainteStatus,
            depositionReason: depositionReason,
            // Operation
            opIncidentType: opIncidentType,
            opLocation: opLocation,
            opDemands: opDemands,
            opLeadNego: opLeadNego,
            opLeadTerrain: opLeadTerrain,
            opHostages: currentOperationHostages || [],
            
            possession: possession,
            station: station,
            legal: legalName,
            officers: currentArrestOfficers || [],
            content: content,
            photos: currentArrestPhotos || [],
            charges: currentArrestCharges || [],
            fineScale: fineScale,
            vehicles: currentArrestVehicles || [],
            weapons: currentArrestWeapons || []
        };
        
        // We store the structured data as a JSON string in the description field
        let prefix = "Rapport d'Arrestation";
        if (currentReportType === 'dossier') prefix = "Dossier d'Arrestation";
        else if (currentReportType === 'plainte') prefix = "Plainte";
        else if (currentReportType === 'deposition') prefix = "Déposition";
        else if (currentReportType === 'operation') prefix = "Rapport d'Opération";
        else if (currentReportType === 'incident') prefix = "Rapport d'Incident";
        
        const title = `${prefix} - ${date}`;
        const description = JSON.stringify(reportData);

        const endpoint = id ? 'updateReport' : 'createReport';
        const body = { 
            title: title, 
            description: description,
            char_identifier: currentPersonIdentifier 
        };
        if (id) body.id = id;

        fetch(`https://${GetParentResourceName()}/${endpoint}`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify(body)
        }).then(resp => {
            console.log("Arrest report response status:", resp.status);
            if (!resp.ok) return {};
            return resp.text().then(text => text ? JSON.parse(text) : {});
        }).then(resp => {
            console.log("Arrest report success:", resp);
            
            loadReports();
            if (currentPersonIdentifier) {
                loadArrestReports(currentPersonIdentifier);
                loadArrestDossiers(currentPersonIdentifier);
                loadArrestPlaintes(currentPersonIdentifier);
                if(typeof loadArrestDepositions === 'function') loadArrestDepositions(currentPersonIdentifier);
            }

            // Handle Creation (New ID returned)
            if (resp.id) {
                // Update UI to reflect saved state without closing
                const idInput = document.getElementById('arrest-report-id');
                if(idInput) idInput.value = resp.id;
                
                // Enable Evidence Locker
                const lockerMsg = document.getElementById('evidence-locker-message');
                const lockerContainer = document.getElementById('evidence-locker-container');
                
                if (lockerMsg) lockerMsg.style.display = 'none';
                if (lockerContainer) lockerContainer.style.display = 'block';
                
                currentReportIdForEvidence = resp.id;
                loadEvidenceLocker(resp.id);
                
                // Show feedback
                const btn = document.querySelector('#arrest-report-modal .action-btn');
                if(btn) {
                    const originalText = btn.innerText;
                    btn.innerText = "Sauvegardé !";
                    btn.style.backgroundColor = "#a3be8c";
                    setTimeout(() => {
                        btn.innerText = originalText;
                        btn.style.backgroundColor = "#5e81ac";
                    }, 2000);
                }
            } else {
                // Update or no ID returned (legacy/error) -> Close modal as before
                closeModal('arrest-report-modal');
            }

        }).catch(err => {
            console.error("Erreur sauvegarde:", err);
            // Optionally show error in UI
        });
    } catch (e) {
        console.error("Critical error in submitArrestReport:", e);
    }
}

// Override openEditReportModal to handle new format
function openEditReportModal(id) {
    const report = currentReportsData[id];
    if (!report) return;
    
    try {
        const data = JSON.parse(report.description);
        if (['arrest', 'dossier', 'plainte', 'deposition', 'operation', 'incident'].includes(data.type)) {
            currentReportType = data.type;
            
            updateReportModalLayout(currentReportType);

            // It's an arrest report, populate the complex form
            document.getElementById('arrest-report-id').value = report.id;
            // The stored data.date is usually ISO or formatted string.
            // If it's ISO, formatDateFR converts it to french format.
            // If it's already french format (e.g. from previous edit), it keeps it.
            document.getElementById('arrest-date').value = formatDateFR(data.date || '');
            
            // Populate new dossier fields
            const dateDossierInput = document.getElementById('arrest-date-dossier');
            if(dateDossierInput) dateDossierInput.value = formatDateFR(data.dateDossier || '');
            
            const forceCheckbox = document.getElementById('arrest-force-used');
            if(forceCheckbox) forceCheckbox.checked = data.forceUsed || false;

            // Populate Plainte fields
            const plainteReason = document.getElementById('plainte-reason');
            if(plainteReason) plainteReason.value = data.plainteReason || '';
            const plainteTarget = document.getElementById('plainte-target');
            if(plainteTarget) plainteTarget.value = data.plainteTarget || '';
            const plainteStatus = document.getElementById('plainte-status');
            if(plainteStatus) plainteStatus.value = data.plainteStatus || 'Non commencée';

            // Populate Deposition fields
            const depositionReason = document.getElementById('deposition-reason');
            if(depositionReason) depositionReason.value = data.depositionReason || '';

            // Populate Operation fields
            const opIncidentType = document.getElementById('operation-incident-type');
            if(opIncidentType) opIncidentType.value = data.opIncidentType || '';
            const opLocation = document.getElementById('operation-location');
            if(opLocation) opLocation.value = data.opLocation || '';
            const opDemands = document.getElementById('operation-demands');
            if(opDemands) opDemands.value = data.opDemands || '';
            const opLeadNego = document.getElementById('operation-lead-nego');
            if(opLeadNego) opLeadNego.value = data.opLeadNego || '';
            const opLeadTerrain = document.getElementById('operation-lead-terrain');
            if(opLeadTerrain) opLeadTerrain.value = data.opLeadTerrain || '';
            
            currentOperationHostages = data.opHostages || [];
            renderTags('operation-hostages-list', currentOperationHostages, 'removeOperationHostage');

            document.getElementById('arrest-possession').value = data.possession || '';
            document.getElementById('arrest-station').value = data.station || '';
            
            // Handle legal as string or array (legacy)
            if (Array.isArray(data.legal)) {
                 document.getElementById('legal-name').value = data.legal.map(l => l.name).join(', ');
            } else {
                 document.getElementById('legal-name').value = data.legal || '';
            }

            currentArrestOfficers = data.officers || [];
            renderTags('arrest-officers-list', currentArrestOfficers, 'removeArrestOfficer');
            
            // currentLegalPersons = data.legal || []; // Removed legacy support for editing list
            // renderLegalPersons();
            
            document.getElementById('arrest-report-content').innerHTML = data.content || '';
            
            currentArrestPhotos = data.photos || [];
            renderArrestPhotos();
            
            currentArrestCharges = data.charges || [];
            renderTags('arrest-charges-list', currentArrestCharges.map(c => c.label), 'removeArrestCharge');
            updateArrestTotals();
            
            document.getElementById('arrest-fine-scale').value = data.fineScale || 'nominal';
            
            currentArrestVehicles = data.vehicles || [];
            renderTags('arrest-vehicles-list', currentArrestVehicles, 'removeArrestVehicle');
            
            currentArrestWeapons = data.weapons || [];
            renderTags('arrest-weapons-list', currentArrestWeapons, 'removeArrestWeapon');
            
            // Populate officer select just in case
            const resourceName = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'police_mdt';
             fetch(`https://${resourceName}/getPoliceForce`, {
                method: 'POST',
                body: JSON.stringify({})
            }).then(resp => resp.json()).then(pData => {
                const select = document.getElementById('arrest-officers-select');
                const nego = document.getElementById('operation-lead-nego');
                const terrain = document.getElementById('operation-lead-terrain');
                
                const optionHtml = (off) => `<option value="${off.firstname} ${off.lastname}">${off.grade_label} ${off.firstname} ${off.lastname}</option>`;
                
                if(select) {
                    select.innerHTML = '<option value="">Selectionnez les agents...</option>';
                    pData.forEach(officer => select.innerHTML += optionHtml(officer));
                }
                if(nego) {
                    nego.innerHTML = '<option value="">Ajoutez le lead négociateur</option>';
                    pData.forEach(officer => nego.innerHTML += optionHtml(officer));
                    if(data.opLeadNego) nego.value = data.opLeadNego;
                }
                if(terrain) {
                    terrain.innerHTML = '<option value="">Ajoutez le lead terrain</option>';
                    pData.forEach(officer => terrain.innerHTML += optionHtml(officer));
                    if(data.opLeadTerrain) terrain.value = data.opLeadTerrain;
                }
            }).catch(e => console.error("Error fetching police force in edit:", e));

            // Populate charges select
            const chargesSelect = document.getElementById('arrest-charges-select');
            if (chargesSelect) {
                chargesSelect.innerHTML = '<option value="">Selectionnez les charges...</option>';
                const allCharges = [...TRAFFIC_CHARGES, ...CRIMINAL_CHARGES];
                if (typeof allCharges !== 'undefined') {
                    allCharges.forEach((charge, index) => {
                        chargesSelect.innerHTML += `<option value="${index}">${charge.label} (${charge.amount}$)</option>`;
                    });
                }
            }

            document.getElementById('arrest-report-modal').style.display = 'flex';
            return;
        }
    } catch (e) {
        // Not JSON or not arrest report, fall back to simple view?
        // Actually we removed the simple modal logic. We should probably just show the simple one if it's not arrest.
        // But since we replaced the modal HTML, we need to handle legacy/simple reports too.
        // For now, let's assume all new reports are arrest reports or we treat them as simple text in the content area.
    }
    
    // Fallback for legacy reports: Open in Arrest modal but put description in content
    document.getElementById('arrest-report-id').value = report.id;
    document.getElementById('arrest-date').value = new Date().toISOString().slice(0, 16);
    document.getElementById('arrest-report-content').innerHTML = report.description; // Just put text here
    document.getElementById('arrest-report-modal').style.display = 'flex';
}

function openNewWarrantModal() {
    document.getElementById('warrant-modal').style.display = 'flex';
}

function openNewConvictionModal() {
    document.getElementById('conviction-modal').style.display = 'flex';
}

function closeModal(modalId) {
    document.getElementById(modalId).style.display = 'none';
    
    // If we are in paper item mode, closing the modal should close the MDT
    if (document.body.classList.contains('paper-item-mode')) {
        fetch(`https://${GetParentResourceName()}/close`, {
            method: 'POST',
            body: JSON.stringify({})
        });
    }
}

function submitReport() {
    const id = document.getElementById('report-id').value;
    const title = document.getElementById('report-title').value;
    const description = document.getElementById('report-description').value;
    
    if (!title || !description) return;

    const endpoint = id ? 'updateReport' : 'createReport';
    const body = { title: title, description: description };
    if (id) body.id = id;

    fetch(`https://${GetParentResourceName()}/${endpoint}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify(body)
    }).then(resp => {
        if (!resp.ok) return {};
        return resp.text().then(text => text ? JSON.parse(text) : {});
    }).then(resp => {
        closeModal('report-modal');
        document.getElementById('report-title').value = '';
        document.getElementById('report-description').value = '';
        document.getElementById('report-id').value = '';
        loadReports(); // Refresh list
    }).catch(err => {
        console.error("Erreur sauvegarde:", err);
    });
}

function submitWarrant() {
    const target = document.getElementById('warrant-target').value;
    const reason = document.getElementById('warrant-reason').value;

    if (!target || !reason) return;

    fetch(`https://${GetParentResourceName()}/createWarrant`, {
        method: 'POST',
        body: JSON.stringify({
            target: target,
            reason: reason
        })
    }).then(resp => resp.json()).then(resp => {
        closeModal('warrant-modal');
        document.getElementById('warrant-target').value = '';
        document.getElementById('warrant-reason').value = '';
        loadWarrants(); // Refresh list
    });
}

function submitConviction() {
    const targetId = document.getElementById('conviction-target-id').value;
    const offense = document.getElementById('conviction-offense').value;
    const sentence = document.getElementById('conviction-sentence').value;

    if (!targetId || !offense || !sentence) return;

    fetch(`https://${GetParentResourceName()}/addConviction`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({
            identifier: targetId,
            offense: offense,
            sentence: sentence
        })
    }).then(resp => resp.json()).then(resp => {
        closeModal('conviction-modal');
        document.getElementById('conviction-offense').value = '';
        document.getElementById('conviction-sentence').value = '';
        loadConvictions(targetId); // Refresh list
    });
}

function loadPoliceForce() {
    const container = document.getElementById('police-force-list');
    container.innerHTML = '<tr><td colspan="6" style="text-align: center; padding: 20px;">Chargement...</td></tr>';
    
    fetch(`https://${GetParentResourceName()}/getPoliceForce`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({})
    }).then(resp => resp.json()).then(data => {
        container.innerHTML = '';
        if (data.length === 0) {
            container.innerHTML = '<tr><td colspan="6" style="text-align: center; padding: 20px;">Aucun officier trouve.</td></tr>';
            return;
        }
        data.forEach(officer => {
            const tr = document.createElement('tr');
            tr.style.borderBottom = '1px solid #3b4252';
            tr.innerHTML = `
                <td style="padding: 10px;">${officer.matricule}</td>
                <td style="padding: 10px;">${officer.grade_label}</td>
                <td style="padding: 10px;">${officer.lastname}</td>
                <td style="padding: 10px;">${officer.firstname}</td>
                <td style="padding: 10px;">${officer.phone}</td>
                <td style="padding: 10px;">${officer.email}</td>
            `;
            container.appendChild(tr);
        });
    });
}

document.onkeyup = function(data) {
    if (data.which == 27) { // ESC key
        const modals = ['report-modal', 'warrant-modal', 'conviction-modal', 'officer-profile-modal', 'citizen-edit-modal', 'criminal-record-modal', 'traffic-ticket-modal', 'mugshot-update-modal'];
        let modalClosed = false;
        
        for (const id of modals) {
            const el = document.getElementById(id);
            if (el && el.style.display === 'flex') {
                closeModal(id);
                modalClosed = true;
                break;
            }
        }

        if (!modalClosed) {
            // If in profile section, go back to search, otherwise logout
            if (document.getElementById('citizen-profile-section').style.display !== 'none') {
                showPage('search-person');
            } else {
                logout();
            }
        }
    }
};

// Traffic Ticket Logic


let currentTicketCharges = [];

function openTrafficTicketModal() {
    // Reset fields
    document.getElementById('ticket-photo-area').innerHTML = ''; 
    document.getElementById('ticket-photo-area').style.backgroundImage = '';
    document.getElementById('ticket-photo-url').value = '';
    
    // Set date
    const now = new Date();
    const dateStr = formatDateFR(now);
    document.getElementById('ticket-date').value = dateStr;

    document.getElementById('ticket-plate').value = '';
    document.getElementById('ticket-location').value = '';
    
    // Populate charges select
    const select = document.getElementById('ticket-charges-select');
    select.innerHTML = '<option value="">Selectionnez les charges...</option>';
    TRAFFIC_CHARGES.forEach((charge, index) => {
        select.innerHTML += `<option value="${index}">${charge.label} (${charge.amount}$)</option>`;
    });

    currentTicketCharges = [];
    renderTicketCharges();

    document.getElementById('traffic-ticket-modal').style.display = 'flex';
}

function handleTicketPhotoPaste(e) {
    e.preventDefault();
    const items = (e.clipboardData || e.originalEvent.clipboardData).items;
    for (let index in items) {
        const item = items[index];
        if (item.kind === 'file') {
            const blob = item.getAsFile();
            const reader = new FileReader();
            reader.onload = function(event) {
                document.getElementById('ticket-photo-area').style.backgroundImage = `url('${event.target.result}')`;
                document.getElementById('ticket-photo-url').value = event.target.result;
            };
            reader.readAsDataURL(blob);
        } else if (item.kind === 'string' && item.type.match('^text/plain')) {
             item.getAsString(function(s){
                 if (s.match(/\.(jpeg|jpg|gif|png)$/) != null || s.startsWith('http')) {
                     document.getElementById('ticket-photo-area').style.backgroundImage = `url('${s}')`;
                     document.getElementById('ticket-photo-url').value = s;
                 }
            });
        }
    }
    document.getElementById('ticket-photo-area').innerHTML = '';
}

function addTicketCharge(index) {
    if (index === "") return;
    const charge = TRAFFIC_CHARGES[index];
    currentTicketCharges.push(charge);
    renderTicketCharges();
    document.getElementById('ticket-charges-select').value = "";
}

function removeTicketCharge(index) {
    currentTicketCharges.splice(index, 1);
    renderTicketCharges();
}

function renderTicketCharges() {
    const container = document.getElementById('selected-charges-container');
    container.innerHTML = '';
    currentTicketCharges.forEach((c, i) => {
        container.innerHTML += `<div class="charge-chip">${c.label} - ${c.amount}$ <span onclick="removeTicketCharge(${i})">&times;</span></div>`;
    });
}

function submitTrafficTicket() {
    const photoUrl = document.getElementById('ticket-photo-url').value;
    const plate = document.getElementById('ticket-plate').value;
    const location = document.getElementById('ticket-location').value;
    
    if (!plate || !location) {
        // alert("Veuillez remplir la plaque et la localisation.");
        return;
    }
    
    // if (currentTicketCharges.length === 0) {
    //     if (!confirm("Aucune charge selectionnee. Continuer ?")) return;
    // }

    const totalAmount = currentTicketCharges.reduce((acc, c) => acc + c.amount, 0);

    const btn = document.querySelector('#traffic-ticket-modal button');
    btn.disabled = true;

    // We need the current person identifier.
    if (!currentPersonIdentifier) {
        console.error("Erreur: Impossible de recuperer l'identifiant du citoyen.");
        btn.disabled = false;
        return;
    }

    fetch(`https://${GetParentResourceName()}/createTicket`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({
            target_identifier: currentPersonIdentifier,
            plate: plate,
            location: location,
            charges: currentTicketCharges,
            photo_url: photoUrl,
            amount: totalAmount
        })
    }).then(resp => resp.json()).then(success => {
        btn.disabled = false;
        if (success) {
            closeModal('traffic-ticket-modal');
            // alert("Ticket cree avec succès."); // Removed alert for smoother flow, or keep it? User didn't complain about alert.
            // Refresh tickets tab if we are in profile view
            if (document.getElementById('citizen-profile-section').style.display !== 'none') {
                loadTickets(currentPersonIdentifier);
                
                // Automatically switch to Ticket Routier tab
                const ticketTab = document.querySelector('.profile-tab[onclick*="tab-tickets"]');
                if (ticketTab) {
                    switchProfileTab(ticketTab, 'tab-tickets');
                }
            }
        } else {
            console.error("Erreur lors de la creation du ticket.");
        }
    }).catch(err => {
        console.error("Error submitting ticket:", err);
        btn.disabled = false;
        console.error("Une erreur est survenue lors de la création du ticket.");
    });
}

function loadTickets(identifier) {
    const container = document.getElementById('tab-tickets');
    container.innerHTML = '<p style="text-align: center; color: #8891a0;">Chargement...</p>';

    fetch(`https://${GetParentResourceName()}/getTickets`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({ identifier: identifier })
    }).then(resp => resp.text()).then(text => {
        const data = text ? JSON.parse(text) : [];
        container.innerHTML = '';
        if (data.length === 0) {
            container.innerHTML = '<h3 style="color: #88c0d0; margin-bottom: 10px;">Tickets Routiers</h3><p style="color: #8891a0;">Aucun ticket routier.</p>';
            return;
        }

        data.forEach(t => {
            const date = formatDateFR(t.created_at);
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.cursor = 'pointer';
            div.onclick = () => openTicketDetails(t);
            
            div.innerHTML = `
                <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                    <h4 style="color: #eceff4; margin: 0;">Rapport #${t.id}</h4>
                    <button class="action-btn small-btn" style="background-color: #bf616a; padding: 2px 6px; font-size: 0.8em;" onclick="event.stopPropagation(); deleteTicket('${t.id}')">Supprimer</button>
                </div>
                <p style="margin: 5px 0 0 0; color: #d8dee9;">Ecrit par : <span style="color: #88c0d0;">${t.author}</span></p>
                <p style="margin: 2px 0 0 0; color: #8891a0; font-size: 0.9em;">Le ${date}</p>
            `;
            container.appendChild(div);
        });
    });
}

function openTicketDetails(ticket) {
    const content = document.getElementById('ticket-details-content');
    const charges = JSON.parse(ticket.charges || '[]');
    const date = formatDateFR(ticket.created_at);

    // Name formatting
    const nameParts = (currentPersonName || 'Inconnu').split(' ');
    const lastName = nameParts.length > 1 ? nameParts.pop() : ''; 
    const firstName = nameParts.join(' ');
    
    // Rows for table
    const chargesRows = charges.map(c => `
        <tr>
            <td style="color: #5e81ac;">${c.label}</td>
            <td style="color: #bf616a; text-align: center;">1</td>
            <td style="text-align: right;">${c.amount.toFixed(2)} $</td>
            <td style="text-align: right;">00:00:00</td>
        </tr>
    `).join('');

    let photoHtml = '';
    if (ticket.photo_url) {
        photoHtml = `
            <div class="ticket-report-section-title" style="margin-top: 20px;">Photo jointe</div>
            <div class="ticket-photo-frame" style="background-image: url('${ticket.photo_url}'); cursor: pointer;" onclick="openFullScreenPhoto('${ticket.photo_url}')">
                <div class="magnify-icon"><i class="fas fa-search-plus"></i></div>
            </div>
        `;
    }

    content.innerHTML = `
        <div class="ticket-report-paper">
            <div class="ticket-report-header">
                <div class="ticket-report-logo">
                    <img src="assets/logo.png" alt="SASP" onerror="this.style.display='none'"> 
                </div>
                <div class="ticket-report-header-text">
                    <div class="ticket-report-header-dept">San Andreas State Police Department</div>
                    <div class="ticket-report-header-loc">Los Santos, San Andreas</div>
                    <div class="ticket-report-header-country">United States of America</div>
                </div>
            </div>

            <div class="ticket-report-title-bar">
                Ticket routier : ${firstName} <span style="color: #bf616a;">${lastName || firstName}</span>
            </div>

            <div class="ticket-report-section-title">Informations generales</div>
            <div class="ticket-report-info-grid">
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Redige par :</span>
                    <span class="ticket-report-value highlight">${ticket.author}</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Rapport numero :</span>
                    <span class="ticket-report-value highlight">${ticket.id}</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Date :</span>
                    <span class="ticket-report-value">Le ${date}</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Lieu :</span>
                    <span class="ticket-report-value highlight">${ticket.location}</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Plaque :</span>
                    <span class="ticket-report-value highlight">${ticket.plate}</span>
                </div>
            </div>

            <div class="ticket-report-section-title">Infractions :</div>
            <table class="ticket-report-table">
                <thead>
                    <tr>
                        <th>Charge</th>
                        <th style="text-align: center;">Quantite</th>
                        <th style="text-align: right;">Amende</th>
                        <th style="text-align: right;">Peine</th>
                    </tr>
                </thead>
                <tbody>
                    ${chargesRows}
                </tbody>
            </table>
            
            <div class="ticket-total">
                Total Amende : ${ticket.amount.toFixed(2)} $
            </div>

            ${photoHtml}

            <div class="no-print" style="margin-top: 20px; text-align: center;">
                <button class="action-btn" onclick="duplicateReportItem('ticket', ${ticket.id})">Dupliquer (Item)</button>
            </div>
        </div>
    `;
    
    document.getElementById('ticket-details-modal').style.display = 'flex';
}

// Evidence Locker Logic
let currentReportIdForEvidence = null;

function loadEvidenceLocker(reportId) {
    currentReportIdForEvidence = reportId;
    const container = document.getElementById('evidence-locker-content');
    if (!container) return;
    
    container.innerHTML = '<p style="color: #8891a0;">Chargement...</p>';

    fetch(`https://${GetParentResourceName()}/getEvidence`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ report_id: reportId })
    }).then(resp => resp.json()).then(data => {
        renderEvidenceLocker(data);
    }).catch(err => {
        console.error("Error loading evidence:", err);
        container.innerHTML = '<p style="color: #bf616a;">Erreur de chargement.</p>';
    });
}

function renderEvidenceLocker(evidenceList) {
    const container = document.getElementById('evidence-locker-content');
    if (!container) return;
    
    container.innerHTML = '';
    
    if (!evidenceList || evidenceList.length === 0) {
        container.innerHTML = '<p style="color: #8891a0; grid-column: 1/-1;">Aucune preuve dans le casier.</p>';
        return;
    }

    evidenceList.forEach(ev => {
        const div = document.createElement('div');
        div.className = 'evidence-item';
        div.style.background = '#3b4252';
        div.style.padding = '10px';
        div.style.borderRadius = '4px';
        div.style.position = 'relative';
        
        let contentHtml = '';
        if (ev.type === 'photo') {
            contentHtml = `<div style="height: 100px; background-image: url('${ev.url}'); background-size: cover; background-position: center; border-radius: 4px; margin-bottom: 5px; cursor: pointer;" onclick="window.open('${ev.url}', '_blank')"></div>`;
        } else {
            contentHtml = `<div style="height: 100px; display: flex; align-items: center; justify-content: center; background: #2e3440; border-radius: 4px; margin-bottom: 5px; color: #eceff4;"><i class="fas fa-file-alt" style="font-size: 2em;"></i></div>`;
        }

        div.innerHTML = `
            ${contentHtml}
            <div style="font-size: 0.9em; color: #eceff4; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;" title="${ev.description}">${ev.description || 'Sans description'}</div>
            <div style="font-size: 0.8em; color: #81a1c1;">${ev.type}</div>
            <button onclick="deleteEvidenceFromLocker(${ev.id})" style="position: absolute; top: 5px; right: 5px; background: rgba(191, 97, 106, 0.8); border: none; color: white; border-radius: 50%; width: 20px; height: 20px; cursor: pointer; display: flex; align-items: center; justify-content: center;">&times;</button>
        `;
        container.appendChild(div);
    });
}

function addEvidenceToLocker() {
    if (!currentReportIdForEvidence) return;
    
    const url = document.getElementById('evidence-url').value;
    const desc = document.getElementById('evidence-desc').value;
    const type = document.getElementById('evidence-type').value;
    
    if (!url) {
        return;
    }

    fetch(`https://${GetParentResourceName()}/addEvidence`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({
            report_id: currentReportIdForEvidence,
            url: url,
            description: desc,
            type: type
        })
    }).then(resp => resp.json()).then(success => {
        if (success) {
            document.getElementById('evidence-url').value = '';
            document.getElementById('evidence-desc').value = '';
            loadEvidenceLocker(currentReportIdForEvidence);
        } else {
            console.error("Erreur lors de l'ajout de la preuve.");
        }
    });
}

function deleteEvidenceFromLocker(id) {
    // Confirmation prompt removed as requested
    
    fetch(`https://${GetParentResourceName()}/deleteEvidence`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ id: id })
    }).then(resp => resp.json()).then(success => {
        if (success) {
            loadEvidenceLocker(currentReportIdForEvidence);
        } else {
            console.error("Erreur lors de la suppression.");
        }
    });
}

// ==========================================
// WEAPON CONTEXT MENU LOGIC
// ==========================================

let activeWeaponId = null;
let activeWeaponStatus = false;

function openWeaponActionMenu(id, isStolen, event) {
    if (event) {
        event.stopPropagation();
    }
    
    activeWeaponId = id;
    activeWeaponStatus = isStolen;
    
    const menu = document.getElementById('weapon-context-menu');
    const statusBtn = document.getElementById('weapon-menu-status');
    
    if (isStolen) {
        statusBtn.innerText = "Marquer comme Non volée";
        statusBtn.style.color = "#a3be8c";
    } else {
        statusBtn.innerText = "Marquer comme Volée";
        statusBtn.style.color = "#bf616a";
    }
    
    menu.style.display = 'block';
    // Position menu near the mouse cursor
    // Adjust if close to right edge
    const x = event.pageX;
    const y = event.pageY;
    
    // Simple positioning
    menu.style.left = (x - 150) + 'px'; 
    menu.style.top = y + 'px';
}

function toggleWeaponStatusFromMenu() {
    if (!activeWeaponId) return;
    
    const newStatus = !activeWeaponStatus;
    
    fetch(`https://${GetParentResourceName()}/updateWeaponStatus`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ id: activeWeaponId, is_stolen: newStatus })
    }).then(resp => resp.json()).then(success => {
        if (success) {
            loadWeaponsRegistry();
            document.getElementById('weapon-context-menu').style.display = 'none';
        } else {
            console.error("Erreur lors de la mise à jour du statut.");
        }
    });
}

// Close menu when clicking outside
window.addEventListener('click', function(e) {
    const menu = document.getElementById('weapon-context-menu');
    if (menu && menu.style.display === 'block') {
        menu.style.display = 'none';
    }
});

// Weapons Registry Logic

let weaponsRegistry = []; // Data fetched from server

function loadWeaponsRegistry() {
    fetch(`https://${GetParentResourceName()}/getWeaponsRegistry`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({})
    }).then(resp => resp.json()).then(data => {
        weaponsRegistry = data;
        const container = document.getElementById('weapons-registry-list');
        if (!container) return;
        container.innerHTML = '';
        
        weaponsRegistry.forEach(w => {
            const row = document.createElement('tr');
            row.style.borderBottom = '1px solid #3b4252';
            row.style.background = '#2e3440';
            
            // Database returns 'created_at', 'is_stolen', 'registered_by'
            const dateStr = formatDateFR(w.created_at || w.date); 
            // Handle both boolean and 0/1 from DB
            const isStolen = (w.is_stolen === true || w.is_stolen === 1 || w.stolen === true);
            const stolenStatus = isStolen
                ? '<span style="color: #bf616a; font-weight: bold;">● Volée</span>' 
                : '<span style="color: #a3be8c; font-weight: bold;">● Non volée</span>';

            row.innerHTML = `
                <td style="padding: 15px; text-align: center; cursor: pointer;" onclick="toggleWeaponDetails(${w.id})">
                    <i id="chevron-${w.id}" class="fas fa-chevron-right" style="color: #d8dee9; transition: transform 0.3s;"></i>
                </td>
                <td style="padding: 15px; text-align: center;">Le ${dateStr}</td>
                <td style="padding: 15px; text-align: center; font-family: monospace;">${w.serial}</td>
                <td style="padding: 15px; text-align: center;">${w.model}</td>
                <td style="padding: 15px; text-align: center;">${stolenStatus}</td>
                <td style="padding: 15px; text-align: center; cursor: pointer;" onclick="openWeaponActionMenu(${w.id}, ${isStolen}, event)">
                    <i class="fas fa-ellipsis-v" style="color: #d8dee9;"></i>
                </td>
            `;
            container.appendChild(row);
            
            // Details Row
            const detailsRow = document.createElement('tr');
            detailsRow.id = `details-${w.id}`;
            detailsRow.style.display = 'none';
            detailsRow.style.background = '#3b4252';
            detailsRow.innerHTML = `
                <td colspan="6" style="padding: 20px;">
                    <div style="display: flex; gap: 40px; justify-content: flex-start; padding-left: 50px;">
                        <div>
                            <p style="margin: 0; color: #88c0d0; font-size: 0.8em; text-transform: uppercase;">Propriétaire</p>
                            <p style="margin: 5px 0 0 0; color: #eceff4; font-weight: bold;">${w.owner || 'Inconnu'}</p>
                        </div>
                        <div>
                             <p style="margin: 0; color: #88c0d0; font-size: 0.8em; text-transform: uppercase;">Enregistré par</p>
                             <p style="margin: 5px 0 0 0; color: #eceff4; font-weight: bold;">${w.registered_by || 'Système'}</p>
                        </div>
                         <div>
                             <p style="margin: 0; color: #88c0d0; font-size: 0.8em; text-transform: uppercase;">Action</p>
                             <button style="background: #bf616a; border: none; color: white; padding: 5px 10px; border-radius: 4px; cursor: pointer;" onclick="deleteWeapon(${w.id})">Supprimer</button>
                        </div>
                    </div>
                </td>
            `;
            container.appendChild(detailsRow);
        });
    });
}

function toggleWeaponDetails(id) {
    const row = document.getElementById(`details-${id}`);
    const chevron = document.getElementById(`chevron-${id}`);
    if (row.style.display === 'none') {
        row.style.display = 'table-row';
        chevron.style.transform = 'rotate(90deg)';
    } else {
        row.style.display = 'none';
        chevron.style.transform = 'rotate(0deg)';
    }
}

function openWeaponRegistrationModal() {
    document.getElementById('weapon-registration-modal').style.display = 'flex';
    // Format date like "05/09/2025 23:08"
    const now = new Date();
    const day = String(now.getDate()).padStart(2, '0');
    const month = String(now.getMonth() + 1).padStart(2, '0');
    const year = now.getFullYear();
    const hours = String(now.getHours()).padStart(2, '0');
    const minutes = String(now.getMinutes()).padStart(2, '0');
    document.getElementById('reg-weapon-date').value = `${day}/${month}/${year} ${hours}:${minutes}`;
    
    // Attempt to load citizens list if not already loaded (simulated)
    loadCitizensForSelect();
}

// Dummy function to simulate loading citizens from database
function loadCitizensForSelect() {
    const select = document.getElementById('reg-weapon-owner');
    if (!select) return;
    
    // Check if already populated (more than just the placeholder)
    if (select.options.length > 1) return;

    fetch(`https://${GetParentResourceName()}/getRegisteredCitizens`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({})
    }).then(resp => resp.json()).then(citizens => {
        if (!citizens || !Array.isArray(citizens)) return;
        
        citizens.forEach(name => {
            const opt = document.createElement('option');
            opt.value = name;
            opt.innerText = name;
            select.appendChild(opt);
        });
    }).catch(err => {
        console.error("Erreur lors du chargement des citoyens:", err);
    });
}

function submitWeaponRegistration() {
    const model = document.getElementById('reg-weapon-model').value;
    const serial = document.getElementById('reg-weapon-serial').value;
    const owner = document.getElementById('reg-weapon-owner').value;
    const isCrime = document.getElementById('reg-weapon-crime').checked;
    
    if (!model || !serial) {
        console.error("Veuillez remplir au moins le modèle et le numéro de série.");
        return;
    }

    const newWeapon = {
        serial: serial,
        model: model,
        owner: owner || "Inconnu",
        is_stolen: isCrime
    };
    
    fetch(`https://${GetParentResourceName()}/addWeaponToRegistry`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(newWeapon)
    }).then(resp => resp.json()).then(success => {
        if (success) {
            loadWeaponsRegistry();
            closeModal('weapon-registration-modal');
            
            // Clear inputs
            document.getElementById('reg-weapon-model').value = '';
            document.getElementById('reg-weapon-serial').value = '';
            document.getElementById('reg-weapon-owner').value = '';
            if(document.getElementById('reg-weapon-reason')) document.getElementById('reg-weapon-reason').value = '';
            document.getElementById('reg-weapon-crime').checked = false;
        } else {
            console.error("Erreur lors de l'enregistrement de l'arme.");
        }
    });
}

function deleteWeapon(id) {
    fetch(`https://${GetParentResourceName()}/deleteWeaponFromRegistry`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ id: id })
    }).then(resp => resp.json()).then(success => {
        if (success) {
            loadWeaponsRegistry();
        } else {
            console.error("Impossible de supprimer l'arme.");
        }
    });
}

function openArrestReportDetails(id) {
    const report = currentReportsData[id];
    if (!report) return;

    let data = {};
    try {
        data = JSON.parse(report.description);
    } catch (e) {
        data = { content: report.description };
    }

    const content = document.getElementById('ticket-details-content');
    const date = formatDateFR(report.created_at);
    
    // For "Date et heure lecture des droits", we prefer the one from the form if available
    // data.date is now likely already in french format (DD/MM/YYYY HH:MM) from the new text input.
    // formatDateFR checks if it's a valid date string. If it's already "DD/MM/YYYY HH:MM", new Date() might fail or be weird.
    // So we should check if it matches the format or let formatDateFR fallback.
    const rightsDate = data.date ? formatDateFR(data.date) : date;

    // Suspect Info
    const suspectName = currentPersonName || "Inconnu";
    const suspectPhone = currentPersonPhone || "Non renseigné";

    if (data.type === 'plainte') {
        let statusColor = '#4c566a'; // default grey
        let statusIcon = '<i class="fas fa-circle"></i>';
        const pStatus = data.plainteStatus || 'Non commencé';
        
        if (pStatus.includes('Terminé') || pStatus.includes('Terminée')) {
            statusColor = '#a3be8c'; // green
            statusIcon = '<i class="fas fa-check-square"></i>';
        } else if (pStatus.includes('En cours')) {
            statusColor = '#ebcb8b'; // yellow/orange
            statusIcon = '<i class="fas fa-spinner"></i>';
        } else if (pStatus.includes('Non commencé')) {
            statusColor = '#bf616a'; // red
            statusIcon = '<i class="fas fa-times-circle"></i>';
        }

        // Photos for Plainte
        let photosHtml = '';
        if (data.photos && Array.isArray(data.photos) && data.photos.length > 0) {
            photosHtml = `<div class="ticket-report-section-title" style="margin-top: 20px;">Photos preuves</div>
                          <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 20px;">`;
            data.photos.forEach(url => {
                photosHtml += `<div style="width: 150px; height: 150px; background-image: url('${url}'); background-size: cover; background-position: center; border: 1px solid #d8dee9; cursor: pointer;" onclick="openFullScreenPhoto('${url}')"></div>`;
            });
            photosHtml += `</div>`;
        }

        content.innerHTML = `
        <div class="ticket-report-paper">
            <div class="ticket-report-header">
                <div class="ticket-report-logo">
                    <img src="assets/logo.png" alt="SASP" onerror="this.style.display='none'"> 
                </div>
                <div class="ticket-report-header-text">
                    <div class="ticket-report-header-dept">San Andreas Police Department</div>
                    <div class="ticket-report-header-loc">San Andreas State Police | Vespucci</div>
                    <div class="ticket-report-header-country">Los Santos, San Andreas</div>
                    <div class="ticket-report-header-country">United States of America</div>
                </div>
            </div>

            <div style="text-align: center; margin-top: 20px; padding-bottom: 10px; border-bottom: 2px solid #d8dee9;">
                <h2 style="margin: 0; color: #2e3440;">Plainte de ${suspectName}</h2>
                <div style="margin-top: 5px; font-size: 0.9em;">
                    Status : <span style="color: ${statusColor}; font-weight: bold;">${statusIcon} ${pStatus}</span>
                </div>
            </div>

            <div class="ticket-report-section-title" style="margin-top: 20px;">Informations générales</div>
            <div style="background: #e5e9f0; padding: 15px; border-radius: 4px; font-size: 0.95em;">
                <div style="margin-bottom: 5px; color: #4c566a;">Le ${formatDateFR(data.date)}</div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Pris par :</span>
                    <span class="ticket-report-value">${report.author} ||</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Déposé par :</span>
                    <span class="ticket-report-value">${suspectName} | ${suspectPhone}</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Contre :</span>
                    <span class="ticket-report-value">${data.plainteTarget || 'Inconnu'}</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Pour :</span>
                    <span class="ticket-report-value">${data.plainteReason || 'Non spécifié'}</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Avocats :</span>
                    <span class="ticket-report-value">${data.legal || "Pas d'avocat renseigné"}</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Statut :</span>
                    <span class="ticket-report-value" style="color: ${statusColor}; font-weight: bold;">${statusIcon} ${pStatus}</span>
                </div>
            </div>

            <div class="ticket-report-section-title" style="margin-top: 20px;">Corps de la plainte</div>
            <div style="padding: 15px; border-left: 4px solid #d8dee9; background: #f4f6f9; margin-top: 10px; white-space: pre-wrap;">${data.content}</div>

            ${photosHtml}

            <div style="text-align: center; margin-top: 40px; color: #88c0d0; font-size: 0.9em;">
                San Andreas State Police | Vespucci
            </div>
            <div class="no-print" style="margin-top: 20px; text-align: center;">
                <button class="action-btn" onclick="duplicateReportItem('plainte', ${report.id})">Dupliquer (Item)</button>
            </div>
        </div>
        `;
        document.getElementById('ticket-details-modal').style.display = 'flex';
        return;
    } else if (data.type === 'operation') {
        // Photos for Operation
        let photosHtml = '';
        if (data.photos && Array.isArray(data.photos) && data.photos.length > 0) {
             photosHtml = `<div class="ticket-report-section-title" style="margin-top: 20px;">Photos Jointes</div>
                          <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 20px;">`;
            data.photos.forEach(url => {
                photosHtml += `<div style="width: 150px; height: 150px; background-image: url('${url}'); background-size: cover; background-position: center; border: 1px solid #d8dee9; cursor: pointer;" onclick="openFullScreenPhoto('${url}')"></div>`;
            });
            photosHtml += `</div>`;
        }
        
        // Agents
        let officersHtml = '';
        if (data.officers && Array.isArray(data.officers)) {
            officersHtml = data.officers.map(o => `<li>${o}</li>`).join('');
        }

        // Hostages
        let hostagesHtml = '';
        if (data.opHostages && Array.isArray(data.opHostages)) {
            hostagesHtml = data.opHostages.map(h => `<li>${h}</li>`).join('');
        } else {
             hostagesHtml = '<li>Aucun otage</li>';
        }

        content.innerHTML = `
        <div class="ticket-report-paper">
            <div style="display: flex; align-items: flex-start; margin-bottom: 30px;">
                <div class="ticket-report-logo" style="margin-right: 20px;">
                    <img src="assets/logo.png" alt="SASP" onerror="this.style.display='none'"> 
                </div>
                 <div style="flex-grow: 1;">
                    <h1 style="margin: 0 0 10px 0; color: #2e3440; font-size: 28px;">Rapport d'opération</h1>
                    <div style="color: #4c566a; font-size: 0.95em; line-height: 1.5;">
                        <div><strong style="color: #2e3440;">Numéro :</strong> #${report.id}</div>
                        <div><strong style="color: #2e3440;">Rédacteur :</strong> ${report.author}</div>
                        <div><strong style="color: #2e3440;">Date :</strong> Le ${formatDateFR(report.created_at)}</div>
                    </div>
                </div>
            </div>

            <div class="ticket-report-section-title" style="margin-top: 20px;">Informations générales</div>
            <div style="margin-bottom: 20px; font-size: 0.95em; color: #2e3440; line-height: 1.6;">
                <div><strong style="color: #4c566a;">Lieu :</strong> ${data.opLocation || ''}</div>
                <div><strong style="color: #4c566a;">Type d'incident :</strong> ${data.opIncidentType || ''}</div>
                <div><strong style="color: #4c566a;">Lead terrain :</strong> ${data.opLeadTerrain || ''}</div>
                <div><strong style="color: #4c566a;">Lead négociateur :</strong> ${data.opLeadNego || ''}</div>
                <div><strong style="color: #4c566a;">Revendication :</strong> ${data.opDemands || ''}</div>
            </div>

            <div class="ticket-report-section-title">Agents impliqués</div>
            <ul style="margin: 10px 0 20px 20px; color: #4c566a; list-style-type: disc;">
                ${officersHtml}
            </ul>

            <div class="ticket-report-section-title">Otage(s)</div>
             <ul style="margin: 10px 0 20px 20px; color: #4c566a; list-style-type: disc;">
                ${hostagesHtml}
            </ul>

            <div class="ticket-report-section-title">Rapport détaillé</div>
            <div style="padding: 15px; border: 1px solid #e5e9f0; border-radius: 4px; color: #4c566a; margin-bottom: 20px; white-space: pre-wrap; background: #fff;">${data.content || "Aucun contenu."}</div>

            ${photosHtml}

            <div class="no-print" style="margin-top: 20px; text-align: center;">
                <button class="action-btn" onclick="duplicateReportItem('operation', ${report.id})">Dupliquer (Item)</button>
            </div>
        </div>
        `;
        document.getElementById('ticket-details-modal').style.display = 'flex';
        return;
    } else if (data.type === 'incident') {
        // Photos for Incident
        let photosHtml = '';
        if (data.photos && Array.isArray(data.photos) && data.photos.length > 0) {
             photosHtml = `<div class="ticket-report-section-title" style="margin-top: 20px;">Photos Jointes</div>
                          <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 20px;">`;
            data.photos.forEach(url => {
                photosHtml += `<div style="width: 150px; height: 150px; background-image: url('${url}'); background-size: cover; background-position: center; border: 1px solid #d8dee9; cursor: pointer;" onclick="openFullScreenPhoto('${url}')"></div>`;
            });
            photosHtml += `</div>`;
        }
        
        // Agents
        let officersHtml = '';
        if (data.officers && Array.isArray(data.officers)) {
            officersHtml = data.officers.map(o => `<li>${o}</li>`).join('');
        } else {
            officersHtml = '<li>Aucun agent spécifié</li>';
        }

        content.innerHTML = `
        <div class="ticket-report-paper">
            <div style="display: flex; align-items: flex-start; margin-bottom: 30px;">
                <div class="ticket-report-logo" style="margin-right: 20px;">
                    <img src="assets/logo.png" alt="SASP" onerror="this.style.display='none'"> 
                </div>
                 <div style="flex-grow: 1;">
                    <h1 style="margin: 0 0 10px 0; color: #2e3440; font-size: 28px;">Rapport d'incident</h1>
                    <div style="color: #4c566a; font-size: 0.95em; line-height: 1.5;">
                        <div><strong style="color: #2e3440;">Numéro :</strong> #${report.id}</div>
                        <div><strong style="color: #2e3440;">Rédacteur :</strong> ${report.author}</div>
                        <div><strong style="color: #2e3440;">Date :</strong> Le ${formatDateFR(report.created_at)}</div>
                    </div>
                </div>
            </div>

            <div class="ticket-report-section-title">Agents impliqués</div>
            <ul style="margin: 10px 0 20px 20px; color: #4c566a; list-style-type: disc;">
                ${officersHtml}
            </ul>

            <div class="ticket-report-section-title">Rapport détaillé</div>
            <div style="padding: 15px; border: 1px solid #e5e9f0; border-radius: 4px; color: #4c566a; margin-bottom: 20px; white-space: pre-wrap; background: #fff;">${data.content || "Aucun contenu."}</div>

            ${photosHtml}
        </div>
        `;
        document.getElementById('ticket-details-modal').style.display = 'flex';
        return;
    } else if (data.type === 'deposition') {
        // Photos for Deposition
        let photosHtml = '';
        if (data.photos && Array.isArray(data.photos) && data.photos.length > 0) {
            photosHtml = `<div class="ticket-report-section-title" style="margin-top: 20px;">Photos preuves</div>
                          <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 20px;">`;
            data.photos.forEach(url => {
                photosHtml += `<div style="width: 150px; height: 150px; background-image: url('${url}'); background-size: cover; background-position: center; border: 1px solid #d8dee9; cursor: pointer;" onclick="openFullScreenPhoto('${url}')"></div>`;
            });
            photosHtml += `</div>`;
        }

        content.innerHTML = `
        <div class="ticket-report-paper">
            <div class="ticket-report-header">
                <div class="ticket-report-logo">
                    <img src="assets/logo.png" alt="SASP" onerror="this.style.display='none'"> 
                </div>
                <div class="ticket-report-header-text">
                    <div class="ticket-report-header-dept">San Andreas Police Department</div>
                    <div class="ticket-report-header-loc">San Andreas State Police | Vespucci</div>
                    <div class="ticket-report-header-country">Los Santos, San Andreas</div>
                    <div class="ticket-report-header-country">United States of America</div>
                </div>
            </div>

            <div style="text-align: center; margin-top: 20px; padding-bottom: 10px; border-bottom: 2px solid #d8dee9;">
                <h2 style="margin: 0; color: #2e3440;">Déposition de ${suspectName}</h2>
            </div>

            <div class="ticket-report-section-title" style="margin-top: 20px;">Informations générales</div>
            <div style="background: #e5e9f0; padding: 15px; border-radius: 4px; font-size: 0.95em;">
                <div style="margin-bottom: 5px; color: #4c566a;">Le ${formatDateFR(data.date)}</div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Pris par :</span>
                    <span class="ticket-report-value">${report.author}</span>
                </div>
                 <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Raison :</span>
                    <span class="ticket-report-value">${data.depositionReason || 'Non spécifiée'}</span>
                </div>
                <div class="ticket-report-info-row">
                    <span class="ticket-report-label">Poste de police :</span>
                    <span class="ticket-report-value">${data.station || 'Non spécifié'}</span>
                </div>
            </div>

            <div class="ticket-report-section-title" style="margin-top: 20px;">Corps de la déposition</div>
            <div style="padding: 15px; border-left: 4px solid #d8dee9; background: #f4f6f9; margin-top: 10px; white-space: pre-wrap;">${data.content}</div>

            ${photosHtml}

            <div style="text-align: center; margin-top: 40px; color: #88c0d0; font-size: 0.9em;">
                San Andreas State Police | Vespucci
            </div>
        </div>
        `;
        document.getElementById('ticket-details-modal').style.display = 'flex';
        return;
    }

    // Officers
    let officersHtml = '';
    if (data.officers && Array.isArray(data.officers)) {
        officersHtml = data.officers.map(o => `<li>${o}</li>`).join('');
    } else {
        officersHtml = '<li>Non spécifié</li>';
    }

    // Vehicles
    let vehiclesHtml = 'Non renseigné';
    if (data.vehicles && Array.isArray(data.vehicles) && data.vehicles.length > 0) {
        vehiclesHtml = data.vehicles.join(', ');
    }

    // Weapons
    let weaponsHtml = 'Non renseigné';
    if (data.weapons && Array.isArray(data.weapons) && data.weapons.length > 0) {
        weaponsHtml = data.weapons.join(', ');
    }

    // Photos
    let photosHtml = '';
    if (data.photos && Array.isArray(data.photos) && data.photos.length > 0) {
        photosHtml = `<div class="ticket-report-section-title" style="margin-top: 20px;">Dossier Photo</div>
                      <div style="display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 20px;">`;
        data.photos.forEach(url => {
            photosHtml += `<div style="width: 150px; height: 150px; background-image: url('${url}'); background-size: cover; background-position: center; border: 1px solid #d8dee9; cursor: pointer;" onclick="openFullScreenPhoto('${url}')"></div>`;
        });
        photosHtml += `</div>`;
    }

    // Charges
    let chargesRows = '';
    let totalFine = 0;
    let totalTime = "00:00:00"; // Placeholder for time calc if needed
    
    if (data.charges && Array.isArray(data.charges)) {
        chargesRows = data.charges.map(c => {
            const amount = c.amount || 0;
            totalFine += amount;
            return `
            <tr>
                <td style="color: #5e81ac;">${c.label}</td>
                <td style="text-align: center;">1</td>
                <td style="text-align: center;">Non</td>
                <td style="text-align: center;">Non</td>
                <td style="text-align: right;">${amount.toFixed(2)} $</td>
                <td style="text-align: right;">00:00:00</td>
            </tr>`;
        }).join('');
    }

    // Main HTML Structure matching the "screen" request
    content.innerHTML = `
        <div class="ticket-report-paper">
            <div class="ticket-report-header">
                <div class="ticket-report-logo">
                    <img src="assets/logo.png" alt="SASP" onerror="this.style.display='none'"> 
                </div>
                <div class="ticket-report-header-text">
                    <div class="ticket-report-header-dept">San Andreas Police Department</div>
                    <div class="ticket-report-header-loc">San Andreas State Police | Vespucci</div>
                    <div class="ticket-report-header-country">Los Santos, San Andreas</div>
                    <div class="ticket-report-header-country">United States of America</div>
                </div>
            </div>

            <div class="ticket-report-title-bar" style="margin-top: 20px; text-align: center; font-size: 1.4em; border-bottom: 2px solid #d8dee9; padding-bottom: 10px;">
                Rapport d'arrestation : <span style="color: #bf616a;">${suspectName}</span>
            </div>

            <div class="ticket-report-section-title" style="margin-top: 20px;">Informations générales</div>
            <div class="ticket-report-info-grid" style="grid-template-columns: 1fr 1fr; gap: 20px;">
                <div style="display: flex; flex-direction: column; gap: 5px;">
                    <div class="ticket-report-info-row">
                        <span class="ticket-report-label">Numéro de rapport :</span>
                        <span class="ticket-report-value highlight">#${report.id}</span>
                    </div>
                    <div class="ticket-report-info-row">
                        <span class="ticket-report-label">Rédacteur :</span>
                        <span class="ticket-report-value highlight">${report.author}</span>
                    </div>
                    <div class="ticket-report-info-row">
                        <span class="ticket-report-label">Suspect :</span>
                        <span class="ticket-report-value" style="color: #bf616a;">${suspectName}</span>
                    </div>
                    <div class="ticket-report-info-row">
                        <span class="ticket-report-label">Poste de Police :</span>
                        <span class="ticket-report-value">${data.station || 'Non renseigné'}</span>
                    </div>
                </div>
                <div style="display: flex; flex-direction: column; gap: 5px;">
                     <div class="ticket-report-info-row">
                        <span class="ticket-report-label">Lecture des droits :</span>
                        <span class="ticket-report-value">${rightsDate}</span>
                    </div>
                    <div class="ticket-report-info-row">
                        <span class="ticket-report-label">Possession :</span>
                        <span class="ticket-report-value">${data.possession || 'Non renseigné'}</span>
                    </div>
                     <div class="ticket-report-info-row">
                        <span class="ticket-report-label">Avocat / Procureur :</span>
                        <span class="ticket-report-value">${data.legal || 'Non renseigné'}</span>
                    </div>
                </div>
            </div>

            <div class="ticket-report-section-title" style="margin-top: 20px;">Détails de l'intervention</div>
             <div class="ticket-report-info-grid" style="grid-template-columns: 1fr 1fr; gap: 20px;">
                 <div>
                    <span class="ticket-report-label" style="display: block; margin-bottom: 5px;">Agents impliqués :</span>
                    <ul style="margin: 0 0 0 20px; color: #4c566a;">${officersHtml}</ul>
                 </div>
                 <div>
                    <div style="margin-bottom: 10px;">
                        <span class="ticket-report-label">Voiture utilisée :</span>
                        <span class="ticket-report-value">${vehiclesHtml}</span>
                    </div>
                     <div>
                        <span class="ticket-report-label">Armes utilisé :</span>
                        <span class="ticket-report-value">${weaponsHtml}</span>
                    </div>
                 </div>
             </div>

            <div class="ticket-report-section-title">Rapport détaillé</div>
            <div style="background: #e5e9f0; padding: 10px; border-radius: 4px; color: #2e3440; min-height: 60px; margin-bottom: 20px; white-space: pre-wrap;">
                ${data.content || "Aucun contenu."}
            </div>
            
            ${photosHtml}

            <div class="ticket-report-section-title">Charges appliquées</div>
            <table class="ticket-report-table">
                <thead>
                    <tr>
                        <th>Charge</th>
                        <th style="text-align: center;">Quantité</th>
                        <th style="text-align: center;">Tentative</th>
                        <th style="text-align: center;">Complicité</th>
                        <th style="text-align: right;">Amende</th>
                        <th style="text-align: right;">Peine</th>
                    </tr>
                </thead>
                <tbody>
                    ${chargesRows}
                </tbody>
            </table>
            
            <div style="text-align: right; margin-top: 10px; font-weight: bold; color: #2e3440;">
                <div style="color: #bf616a; font-size: 0.9em;">Nominal</div>
                <div>Total Amende : ${totalFine.toFixed(2)} $</div>
                <div>Total UP : ${totalTime}</div>
            </div>

            <div style="text-align: center; margin-top: 40px; color: #88c0d0; font-size: 0.9em;">
                San Andreas State Police | Vespucci
            </div>
            <div class="no-print" style="margin-top: 20px; text-align: center;">
                <button class="action-btn" onclick="duplicateReportItem('arrest', ${report.id})">Dupliquer (Item)</button>
            </div>
        </div>
    `;

    document.getElementById('ticket-details-modal').style.display = 'flex';
}


let currentPenalCode = [];

function loadPenalCode() {
    // Merge arrays if not already done or just use them
    const allCharges = [
        ...TRAFFIC_CHARGES.map(c => ({...c, category: 'traffic'})),
        ...CRIMINAL_CHARGES.map(c => ({...c, category: 'criminal'}))
    ];
    currentPenalCode = allCharges;
    filterPenalCode();
}

let selectedCharges = [];

function filterPenalCode() {
    const category = document.getElementById('penal-code-category-filter').value;
    const search = document.getElementById('penal-code-search').value.toLowerCase();
    
    const filtered = currentPenalCode.filter(c => {
        const matchCategory = category === 'all' || c.category === category;
        const matchSearch = c.label.toLowerCase().includes(search);
        return matchCategory && matchSearch;
    });
    
    const tbody = document.getElementById('penal-code-list');
    if (tbody) {
        tbody.innerHTML = '';
        
        if (filtered.length === 0) {
            tbody.innerHTML = '<tr><td colspan="6" style="text-align: center; padding: 20px;">Aucune charge trouvée.</td></tr>';
            return;
        }
        
        filtered.forEach((c, index) => {
            const isSelected = selectedCharges.some(sc => sc.label === c.label);
            const tr = document.createElement('tr');
            tr.style.borderBottom = '1px solid #434c5e';
            tr.style.background = isSelected ? 'rgba(163, 190, 140, 0.1)' : 'transparent';
            
            tr.innerHTML = `
                <td style="padding: 12px 10px; text-align: center;">
                    <input type="checkbox" onchange="toggleCharge('${c.label.replace(/'/g, "\\'")}')" ${isSelected ? 'checked' : ''} style="cursor: pointer;">
                </td>
                <td style="padding: 12px 10px; font-weight: 500; color: #eceff4;">${c.label}</td>
                <td style="padding: 12px 10px; color: #d8dee9;">${c.type || 'N/A'}</td>
                <td style="padding: 12px 10px; color: #a3be8c;">${c.amount} $</td>
                <td style="padding: 12px 10px; color: #d8dee9; font-size: 0.9em;">${c.instruction || ''}</td>
                <td style="padding: 12px 10px; text-align: right; color: #bf616a;">${c.jail || '00:00:00'}</td>
            `;
            // Allow row click to toggle checkbox
            tr.onclick = (e) => {
                if (e.target.type !== 'checkbox') {
                    const checkbox = tr.querySelector('input[type="checkbox"]');
                    checkbox.checked = !checkbox.checked;
                    toggleCharge(c.label);
                }
            };
            tr.style.cursor = 'pointer';
            tbody.appendChild(tr);
        });
    }
}

function toggleCharge(label) {
    const charge = currentPenalCode.find(c => c.label === label);
    if (!charge) return;

    const index = selectedCharges.findIndex(sc => sc.label === label);
    if (index === -1) {
        selectedCharges.push(charge);
    } else {
        selectedCharges.splice(index, 1);
    }
    updateCalculator();
    filterPenalCode(); // Refresh to update styles
}

function updateCalculator() {
    let totalFine = 0;
    let totalJailMinutes = 0;

    selectedCharges.forEach(c => {
        totalFine += c.amount;
        // Parse jail time HH:MM:SS
        if (c.jail && c.jail !== '00:00:00') {
            const parts = c.jail.split(':');
            if (parts.length === 3) {
                totalJailMinutes += (parseInt(parts[0]) * 60) + parseInt(parts[1]);
            }
        }
    });

    document.getElementById('calc-total-fine').innerText = totalFine;
    document.getElementById('calc-total-jail').innerText = totalJailMinutes;
    document.getElementById('calc-total-count').innerText = selectedCharges.length;
}

function resetCalculator() {
    selectedCharges = [];
    updateCalculator();
    filterPenalCode();
}

function copyCalculatorDetails() {
    if (selectedCharges.length === 0) return;

    let text = "--- RAPPORT CHARGES ---\n";
    selectedCharges.forEach(c => {
        text += `- ${c.label} (${c.amount}$) [${c.jail}]\n`;
    });
    
    let totalFine = document.getElementById('calc-total-fine').innerText;
    let totalJail = document.getElementById('calc-total-jail').innerText;
    
    text += "\n----------------------\n";
    text += `TOTAL AMENDE: ${totalFine} $\n`;
    text += `TOTAL PRISON: ${totalJail} mois\n`;

    // Copy to clipboard
    const el = document.createElement('textarea');
    el.value = text;
    document.body.appendChild(el);
    el.select();
    document.execCommand('copy');
    document.body.removeChild(el);

    // Visual feedback
    const btn = document.querySelector('button[onclick="copyCalculatorDetails()"]');
    const originalText = btn.innerHTML;
    btn.innerHTML = '<i class="fas fa-check"></i> Copié !';
    setTimeout(() => {
        btn.innerHTML = originalText;
    }, 2000);
}

window.addEventListener('load', () => {
    const mugshotInput = document.getElementById('mugshot-url-input');
    if (mugshotInput) {
        mugshotInput.addEventListener('paste', (e) => {
            const items = (e.clipboardData || e.originalEvent.clipboardData).items;
            for (const item of items) {
                if (item.type.indexOf('image') === 0) {
                    e.preventDefault();
                    const blob = item.getAsFile();
                    const reader = new FileReader();
                    reader.onload = (event) => {
                        const base64 = event.target.result;
                        mugshotInput.value = base64;
                        if (typeof updateMugshotPreview === 'function') {
                            updateMugshotPreview(base64);
                        }
                    };
                    reader.readAsDataURL(blob);
                }
            }
        });
    }
});

// Vehicle Details Modal Functions
let currentVehiclePlate = null;

function openFullScreenPhoto(url) {
    const modal = document.getElementById('full-screen-photo-modal');
    const img = document.getElementById('full-screen-photo-img');
    if (modal && img) {
        img.src = url;
        modal.style.display = 'flex';
    }
}

function openVehicleDetails(plate) {
    console.log('openVehicleDetails called', plate);
    currentVehiclePlate = plate;
    const modal = document.getElementById('vehicle-details-modal');
    if (modal) {
        modal.style.display = 'flex';
    } else {
        console.error('Vehicle details modal not found!');
        return;
    }
    
    // Reset fields
    if(document.getElementById('vehicle-detail-owner')) document.getElementById('vehicle-detail-owner').innerText = 'Chargement...';
    if(document.getElementById('vehicle-detail-plate')) document.getElementById('vehicle-detail-plate').innerText = plate;
    if(document.getElementById('vehicle-detail-model')) document.getElementById('vehicle-detail-model').innerText = 'Chargement...';
    if(document.getElementById('vehicle-detail-price')) document.getElementById('vehicle-detail-price').innerText = 'Non disponible';
    if(document.getElementById('vehicle-detail-date')) document.getElementById('vehicle-detail-date').innerText = 'Chargement...';
    if(document.getElementById('vehicle-detail-image')) document.getElementById('vehicle-detail-image').src = 'assets/logo.png';
    if(document.getElementById('vehicle-detail-photo-url')) document.getElementById('vehicle-detail-photo-url').value = '';

    fetch(`https://${GetParentResourceName()}/getVehicleDetails`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ plate: plate })
    }).then(resp => resp.text()).then(text => {
        const data = text ? JSON.parse(text) : null;
        if (!data) {
            if(document.getElementById('vehicle-detail-owner')) document.getElementById('vehicle-detail-owner').innerText = 'Erreur / Non trouvé';
            if(document.getElementById('vehicle-detail-model')) document.getElementById('vehicle-detail-model').innerText = 'Inconnu';
            if(document.getElementById('vehicle-detail-date')) document.getElementById('vehicle-detail-date').innerText = 'Inconnu';
            if(document.getElementById('vehicle-detail-price')) document.getElementById('vehicle-detail-price').innerText = 'Inconnu';
            return;
        }

        const ownerName = (data.firstname && data.lastname) ? `${data.firstname} ${data.lastname}` : 'Inconnu';
        if(document.getElementById('vehicle-detail-owner')) document.getElementById('vehicle-detail-owner').innerText = ownerName;
        if(document.getElementById('vehicle-detail-date')) document.getElementById('vehicle-detail-date').innerText = data.created_at ? formatDateFR(data.created_at) : 'Non disponible';
        if(document.getElementById('vehicle-detail-price')) document.getElementById('vehicle-detail-price').innerText = data.price ? `${data.price}$` : 'Non disponible';
        
        // Image handling: 
        // 1. Prioritize manually saved photo (data.image_url)
        // 2. Fallback to generic image from a public repo based on model name (if we can resolve it)
        // 3. Fallback to default logo
        const imgElement = document.getElementById('vehicle-detail-image');
        if (imgElement) {
            imgElement.src = data.image_url || 'assets/logo.png';
            // We'll update the image again after we fetch the model label if no custom image is set
        }

        // Get Model Label & Auto Image
        let modelHash = null;
        try {
             if (data.vehicle) modelHash = JSON.parse(data.vehicle).model;
        } catch (e) { console.error("Error parsing vehicle json", e); }

        if (modelHash) {
             fetch(`https://${GetParentResourceName()}/getVehicleLabel`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                body: JSON.stringify({ model: modelHash })
            }).then(resp => resp.json()).then(label => {
                if(document.getElementById('vehicle-detail-model')) document.getElementById('vehicle-detail-model').innerText = label; 
                
                // Try to set automatic image if no manual image exists
                if (!data.image_url && imgElement) {
                     // Using a common public repo for GTA vehicle images. 
                     // The label might be the friendly name (e.g. "Adder") or the model name (e.g. "adder").
                     // We need the model name (e.g. "adder") for URLs usually.
                     // The 'getVehicleLabel' callback returns the label. 
                     // We might need to ask the client for the model NAME as well.
                     // For now, let's try to use the label lowercased, but it's risky (e.g. "Police Cruiser" vs "police").
                     
                     // Better approach: Use the hash to find the image? No.
                     // Let's stick to the manual photo for now as the robust solution.
                     // Or suggest the user to use the manual photo feature.
                }
            }).catch(e => {
                 if(document.getElementById('vehicle-detail-model')) document.getElementById('vehicle-detail-model').innerText = 'Inconnu';
            });
        } else {
             if(document.getElementById('vehicle-detail-model')) document.getElementById('vehicle-detail-model').innerText = 'Inconnu';
        }
    }).catch(err => {
        console.error("Error loading vehicle details:", err);
    });
}

function saveVehiclePhoto() {
    const url = document.getElementById('vehicle-detail-photo-url').value;
    if (!url || !currentVehiclePlate) return;

    fetch(`https://${GetParentResourceName()}/saveVehicleImage`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ plate: currentVehiclePlate, url: url })
    }).then(resp => resp.json()).then(success => {
        if (success) {
            if(document.getElementById('vehicle-detail-image')) document.getElementById('vehicle-detail-image').src = url;
            if(document.getElementById('vehicle-detail-photo-url')) document.getElementById('vehicle-detail-photo-url').value = '';
        }
    });
}