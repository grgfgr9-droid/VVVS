Config = {
    Vehicles = {
        {name = "Panto", basePrice = 35, image = './img/panto.png'}, -- html/img
        {name = "Surge", basePrice = 70, image = './img/surge.png'}, -- html/img
        {name = "Utillitruck3", basePrice = 110, image = './img/utillitruck3.png'}, -- html/img
    },

    RentalDurations = {
        {duration = 15, label = "15 minutes", multiplier = 1}, 
        {duration = 30, label = "30 minutes", multiplier = 1.8}, 
        {duration = 60, label = "1 heure", multiplier = 3} 
    },

    RentalLocations = {
        {
            menuMarker = vector3(-239.21, -991.68, 29.29),
            spawnPoint = vector4(-253.38, -997.86, 29.45, 245.4),
            blipInfo = {sprite = 226, color = 3, label = "Location de véhicules"}
        },
        {
            menuMarker = vector3(-1034.9, -2733.24, 20.17),
            spawnPoint = vector4(-1032.87, -2731.45, 19.49, 239.4),
            blipInfo = {sprite = 226, color = 3, label = "Location de véhicules"}
        },
    },
    MarkerSettings = {
        type = 36,
        size = vector3(0.5, 0.5, 0.5),
        color = {r = 163, g = 158, b = 109, a = 100},
        bobUpAndDown = false,
        faceCamera = false,
        rotate = true,
        drawDistance = 10.0
    }
}