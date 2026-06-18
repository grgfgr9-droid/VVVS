config = {} 

Configk2rUI = {}

Configk2rUI.Menu = {
    TitreMenu = "MannyDEV",
    CouleurBouton = { R = 173, G = 36, B = 36},
    DegraderBanniere = { R = 33, G = 67, B = 235}
}

config.weaponHash = GetHashKey("WEAPON_POCKETLIGHT") -- si vous voulez utiliser un autre item pour la lampe uv
config.interactionKey = 38   
config.showHelpNotification = false 

config.getBloodGrp = function(firstName, lastName) -- si jamais vous avez un script avec des trucs de groupe sanguin
    return 'AB-'
end

config.notif = function(text) -- fonction de notification
    local ESX = exports.es_extended:getSharedObject()
    if ESX then
        ESX.ShowNotification(text)
    end
end

config.analysisTime = {
    blood = 1500,
    shell = 15000,
    bullet = 200
}

config.allowedJobs = {
    douille = { "police" },
    impact = { "police" },
    blood = { "ambulance" }
}

config.creatorCommand = 'sciencelabcreator'

config.hasPerm = function() -- si le joueuru peux ouvrir le creator 
    local ESX = exports.es_extended:getSharedObject()
    if not ESX then return false end

    local xPlayer = ESX.GetPlayerData()
    
    if xPlayer and xPlayer.group then
        return xPlayer.group == 'admin' or xPlayer.group == 'superadmin'
    end
    
    return false
end

