lib.locale()
ESX = exports["es_extended"]:getSharedObject()
Keys = {}
Keys.Distance = 5 -- Distance to open or close
Keys.DistanceCreate = 5 -- Distance to create key
Keys.CreateKeyTime = 5000 -- progressBar time
Keys.ItemName = 'carkeys' -- Name item DB
Keys.CopyPrice = 50  -- Price to buy copy keys
Keys.Key = 'U'  -- KeyBind
Keys.NpcReclameKey = {
    {
        hash = '',
        pos =   vector3(-52.33, -1100.5, 26.44) ,
        heading = 116.0,
        icon = 'fas fa-key',
        label = locale('cerrajero'),
        blip = false 
    }
}
--Noti
RegisterNetEvent('sy_carkeys:Notification')
AddEventHandler('sy_carkeys:Notification', function(title, msg, type)
    ESX.ShowAdvancedNotification(msg)
end)