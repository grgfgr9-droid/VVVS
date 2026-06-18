let currentPage = 'home';
let currentUserRank = 'ambulancier';
let currentUsername = '';
let currentPersonIdentifier = null;
let currentPersonName = null;
let currentReportsData = {};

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

const MEDICAL_ACTS = [
    { label: "Premiers Soins", type: "Soin", amount: 100, instruction: "Bandages, Desinfection" },
    { label: "Réanimation", type: "Urgence", amount: 500, instruction: "CPR, Defibrillateur" },
    { label: "Transport Hôpital", type: "Transport", amount: 200, instruction: "Transport en ambulance" },
    { label: "Chirurgie Légère", type: "Operation", amount: 1500, instruction: "Sutures, petite plaie" },
    { label: "Chirurgie Lourde", type: "Operation", amount: 5000, instruction: "Bloc operatoire, balle, fracture" },
    { label: "Consultation", type: "General", amount: 100, instruction: "Check-up complet" },
    { label: "Prescription Médicaments", type: "Medicament", amount: 50, instruction: "Ordonnance" },
    { label: "Rayon X / IRM", type: "Examen", amount: 300, instruction: "Imagerie medicale" },
    { label: "Prise de sang", type: "Examen", amount: 150, instruction: "Analyse sanguine" },
    { label: "Soins intensifs", type: "Urgence", amount: 2000, instruction: "Surveillance continue" },
    { label: "Vaccination", type: "Prevention", amount: 50, instruction: "Injection vaccin" },
    { label: "Psychologie", type: "Suivi", amount: 150, instruction: "Seance de psy" }
];

window.addEventListener('message', function(event) {
    if (event.data.action === 'open') {
        const container = document.getElementById('mdt-container');
        container.style.display = 'flex';
        
        // Apply theme
        if (event.data.style === 'paper') {
            document.body.classList.add('paper-theme');
            
            if (event.data.reportData) {
                document.body.classList.add('paper-item-mode');
                document.getElementById('login-page').style.display = 'none';
                document.getElementById('dashboard-page').style.display = 'none';
                container.style.display = 'none';
                
                const rd = event.data.reportData;
                fetchReportAndShow(rd.id);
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
        document.body.classList.remove('paper-theme');
        document.body.classList.remove('paper-item-mode');
        closeModal('report-details-modal');
    }
});

function fetchReportAndShow(id) {
    fetch(`https://${GetParentResourceName()}/getReport`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ id: id })
    }).then(resp => resp.json()).then(report => {
        if (report) {
            if (!window.currentReportsData) window.currentReportsData = {};
            window.currentReportsData[report.id] = report;
            openReportDetails(report.id);
        }
    });
}

function login() {
    const username = document.getElementById('username').value;
    const password = document.getElementById('password').value;

    fetch(`https://${GetParentResourceName()}/login`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ username: username, password: password })
    }).then(resp => resp.json()).then(resp => {
        if (resp.status === 'ok') {
            document.getElementById('login-page').style.display = 'none';
            document.getElementById('dashboard-page').style.display = 'flex';
            document.getElementById('header-officer-name').innerText = resp.name;
            document.getElementById('header-officer-rank').innerText = resp.rank;
            currentUsername = resp.name;
            currentUserRank = resp.rank || 'ambulancier';
            showPage('home');
        } else {
            document.getElementById('login-error').innerText = resp.message;
        }
    });
}

function logout() {
    fetch(`https://${GetParentResourceName()}/close`, { method: 'POST' });
    document.getElementById('mdt-container').style.display = 'none';
}

function toggleSubmenu(id) {
    const submenu = document.getElementById(id);
    if (submenu && submenu.style.display === 'block') {
        submenu.style.display = 'none';
    } else if (submenu) {
        submenu.style.display = 'block';
    }
}

function showPage(pageId) {
    const sections = document.querySelectorAll('.page-section');
    sections.forEach(s => s.style.display = 'none');
    
    let sectionId = pageId;
    // Map navigation IDs to section IDs
    if (pageId === 'home') sectionId = 'home';
    if (pageId === 'search-person') sectionId = 'search-person';
    if (pageId === 'reports') sectionId = 'reports';
    if (pageId === 'ambulance-force') sectionId = 'ambulance-force';
    if (pageId === 'register-citizen') sectionId = 'register-citizen';

    const target = document.getElementById(`${sectionId}-section`);
    if (target) {
        target.style.display = 'block';
    }

    const navButtons = document.querySelectorAll('.sidebar nav button');
    navButtons.forEach(btn => btn.classList.remove('active'));
    const activeBtn = Array.from(navButtons).find(b => b.getAttribute('onclick') && b.getAttribute('onclick').includes(pageId));
    if (activeBtn) activeBtn.classList.add('active');

    if (pageId === 'home') loadHomeData();
    if (pageId === 'reports') loadReports();
    if (pageId === 'ambulance-force') loadAmbulanceForce();
    if (pageId === 'search-person') {
        const input = document.getElementById('search-person-input');
        if(input) input.value = '';
        // Clear previous results
        document.getElementById('person-results').innerHTML = '';
    }
}

// --- Home Data ---
function loadHomeData() {
    // Show recent reports on home page
    fetch(`https://${GetParentResourceName()}/getReports`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ limit: 5 })
    }).then(resp => resp.json()).then(data => {
        // Ideally populate a summary here
    });
    
    // Set officer details
    // We wait for getOfficerInfo to get the real firstname/lastname
    
    // Fetch officer info (matricule, mugshot)
    fetch(`https://${GetParentResourceName()}/getOfficerInfo`, {
        method: 'POST'
    }).then(resp => resp.json()).then(data => {
        if(data.matricule) document.getElementById('home-matricule').innerText = data.matricule;
        
        // Update Name/Firstname from server data
        if(data.firstname) document.getElementById('home-firstname').innerText = data.firstname;
        if(data.lastname) document.getElementById('home-lastname').innerText = data.lastname;
        if(data.phone) document.getElementById('home-phone').innerText = data.phone;

        if(data.note && document.getElementById('officer-personal-note')) {
            document.getElementById('officer-personal-note').value = data.note;
        }
        
        // Update header profile picture if URL exists
        const profileIconDiv = document.querySelector('.profile-icon');
        if(data.mugshot_url && profileIconDiv) {
            profileIconDiv.innerHTML = `<img src="${data.mugshot_url}" style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;">`;
        }
    });
}

// --- Search Patient ---
function searchPerson() {
    const query = document.getElementById('search-person-input').value;
    fetch(`https://${GetParentResourceName()}/searchPerson`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ query: query })
    }).then(resp => resp.json()).then(data => {
        const container = document.getElementById('person-results');
        container.innerHTML = '';
        if (data.length === 0) {
            container.innerHTML = '<p>Aucun patient trouvé.</p>';
            return;
        }
        data.forEach(p => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.cursor = 'pointer';
            div.innerHTML = `
                <div style="display: flex; align-items: center; gap: 15px;">
                    <img src="${p.mugshot_url || 'assets/default_avatar.png'}" style="width: 60px; height: 60px; border-radius: 50%; object-fit: cover; border: 2px solid #bf616a;">
                    <div>
                        <h4 style="margin: 0 0 5px 0;">${p.firstname} ${p.lastname}</h4>
                        <p style="margin: 0; font-size: 0.9em; color: #d8dee9;">Né(e) le: ${p.dateofbirth}</p>
                        <p style="margin: 0; font-size: 0.9em; color: #d8dee9;">Sexe: ${p.sex}</p>
                    </div>
                </div>
            `;
            div.onclick = () => openCitizenProfile(p);
            container.appendChild(div);
        });
    });
}

// --- Citizen Profile ---
function openCitizenProfile(person) {
    currentPersonIdentifier = person.identifier;
    currentPersonName = `${person.firstname} ${person.lastname}`;
    showPage('citizen-profile'); 
    
    // Hide search results and show profile
    document.getElementById('search-person-section').style.display = 'none';
    const profileSection = document.getElementById('citizen-profile-section');
    if(profileSection) {
        profileSection.style.display = 'block';
    }

    document.getElementById('profile-name').innerText = currentPersonName;
    document.getElementById('profile-dob').innerText = person.dateofbirth || 'Inconnu';
    document.getElementById('profile-sex').innerText = person.sex || 'Inconnu';
    document.getElementById('profile-height').innerText = (person.height || '???') + " cm";
    document.getElementById('profile-phone').innerText = person.phone_number || 'Inconnu';
    
    fetch(`https://${GetParentResourceName()}/getCitizenData`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ identifier: person.identifier })
    }).then(resp => resp.json()).then(data => {
        const mugshot = data.mugshot_url || 'assets/default_avatar.png';
        const blood = data.blood_type || 'Inconnu';
        const allergies = data.allergies || 'Aucune';
        const notes = data.medical_notes || 'Aucune';

        document.getElementById('profile-blood-type').innerText = blood;
        document.getElementById('profile-allergies').innerText = allergies;
        document.getElementById('profile-medical-notes').innerText = notes;
        
        const avatarImg = document.getElementById('profile-mugshot');
        if(avatarImg) avatarImg.src = mugshot;
        
        // Load history
        loadPatientReports(person.identifier);
    });
}

function savePatientMedicalInfo() {
    // Placeholder for saving medical info edit
}

// --- Reports Management ---
function loadReports() {
    const container = document.getElementById('reports-list');
    if(container) {
        container.innerHTML = '<p>Chargement...</p>';
    }
    
    // Also check for full list container
    const fullContainer = document.getElementById('reports-list-full');
    if(fullContainer) fullContainer.innerHTML = '<p>Chargement...</p>';

    fetch(`https://${GetParentResourceName()}/getReports`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ limit: 50 })
    }).then(resp => resp.json()).then(data => {
        if(container) container.innerHTML = '';
        if(fullContainer) fullContainer.innerHTML = '';
        
        if (data.length === 0) {
            const emptyMsg = '<p>Aucun rapport récent.</p>';
            if(container) container.innerHTML = emptyMsg;
            if(fullContainer) fullContainer.innerHTML = emptyMsg;
            return;
        }
        
        data.forEach(r => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.innerHTML = `
                <div style="display: flex; justify-content: space-between;">
                    <h4 style="margin: 0; color: #bf616a;">${r.title}</h4>
                    <span style="font-size: 0.8em; color: #8891a0;">${formatDateFR(r.created_at)}</span>
                </div>
                <p style="font-size: 0.9em; margin: 5px 0;">Par: ${r.author}</p>
            `;
            div.onclick = () => openReportDetails(r.id);
            
            if(container) container.appendChild(div.cloneNode(true)); // careful with click event on clone
            
            // Re-create for full container to ensure events work
            const divFull = document.createElement('div');
            divFull.className = 'result-item';
            divFull.innerHTML = div.innerHTML;
            divFull.onclick = () => openReportDetails(r.id);
            if(fullContainer) fullContainer.appendChild(divFull);
            
            if(!currentReportsData) currentReportsData = {};
            currentReportsData[r.id] = r;
        });
    });
}

function loadPatientReports(identifier) {
    const container = document.getElementById('medical-history-list');
    if(!container) return;
    container.innerHTML = '<p>Chargement...</p>';
    
    // Using general getReports for now, but ideally filtering
    fetch(`https://${GetParentResourceName()}/getReports`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ limit: 20 }) 
    }).then(resp => resp.json()).then(data => {
        container.innerHTML = '';
        // Filter client side for now as we don't have getPatientReports
        // Assuming report description contains patient identifier
        const patientReports = data.filter(r => {
             try {
                 const desc = JSON.parse(r.description);
                 return desc.patientId === identifier;
             } catch(e) { return false; }
        });

        if (patientReports.length === 0) {
            container.innerHTML = '<p>Aucun historique.</p>';
            return;
        }

        patientReports.forEach(r => {
             const div = document.createElement('div');
             div.className = 'history-item';
             // Inline styles removed, handled by CSS
             div.innerHTML = `
                <div class="history-item-date">${formatDateFR(r.created_at)} - ${r.author}</div>
                <div class="history-item-title">${r.title}</div>
             `;
             div.onclick = () => openReportDetails(r.id);
             container.appendChild(div);
        });
    });
}

function openNewReportModal(type) {
    const modal = document.getElementById('new-report-modal');
    if(modal) {
        modal.style.display = 'block';
        // Clear form
        document.getElementById('report-title').value = '';
        document.getElementById('report-description').value = '';
    } else {
        // Fallback if modal ID differs
        document.getElementById('report-modal').style.display = 'block';
    }
    // Reset acts if applicable
    renderMedicalActs();
}

function renderMedicalActs() {
    const container = document.getElementById('medical-acts-list');
    if(!container) return;
    container.innerHTML = '';
    MEDICAL_ACTS.forEach((act, index) => {
        const div = document.createElement('div');
        div.className = 'charge-item';
        div.innerHTML = `
            <span>${act.label}</span>
            <span>${act.amount}$</span>
        `;
        div.onclick = function() {
            this.classList.toggle('selected');
            calculateTotal();
        };
        container.appendChild(div);
    });
}

function calculateTotal() {
    let total = 0;
    document.querySelectorAll('.charge-item.selected').forEach(item => {
        const label = item.querySelector('span:first-child').innerText;
        const act = MEDICAL_ACTS.find(a => a.label === label);
        if(act) total += act.amount;
    });
    const totalEl = document.getElementById('report-total-amount');
    if(totalEl) totalEl.innerText = total + '$';
}

function submitReport() {
    const title = document.getElementById('report-title').value;
    let content = '';
    
    // Check which input is used
    if(document.getElementById('report-description')) {
        content = document.getElementById('report-description').value;
    } else if(document.getElementById('report-content')) {
        content = document.getElementById('report-content').value;
    }

    const acts = [];
    document.querySelectorAll('.charge-item.selected').forEach(item => {
        const label = item.querySelector('span:first-child').innerText;
        acts.push(label);
    });

    const reportData = {
        title: title,
        description: JSON.stringify({
            content: content,
            acts: acts,
            patient: currentPersonName,
            patientId: currentPersonIdentifier
        })
    };

    fetch(`https://${GetParentResourceName()}/createReport`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(reportData)
    }).then(resp => resp.json()).then(data => {
        closeModal('new-report-modal');
        closeModal('report-modal');
        loadReports();
        if(currentPersonIdentifier) loadPatientReports(currentPersonIdentifier);
    });
}

function openReportDetails(id) {
    const report = currentReportsData[id];
    if(!report) return;

    let desc = {};
    try {
        desc = JSON.parse(report.description);
    } catch(e) {
        desc = { content: report.description };
    }

    let extraInfo = '';
    if (desc.reason) {
        extraInfo += `<p><strong>Raison:</strong> ${desc.reason}</p>`;
    }
    if (desc.doctor) {
        extraInfo += `<p><strong>Médecin:</strong> ${desc.doctor}</p>`;
    }
    if (desc.date) {
         extraInfo += `<p><strong>Date de l'acte:</strong> ${desc.date}</p>`;
    }

    const contentHtml = `
        <h3>${report.title}</h3>
        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-bottom: 15px; background: rgba(0,0,0,0.2); padding: 10px; border-radius: 4px;">
            <div><strong>Patient:</strong> ${desc.patient || 'Inconnu'}</div>
            <div><strong>Auteur:</strong> ${report.author}</div>
            <div><strong>Date:</strong> ${formatDateFR(report.created_at)}</div>
            ${desc.doctor ? `<div><strong>Médecin:</strong> ${desc.doctor}</div>` : ''}
            ${desc.date ? `<div><strong>Date Acte:</strong> ${desc.date}</div>` : ''}
        </div>
        
        ${desc.reason ? `<div style="margin-bottom: 10px; padding: 10px; background: rgba(136, 192, 208, 0.1); border-left: 3px solid #88c0d0;"><strong>Raison:</strong> ${desc.reason}</div>` : ''}
        
        <div style="margin-bottom: 15px;">
            <strong>Détails / Observations:</strong>
            <p style="white-space: pre-wrap; margin-top: 5px;">${desc.content || ''}</p>
        </div>

        ${(desc.acts && desc.acts.length > 0) ? `<h4>Soins prodigués:</h4><ul>${(desc.acts || []).map(a => `<li>${a}</li>`).join('')}</ul>` : ''}
    `;

    const detailsContent = document.getElementById('report-details-content');
    if(detailsContent) detailsContent.innerHTML = contentHtml;
    
    const modal = document.getElementById('report-details-modal');
    if(modal) modal.style.display = 'block';
}

function closeModal(id) {
    const el = document.getElementById(id);
    if(el) el.style.display = 'none';
}

function loadAmbulanceForce() {
    fetch(`https://${GetParentResourceName()}/getAmbulanceForce`, {
        method: 'POST'
    }).then(resp => resp.json()).then(data => {
        const container = document.getElementById('ambulance-force-list');
        if(!container) return;
        container.innerHTML = '';
        data.forEach(p => {
            const div = document.createElement('div');
            div.className = 'result-item';
            
            let statusClass = p.status === 'En Service' ? 'success' : 'tag-gray';
            if (p.status !== 'En Service') statusClass = 'tag-gray'; // Ensure grey for offline

            // Fallback for grade label if it's a number (db fetch)
            let gradeDisplay = p.grade;
            if(!isNaN(p.grade)) gradeDisplay = `Grade ${p.grade}`;

            div.innerHTML = `
                <div style="display: flex; justify-content: space-between; align-items: center;">
                    <div style="display: flex; flex-direction: column;">
                        <strong style="font-size: 1.1em; color: #eceff4;">${p.lastname} ${p.firstname}</strong>
                        <span style="font-size: 0.85em; color: #88c0d0;">${p.matricule}</span>
                    </div>
                    <span class="tag ${statusClass}" style="background: ${p.status === 'En Service' ? '#a3be8c' : '#4c566a'}; color: white;">${p.status}</span>
                </div>
                <div style="margin-top: 8px; display: flex; justify-content: space-between; align-items: center; font-size: 0.9em; color: #d8dee9;">
                    <span><i class="fas fa-star" style="color: #ebcb8b; margin-right: 5px;"></i> ${gradeDisplay}</span>
                    <span><i class="fas fa-phone" style="color: #81a1c1; margin-right: 5px;"></i> ${p.phone || 'N/A'}</span>
                </div>
            `;
            container.appendChild(div);
        });
    });
}

// --- Additional UI Functions ---

function openOfficerProfileModal() {
    const modal = document.getElementById('officer-profile-modal');
    if(modal) {
        modal.style.display = 'block';
        
        // Show loading state
        document.getElementById('officer-fullname').value = 'Chargement...';
        document.getElementById('officer-matricule').value = '';
        document.getElementById('officer-phone').value = '';
        document.getElementById('officer-photo-url').value = '';
        document.getElementById('officer-preview-img').src = 'assets/default_avatar.png';

        // Fetch current data
        fetch(`https://${GetParentResourceName()}/getOfficerInfo`, {
            method: 'POST'
        }).then(resp => resp.json()).then(data => {
            document.getElementById('officer-fullname').value = (data.firstname || '') + ' ' + (data.lastname || '');
            document.getElementById('officer-matricule').value = data.matricule || '';
            document.getElementById('officer-phone').value = data.phone || '';
            
            if (data.mugshot_url) {
                document.getElementById('officer-photo-url').value = data.mugshot_url;
                document.getElementById('officer-preview-img').src = data.mugshot_url;
            }
        });
    }
}

function submitOfficerProfile() {
    const url = document.getElementById('officer-photo-url').value;
    const matricule = document.getElementById('officer-matricule').value;
    const phone = document.getElementById('officer-phone').value;
    
    const data = {
        url: url,
        matricule: matricule,
        phone: phone
    };
    
    fetch(`https://${GetParentResourceName()}/updateOfficerInfo`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data)
    }).then(resp => {
        if (!resp.ok) {
            throw new Error('Network response was not ok');
        }
        return resp.json();
    }).then(success => {
        if(success) {
            closeModal('officer-profile-modal');
            loadHomeData(); // Refresh dashboard
        } else {
            console.error("Update returned false");
        }
    }).catch(error => {
        console.error("Error updating profile:", error);
    });
}

function submitMugshotUpdate() {
    const url = document.getElementById('new-mugshot-url').value;
    if(!currentPersonIdentifier) return;

    fetch(`https://${GetParentResourceName()}/updateMugshot`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ identifier: currentPersonIdentifier, url: url })
    }).then(resp => resp.json()).then(success => {
        if(success) {
            closeModal('update-mugshot-modal');
            // Refresh profile
            openCitizenProfile({ 
                identifier: currentPersonIdentifier, 
                firstname: currentPersonName.split(' ')[0], 
                lastname: currentPersonName.split(' ')[1],
                // We need to keep other data, ideally we re-fetch everything or just update the image
                dateofbirth: document.getElementById('profile-dob').innerText,
                sex: document.getElementById('profile-sex').innerText
            });
            // Or simpler: just update the image src
            const img = document.getElementById('profile-mugshot');
            if(img) img.src = url;
        }
    });
}

function openAddMedicalEntryModal() {
    const modal = document.getElementById('add-medical-entry-modal');
    if(modal) {
        modal.style.display = 'block';
        
        // Auto-fill fields
        document.getElementById('entry-date').value = formatDateFR(new Date());
        document.getElementById('entry-doctor').value = document.getElementById('header-officer-name').innerText || 'Inconnu';
        
        document.getElementById('entry-reason').value = '';
        document.getElementById('entry-title').value = '';
        document.getElementById('entry-description').value = '';
    }
}

function submitMedicalEntry() {
    const date = document.getElementById('entry-date').value;
    const doctor = document.getElementById('entry-doctor').value;
    const reason = document.getElementById('entry-reason').value;
    const title = document.getElementById('entry-title').value;
    const description = document.getElementById('entry-description').value;
    
    if(!title || !description || !reason) {
        // Simple validation visual feedback could be added here
        return;
    }
    
    // Create a report linked to the patient
    const reportData = {
        title: title,
        description: JSON.stringify({
            content: description,
            reason: reason,
            doctor: doctor,
            date: date,
            acts: [], // No billing acts for simple entry
            patient: currentPersonName,
            patientId: currentPersonIdentifier,
            type: 'medical_entry'
        })
    };

    fetch(`https://${GetParentResourceName()}/createReport`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(reportData)
    }).then(resp => resp.json()).then(id => {
        if(id) {
            closeModal('add-medical-entry-modal');
            loadPatientReports(currentPersonIdentifier);
        }
    });
}

function saveOfficerNote() {
    const note = document.getElementById('officer-personal-note').value;
    
    fetch(`https://${GetParentResourceName()}/saveOfficerNote`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ note: note })
    }).then(resp => resp.json()).then(success => {
        if(success) {
             const btn = document.getElementById('save-note-btn');
             if(btn) {
                 const originalText = btn.innerText;
                 btn.innerText = "Sauvegardé !";
                 setTimeout(() => btn.innerText = originalText, 2000);
             }
        }
    });
}

// Removed window load listener for local storage


function openEditPatientModal() {
    if(!currentPersonIdentifier) return;

    const modal = document.getElementById('edit-patient-modal');
    if(modal) {
        modal.style.display = 'block';
        
        // Populate fields
        document.getElementById('edit-patient-phone').value = document.getElementById('profile-phone').innerText;
        document.getElementById('edit-patient-blood').value = document.getElementById('profile-blood-type').innerText;
        document.getElementById('edit-patient-allergies').value = document.getElementById('profile-allergies').innerText;
        document.getElementById('edit-patient-notes').value = document.getElementById('profile-medical-notes').innerText;
    }
}

function submitPatientUpdate() {
    if(!currentPersonIdentifier) return;

    const phone = document.getElementById('edit-patient-phone').value;
    const blood = document.getElementById('edit-patient-blood').value;
    const allergies = document.getElementById('edit-patient-allergies').value;
    const notes = document.getElementById('edit-patient-notes').value;

    const data = {
        identifier: currentPersonIdentifier,
        phone: phone,
        blood_type: blood,
        allergies: allergies,
        medical_notes: notes
    };

    fetch(`https://${GetParentResourceName()}/updateCitizenData`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data)
    }).then(resp => resp.json()).then(success => {
        if(success) {
            closeModal('edit-patient-modal');
            
            // Update UI directly
            document.getElementById('profile-phone').innerText = phone;
            document.getElementById('profile-blood-type').innerText = blood;
            document.getElementById('profile-allergies').innerText = allergies;
            document.getElementById('profile-medical-notes').innerText = notes;
            
            // Re-open profile to refresh proper structure if needed, or just leave it
            // openCitizenProfile({...}) might be needed if we want to ensure full consistency, 
            // but for these fields direct DOM update is fine.
        }
    });
}

function searchUnregistered() {
    const query = document.getElementById('register-search-input').value;
    const container = document.getElementById('register-results');
    container.innerHTML = '<p style="text-align: center; color: #8891a0;">Recherche en cours...</p>';

    fetch(`https://${GetParentResourceName()}/searchUnregisteredPerson`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify({ query: query })
    }).then(resp => resp.json()).then(data => {
        container.innerHTML = '';
        if (data.length === 0) {
            container.innerHTML = '<p style="text-align: center; color: #bf616a;">Aucun citoyen non enregistré trouvé.</p>';
            return;
        }

        data.forEach(p => {
            const div = document.createElement('div');
            div.className = 'result-item';
            div.style.cursor = 'pointer';
            div.innerHTML = `
                <div style="font-weight: bold;">${p.firstname} ${p.lastname}</div>
                <div style="font-size: 0.85em; color: #d8dee9;">Né(e): ${p.dateofbirth} | Sexe: ${p.sex}</div>
            `;
            div.onclick = () => selectUnregistered(p);
            container.appendChild(div);
        });
    });
}

function selectUnregistered(person) {
    document.getElementById('reg-identifier').value = person.identifier;
    document.getElementById('reg-firstname').value = person.firstname;
    document.getElementById('reg-lastname').value = person.lastname;
    document.getElementById('reg-dob').value = person.dateofbirth;
    document.getElementById('reg-sex').value = person.sex;
    
    // Show form
    document.getElementById('register-form-container').style.display = 'flex';
    document.getElementById('register-form-placeholder').style.display = 'none';
}

function updateRegPreview(url) {
    const img = document.getElementById('reg-preview-img');
    if (img) img.src = url || 'https://upload.wikimedia.org/wikipedia/commons/7/7c/Profile_avatar_placeholder_large.png';
}

function submitFullRegistration() {
    const identifier = document.getElementById('reg-identifier').value;
    if (!identifier) {
        return; 
    }

    const data = {
        identifier: identifier,
        phone: document.getElementById('reg-phone').value,
        blood_type: document.getElementById('reg-blood-type').value,
        allergies: document.getElementById('reg-allergies').value,
        medical_notes: document.getElementById('reg-medical-notes').value,
        url: document.getElementById('reg-photo-url').value
    };
    
    fetch(`https://${GetParentResourceName()}/registerCitizen`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data)
    }).then(resp => resp.json()).then(success => {
        if (success) {
            showPage('search-person');
            document.getElementById('register-form-container').style.display = 'none';
            document.getElementById('register-form-placeholder').style.display = 'flex';
            document.getElementById('register-search-input').value = '';
            document.getElementById('register-results').innerHTML = '<p style="text-align: center; color: #666;">Les resultats s\'afficheront ici.</p>';
        }
    });
}

function filterReports() {
    const query = document.getElementById('report-search-input').value.toLowerCase();
    const items = document.querySelectorAll('#reports-list-full .result-item');
    items.forEach(item => {
        const text = item.innerText.toLowerCase();
        item.style.display = text.includes(query) ? 'block' : 'none';
    });
}

function openUpdateMugshotModal() {
    const modal = document.getElementById('update-mugshot-modal');
    if(modal) modal.style.display = 'block';
}

document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' || event.keyCode === 27) {
        fetch(`https://${GetParentResourceName()}/close`, {
            method: 'POST'
        });
    }
});
