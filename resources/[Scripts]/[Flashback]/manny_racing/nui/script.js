$(document).ready(function() {
    window.addEventListener('message', function(event) {
        if (event.data.action === "openTablet") {
            showHomeScreen(event.data.races);
            $('#tablet').fadeIn(300);
        } else if (event.data.action === "showLeaderboard") {
            showLeaderboardScreen(event.data.raceName, event.data.results);
        } else if (event.data.action === "close") {
            $('#tablet').fadeOut(300);
        }
    });

    function showHomeScreen(races) {
        $('#leaderboard-screen').hide();
        $('#home-screen').fadeIn(200);
        
        let container = $('#race-list');
        container.empty();

        if (!races || races.length === 0) {
            container.append('<div class="no-races">Aucune course disponible</div>');
            return;
        }

        races.forEach(race => {
            let typeLabel = race.type === 'circuit' ? 'CIRCUIT' : 'SPRINT';
            let card = `
                <div class="race-card" data-id="${race.id}">
                    <div class="card-icon">
                        <i class="fas fa-flag-checkered"></i>
                    </div>
                    <div class="card-info">
                        <h3>${race.name}</h3>
                        <div class="card-meta">
                            <span class="badge ${race.type}">${typeLabel}</span>
                            <span><i class="fas fa-sync-alt"></i> ${race.laps} Tour(s)</span>
                        </div>
                    </div>
                    <div class="card-arrow">
                        <i class="fas fa-chevron-right"></i>
                    </div>
                </div>
            `;
            container.append(card);
        });
    }

    function showLeaderboardScreen(raceName, results) {
        $('#home-screen').hide();
        $('#leaderboard-screen').fadeIn(200);
        $('#race-name').text(raceName);
        updateLeaderboard(results);
    }

    function updateLeaderboard(results) {
        let tbody = $('#leaderboard-table tbody');
        tbody.empty();

        if (!results || results.length === 0) {
            tbody.append('<tr><td colspan="5" style="text-align:center;">Aucun temps enregistré</td></tr>');
            $('#total-count').text("0");
            return;
        }

        $('#total-count').text(results.length);

        results.forEach((result, index) => {
            let rank = index + 1;
            let vehicle = result.vehicle || "Inconnu";
            let time = formatTime(result.time);
            
            let rankClass = "";
            let icon = `<span class="rank-num">${rank}</span>`;
            
            if (rank === 1) {
                rankClass = "rank-1";
                icon = `<i class="fas fa-trophy" style="color: #ffd700;"></i>`;
            } else if (rank === 2) {
                rankClass = "rank-2";
                icon = `<i class="fas fa-trophy" style="color: #c0c0c0;"></i>`;
            } else if (rank === 3) {
                rankClass = "rank-3";
                icon = `<i class="fas fa-trophy" style="color: #cd7f32;"></i>`;
            }

            let gap = "";
            if (index > 0) {
                let diff = result.time - results[0].time;
                gap = "+" + formatTime(diff, true);
            } else {
                gap = "-";
            }
            
            let row = `
                <tr class="${rankClass}" style="animation-delay: ${index * 0.05}s">
                    <td class="rank-cell">${icon}</td>
                    <td class="pilot-name">${result.player_name}</td>
                    <td class="time-cell">${time}</td>
                    <td class="gap-cell">${gap}</td>
                    <td class="vehicle-cell">${vehicle}</td>
                </tr>
            `;
            tbody.append(row);
        });
    }

    function formatTime(ms, isGap = false) {
        let seconds = Math.floor(ms / 1000);
        let minutes = Math.floor(seconds / 60);
        let remainingSeconds = seconds % 60;
        let milliseconds = ms % 1000;
        
        if (isGap && minutes === 0) {
             return `${remainingSeconds}.${pad(milliseconds, 3)}`;
        }
        
        return `${pad(minutes)}:${pad(remainingSeconds)}.${pad(milliseconds, 3)}`;
    }

    function pad(num, size = 2) {
        let s = num + "";
        while (s.length < size) s = "0" + s;
        return s;
    }

    // Event Listeners
    $(document).on('click', '.race-card', function() {
        let raceId = $(this).data('id');
        // Play click sound if possible (optional)
        $.post('https://manny_racing/viewRaceLeaderboard', JSON.stringify({
            raceId: raceId
        }));
    });

    $('#back-button').click(function() {
        $('#leaderboard-screen').hide();
        $('#home-screen').fadeIn(200);
    });

    // Close on Escape
    $(document).keyup(function(e) {
        if (e.key === "Escape") {
            if ($('#leaderboard-screen').is(':visible')) {
                $('#leaderboard-screen').hide();
                $('#home-screen').fadeIn(200);
            } else {
                $.post('https://manny_racing/closeLeaderboard', JSON.stringify({}));
            }
        }
    });
});
