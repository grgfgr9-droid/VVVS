window.addEventListener('message', function(event) {
    const item = event.data;

    if (item.type === 'open') {
        document.body.style.display = 'flex';
        document.getElementById('bank-title').textContent = 'Code ' + item.label;
        
        const grid = document.getElementById('code-grid');
        grid.innerHTML = '';

        // Sort codes by locker ID (A1, A2, B1...)
        item.codes.sort((a, b) => {
            return a.locker.localeCompare(b.locker, undefined, {numeric: true, sensitivity: 'base'});
        });

        item.codes.forEach(code => {
            const div = document.createElement('div');
            div.className = 'code-item';
            div.innerHTML = `CODE ${code.locker} = <span class="code-value">${code.code}</span>`;
            grid.appendChild(div);
        });
    } else if (item.type === 'close') {
        document.body.style.display = 'none';
    }
});

document.getElementById('close-btn').addEventListener('click', function() {
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({})
    }).then(resp => resp.json());
});

document.onkeyup = function (data) {
    if (data.which == 27) { // ESC key
        fetch(`https://${GetParentResourceName()}/close`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json; charset=UTF-8',
            },
            body: JSON.stringify({})
        }).then(resp => resp.json());
    }
};
