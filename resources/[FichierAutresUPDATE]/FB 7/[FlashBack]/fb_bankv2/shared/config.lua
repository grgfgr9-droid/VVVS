Config = {
    distance = 3,
    OpenBankMessage = "Appuyez sur ~INPUT_CONTEXT~ pour ouvrir la bank",
    CreateAccountMessage = "Appuyez sur ~INPUT_CONTEXT~ pour créer un compte bancaire",
    depositmax = true,
    depositmaxprice = 4000,
    maxLegacyMigration = 1000000,
    autoMigrationEnabled = false,
    CashItem = 'money', -- nom de l'item cash dans ox_inventory (ex: 'money' ou 'cash')
}

Config.Banks = {
    {type = 6, vector3(257.156036, 221.498902, 106.266)},
    --{type = 6, vector3(249.191208, 220.364838, 106.283569)},
}

Config.CreateAccount = {
    {type = 6, vector3(252.31, 224.584610, 106.283570)}
}

Config.ATMProps = {
    `prop_atm_01`,  -- ATM mural
    `prop_atm_02`,  -- ATM debout
    `prop_atm_03`,  -- autre variation
    `prop_fleeca_atm` -- ATM Fleeca (certains mappings)
}
Config.ATMs = {
    -- Exemple d’ATM (ajoute-en autant que tu veux)
    vector3(-2839.05, 6234.5, 9.77),
}

Config.ATMMessage = "~g~Appuyez sur ~INPUT_CONTEXT~ pour accéder à l'ATM"

-- Utilisé coté server !
Config.GetPlayerMoneyItem = function(source)
    return exports.ox_inventory:GetItem(source, Config.CashItem)
end
Config.RemoveItem = function(source, item, count)
    return exports.ox_inventory:RemoveItem(source, item, count)
end
Config.AddItem = function(source, item, count)
    return exports.ox_inventory:AddItem(source, item, count)
end

-- Utilisé coté client !
Config.GetAllItems = function()
    -- Essaye d'utiliser ox_inventory côté client de manière sûre
    local ok, res
    -- Tentative 1: Search (certains builds)
    ok, res = pcall(function()
        if exports and exports.ox_inventory and exports.ox_inventory.Search then
            -- Retourne la liste des items (mode 'slots')
            return exports.ox_inventory:Search('slots')
        end
        return nil
    end)
    if ok and res then return res end

    -- Tentative 2: GetPlayerItems (autres builds)
    ok, res = pcall(function()
        if exports and exports.ox_inventory and exports.ox_inventory.GetPlayerItems then
            return exports.ox_inventory:GetPlayerItems()
        end
        return nil
    end)
    if ok and res then return res end

    -- Fallback: aucun inventaire compatible détecté
    return {}
end
