var selectedWindow = "none";
var cb;
var cbSign;
var readOnly = false;

const playAudio = (src, volume) => {
    try {
        const audio = new Audio(src);
        if (typeof volume === 'number') {
            audio.volume = Math.min(Math.max(volume, 0), 1);
        }
        const p = audio.play();
        if (p && typeof p.catch === 'function') {
            p.catch(() => {});
        }
    } catch (_) {}
};


let showDocument = (data) => {
	console.log('showDocument appelé avec:', data);
	
	$("#title")[0].innerHTML = HtmlSanitizer.SanitizeHtml(data.title);
	$("#contractContent")[0].innerHTML = HtmlSanitizer.SanitizeHtml(data.content);

	$("#signtest").html("");
	$("#signtest2").html("");

	$("#bigSign1").addClass('invisible');
	$("#bigSign2").addClass('invisible');
	$("#signContract").removeClass('d-none');

	$(".contract1").fadeIn();

    playAudio('popup.mp3', 0.4);

	if (data.showSign) {
		if (data.signed1) {
			$("#bigSign1").removeClass('invisible');
			createSignature("#signtest", data.signed1);
		};

		if (data.signed2) {
			$("#bigSign2").removeClass('invisible');
			$("#signContract").addClass('d-none');
			createSignature("#signtest2", data.signed2);
		};
	};

	if (readOnly) {
		$("#signContract").addClass('d-none');
		$("#title").attr('contenteditable', false);
		$("#contractContent").attr('contenteditable', false);
	} else {
		if (data.signed1 || (data.signed1 && data.signed2)) {
			$("#title").attr('contenteditable', false);
			$("#contractContent").attr('contenteditable', false);
		} else {
			$("#title").attr('contenteditable', true);
			$("#contractContent").attr('contenteditable', true);
		};
	};
}

let hideDocument = (sound) => {
    if (sound) {
        playAudio('popupreverse.mp3', 0.4);
    };

	$(".contract1").fadeOut();

	$.post('https://fb_contract/action', JSON.stringify({
		action: "close",
		title: $("#title")[0].innerHTML,
		content: $("#contractContent")[0].innerHTML,
		readOnly: readOnly,
		cb: cb,
		cbSign: cbSign,
	}));
}

let signDocument = (sound) => {
	if (readOnly) return;
    if (sound) {
        playAudio('accept.mp3', 0.5);
    };

	$(".contract1").fadeOut();

	$.post('https://fb_contract/signContract', JSON.stringify({
		title: $("#title")[0].innerHTML,
		content: $("#contractContent")[0].innerHTML,
		cbSign: cbSign
	}));
}

let createSignature = (id, name) => {
	if (name == false || name == undefined || name == null) { return; }
	let newSignature = new Vara(id, "SatisfySL.json", [{
		text: name,
		fontSize: 18,
		strokeWidth: 2,
		color: "#000",
		id: "",
		duration: 100,
		textAlign: "center",
		x: 0,
		y: 0,
		fromCurrentPosition:{
			x: true,
			y: true,
		},
		autoAnimation: true,
		queued: true,
		delay: 0,
		letterSpacing: 0
	}]);
};


window.addEventListener('message', function(event) {
	console.log('Message reçu:', event.data);
	
	if (event.data.action === 'openContract') {
		cb = event.data.cb;
		cbSign = event.data.cbSign;
		readOnly = event.data.readOnly || false;
		showDocument(event.data);
	} else if (event.data.action == 'showContract') {
		cb = null;
		cbSign = null;
		readOnly = true
		showDocument(event.data);
	}
});

$(document).on('click', "#signContract", function() { signDocument(true); });
$(document).on('click', "#closeContract", function() { hideDocument(true); });

$(document).keyup(function (event) {
	if (event.keyCode == 27) { hideDocument(true); };
});
