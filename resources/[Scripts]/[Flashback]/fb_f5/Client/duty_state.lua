FBF5_PublicServiceOnDuty = false

function IsPublicServiceOnDuty()
    return FBF5_PublicServiceOnDuty == true
end
--gére avec Zone illgales
RegisterNetEvent('Exost:client:PublicService:DutyState')
AddEventHandler('Exost:client:PublicService:DutyState', function(isOnDuty)
    FBF5_PublicServiceOnDuty = (isOnDuty == true)
    if ESX and ESX.ShowNotification then
        if FBF5_PublicServiceOnDuty then
            ESX.ShowNotification("~g~Service public: en service")
        else
            ESX.ShowNotification("~r~Service public: hors service")
        end
    end
end)