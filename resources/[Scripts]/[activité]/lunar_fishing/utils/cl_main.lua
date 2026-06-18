lib.locale('fr')

Utils = {}

---@diagnostic disable-next-line: duplicate-set-field
function Utils.getTableSize(t)
    local count = 0

	for _,_ in pairs(t) do
		count = count + 1
	end

	return count
end

---@generic K, V
---@param t table<K, V>
---@return V, K
---@diagnostic disable-next-line: duplicate-set-field
function Utils.randomFromTable(t)
    local index = math.random(1, #t)
    return t[index], index
end

local scenarios = {
    'WORLD_HUMAN_AA_COFFEE',
    'WORLD_HUMAN_AA_SMOKE',
    'WORLD_HUMAN_SMOKING'
}

local count = 0

function Utils.createPed(coords, model, options)
    if not IsModelValid(model) then
        error('Invalid ped model: %s', model)
    end

    local ped
    local interactPoint
    local active = false
    lib.points.new({
        coords = coords.xyz,
        distance = 100.0,
        onEnter = function()
            lib.requestModel(model)
            ped = CreatePed(4, model, coords.x, coords.y, coords.z - 1.0, coords.w, false, true)
            SetEntityInvincible(ped, true)
            FreezeEntityPosition(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            TaskStartScenarioInPlace(ped, Utils.randomFromTable(scenarios))

            if options then
                interactPoint = lib.points.new({
                    coords = coords.xyz,
                    distance = 2.0,
                    onEnter = function()
                        local opt = options[1]
                        if not opt then return end
                        active = true
                        ShowUI(opt.label, opt.icon or 0)
                        CreateThread(function()
                            while active do
                                Wait(0)
                                if IsControlJustReleased(0, 38) then
                                    if opt.onSelect then
                                        opt.onSelect(opt.args)
                                    end
                                end
                            end
                        end)
                    end,
                    onExit = function()
                        if not active then return end
                        active = false
                        HideUI()
                    end
                })
            end
        end,
        onExit = function()
            DeleteEntity(ped)
            SetModelAsNoLongerNeeded(model)
            ped = nil
            if interactPoint then
                interactPoint:remove()
                interactPoint = nil
                active = false
            end
        end
    })
end

---@class BlipData
---@field name string
---@field sprite integer
---@field color integer
---@field scale number

---@param coords vector3 | vector4
---@param data BlipData
function Utils.createBlip(coords, data)
    if not data then return end

    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)

    SetBlipSprite (blip, data.sprite)
    SetBlipDisplay(blip, 4)
    SetBlipScale  (blip, data.scale)
    SetBlipColour (blip, data.color)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(data.name)
    EndTextCommandSetBlipName(blip)

    return blip
end

---@param coords vector3 | vector4
---@param scale number
---@param color integer
function Utils.createRadiusBlip(coords, scale, color)
    local blip = AddBlipForRadius(coords.x, coords.y, coords.z, scale)

    SetBlipDisplay(blip, 4)
    SetBlipScale  (blip, scale)
    SetBlipColour (blip, color)
    SetBlipAsShortRange(blip, true)
    SetBlipAlpha(blip, 150)

    return blip
end

---@param jobs string | string[]
function Utils.hasJobs(jobs)
    if type(jobs) == 'string' then
        jobs = { jobs } ---@cast jobs string[]
    end

    for _, name in ipairs(jobs) do
        if Framework.getJob() ~= name then
            return false
        end
    end

    return true
end

---@class KeybindData
---@field name string
---@field description string
---@field defaultMapper? string (see: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/)
---@field defaultKey? string
---@field disabled? boolean
---@field disable? fun(self: CKeybind, toggle: boolean)

---@class Keybind : CKeybind
---@field addListener fun(name: string, cb: fun(self: CKeybind), args...: any)
---@field removeListener fun(name: string)

-- A wrapper around lib.addKeybind with extra functions.
---@param data KeybindData
---@return Keybind
function Utils.addKeybind(data)
    local bind = lib.addKeybind(data --[[@as KeybindProps]]) 

    local listeners = {}

    function bind.addListener(name, cb, ...)
        local args = ...
        listeners[name] = function()
            CreateThread(function()
                cb(args)
            end)
        end
    end

    function bind.removeListener(name)
        listeners[name] = nil
    end

    function bind.onReleased(self)
        for _, cb in pairs(listeners) do
            cb()
        end
    end

    return bind --[[@as Keybind]]
end

local labels = {}

lib.callback('lunar_fishing:getItemLabels', false, function(data)
    labels = data
end)

---@param name string
---@diagnostic disable-next-line: duplicate-set-field
function Utils.getItemLabel(name)
    return labels[name] or labels[name:upper()] or 'ITEM_NOT_FOUND'
end
if not Configk2rUI then
    Configk2rUI = {
        Menu = {
            TitreMenu = locale('fisherman'),
            CouleurBouton = { R = 255, G = 0, B = 0 },
            DegraderBanniere = { R = 255, G = 0, B = 0 }
        }
    }
end
