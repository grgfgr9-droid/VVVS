local function sell(fishName)
    local fish = Config.fish[fishName]
    local heading = type(fish.price) == 'number' 
                    and locale('sell_fish_heading', Utils.getItemLabel(fishName), fish.price)
                    or locale('sell_fish_heading2', Utils.getItemLabel(fishName), fish.price.min, fish.price.max)
    local amount = lib.inputDialog(heading, {
        {
            type = 'number',
            label = locale('amount'),
            min = 1,
            required = true
        }
    })?[1] --[[@as number?]]

    if not amount then
        lib.showContext('sell_fish')
        return
    end

    local success = lib.callback.await('lunar_fishing:sellFish', false, fishName, amount)

    if success then
        ShowProgressBar(locale('selling'), 3000, false, {
            dict = 'misscarsteal4@actor',
            clip = 'actor_berating_loop'
        })
        ShowNotification(locale('sold_fish'), 'success')
    else
        ShowNotification(locale('not_enough_fish'), 'error')
    end
end

local function sellFish()
    local options = {}

    for fishName, fish in pairs(Config.fish) do
        if Framework.hasItem(fishName) then
            table.insert(options, {
                title = Utils.getItemLabel(fishName),
                ---@diagnostic disable-next-line: unused-function, param-type-mismatch
                description = type(fish.price) == 'number' and locale('fish_price', fish.price)
                            or locale('fish_price2', fish.price.min, fish.price.max),
                image = GetInventoryIcon(fishName),
                onSelect = sell,
                price = type(fish.price) == 'number' and fish.price or fish.price.min,
                args = fishName
            })
        end
    end

    if #options == 0 then
        ShowNotification(locale('nothing_to_sell'), 'error')
        return
    end

    table.sort(options, function(a, b)
        return a.price < b.price
    end)

    lib.registerContext({
        id = 'sell_fish',
        title = locale('sell_fish'),
        menu = 'fisherman',
        options = options
    })

    Wait(60)

    lib.showContext('sell_fish')
end

---@param data { type: string, index: integer }
local function buy(data)
    local type, index in data
    local item = Config[type][index]
    local amount = lib.inputDialog(locale('buy_heading', Utils.getItemLabel(item.name), item.price), {
        {
            type = 'number',
            label = locale('amount'),
            min = 1,
            required = true
        }
    })?[1] --[[@as number?]]

    if not amount then
        lib.showContext(type == 'fishingRods' and 'buy_rods' or 'buy_baits')
        return
    end

    local success = lib.callback.await('lunar_fishing:buy', false, data, amount)

    if success then
        ShowProgressBar(locale('buying'), 3000, false, {
            dict = 'misscarsteal4@actor',
            clip = 'actor_berating_loop'
        })
        ShowNotification(locale('bought_item'), 'success')
    else
        ShowNotification(locale('not_enough_' .. Config.ped.buyAccount), 'error')
    end
end

local function buyRods()
    local options = {}

    for index, rod in ipairs(Config.fishingRods) do
        table.insert(options, {
            title = Utils.getItemLabel(rod.name),
            description = locale('rod_price', rod.price),
            image = GetInventoryIcon(rod.name),
            disabled = rod.minLevel > GetCurrentLevel(),
            onSelect = buy,
            args = { type = 'fishingRods', index = index }
        })
    end

    lib.registerContext({
        id = 'buy_rods',
        title = locale('buy_rods'),
        menu = 'fisherman',
        options = options
    })

    Wait(60)

    lib.showContext('buy_rods')
end

local function buyBaits()
    local options = {}

    for index, bait in ipairs(Config.baits) do
        table.insert(options, {
            title = Utils.getItemLabel(bait.name),
            description = locale('bait_price', bait.price),
            image = GetInventoryIcon(bait.name),
            disabled = bait.minLevel > GetCurrentLevel(),
            onSelect = buy,
            args = { type = 'baits', index = index }
        })
    end

    lib.registerContext({
        id = 'buy_baits',
        title = locale('buy_baits'),
        menu = 'fisherman',
        options = options
    })

    Wait(60)

    lib.showContext('buy_baits')
end

local fishermanMenu, buyRodsMenu, buyBaitsMenu, sellFishMenu
local uiStarted = false

local function ensureMenus()
    if not fishermanMenu then
        fishermanMenu = RageUI.CreateMenu(locale('fisherman'), "", 1400, 110)
        buyRodsMenu = RageUI.CreateSubMenuStaff(fishermanMenu, locale('buy_rods'), "")
        buyBaitsMenu = RageUI.CreateSubMenuStaff(fishermanMenu, locale('buy_baits'), "")
        sellFishMenu = RageUI.CreateSubMenuStaff(fishermanMenu, locale('sell_fish'), "")
    end

    if not uiStarted then
        uiStarted = true
        CreateThread(function()
            while true do
                Wait(0)
                RageUI.IsVisible(fishermanMenu, function()
                    local level = GetCurrentLevel()
                    local progress = GetCurrentLevelProgress() * 100
                    RageUI.Button(locale('level', level), locale('level_desc', math.floor(100 - progress)), {}, false, {})
                    RageUI.Button(locale('buy_rods'), locale('buy_rods_desc'), {}, true, {}, buyRodsMenu)
                    RageUI.Button(locale('buy_baits'), locale('buy_baits_desc'), {}, true, {}, buyBaitsMenu)
                    RageUI.Button(locale('sell_fish'), locale('sell_fish_desc'), {}, true, {}, sellFishMenu)
                end)

                RageUI.IsVisible(buyRodsMenu, function()
                    for index, rod in ipairs(Config.fishingRods) do
                        local enabled = rod.minLevel <= GetCurrentLevel()
                        RageUI.Button(Utils.getItemLabel(rod.name), locale('rod_price', rod.price), {}, enabled, { onSelected = function() buy({ type = 'fishingRods', index = index }) end })
                    end
                end)

                RageUI.IsVisible(buyBaitsMenu, function()
                    for index, bait in ipairs(Config.baits) do
                        local enabled = bait.minLevel <= GetCurrentLevel()
                        RageUI.Button(Utils.getItemLabel(bait.name), locale('bait_price', bait.price), {}, enabled, { onSelected = function() buy({ type = 'baits', index = index }) end })
                    end
                end)

                RageUI.IsVisible(sellFishMenu, function()
                    local any = false
                    for fishName, fish in pairs(Config.fish) do
                        if Framework.hasItem(fishName) then
                            any = true
                            local desc = type(fish.price) == 'number' and locale('fish_price', fish.price) or locale('fish_price2', fish.price.min, fish.price.max)
                            RageUI.Button(Utils.getItemLabel(fishName), desc, {}, true, { onSelected = function() sell(fishName) end })
                        end
                    end
                    if not any then
                        RageUI.Button(locale('nothing_to_sell'), '', {}, false, {})
                    end
                end)
            end
        end)
    end
end

local function open()
    ensureMenus()
    RageUI.Visible(fishermanMenu, true)
end

for _, coords in ipairs(Config.ped.locations) do
    Utils.createPed(coords, Config.ped.model, {
        {
            label = locale('open_fisherman'),
            icon = 'comment',
            onSelect = open
        }
    })
    if GetResourceState('fb_context') == 'started' then
        local ECM = exports['fb_context']
        ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
            if not hitSomething or not hitEntity or not IsEntityAPed(hitEntity) then return end
            if GetEntityModel(hitEntity) ~= Config.ped.model then return end
            local epos = GetEntityCoords(hitEntity)
            local pos = coords.xyz
            if #(epos - pos) > 3.0 then return end
            local item = ECM:AddItem(0, locale('open_fisherman'))
            ECM:OnActivate(item, function()
                open()
            end)
            ECM:CloseOnActivate(item, true)
        end)
    end
    Utils.createBlip(coords, Config.ped.blip)
end
