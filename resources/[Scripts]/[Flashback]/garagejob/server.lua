ESX = exports["es_extended"]:getSharedObject()


RegisterNetEvent("garagejob:spawnVehicle")
AddEventHandler("garagejob:spawnVehicle", function(model, spawn)
    TriggerClientEvent("garagejob:spawnVehicle", source, model, spawn)
end)

-- ========================
--   GARAGE BUILDER SAVE
-- ========================

local function loadConfigFile()
    local path = GetResourcePath(GetCurrentResourceName()) .. "/config.lua"
    local f = io.open(path, "r")
    if not f then return nil, "Impossible d'ouvrir config.lua" end
    local content = f:read("*a")
    f:close()
    return content
end

local function saveConfigFile(content)
    local path = GetResourcePath(GetCurrentResourceName()) .. "/config.lua"
    local f = io.open(path, "w+")
    if not f then return false, "Impossible d'écrire config.lua" end
    f:write(content)
    f:close()
    return true
end

local function serializeGarage(g)
    local function fmtVec3Raw(v)
        return ("vector3(%f, %f, %f)"):format(v.x, v.y, v.z)
    end
    local function fmtVec4Raw(v)
        return ("vector4(%f, %f, %f, %f)"):format(v.x, v.y, v.z, v.h)
    end

    local lines = {}
    lines[#lines+1] = "        {"
    lines[#lines+1] = ("            label = \"%s\","):format(g.label:gsub('"','\\"'))
    lines[#lines+1] = ("            menu = %s,"):format(fmtVec3Raw(g.menu))
    lines[#lines+1] = "            spawns = {"
    for _,s in ipairs(g.spawns or {}) do
        lines[#lines+1] = "                " .. fmtVec4Raw(s) .. ","
    end
    lines[#lines+1] = "            },"
    lines[#lines+1] = ("            despawn = %s"):format(fmtVec3Raw(g.despawn))
    if g.vehicles and #g.vehicles > 0 then
        lines[#lines+1] = ","
        lines[#lines+1] = "            vehicles = {"
        for _,v in ipairs(g.vehicles) do
            local lab = (v.label or ""):gsub('"','\\"')
            local mod = (v.model or ""):gsub('"','\\"')
            local img = (v.image or ""):gsub('"','\\"')
            lines[#lines+1] = ("                { label = \"%s\", model = \"%s\", image = \"%s\" },"):format(lab, mod, img)
        end
        lines[#lines+1] = "            }"
    end
    lines[#lines+1] = "        }"
    return table.concat(lines, "\n")
end

local function findMatchingBrace(txt, openPos)
    local i = openPos
    local depth = 1
    while i < #txt do
        i = i + 1
        local ch = txt:sub(i, i)
        if ch == '{' then depth = depth + 1 end
        if ch == '}' then
            depth = depth - 1
            if depth == 0 then return i end
        end
    end
    return nil
end

RegisterNetEvent('garagebuilder:save')
AddEventHandler('garagebuilder:save', function(data)
    local src = source
    if type(data) ~= 'table' or not data.job or not data.label or not data.menu or not data.despawn or not data.spawns or #data.spawns == 0 then
        TriggerClientEvent('garagebuilder:saved', src, { success=false, message='Champs manquants' })
        return
    end

    local content, err = loadConfigFile()
    if not content then
        TriggerClientEvent('garagebuilder:saved', src, { success=false, message=err })
        return
    end

    -- Locate Config.Garages block boundaries
    local garagesDecl = content:find("Config%.Garages%s*=%s*{")
    if not garagesDecl then
        TriggerClientEvent('garagebuilder:saved', src, { success=false, message='Config.Garages introuvable' })
        return
    end
    local garagesOpen = content:find("{", garagesDecl)
    local garagesClose = findMatchingBrace(content, garagesOpen)
    if not garagesOpen or not garagesClose then
        TriggerClientEvent('garagebuilder:saved', src, { success=false, message='Bloc Config.Garages invalide' })
        return
    end

    -- Search job block inside Garages block only
    local garagesBlock = content:sub(garagesOpen, garagesClose)
    -- Escape job for plain pattern and prepare quoted pattern
    local escapePlain = data.job:gsub("%%","%%%%"):gsub("%-","%%-"):gsub("%.","%%."):gsub("%+","%%+"):gsub("%*","%%*"):gsub("%?","%%?"):gsub("%(","%%("):gsub("%)","%%)")
    local quoted = data.job:gsub('"','\\"')
    local jobKeyStart = garagesBlock:find(escapePlain .. "%s*=%s*{") or garagesBlock:find("%[\""..quoted.."\"%]%s*=%s*{")

    if not jobKeyStart then
        -- Insert an empty job section just before the closing brace of Garages
        -- Assure a comma exists between the previous last entry and the new one
        local j = garagesClose - 1
        while j > garagesOpen do
            local ch = content:sub(j, j)
            if ch:match("%s") then
                j = j - 1
            else
                break
            end
        end
        local prevChar = content:sub(j, j)
        local separator = (prevChar ~= '{' and prevChar ~= ',' and prevChar ~= nil) and ",\n" or "\n"

        local safeKey = ("[\"%s\"]"):format(quoted)
        local newSection = ("    %s = {\n    }\n"):format(safeKey)
        content = content:sub(1, garagesClose - 1) .. separator .. newSection .. content:sub(garagesClose)
        -- Recompute boundaries after insertion
        garagesDecl = content:find("Config%.Garages%s*=%s*{")
        garagesOpen = content:find("{", garagesDecl)
        garagesClose = findMatchingBrace(content, garagesOpen)
        garagesBlock = content:sub(garagesOpen, garagesClose)
        jobKeyStart = garagesBlock:find("%[\""..quoted.."\"%]%s*=%s*{")
    end

    if not jobKeyStart then
        TriggerClientEvent('garagebuilder:saved', src, { success=false, message='Impossible de créer/trouver la section du job' })
        return
    end

    -- Compute absolute position of the job block open brace
    local relJobOpen = garagesBlock:find("{", jobKeyStart)
    local absJobOpen = (garagesOpen - 1) + relJobOpen
    local absJobClose = findMatchingBrace(content, absJobOpen)
    if not absJobClose then
        TriggerClientEvent('garagebuilder:saved', src, { success=false, message='Bloc job invalide' })
        return
    end

    -- Determine if we need a leading comma (if block already contains entries)
    local inside = content:sub(absJobOpen + 1, absJobClose - 1)
    local hasEntries = inside:match("%S") ~= nil

    local garageBlock = serializeGarage({
        label = data.label,
        menu = data.menu,
        spawns = data.spawns,
        despawn = data.despawn,
        vehicles = data.vehicles
    })

    local insertion = (hasEntries and ",\n" or "\n") .. garageBlock .. "\n"
    content = content:sub(1, absJobClose - 1) .. insertion .. content:sub(absJobClose)

    local ok, werr = saveConfigFile(content)
    if not ok then
        TriggerClientEvent('garagebuilder:saved', src, { success=false, message=werr })
        return
    end

    TriggerClientEvent('garagebuilder:saved', src, { success=true, job=data.job, garage=data })
end)

RegisterNetEvent('garagebuilder:delete')
AddEventHandler('garagebuilder:delete', function(data)
    local src = source
    if type(data) ~= 'table' or type(data.job) ~= 'string' or type(data.index) ~= 'number' then
        TriggerClientEvent('garagebuilder:deleted', src, { success=false, message='Paramètres invalides' })
        return
    end

    local content, err = loadConfigFile()
    if not content then
        TriggerClientEvent('garagebuilder:deleted', src, { success=false, message=err })
        return
    end

    -- Localiser le bloc Config.Garages
    local garagesDecl = content:find("Config%.Garages%s*=%s*{")
    if not garagesDecl then
        TriggerClientEvent('garagebuilder:deleted', src, { success=false, message='Config.Garages introuvable' })
        return
    end
    local garagesOpen = content:find("{", garagesDecl)
    local garagesClose = findMatchingBrace(content, garagesOpen)
    if not garagesOpen or not garagesClose then
        TriggerClientEvent('garagebuilder:deleted', src, { success=false, message='Bloc Config.Garages invalide' })
        return
    end

    local garagesBlock = content:sub(garagesOpen, garagesClose)
    -- Autoriser clés avec et sans guillemets
    local escapePlain = data.job:gsub("%%","%%%%"):gsub("%-","%%-"):gsub("%.","%%."):gsub("%+","%%+"):gsub("%*","%%*"):gsub("%?","%%?"):gsub("%(","%%("):gsub("%)","%%)")
    local quoted = data.job:gsub('"','\\"')
    local jobKeyStart = garagesBlock:find(escapePlain .. "%s*=%s*{") or garagesBlock:find("%[%\""..quoted.."\"%]%s*=%s*{")
    if not jobKeyStart then
        TriggerClientEvent('garagebuilder:deleted', src, { success=false, message='Job introuvable dans Config.Garages' })
        return
    end

    local relJobOpen = garagesBlock:find("{", jobKeyStart)
    local absJobOpen = (garagesOpen - 1) + relJobOpen
    local absJobClose = findMatchingBrace(content, absJobOpen)
    if not absJobClose then
        TriggerClientEvent('garagebuilder:deleted', src, { success=false, message='Bloc job invalide' })
        return
    end

    -- Parcourir les entrées top-level (garages) avec leurs séparateurs précédents
    local items = {}
    local p = absJobOpen + 1
    while p < absJobClose do
        -- ignorer espaces
        while p < absJobClose and content:sub(p,p):match('%s') do p = p + 1 end
        if p >= absJobClose then break end

        -- séparateur optionnel avant l'entrée (comma)
        local sepStart, sepEnd = nil, nil
        if content:sub(p,p) == ',' then
            sepStart = p
            p = p + 1
            while p < absJobClose and content:sub(p,p):match('%s') do p = p + 1 end
            sepEnd = p - 1
        end

        -- ignorer espaces avant l'accolade
        while p < absJobClose and content:sub(p,p):match('%s') do p = p + 1 end
        if p >= absJobClose then break end
        if content:sub(p,p) ~= '{' then
            local nextOpen = content:find('{', p)
            if not nextOpen or nextOpen >= absJobClose then break end
            p = nextOpen
        end
        local blockStart = p
        local blockEnd = findMatchingBrace(content, blockStart)
        if not blockEnd or blockEnd > absJobClose then break end

        items[#items+1] = { sepStart = sepStart, sepEnd = sepEnd or sepStart, blockStart = blockStart, blockEnd = blockEnd }
        p = blockEnd + 1
    end

    local idx = math.floor(data.index)
    if idx < 1 or idx > #items then
        TriggerClientEvent('garagebuilder:deleted', src, { success=false, message=('Index invalide (1-%d)'):format(#items) })
        return
    end

    local delStart, delEnd
    if items[idx].sepStart then
        -- Entrée non première: supprimer son séparateur précédent + le bloc
        delStart = items[idx].sepStart
        delEnd = items[idx].blockEnd
    else
        -- Première entrée: supprimer le bloc et, s'il existe, le séparateur qui précède la suivante
        delStart = items[idx].blockStart
        delEnd = items[idx].blockEnd
        if items[idx+1] and items[idx+1].sepStart then
            delEnd = items[idx+1].sepEnd or items[idx+1].sepStart
        end
    end

    content = content:sub(1, delStart - 1) .. content:sub(delEnd + 1)

    local ok, werr = saveConfigFile(content)
    if not ok then
        TriggerClientEvent('garagebuilder:deleted', src, { success=false, message=werr })
        return
    end

    TriggerClientEvent('garagebuilder:deleted', src, { success=true, job=data.job, index=idx })
end)
