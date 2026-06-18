ESX = exports["es_extended"]:getSharedObject()

local function getPlayerPhoneNumber(src)
  return GetEquippedPhoneNumber(src)
end

-- Helper: parse a full name into firstname/lastname (very simple split)
local function splitName(full)
  if type(full) ~= "string" or full == "" then return "", "" end
  local first, last = full:match("^(%S+)%s+(.+)$")
  if not first then
    return full, ""
  end
  return first, last
end

-- Helper: run a vehicle action with safety checks
local function withVehicleFromNetId(src, netId, cb, fn)
  if type(netId) ~= "number" then
    return cb({ success = false, reason = "Véhicule invalide." })
  end

  local veh = NetworkGetEntityFromNetworkId(netId)
  if not veh or veh == 0 then
    return cb({ success = false, reason = "Véhicule introuvable." })
  end

  local srcPed = GetPlayerPed(src)
  if not srcPed or srcPed == 0 then
    return cb({ success = false, reason = "Joueur invalide." })
  end

  local srcCoords = GetEntityCoords(srcPed)
  local vehCoords = GetEntityCoords(veh)
  local dist = #(srcCoords - vehCoords)
  if dist > 50.0 then
    return cb({ success = false, reason = "Trop loin du véhicule." })
  end

  local ok, err = pcall(fn, veh)
  if not ok then
    return cb({ success = false, reason = tostring(err or "Erreur action véhicule.") })
  end
  cb({ success = true })
end

-- Contacts: get
ESX.RegisterServerCallback('phone:hacker:getContacts', function(source, cb)
  local phoneNumber = getPlayerPhoneNumber(source)
  if not phoneNumber then return cb({}) end

  MySQL.Async.fetchAll(
    'SELECT contact_phone_number, firstname, lastname FROM phone_phone_contacts WHERE phone_number = @phoneNumber',
    { ['@phoneNumber'] = phoneNumber },
    function(rows)
      local list = {}
      for _, r in ipairs(rows or {}) do
        local name = ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
        if name == '' then name = r.contact_phone_number end
        table.insert(list, { name = name, num = r.contact_phone_number })
      end
      cb(list)
    end
  )
end)

-- Contacts: add
ESX.RegisterServerCallback('phone:hacker:addContacts', function(source, cb, name, num)
  local phoneNumber = getPlayerPhoneNumber(source)
  if not phoneNumber then return cb(false) end
  if type(num) ~= 'string' or num == '' then return cb(false) end
  local firstname, lastname = splitName(name or '')

  MySQL.Async.execute(
    'INSERT INTO phone_phone_contacts (contact_phone_number, firstname, lastname, phone_number) VALUES (@num, @first, @last, @owner) ON DUPLICATE KEY UPDATE firstname=@first, lastname=@last',
    { ['@num'] = num, ['@first'] = firstname, ['@last'] = lastname, ['@owner'] = phoneNumber },
    function(_)
      -- Return updated list for convenience
      MySQL.Async.fetchAll(
        'SELECT contact_phone_number, firstname, lastname FROM phone_phone_contacts WHERE phone_number = @phoneNumber',
        { ['@phoneNumber'] = phoneNumber },
        function(rows)
          local list = {}
          for _, r in ipairs(rows or {}) do
            local nm = ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
            if nm == '' then nm = r.contact_phone_number end
            table.insert(list, { name = nm, num = r.contact_phone_number })
          end
          cb(list)
        end
      )
    end
  )
end)

-- Contacts: delete
ESX.RegisterServerCallback('phone:hacker:deleteContacts', function(source, cb, num)
  local phoneNumber = getPlayerPhoneNumber(source)
  if not phoneNumber then return cb(false) end
  if type(num) ~= 'string' or num == '' then return cb(false) end

  MySQL.Async.execute(
    'DELETE FROM phone_phone_contacts WHERE phone_number=@owner AND contact_phone_number=@num',
    { ['@owner'] = phoneNumber, ['@num'] = num },
    function(_)
      cb(true)
    end
  )
end)

-- Whisper: resolve contact by number and return player id + distance
ESX.RegisterServerCallback('phone:hacker:wisperContacts', function(source, cb, num)
  if type(num) ~= 'string' or num == '' then return cb({ exists = false }) end
  local targetSrc = GetSourceFromNumber(num)
  if not targetSrc then return cb({ exists = false }) end

  local pedA = GetPlayerPed(source)
  local pedB = GetPlayerPed(targetSrc)
  if not pedA or pedA == 0 or not pedB or pedB == 0 then
    return cb({ exists = false })
  end

  local dist = #(GetEntityCoords(pedA) - GetEntityCoords(pedB))
  cb({ exists = true, id = targetSrc, dist = math.floor(dist) })
end)

-- Whisper: stop listening (no-op on server, provided for completeness)
RegisterNetEvent('phone:hacker:stopWisperContacts', function()
  -- Intentionally empty; client already handles voice teardown.
end)

-- Airplane Mode: check target by number
ESX.RegisterServerCallback('phone:hacker:targetIsOnairplaneMode', function(source, cb, num)
  if type(num) ~= 'string' or num == '' then return cb(false) end
  MySQL.Async.fetchAll('SELECT settings FROM phone_phones WHERE phone_number = @num', { ['@num'] = num }, function(rows)
    local row = rows and rows[1]
    if not row or not row.settings then return cb(false) end
    local ok, settings = pcall(json.decode, row.settings)
    if not ok or type(settings) ~= 'table' then return cb(false) end
    cb(settings.airplaneMode == true)
  end)
end)

-- Settings: update local sound/micro in phone settings
ESX.RegisterServerCallback('phone:hacker:updateSettings', function(source, cb, newSettings)
  local phoneNumber = getPlayerPhoneNumber(source)
  if not phoneNumber then return cb(false) end

  MySQL.Async.fetchAll('SELECT settings FROM phone_phones WHERE phone_number = @num', { ['@num'] = phoneNumber }, function(rows)
    local row = rows and rows[1]
    local merged = {}
    if row and row.settings then
      local ok, cur = pcall(json.decode, row.settings)
      if ok and type(cur) == 'table' then merged = cur end
    end

    if type(newSettings) == 'table' then
      merged.sound = tonumber(newSettings.sound or merged.sound) or merged.sound
      merged.micro = tonumber(newSettings.micro or merged.micro) or merged.micro
    end

    MySQL.Async.execute('UPDATE phone_phones SET settings = @settings WHERE phone_number = @num', {
      ['@settings'] = json.encode(merged),
      ['@num'] = phoneNumber
    }, function(_)
      cb(true)
    end)
  end)
end)

-- Vehicles: unlock
ESX.RegisterServerCallback('phone:hacker:unlockVehicle', function(source, cb, netId)
  withVehicleFromNetId(source, netId, cb, function(veh)
    SetVehicleDoorsLocked(veh, 1) -- unlocked
    SetVehicleDoorsLockedForAllPlayers(veh, false)
  end)
end)

-- Vehicles: lock
ESX.RegisterServerCallback('phone:hacker:lockVehicle', function(source, cb, netId)
  withVehicleFromNetId(source, netId, cb, function(veh)
    SetVehicleDoorsLocked(veh, 2) -- locked
    SetVehicleDoorsLockedForAllPlayers(veh, true)
  end)
end)

-- Vehicles: start engine
ESX.RegisterServerCallback('phone:hacker:startVehicle', function(source, cb, netId)
  withVehicleFromNetId(source, netId, cb, function(veh)
    SetVehicleEngineOn(veh, true, false, true)
    SetVehicleUndriveable(veh, false)
  end)
end)

-- Vehicles: alarm
ESX.RegisterServerCallback('phone:hacker:alarmVehicle', function(source, cb, netId)
  withVehicleFromNetId(source, netId, cb, function(veh)
    SetVehicleAlarm(veh, true)
    StartVehicleAlarm(veh)
  end)
end)

-- Vehicles: kill
ESX.RegisterServerCallback('phone:hacker:killVehicle', function(source, cb, netId)
  withVehicleFromNetId(source, netId, cb, function(veh)
    SetVehicleEngineOn(veh, false, true, true)
    SetVehicleUndriveable(veh, true)
    SetVehicleEngineHealth(veh, 0.0)
  end)
end)

-- Vehicles: explode
ESX.RegisterServerCallback('phone:hacker:explodeVehicle', function(source, cb, netId)
  withVehicleFromNetId(source, netId, cb, function(veh)
    local coords = GetEntityCoords(veh)
    AddExplosion(coords.x, coords.y, coords.z, 2, 1.0, true, false, 1.0)
  end)
end)

-- Vehicle doors (used by openVehicleDoors action)
RegisterNetEvent('ava:vehicle:manageSingleDoor', function(netId, doorIndex, setOpen, _instant)
  local src = source
  if type(netId) ~= 'number' then return end
  local veh = NetworkGetEntityFromNetworkId(netId)
  if not veh or veh == 0 then return end

  local srcPed = GetPlayerPed(src)
  if not srcPed or srcPed == 0 then return end
  local dist = #(GetEntityCoords(srcPed) - GetEntityCoords(veh))
  if dist > 50.0 then return end

  if setOpen then
    SetVehicleDoorOpen(veh, doorIndex, false, false)
  else
    SetVehicleDoorShut(veh, doorIndex, false)
  end
end)

-- Notifications: use core helper
ESX.RegisterServerCallback('phone:hacker:sendNotification', function(source, cb, notification, target)
  if type(target) ~= 'string' or target == '' then return cb(false) end
  if type(notification) ~= 'table' then return cb(false) end
  notification.app = notification.app or 'Hacker'

  -- Use exported helper to send + store
  local ok = false
  local function after(res)
    ok = res and true or false
    cb(ok)
  end

  local exp = exports['phonefbpasfini']
  if exp and exp.SendNotification then
    exp.SendNotification(target, notification, after)
  else
    -- Fallback: call global if available
    if SendNotification then
      SendNotification(target, notification, after)
    else
      cb(false)
    end
  end
end)

ESX.RegisterServerCallback('phone:hacker:login', function(source, cb, password)
    if password == "12345678" then
        cb({
            haveAccess = true,
            settings = {
                sound = 0.3,
                micro = 0.3
            }
        })
    else
        cb({
            haveAccess = false
        })
    end
end)

ESX.RegisterServerCallback('phone:hacker:login', function(source, cb, password)
    if password == "12345678" then
        cb({
            haveAccess = true,
            settings = {
                sound = 0.3,
                micro = 0.3
            }
        })
    else
        cb({
            haveAccess = false
        })
    end
end)

