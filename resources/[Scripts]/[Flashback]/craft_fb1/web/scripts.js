function addStr(str, index, stringToAdd){
	return str.substring(0, index) + stringToAdd + str.substring(index, str.length);
}

function formatTime(seconds) {
    if (!seconds) return '0s';
    if (seconds < 60) return seconds + 's';
    var m = Math.floor(seconds / 60);
    var s = seconds % 60;
    return m + 'm ' + s + 's';
}

var isTimerOn = false;
var lastTime;
var currentSideCraftData = null;

function updateRequirements() {
    if (!currentSideCraftData) return;
    var quantity = parseInt($('.quantite').val()) || 1;
    if (quantity < 1) quantity = 1;

    var num = currentSideCraftData.recipe.length;
    var recipeHtml = '';
    
    for(var i = 0; i < num; i++){
        var idName = currentSideCraftData.recipe[i][0];
        var baseAmount = currentSideCraftData.recipe[i][1];
        var requiredAmount = baseAmount * quantity;
        var hasAmount = currentSideCraftData.inventory[i].key;
        var color = hasAmount < requiredAmount ? 'color: red;' : 'color: #fff;';
        
        if (currentSideCraftData.recipe[i][2]){
            recipeHtml += `
            <div class="d-flex justify-content-start align-items-center mx-1 flex-wrap">
            <div class="custom-item-card square-card">
                <img src="icons/${currentSideCraftData.recipe[i][0]}.png" class="image_components">
                <div class="item-info">
                    <span class="item-quantity" style="${hasAmount < requiredAmount ? 'color: #ff4d4d;' : ''}">${hasAmount} / ${requiredAmount}</span>
                </div>
            </div>
            `;                            
        } else {
            recipeHtml += `
                <div class="d-flex align-items-center mx-1">
                    <img src="icons/${currentSideCraftData.recipe[i][0]}.png" class="image_components">
                    <span style="${color} font-weight: 600; font-size: 20px;" class="ms-2">${currentSideCraftData.itemNames[idName]} x${requiredAmount} (${hasAmount})</span>
                </div>
            `;
        }
    }
    $('.components-responsive').html(recipeHtml);
}

window.addEventListener('message', function(event) {
	item = event.data;
	switch (event.data.action) {
		case 'openCraft':
			var craft = event.data.craft;
			var num = craft.length;
			var paragraph = '';
			var row = '<div class="row">';
			var lastRowNum = 0;
			var job = event.data.job;
			var added = 0
			var prevItemId = null

			for(var i = 0; i < num; i++) {
				for(var i1 = 0; i1 < craft[i].job.length; i1++){
					if(craft[i].job[i1] == job || craft[i].job[i1] == ''){
						var itemName = event.data.itemNames;
						var itemId = craft[i].item;
						var displayLabel = craft[i].label || itemName[itemId];
						var index = i + 1;
						var htmlId = `${itemId}_${index}wb_${event.data.wb}`;
						added++
                        
                        var timeStr = formatTime(craft[i].time);
                        var percentage = (craft[i].successCraftPercentage || 100) + '%';
                        var amount = (craft[i].amount || 1) + ' pièces';

                        row += `
                            <div class="col-12 mb-3">
                                <div class="card item-card" id="${htmlId}" data-item="${itemId}" data-index="${index}">
                                    <div class="card-body item-card-body d-flex align-items-center" id="selected${htmlId}">
                                        
                                        <div class="info-badges">
                                            <div class="badge-purple mb-1"><i class="fas fa-clock"></i> ${timeStr}</div>
                                            <div class="badge-purple">${craft[i].successCraftPercentage || 100}%</div>
                                        </div>

                                        <div class="item-image-container text-center me-3">
                                             <img src="icons/${itemId}.png" class="main-item-image">
                                        </div>

                                        <div class="item-details flex-grow-1 text-start">
                                            <div class="item-name-large">${displayLabel}</div>
                                            <div class="item-name-small">${itemId}</div>
                                            <div class="item-quantity">${amount}</div>
                                        </div>

                                    </div>
                                </div>
                            </div>
                        `;
						var myEle = document.getElementById(htmlId);
					if(!myEle) {
						$(document).on('click', "#"+htmlId, function() {
							var id = this.dataset.item;
							var craftIndex = this.dataset.index;
							$('.item-card-body').css('background-color', 'rgba(220, 220, 220, 0.20)');
							$('#selected'+this.id).css('background', 'linear-gradient(to right, rgba(0, 0, 0, .5), rgba(0, 0, 0, .2))');
							var sound = new Audio('click.mp3');
							sound.volume = 0.3;
							sound.play();
							$.post('https://'+GetParentResourceName()+'/action', JSON.stringify({
								action: "craft",
								item: id,
								crafts: craft,
								itemName: itemName,
								craftIndex: craftIndex,
							}));
						});
					}

                    prevItemId = itemId;
					}
				}
			}
			row += `</div>`;
			
			$('#craft-table').html(row);
			$('.title-name').html(event.data.name);

			$('.title').fadeIn();
			$('.itemslist').fadeIn();
			$('.crafting-body').fadeIn();
		break
	case 'openSideCraft':
		currentSideCraftData = event.data;
		$('.quantite').val(1);
		$('.quantite').off('input').on('input', function() {
			updateRequirements();
		});

		var canCraft = true
		var num = event.data.recipe.length;
		var recipe = ``;
		var img = `
		<div class="image_itemselected">
			<img src="icons/${event.data.itemNameID}.png" class="image" alt="Image">
			<span style="position: absolute; align-item: center; top: 3%; color: #fff; font-weight: 700; font-size: 30px;" class="ms-2">${event.data.itemName}</span>
		</div>
	`;

		$('#side-image').html(img);
		$('#craft-time').html(event.data.time);
		
		updateRequirements(); // Initial render

		/* Old rendering logic replaced by updateRequirements
		for(var i = 0; i < num; i++){
			var idName = event.data.recipe[i][0];
			if (event.data.recipe[i][2]){
				recipe += `
				<div class="d-flex justify-content-start align-items-center mx-1 flex-wrap">
				<div class="custom-item-card square-card">
					<img src="icons/${event.data.recipe[i][0]}.png" class="image_components">
					<div class="item-info">
						<span class="item-quantity">${event.data.inventory[i].key} / ${event.data.recipe[i][1]}</span>
					</div>
				</div>
			`;							
			} else {
				recipe += `
					<div class="d-flex align-items-center mx-1">
						<img src="icons/${event.data.recipe[i][0]}.png" class="image_components">
						<span style="color: #fff; font-weight: 600; font-size: 20px;" class="ms-2">${event.data.itemNames[idName]} x${event.data.recipe[i][1]} (${event.data.inventory[i].key})</span>
					</div>
				`;
			}
			

			if(event.data.recipe[i][1] > event.data.inventory[i].key){
				canCraft = false
			}
		}
		$('.components-responsive').html(recipe);
		*/

        $('#craft-button-div').html(`
        <button type="button" id="craft-button" data-item="${event.data.itemNameID}" data-recipe="${event.data.recipe}" data-amount="${event.data.itemAmount}" onclick="craft(this)" class="btn btn-blue flex-grow-1 mt-4" style="border-radius: .2vh; flex-basis: 80%; width: 50%; font-weight: 400; display: flex; align-items: center; justify-content: center; position: absolute; bottom: -15vh; left: 50%; transform: translateX(-50%);"><i class="fas fa-tools" style="margin-right: 8px;"></i>Fabriquer</button>
        `);
        $('#craft-button').fadeIn();

		$('#craft-percentage').html(event.data.percentage);

		$('.itemrequirements').fadeIn();
		break
		case 'ShowCraftCount':
    var time = event.data.time;
    var totalTime = event.data.totalTime;

    if (isNaN(totalTime) || totalTime <= 0) {
        totalTime = 10;
    }

    var progressBar = document.getElementById("crafting-progress");
    if (progressBar) {
        var percentage = ((totalTime - time) / totalTime) * 100;
        progressBar.style.width = percentage + "%";
    }

    if (!isTimerOn) {
        isTimerOn = true;
        $('.timer').fadeIn();
    }

    lastTime = time;
    break;
	case 'CompleteCraftCount':
		case 'FailedCraftCount':
			$('.timer').fadeOut();
			setTimeout(() => {
				$('#crafting-progress').css("width", "0%");
			}, 400);
			break;
		
			
				case 'FailedCraftCount':
					var itemName = event.data.name;
				
					$('.timer-card-body').css('background-color', '#990b0b');
					$('#crafting-text').html(`Failed to craft`);
					$('#item-name').html(`${itemName}`);
					$('#item-timer').html(`0s`);
				
					// R initialiser la barre de progression   0
					var progressBar = document.getElementById("crafting-progress");
					progressBar.value = 0;
				
					$('#cog').removeClass('fa-spin');
					$('#cog').removeClass('fa-cog');
				
					$('#cog').addClass('fa-times');
					break;
				
					case 'HideCraftCount':
					isTimerOn = false;
					$('.timer').fadeOut();
					setTimeout(function(){
						$('#cog').removeClass('fa-times');
						$('#cog').removeClass('fa-check');
						$('#cog').addClass('fa-spin');
						$('#cog').addClass('fa-cog');

						$('.timer-card-body').css('background-color', 'rgba(31, 94, 255, 1)');
					}, 400);
					break
	}
});

$(document).ready(function() {
	document.onkeyup = function(data) {
		if (data.which == 27) {
			$('.crafting-body').fadeOut();
			$('.title').fadeOut();
			$('.itemslist').fadeOut();
			$('.itemrequirements').fadeOut();
            $.post('https://'+GetParentResourceName()+'/action', JSON.stringify({
                action: "close",
            }));
		}
	};
});

function craft(t) {
	var itemId = t.dataset.item;
	var recipe = t.dataset.recipe;
	var amount = t.dataset.amount;
	var quantity = $('.quantite').val();
	if (!quantity || quantity < 1) {
		quantity = 1;
	}

    $.post('https://'+GetParentResourceName()+'/action', JSON.stringify({
        action: "craft-button",
        itemID: itemId,
        recipe: recipe,
        amount: amount,
		craftQuantity: quantity
    }));
}

var isTimerOn = false;
var startTime = 0;
var totalTime = 0;
var progressBar = document.getElementById("crafting-progress");

function updateProgress() {
    if (!isTimerOn) return;

    var elapsed = (Date.now() - startTime) / 1000; 
    var percentage = Math.min((elapsed / totalTime) * 100, 100);

    progressBar.style.width = percentage + "%";

    if (percentage < 100) {
        requestAnimationFrame(updateProgress); 
    } else {
        setTimeout(() => { 
            $('.custom-timer').fadeOut();
            progressBar.style.width = "0%"; 
        }, 500);
    }
}

window.addEventListener('message', function (event) {
    switch (event.data.action) {
        case 'ShowCraftCount':
            totalTime = event.data.time; 
            startTime = Date.now();
            isTimerOn = true;

            progressBar.style.width = "0%";
            $('.custom-timer').fadeIn();

            requestAnimationFrame(updateProgress);
            break;

        case 'CompleteCraftCount':
        case 'FailedCraftCount':
            isTimerOn = false;
            setTimeout(() => {
                $('.custom-timer').fadeOut();
                progressBar.style.width = "0%";
            }, 500);
            break;
    }
});
