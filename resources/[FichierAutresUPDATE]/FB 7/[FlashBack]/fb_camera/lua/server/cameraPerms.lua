ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent('videoRecordingCameras:requestCamerasPermission')
AddEventHandler('videoRecordingCameras:requestCamerasPermission', function()
    local cameras = {}
    local source_ = source
    local resourceName = GetCurrentResourceName()
    local files = json.decode(LoadResourceFile(resourceName, "cache/videoPaths.json")) or {}

    local backgroundsById = {}
    for _, cam in ipairs(Config.Cams or {}) do
        backgroundsById[cam.id] = cam.background
    end

    local function ensureBackground(fileEntry)
        if fileEntry and (fileEntry.background == nil or fileEntry.background == '') then
            fileEntry.background = backgroundsById[fileEntry.id]
        end
        return fileEntry
    end

    if Config.Framework == "ESX" then
        local function isCameraAlreadyAdded(cam)
            for _, v in ipairs(cameras) do
                if v.cameras.id == cam then
                    return true
                end
            end
            return false
        end

        local function addCameraIfPermitted(jobName)
            local jobNameLower = jobName and string.lower(jobName) or nil
            for _, cam in ipairs(Config.Cams) do
                for _, job in ipairs(cam.permissions.jobs) do
                    local configuredJobLower = job.name and string.lower(job.name) or nil
                    if configuredJobLower and jobNameLower and configuredJobLower == jobNameLower then
                        if not isCameraAlreadyAdded(cam.id) then
                            for _, file in ipairs(files) do
                                if file.id == cam.id then
                                    table.insert(cameras, {cameras = ensureBackground(file)})
                                end
                            end
                        end
                    end
                end
            end
        end

        local function addCameraIfPermittedLicense(license)
            for _, cam in ipairs(Config.Cams) do
                for _, identifiers in ipairs(cam.permissions.identifiers) do
                    print(identifiers.identifier , license)
                    if identifiers.identifier == license then
                        if not isCameraAlreadyAdded(cam.id) then
                            for _, file in ipairs(files) do
                                if file.id == cam.id then
                                    table.insert(cameras, {cameras = ensureBackground(file)})
                                end
                            end
                        end
                    end
                end
            end
        end

        if Config.Framework == "ESX" then
            local xPlayer = ESX.GetPlayerFromId(source_)
            if xPlayer then
                local jobName = xPlayer.getJob().name
                addCameraIfPermitted(jobName)
                addCameraIfPermittedLicense(xPlayer.identifier)
            end
        end

        TriggerClientEvent('videoRecordingCameras:requestCamerasPermission', source_, cameras)

    else
        local validIdentifiers = {}
        local validJobs = {}
        local playerIdentifiers = GetPlayerIdentifiers(source_) or {}

        local function isCameraAlreadyAdded(cam)
            for _, v in ipairs(cameras) do
                if v.cameras.id == cam then
                    return true
                end
            end
            return false
        end

        local function checkIdentifiers()
            for _, id in ipairs(playerIdentifiers) do
                local match_
                if string.sub(id, 1, string.len("steam:")) == "steam:" then
                    match_ = string.match(id, ":(%w+)")
                elseif string.sub(id, 1, string.len("license:")) == "license:" then
                    match_ = string.match(id, ":(%w+)")
                elseif string.sub(id, 1, string.len("xbl:")) == "xbl:" then
                    match_ = string.match(id, ":(%w+)")
                elseif string.sub(id, 1, string.len("ip:")) == "ip:" then
                    match_ = string.match(id, ":(%w+)")
                elseif string.sub(id, 1, string.len("discord:")) == "discord:" then
                    match_ = string.match(id, ":(%w+)")
                elseif string.sub(id, 1, string.len("live:")) == "live:" then
                    match_ = string.match(id, ":(%w+)")
                end

                if match_ then
                    for _, cam in ipairs(Config.Cams or {}) do
                        for _, perm in ipairs((cam.permissions or {}).identifiers or {}) do
                            local identifier = perm.identifier or ""
                            if identifier ~= "" then
                                local permMatch = string.match(identifier, ":(%w+)")
                                if permMatch == match_ then
                                    validIdentifiers[cam.id] = true
                                end
                            end
                        end
                    end
                end
            end
        end

        local function checkJobs()
            for _, cam in ipairs(Config.Cams or {}) do
                for _, job in ipairs((cam.permissions or {}).jobs or {}) do
                    MySQL.Async.fetchAll(Config.JobsTableQuery, { ["@job"] = job.name }, function(result)
                        tprint(result)
                        if result[1] then
                            validJobs[cam.id] = true
                        end
                    end)
                end
            end
        end

        local function processPermissions()
            for _, cam in ipairs(Config.Cams or {}) do
                if validIdentifiers[cam.id] or validJobs[cam.id] then
                    if not isCameraAlreadyAdded(cam.id) then
                        for _, file in ipairs(files) do
                            if file.id == cam.id then
                                table.insert(cameras, {cameras = ensureBackground(file)})
                            end
                        end
                    end
                end
            end

            TriggerClientEvent('videoRecordingCameras:requestCamerasPermission', source_, cameras)
        end

        checkIdentifiers()
        checkJobs()
        processPermissions()
    end
end)

RegisterNetEvent('videoRecordingCameras:authorizeCameraAccess')
AddEventHandler('videoRecordingCameras:authorizeCameraAccess', function(camId)
    local src = source
    local allowed = false
    local reason = 'Vous n\'avez pas le job pour regarder les caméras'

    local targetCam = nil
    for _, cam in ipairs(Config.Cams or {}) do
        if cam.id == camId then
            targetCam = cam
            break
        end
    end

    if not targetCam then
        TriggerClientEvent('videoRecordingCameras:authorizeCameraAccessResult', src, camId, false, reason)
        return
    end

    local function hasJobAccess(jobName)
        if not jobName or not targetCam.permissions or not targetCam.permissions.jobs then return false end
        local jobLower = string.lower(jobName)
        for _, j in ipairs(targetCam.permissions.jobs) do
            if j.name and jobLower == string.lower(j.name) then
                return true
            end
        end
        return false
    end

    local function hasIdentifierAccess(license)
        if not license or not targetCam.permissions or not targetCam.permissions.identifiers then return false end
        for _, idItem in ipairs(targetCam.permissions.identifiers) do
            if idItem.identifier and idItem.identifier ~= '' and idItem.identifier == license then
                return true
            end
        end
        return false
    end

    if Config.Framework == 'ESX' then
        local xPlayer = ESX and ESX.GetPlayerFromId(src)
        if xPlayer then
            local jobName = nil
            if xPlayer.getJob then
                local j = xPlayer.getJob()
                jobName = j and j.name or nil
            else
                jobName = xPlayer.job and xPlayer.job.name or nil
            end
            local license = xPlayer.identifier
            -- debug
            print('[authorizeCameraAccess][ESX] src=', src, 'camId=', camId, 'job=', jobName, 'identifier=', license)
            allowed = hasJobAccess(jobName) or hasIdentifierAccess(license)
        end
    end

    TriggerClientEvent('videoRecordingCameras:authorizeCameraAccessResult', src, camId, allowed, allowed and nil or reason)
end)

function tprint(tbl, indent)
    if not indent then indent = 0 end
    for k, v in pairs(tbl) do
        local formatting = string.rep("  ", indent) .. k .. ": "
        if type(v) == "table" then
            print(formatting)
            tprint(v, indent + 1)
        elseif type(v) == 'boolean' then
            print(formatting .. tostring(v))
        else
            print(formatting .. v)
        end
    end
end
