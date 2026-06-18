local data = {}

-- Récupérer les objets framework si nécessaire
local ESX, QBCore = nil, nil
if Config.Framework == 'ESX' then
    local ok, obj = pcall(function() return exports['es_extended']:getSharedObject() end)
    if ok then ESX = obj end
elseif Config.Framework == 'QB' then
    local ok, core = pcall(function() return exports['qb-core']:GetCoreObject() end)
    if ok then QBCore = core end
end

Citizen.CreateThread(function()
	local file = json.decode(LoadResourceFile(GetCurrentResourceName(), "cache/videoPaths.json"))

	for k, v in pairs(Config.Cams) do
		if not file[k] then
			table.insert(file, {
				videos = {},
				skins = {},
				id = v.id,
				coords = v.camCoords,
				title = v.title,
				description = v.description,
				minFov = v.minFov,
				maxFov = v.maxFov,
				heading = v.camHeading,
				background = v.background,
				index = #file + 1
			})
		else
			for k_, v_ in pairs(file) do
				if v_.id == v.id then
					v_.coords = v.camCoords
					v_.title = v.title
					v_.description = v.description
					v_.minFov = v.minFov
					v_.maxFov = v.maxFov
					v_.heading = v.camHeading
					v_.background = v.background
				end
			end
		end
	end

	SaveResourceFile(GetCurrentResourceName(), "cache/videoPaths.json", json.encode(file), -1)

end)

local function createVideoCacheFile(tbl, id, center, coords, heading, title, description, minFov, maxFov, skins, recordingId)
	local fileName
	if recordingId then
		fileName = recordingId .. ".json"
	else
		local currentTime = os.time()
		local formattedTime = os.date("%d.%m.%Y_%H.%M.%S", currentTime)
		fileName = formattedTime .. ".json"
	end
	
	local resourceName = GetCurrentResourceName()
	local fullPath = "cache/videos/" .. fileName
	
	-- Check if file exists (load it)
	local existingContent = LoadResourceFile(resourceName, fullPath)
	local isAppend = false
	
	if existingContent and existingContent ~= "" and recordingId then
		-- Append mode
		local existingData = json.decode(existingContent)
		if existingData then
			-- tbl is the new batch of data
			-- We assume tbl is an array of frames
			local newData = json.decode(tbl)
			if newData then
				for _, frame in ipairs(newData) do
					table.insert(existingData, frame)
				end
				SaveResourceFile(resourceName, fullPath, json.encode(existingData), -1)
				isAppend = true
			end
		end
	end
	
	if not isAppend then
		-- Create new file (or overwrite if corrupted/empty)
		local file = SaveResourceFile(resourceName, fullPath, tbl, -1)
		if not file then
			print("Error while creating video cache file")
		end

		local filePaths = json.decode(LoadResourceFile(resourceName, "cache/videoPaths.json"))
		local fileFound = false

		for k, v in pairs(filePaths) do
			if v.id == id then
				fileFound = true
				-- Only insert if not already present (avoid duplicates if logic fails)
				local exists = false
				for _, vid in ipairs(v.videos) do
					if vid == fileName then exists = true break end
				end
				if not exists then
					table.insert(filePaths[k].videos, fileName)
					table.insert(filePaths[k].skins, {[fileName] = data[id]})
				end
			end
		end

		if not fileFound then
			-- récupérer le background défini dans Config.Cams pour cette caméra
			local bg = nil
			for _, cam in pairs(Config.Cams) do
				if cam.id == id then
					bg = cam.background
					break
				end
			end

			table.insert(filePaths, {
				videos = {},
				skins = {},
				id = id,
				center = center,
				coords = coords,
				title = title,
				description = description,
				minFov = minFov,
				maxFov = maxFov,
				heading = heading,
				background = bg,
				index = #filePaths + 1
			})
			table.insert(filePaths[#filePaths].videos, fileName)
		end

		SaveResourceFile(resourceName, "cache/videoPaths.json", json.encode(filePaths), -1)
	end
end

function getVideoCacheFile()
	local resourceName = GetCurrentResourceName()
	local file = LoadResourceFile(resourceName, "cache/videoPaths.json")
	file = json.decode(file)

	return file
end

RegisterNetEvent('videoRecordingCameras:getVideoCacheFile')
AddEventHandler('videoRecordingCameras:getVideoCacheFile', function()
	TriggerClientEvent('videoRecordingCameras:getVideoCacheFile', source, getVideoCacheFile())
end)	

RegisterNetEvent('videoRecordingCameras:createCacheFile')
AddEventHandler('videoRecordingCameras:createCacheFile', function(tbl, id, center, coords, heading, title, description, minFov, maxFov, skins, recordingId)
	createVideoCacheFile(tbl, id, center, coords, heading, title, description, minFov, maxFov, skins, recordingId)
end)	

RegisterNetEvent('videoRecordingCameras:watchVideo')
AddEventHandler('videoRecordingCameras:watchVideo', function(camIndex, videoIndex)
    local src = source
    local resourceName = GetCurrentResourceName()

    -- Autorisation par caméra
    local function findCamConfig(id)
        for _, cam in ipairs(Config.Cams or {}) do
            if cam.id == id then return cam end
        end
        return nil
    end
    local targetCam = findCamConfig(camIndex)
    local allowed = false
    local function hasJobAccess(jobName)
        if not jobName or not targetCam or not targetCam.permissions or not targetCam.permissions.jobs then return false end
        local jLower = string.lower(jobName)
        for _, j in ipairs(targetCam.permissions.jobs) do
            if j.name and jLower == string.lower(j.name) then return true end
        end
        return false
    end
    local function hasIdentifierAccess(license)
        if not license or not targetCam or not targetCam.permissions or not targetCam.permissions.identifiers then return false end
        for _, idItem in ipairs(targetCam.permissions.identifiers) do
            if idItem.identifier and idItem.identifier ~= '' and idItem.identifier == license then return true end
        end
        return false
    end

    if Config.Framework == 'ESX' then
        local xPlayer = ESX and ESX.GetPlayerFromId(src)
        if xPlayer then
            local jobName = (xPlayer.getJob() or {}).name
            local license = xPlayer.identifier
            allowed = hasJobAccess(jobName) or hasIdentifierAccess(license)
        end
    elseif Config.Framework == 'QB' then
        local Player = QBCore and QBCore.Functions.GetPlayer(src) or nil
        if Player then
            local jobName = ((Player.PlayerData or {}).job or {}).name
            local license = (Player.PlayerData or {}).license
            allowed = hasJobAccess(jobName) or hasIdentifierAccess(license)
        end
    else
        local identifiers = GetPlayerIdentifiers(src) or {}
        local licenseMatch = nil
        for _, id in ipairs(identifiers) do
            if string.sub(id, 1, 8) == 'license:' then
                licenseMatch = id
                break
            end
        end
        allowed = hasIdentifierAccess(licenseMatch)
    end

    if not allowed then
        TriggerClientEvent('videoRecordingCameras:watchVideo:denied', src, 'Vous n\'avez pas le job pour regarder les caméras')
        return
    end

    local file = getVideoCacheFile()
    local video
    local fileName

    for _, v in pairs(file) do
        if v.id == camIndex then
            file = v
            for k_, v_ in pairs(v.videos) do
                if k_ == videoIndex then
                    fileName = v_
                    video = LoadResourceFile(GetCurrentResourceName(), "cache/videos/"..v_)
                end
            end
        end
    end
    TriggerClientEvent('videoRecordingCameras:watchVideo', src, video, file, fileName) -- @file = infoFile
end)

RegisterNetEvent('videoRecordingCameras:deleteVideo')
AddEventHandler('videoRecordingCameras:deleteVideo', function(camIndex, videoIndex)
    local src = source
    local resourceName = GetCurrentResourceName()
    local filesJson = LoadResourceFile(resourceName, "cache/videoPaths.json")
    if not filesJson then
        TriggerClientEvent('videoRecordingCameras:deleteVideo:done', src, false)
        return
    end

    local files = json.decode(filesJson)
    if type(files) ~= 'table' then
        TriggerClientEvent('videoRecordingCameras:deleteVideo:done', src, false)
        return
    end

    local deletedFileName = nil
    for _, cam in ipairs(files) do
        if cam.id == camIndex and cam.videos and cam.videos[videoIndex] then
            deletedFileName = cam.videos[videoIndex]
            table.remove(cam.videos, videoIndex)
            if cam.skins and deletedFileName then
                for i = #cam.skins, 1, -1 do
                    local mapping = cam.skins[i]
                    if type(mapping) == 'table' and mapping[deletedFileName] ~= nil then
                        table.remove(cam.skins, i)
                    end
                end
            end
            break
        end
    end

    SaveResourceFile(resourceName, "cache/videoPaths.json", json.encode(files), -1)
    if deletedFileName then
        -- Vider le fichier (FiveM ne supprime pas physiquement)
        SaveResourceFile(resourceName, "cache/videos/" .. deletedFileName, "", -1)
    end

    TriggerClientEvent('videoRecordingCameras:deleteVideo:done', src, deletedFileName ~= nil)
end)

function tprint (tbl, indent)
	if not indent then indent = 0 end
	for k, v in pairs(tbl) do
	  formatting = string.rep("  ", indent) .. k .. ": "
	  if type(v) == "table" then
		print(formatting)
		tprint(v, indent+1)
	  elseif type(v) == 'boolean' then
		print(formatting .. tostring(v))      
	  else
		print(formatting .. v)
	  end
	end
  end


RegisterNetEvent('deleteVehicleForPlayer')
AddEventHandler('deleteVehicleForPlayer', function(vehicleNetId)
    local sourcePlayer = source
    TriggerClientEvent('clientDeleteVehicle', sourcePlayer, vehicleNetId)
end)

local data2 = {} -- weil man data[camId][source_] anscheinend nicht machen kann in json

RegisterNetEvent('GetPlayerOutfit')
AddEventHandler('GetPlayerOutfit', function(camId, outfit)
	if camId then
		local source_ = source

		if not data[camId] then
			data[camId] = {}
			data2[camId] = {}
		end

		if not data2[camId][source_] then
			table.insert( data[camId], {
				skin = outfit,
				id   = source_
			} )	
			data2[camId][source_] = {}
		end
	end
end)