-- ============================================
-- SaltyTrains - Intégration Framework
-- Intégration avec ESX et QBCore
-- ============================================

ESX = nil
QBCore = nil

-- Initialise le framework selon la configuration
if Config.Framework == "ESX" then
    TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
    
    -- Si ESX est déjà chargé
    if ESX == nil then
        ESX = exports["es_extended"]:getSharedObject()
    end
elseif Config.Framework == "QBCore" then
    QBCore = exports['qb-core']:GetCoreObject()
end

-- Vérifie que le framework soit chargé
Citizen.CreateThread(function()
    if Config.Framework == "ESX" then
        while ESX == nil do
            TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
            Citizen.Wait(100)
        end
        print("^2[SaltyTrains]^0 Framework ESX chargé avec succès")
    elseif Config.Framework == "QBCore" then
        while QBCore == nil do
            QBCore = exports['qb-core']:GetCoreObject()
            Citizen.Wait(100)
        end
        print("^2[SaltyTrains]^0 Framework QBCore chargé avec succès")
    else
        print("^3[SaltyTrains]^0 Framework non reconnu : " .. tostring(Config.Framework))
    end
end)

