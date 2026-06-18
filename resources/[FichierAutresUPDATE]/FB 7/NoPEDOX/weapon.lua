local weaponScreen = {}

local currentObject
local currentHash
local createdObjects = {}

local anchorX, anchorY = 3.503, 4.45
local anchorDist = 1.5
local anchorZOffset = -1.0
local anchorYawOffset = 180.0

local function getScreenAnchor()
    local world, normal = GetWorldCoordFromScreenCoord(anchorX, anchorY)
    local target = world + normal * anchorDist
    local camRot = GetGameplayCamRot(2)
    return target, camRot
end

local function ensureDeleted(obj)
    if not obj or not DoesEntityExist(obj) then return end
    SetEntityCollision(obj, false, false)
    SetEntityVisible(obj, false, false)
    SetEntityAsMissionEntity(obj, true, true)
    SetEntityAsNoLongerNeeded(obj)
    DeleteObject(obj)
    DeleteEntity(obj)
end

local function applyComponents(obj, weaponHash, components)
    if not obj or not DoesEntityExist(obj) then return end
    if components and #components > 0 then
        for i = 1, #components do
            local comp = components[i]
            if comp then
                GiveWeaponComponentToWeaponObject(obj, comp)
            end
        end
    end
end

function weaponScreen.Create(args)
    weaponScreen.Delete()
    if not args or not args.weaponHash then return nil end

    if args.x then anchorX = args.x end
    if args.y then anchorY = args.y end
    if args.dist then anchorDist = args.dist end
    if args.z then anchorZOffset = args.z end
    if args.yaw then anchorYawOffset = args.yaw end

    local pos, rot = getScreenAnchor()
    local model = GetWeapontypeModel(args.weaponHash)
    if model and model ~= 0 then
        lib.requestModel(model, 1000)
    end
    local obj = CreateWeaponObject(args.weaponHash, 0, pos.x, pos.y, pos.z, false, 1.0, 0)
    if not obj or not DoesEntityExist(obj) then return nil end

    currentObject = obj
    currentHash = args.weaponHash
    createdObjects[#createdObjects+1] = obj

    SetEntityCollision(obj, false, false)
    SetEntityInvincible(obj, true)
    SetEntityVisible(obj, true)
    FreezeEntityPosition(obj, true)
    SetEntityAsMissionEntity(obj, true, true)

    SetEntityLodDist(obj, 1000)
    SetEntityNoCollisionEntity(obj, PlayerPedId(), false)

    SetEntityRotation(obj, 0.0, 0.0, rot.z + anchorYawOffset, 2, false)

    if args.components then
        applyComponents(obj, args.weaponHash, args.components)
    end

    CreateThread(function()
        while DoesEntityExist(obj) and currentObject == obj do
            local p, r = getScreenAnchor()
            SetEntityCoords(obj, p.x, p.y, p.z + anchorZOffset, false, false, false, true)
            SetEntityRotation(obj, 0.0, 0.0, r.z + anchorYawOffset, 2, false)
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            Wait(0)
        end
    end)

    return obj
end

function weaponScreen.Delete()
    ensureDeleted(currentObject)
    for i = 1, #createdObjects do
        ensureDeleted(createdObjects[i])
    end
    createdObjects = {}
    currentObject = nil
    currentHash = nil
end

function weaponScreen.Set(args)
    if not args or not args.weaponHash then return end
    if not currentObject or not DoesEntityExist(currentObject) or args.weaponHash ~= currentHash then
        return weaponScreen.Create(args)
    end

    if args.x then anchorX = args.x end
    if args.y then anchorY = args.y end
    if args.dist then anchorDist = args.dist end
    if args.z then anchorZOffset = args.z end
    if args.yaw then anchorYawOffset = args.yaw end

    RemoveAllWeaponComponentsFromWeaponObject(currentObject)
    applyComponents(currentObject, args.weaponHash, args.components)
end

function weaponScreen.Attach(componentHash)
    if currentObject and DoesEntityExist(currentObject) and componentHash then
        GiveWeaponComponentToWeaponObject(currentObject, componentHash)
    end
end

function weaponScreen.Detach(componentHash)
    if currentObject and DoesEntityExist(currentObject) and componentHash then
        RemoveWeaponComponentFromWeaponObject(currentObject, componentHash)
    end
end

function weaponScreen.SetAnchor(args)
    if not args then return end
    if args.x then anchorX = args.x end
    if args.y then anchorY = args.y end
    if args.dist then anchorDist = args.dist end
    if args.z then anchorZOffset = args.z end
    if args.yaw then anchorYawOffset = args.yaw end
end

exports('WeaponScreenCreate', weaponScreen.Create)
exports('WeaponScreenDelete', weaponScreen.Delete)
exports('WeaponScreenSet', weaponScreen.Set)
exports('WeaponScreenAttach', weaponScreen.Attach)
exports('WeaponScreenDetach', weaponScreen.Detach)
exports('WeaponScreenSetAnchor', weaponScreen.SetAnchor)

AddEventHandler('onResourceStop', function(res)
    if GetCurrentResourceName() == res then
        weaponScreen.Delete()
    end
end)