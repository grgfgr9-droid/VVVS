local editing = false
local deleting = false
local Point1 = false
local Point2 = false
local ActivePosters = {}
local CurrentPoster = {}
local GLOBAL_COORDS = nil
local DUILoaded = false
TXD = nil

local function RotationToDirection(rot)
	rot = rot or GetGameplayCamRot(2)
	local rotZ = rot.z  * ( 3.141593 / 180.0 )
	local rotX = rot.x  * ( 3.141593 / 180.0 )
	local c = math.cos(rotX)
	local multXY = math.abs(c)   
	local res = vector3((math.sin(rotZ) * -1) * multXY, math.cos(rotZ) * multXY, math.sin(rotX)) 
	return res 
end

local function GetCoordsInFrontOfCam(...)   
	local unpack = table.unpack   
	local coords,direction = GetGameplayCamCoord(), RotationToDirection()   
	local inTable  = {...}   
	local retTable = {}    
	if (#inTable == 0) or (inTable[1] < 0.000001) then
		inTable[1] = 0.000001
	end    
	for k,distance in pairs(inTable) do     
		if (type(distance) == "number") then       
			if (distance == 0) then         
				retTable[k] = coords       
			else         
				retTable[k] = vector3(coords.x + (distance * direction.x), coords.y + (distance * direction.y), coords.z + (distance * direction.z))  
			end     
		end   
	end   
	return unpack(retTable)
end

local function DrawSelectedArea(PointA, PointB, minZ, maxZ, r, g, b, a)
	DrawPoly(PointB.x, PointB.y, minZ, PointB.x, PointB.y, maxZ, PointA.x, PointA.y, maxZ, r, g, b, a)
	DrawPoly(PointB.x, PointB.y, minZ, PointA.x, PointA.y, maxZ, PointA.x, PointA.y, minZ, r, g, b, a)
end

local function DrawImageOnArea(PointA, PointB, minZ, maxZ, r, g, b, a, texture, dict)
	DrawSpritePoly(PointB.x, PointB.y, minZ, PointB.x, PointB.y, maxZ, PointA.x, PointA.y, maxZ, r, g, b, a, texture, dict, 1.0, 1.0, 1.0, 1.0, 0.0, 1.0, 0.0, 0.0, 1.0)
	DrawSpritePoly(PointA.x, PointA.y, maxZ, PointA.x, PointA.y, minZ, PointB.x, PointB.y, minZ, r, g, b, a, texture, dict, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 1.0)
end

--[[
local function CreatePosterDUI(image)
    DUILoaded = false
    image.duiObj = CreateDui(string.format("https://cfx-nui-%s/web/dist/index.html", GetCurrentResourceName()), image.width, image.height)
    image.duiHandle = GetDuiHandle(image.duiObj)
    image.txd = CreateRuntimeTxd(image.textureid)
    image.texture = CreateRuntimeTextureFromDuiHandle(image.txd, image.txn, image.duiHandle)
    while not DUILoaded do Wait(0) end
    SendDuiMessage(image.duiObj, json.encode({
        action = "setDUIVariables",
        imageSrc = image.url,
        width = image.width,
        height = image.height,
    }))
    ActivePosters[#ActivePosters+1] = image
end
function loadData()
    for k,v in pairs(images) do
        DUILoaded = false
        v.duiObj = CreateDui(string.format("https://cfx-nui-%s/web/dist/index.html", GetCurrentResourceName()), v.width, v.height)
        v.duiHandle = GetDuiHandle(v.duiObj)
        v.txd = CreateRuntimeTxd(v.textureid)
        v.texture = CreateRuntimeTextureFromDuiHandle(v.txd, v.txn, v.duiHandle)
        while not DUILoaded do Wait(0) end
        SendDuiMessage(v.duiObj, json.encode({
            action = "setDUIVariables",
            imageSrc = v.url,
            width = v.width,
            height = v.height,
        }))
        ActivePosters[#ActivePosters+1] = v
        Wait(1000)
    end
end]]

local function CreatePosterDUI(image)
    DUILoaded = false
    image.duiObj = CreateDui(string.format("https://cfx-nui-%s/web/dist/index.html", GetCurrentResourceName()), image.width, image.height)
    image.duiHandle = GetDuiHandle(image.duiObj)
    image.txd = CreateRuntimeTxd(image.textureid)
    image.texture = CreateRuntimeTextureFromDuiHandle(image.txd, image.txn, image.duiHandle)
    while not DUILoaded do Wait(0) end
    SendDuiMessage(image.duiObj, json.encode({
        action = "setDUIVariables",
        imageSrc = image.url,
        width = image.width,
        height = image.height,
    }))
    ActivePosters[#ActivePosters+1] = image
end

RegisterNetEvent(POSTERS.EVENTS.CLIENT_DELETE_IMAGE, function(id)
    for k,v in pairs(ActivePosters) do
        if v.id == id then
            DestroyDui(v.duiObj)
            table.remove(ActivePosters, k)
            break
        end
    end
end)

RegisterNetEvent(POSTERS.EVENTS.CLIENT_SEND_ADDED_IMAGE, function(newImage)
    DUILoaded = false
    newImage.duiObj = CreateDui(string.format("https://cfx-nui-%s/web/dist/index.html", GetCurrentResourceName()), newImage.width, newImage.height)
    newImage.duiHandle = GetDuiHandle(newImage.duiObj)
    newImage.txd = CreateRuntimeTxd(newImage.textureid)
    newImage.texture = CreateRuntimeTextureFromDuiHandle(newImage.txd, newImage.txn, newImage.duiHandle)
    while not DUILoaded do Wait(0) end
    SendDuiMessage(newImage.duiObj, json.encode({
        action = "setDUIVariables",
        imageSrc = newImage.url,
        width = newImage.width,
        height = newImage.height,
    }))
    ActivePosters[#ActivePosters+1] = newImage
end)

local function PlaceImage()
    editing = true
    Point1 = false
    Point2 = false
    CurrentPoster = {}
    while editing do
        DisableControlAction(0, POSTERS.CONFIG.CONTROL_PLACE, true)
        local start,fin = GetCoordsInFrontOfCam(0, 5000)
        local ray = StartShapeTestRay(start.x, start.y, start.z, fin.x, fin.y, fin.z, 4294967295, PlayerPedId(), 5000)
        local _ray,hit,pos,norm,ent = GetShapeTestResult(ray)
        if hit then
            DrawSphere(pos, 0.06, 0, 255, 0, 0.5)
            if not Point1 then
                if IsDisabledControlJustReleased(0, POSTERS.CONFIG.CONTROL_PLACE) then
                    Point1 = pos
                    Point2 = pos
                    Wait(100)

                end
            end
            if Point2 then
                Point2 = pos
                if IsDisabledControlJustReleased(0, POSTERS.CONFIG.CONTROL_PLACE) then
                    editing = false
                end
            end
        end
        if Point1 then
            DrawSelectedArea(Point1, Point2, Point2.z, Point1.z, 0, 155, 0, 80)
        end
        Wait(0)
    end
    if #(Point1 - Point2) < POSTERS.CONFIG.MAX_SIZE then
        CurrentPoster.pointA = Point1
        CurrentPoster.pointB = Point2
        SendNUIMessage({ action = "openEditor" })
        SetNuiFocus(true, true)
    else
        exports['vNotif']:createNotification({
            type = 'ROUGE',
            content = "La taille du poster doit être inférieure à 50m"
        })
    end
end

function DeleteImage()
    deleting = true
    AddTextEntry('TEXT_UI', '~INPUT_CONTEXT~ Sélectionner la zone de l\'image')

    while deleting do
        DisableControlAction(0, POSTERS.CONFIG.CONTROL_PLACE, true)

        -- Affichage du texte UI natif
        SetTextComponentFormat('TEXT_UI')
        DisplayHelpTextFromStringLabel(0, 0, 1, -1)

        local start, fin = GetCoordsInFrontOfCam(0, 5000)
        local ray = StartShapeTestRay(start.x, start.y, start.z, fin.x, fin.y, fin.z, 4294967295, PlayerPedId(), 5000)
        local _ray, hit, pos, norm, ent = GetShapeTestResult(ray)

        if hit then
            DrawSphere(pos, 0.06, 0, 255, 0, 0.5)
            if IsDisabledControlJustReleased(0, POSTERS.CONFIG.CONTROL_PLACE) then
                deleting = false
                
                local closestDist, currentKey = 999.9, 1
                local currentPoster = nil
                for k, v in pairs(ActivePosters) do
                    if #(pos - v.pointA) < closestDist then
                        closestDist = #(pos - v.pointA)
                        currentKey = v.id
                        currentPoster = v
                    end
                    if #(pos - v.pointB) < closestDist then
                        closestDist = #(pos - v.pointB)
                        currentKey = v.id
                        currentPoster = v
                    end
                end

                if closestDist < POSTERS.CONFIG.DELETE_DISTANCE then
                    TaskStartScenarioInPlace(PlayerPedId(), "WORLD_HUMAN_MAID_CLEAN", 0, true) 
                    local progress = 10000 

                    Citizen.CreateThread(function()
                        Citizen.Wait(progress)
                        ClearPedTasks(PlayerPedId()) 
                        TriggerServerEvent(POSTERS.EVENTS.DELETE_IMAGE, currentKey, GetPlayerName(PlayerId()) == currentPoster.cid)
                        print('Poster sent for deletion!')
                    end)
                else
                    print('Could not find a poster close enough to delete. Please try again')
                end
            end
        end
        Wait(0)
    end
end

RegisterNUICallback("exit", function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback("loaded", function(_, cb)
    DUILoaded = true
    cb({resName = GetCurrentResourceName()})
end)

RegisterNUICallback("savePoster", function(data, cb)
    SetNuiFocus(false, false)
    CurrentPoster.url = data.url
    CurrentPoster.width = data.width
    CurrentPoster.height = data.height
    CurrentPoster.id = math.random(999999, 999999999)
    CurrentPoster.cid = GetPlayerName(PlayerId())
    CurrentPoster.textureid = "newtexture"..tostring(math.random(1, 100000))
    CurrentPoster.txn = "newtexture"..tostring(math.random(1, 100000))
    TriggerServerEvent(POSTERS.EVENTS.ADD_NEW_IMAGE, CurrentPoster)
    cb('ok')
end)

CreateThread(function()
    while true do
        GLOBAL_COORDS = GetEntityCoords(PlayerPedId())
        Wait(1500)
    end
end)

CreateThread(function()
    while true do
        local sleep = 1500
        for k,v in pairs(ActivePosters) do
            if #(GLOBAL_COORDS - v.pointA) < POSTERS.CONFIG.DRAW_DISTANCE or #(GLOBAL_COORDS - v.pointB) < POSTERS.CONFIG.DRAW_DISTANCE then
                sleep = 0
                DrawImageOnArea(v.pointA, v.pointB, v.pointB.z, v.pointA.z, 255, 255, 255, 255, v.textureid, v.txn)
            end
        end
        Wait(sleep)
    end
end)

RegisterNetEvent(POSTERS.EVENTS.PLACE_IMAGE, PlaceImage)

RegisterNetEvent(POSTERS.EVENTS.REMOVE_POSTER, DeleteImage)

RegisterCommand("poster", function(source, args, raw)
    PlaceImage()
end)

RegisterNetEvent(POSTERS.EVENTS.CLIENT_SEND_ALL, function(images)
    for _, v in ipairs(images) do
        -- Normaliser les points venant du JSON en vector3
        if v.pointA ~= nil and type(v.pointA) == 'table' then
            local ax = v.pointA.x or v.pointA[1] or 0.0
            local ay = v.pointA.y or v.pointA[2] or 0.0
            local az = v.pointA.z or v.pointA[3] or 0.0
            v.pointA = vector3(ax + 0.0, ay + 0.0, az + 0.0)
        end
        if v.pointB ~= nil and type(v.pointB) == 'table' then
            local bx = v.pointB.x or v.pointB[1] or 0.0
            local by = v.pointB.y or v.pointB[2] or 0.0
            local bz = v.pointB.z or v.pointB[3] or 0.0
            v.pointB = vector3(bx + 0.0, by + 0.0, bz + 0.0)
        end
        CreatePosterDUI(v)
    end
end)
CreateThread(function()
    -- Demander les affiches persistées au démarrage du client
    Wait(2000)
    TriggerServerEvent(POSTERS.EVENTS.REQUEST_ALL)
end)