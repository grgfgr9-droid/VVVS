-- Iframe System
-- Web page display system for in-game computers and terminals (French locale)

local ESX = exports.es_extended:getSharedObject()

-- Track active iframes
local activeIframes = {}
local closedIframes = {}

-- Export: Open iframe
exports("openIframe", function(iframeRef, url, imageUrl, autoClose)
  AddNuiFocus("iframe")
  
  -- Mark as active
  activeIframes[iframeRef] = true
  closedIframes[iframeRef] = nil
  
  -- Send to UI
  SendReactMessage("Iframe:Open", {
    ref = iframeRef,
    frameData = {
      url = url,
      img = imageUrl,
      display = true,
      closeAuto = autoClose
    }
  })
end)

-- Export: Display iframe
exports("displayIframe", function(iframeRef)
  AddNuiFocus("iframe")
  
  -- Mark as active
  activeIframes[iframeRef] = true
  closedIframes[iframeRef] = nil
  
  -- Send to UI
  SendReactMessage("Iframe:Display", {
    ref = iframeRef,
    display = true
  })
end)

-- Export: Hide iframe
exports("hideIframe", function(iframeRef)
  RemoveNuiFocus("iframe")
  
  -- Send to UI
  SendReactMessage("Iframe:Display", {
    ref = iframeRef,
    display = false
  })
end)

-- Export: Close iframe
exports("closeIframe", function(iframeRef)
  RemoveNuiFocus("iframe")
  
  -- Send to UI
  SendReactMessage("Iframe:Close", {
    ref = iframeRef
  })
end)

-- NUI Callback: Iframe closed from UI
RegisterNUICallback("Iframe:Close", function(data, cb)
  local autoClose = data.closeAuto
  
  if autoClose then
    -- Auto-close: remove from active list
    activeIframes[data.ref] = nil
  else
    -- Manual close: store timeout
    local timeoutId = math.random(1, 99999999)
    closedIframes[data.ref] = timeoutId
    
    -- Set timeout to cleanup after 5 minutes (300000ms)
    SetTimeout(300000, function()
      -- Check if iframe is still marked as closed
      if activeIframes[data.ref] then
        return  -- Was re-opened
      end
      
      if closedIframes[data.ref] ~= timeoutId then
        return  -- Different timeout, skip
      end
      
      -- Cleanup
      activeIframes[data.ref] = nil
      closedIframes[data.ref] = nil
      
      -- Call close function
      local resource = GetCurrentResourceName()
      exports[resource].closeIframe(data.ref)
    end)
  end
  
  -- Trigger emote cancel event
  TriggerEvent("fb:emotecancel")
  
  -- Remove UI focus
  RemoveNuiFocus("iframe")
  
  cb("ok")
end)

-- Computer/Terminal Locations
local COMPUTER_LOCATIONS = {
  {
    coords = vector3(441, -979, 30),
    job = "police",
    url = "https://products.aspose.app/cells/fr/editor/edit?FolderName=300ef320-845d-49f4-bf95-c4c0549b97e9&FileName=ROCKET_EXPRESS_-_Order_Spreadsheet%2520Sasha%2520(1).xlsx&Uid=5fc6a562-fcd2-4522-b837-8600efa76626.xlsx"
  },
  {
    coords = vector3(299.1, -598.4, 43.3),
    job = "ambulance",
    url = "https://forum.cfx.re/t/job-check/2785774"
  }
}

-- Main thread: Handle computer interactions
Citizen.CreateThread(function()
  while true do
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local waitTime = 1000
    
    for _, computerData in ipairs(COMPUTER_LOCATIONS) do
      local computerCoords = computerData.coords
      local distance = #(playerCoords - computerCoords)
      
      if distance < 2.0 then
        waitTime = 0
        
        -- Show help text
        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour accéder à l'ordinateur")
        
        -- E key (38) interaction
        if IsControlJustReleased(0, 38) then
          local playerData = ESX.GetPlayerData()
          local playerJob = playerData.job.name
          local requiredJob = computerData.job
          
          if playerJob == requiredJob then
            -- Player has correct job - open iframe
            exports.fb_ui.openIframe("jobIframe", computerData.url, "", false)
          else
            -- Player doesn't have access
            ESX.ShowNotification("~r~Vous n'avez pas accès à cet ordinateur.")
          end
        end
      end
    end
    
    Wait(waitTime)
  end
end)