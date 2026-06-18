import WireCut from "./games/WireCut.js";

const minigames = {
    wire_cut: WireCut
};

function start_minigame(name, data) {
    const GameClass = minigames[name];
    if (GameClass) {
        const game = new GameClass();
        game.init(data);
    } else {
        console.warn(`Minigame "${name}" not found.`);
        $.post(`https://${GetParentResourceName()}/minigame_result`, JSON.stringify({ success: false, error: "Game not found" }));
    }
}

window.addEventListener('message', function (event) {
    let data = event.data
    console.log("Received NUI message:", data);
    if (data.action === 'start_minigame') {
        $('#main_container').show();
        start_minigame(data.game, data.data)
    }
});

// Hide container by default or on close
$('#main_container').hide();
