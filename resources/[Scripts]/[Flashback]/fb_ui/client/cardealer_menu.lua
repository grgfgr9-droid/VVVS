ESX = exports['es_extended']:getSharedObject()

RMenu.Add('cardealer', 'main', RageUI.CreateMenu('Concessionnaire', 'Outils'))
RMenu:Get('cardealer', 'main').Closable = true

local function nearestPlayers(radius)
    local res = {}
    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)
    for _, player in ipairs(GetActivePlayers()) do
        if player ~= PlayerId() then
            local ped = GetPlayerPed(player)
            if DoesEntityExist(ped) then
                local coords = GetEntityCoords(ped)
                local dist = #(myCoords - coords)
                if dist <= (radius or 5.0) then
                    table.insert(res, { sid = GetPlayerServerId(player), name = GetPlayerName(player) or ('ID ' .. tostring(GetPlayerServerId(player))), distance = dist })
                end
            end
        end
    end
    table.sort(res, function(a,b) return a.distance < b.distance end)
    return res
end

local playerJobName = nil

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    playerJobName = job and job.name or nil
end)

AddEventHandler('esx:playerLoaded', function(xPlayer)
    playerJobName = xPlayer and xPlayer.job and xPlayer.job.name or nil
end)

function OpenCardealerMenu()
    RageUI.Visible(RMenu:Get('cardealer', 'main'), true)
    CreateThread(function()
        while RageUI.Visible(RMenu:Get('cardealer', 'main')) do
            RageUI.IsVisible(RMenu:Get('cardealer', 'main'), function()
                RageUI.Button('Créer carte grise', nil, { RightLabel = '→→' }, true, {
                    onSelected = function()
                        local fullname = exports.fb_ui:ShowInput('Nom complet', false, 64, 'text', '')
                        if not fullname or fullname == '' then return end
                        local plate = exports.fb_ui:ShowInput('Plaque du véhicule', false, 12, 'text', '')
                        if not plate or plate == '' then return end
                        local near = nearestPlayers(5.0)
                        if #near == 0 then
                            ESX.ShowNotification('~r~Aucun client à proximité')
                            return
                        end
                        local targetId = near[1].sid
                        TriggerServerEvent('fb:vehicle:dealer:greyCardFromMenu', targetId, fullname, plate)
                    end
                })
                RageUI.Button('Créer clés de voiture', nil, { RightLabel = '→→' }, true, {
                    onSelected = function()
                        local plate = exports.fb_ui:ShowInput('Plaque du véhicule', false, 12, 'text', '')
                        if not plate or plate == '' then return end
                        TriggerServerEvent('fb:vehicle:dealer:createKeysSelf', plate)
                    end
                })
            end)
            Wait(0)
        end
    end)
end

RegisterNetEvent('fb_ui:concessopenMenu')
AddEventHandler('fb_ui:concessopenMenu', function()
    OpenCardealerMenu()
end)
--RegisterCommand('cardealer_f6', function()
  --  OpenCardealerMenu()
--end, false)

--RegisterKeyMapping('cardealer_f6', 'Ouvrir menu concessionnaire', 'keyboard', 'F6')
