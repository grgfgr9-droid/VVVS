--=========================================================
-- DUI (Draw UI in 3D World) System
--=========================================================

DUI = {}

-- Utilise l’URL cfx-nui et récupère dynamiquement le nom de ressource
local duiURL = ("https://cfx-nui-%s/web/index.html"):format(GetCurrentResourceName())
local duiWidth = 1280
local duiHeight = 720
local duiScale = 0.05
local scaleformName = "dui_texture"

local scaleform = nil
local duiCreated = false
local duiHandle = nil
local duiPosition = vector3(0.0, 0.0, 0.0)

------------------------------------------------------------
-- Cleanup all resources
------------------------------------------------------------
local function cleanupResources()
    if duiHandle then
        DestroyDui(duiHandle)
        duiHandle = nil
    end

    if scaleform then
        SetScaleformMovieAsNoLongerNeeded(scaleform)
        scaleform = nil
    end

    duiCreated = false
end

cleanupResources = cleanupResources

------------------------------------------------------------
-- Load a scaleform safely with timeout
------------------------------------------------------------
local function loadScaleform(name)
    local handle = RequestScaleformMovie(name)
    local timeout = 1000
    local startTime = GetGameTimer()

    while not HasScaleformMovieLoaded(handle) do
        if GetGameTimer() - startTime > timeout then
            break
        end
        Citizen.Wait(0)
    end

    if not HasScaleformMovieLoaded(handle) then
        print("❌ Échec du chargement du scaleform :", name)
        return nil
    end

    return handle
end

loadScaleform = loadScaleform

------------------------------------------------------------
-- Render Thread (Draw DUI texture in world)
------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        local waitTime = 1000

        if scaleform and HasScaleformMovieLoaded(scaleform) and duiHandle then
            waitTime = 0

            if not duiCreated then
                local txd = CreateRuntimeTxd("dui_texture_dict")
                local duiHandleValue = GetDuiHandle(duiHandle)
                CreateRuntimeTextureFromDuiHandle(txd, "dui_texture", duiHandleValue)

                PushScaleformMovieFunction(scaleform, "SET_TEXTURE")
                PushScaleformMovieMethodParameterString("dui_texture_dict")
                PushScaleformMovieMethodParameterString("dui_texture")
                PushScaleformMovieFunctionParameterInt(0)
                PushScaleformMovieFunctionParameterInt(0)
                PushScaleformMovieFunctionParameterInt(duiWidth)
                PushScaleformMovieFunctionParameterInt(duiHeight)
                PopScaleformMovieFunctionVoid()

                duiCreated = true
            end

            -- Positionnement dynamique face au joueur
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local dx = playerCoords.x - duiPosition.x
            local dy = playerCoords.y - duiPosition.y

            local rotationZ = math.deg(math.atan2(dy, dx)) - 90.0

            DrawScaleformMovie_3d(
                scaleform,
                duiPosition.x, duiPosition.y, duiPosition.z,
                0.0, 0.0, rotationZ,
                0.5, 0.5, 0.5,
                duiScale * 1.0, duiScale * 0.5625,
                1.0
            )
        end

        Citizen.Wait(waitTime)
    end
end)

------------------------------------------------------------
-- Start a DUI (3D UI Display)
------------------------------------------------------------
function DUI.StartDUI(resource, duration, position)
    cleanupResources()

    if position then
        duiPosition = position
    end

    scaleform = loadScaleform(scaleformName)
    if not scaleform then return end

    duiHandle = CreateDui(duiURL, duiWidth, duiHeight)
    if not duiHandle then return end

    Citizen.CreateThread(function()
        local handle = GetDuiHandle(duiHandle)
        local timeout = GetGameTimer() + 5000

        while not handle and GetGameTimer() < timeout do
            Citizen.Wait(10)
            handle = GetDuiHandle(duiHandle)
        end

        if handle then
            SendDuiMessage(duiHandle, json.encode({
                action = "startProgress",
                time = duration
            }))

            Citizen.SetTimeout(duration, function()
                DUI.Destroy()
            end)
        end
    end)
end

------------------------------------------------------------
-- Destroy DUI manually
------------------------------------------------------------
function DUI.Destroy()
    cleanupResources()
end

------------------------------------------------------------
-- Clean up on resource stop
------------------------------------------------------------
AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        cleanupResources()
    end
end)

-- Export for external use
exports('StartDUI', DUI.StartDUI)
exports('DestroyDUI', DUI.Destroy)
