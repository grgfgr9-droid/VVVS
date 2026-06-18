local Wait = Wait
local GetGameTimer = GetGameTimer
local RequestStreamedTextureDict = RequestStreamedTextureDict
local HasStreamedTextureDictLoaded = HasStreamedTextureDictLoaded
local HideHudComponentThisFrame = HideHudComponentThisFrame
local SetScriptGfxAlign = SetScriptGfxAlign
local SetScriptGfxAlignParams = SetScriptGfxAlignParams
local ResetScriptGfxAlign = ResetScriptGfxAlign
local BusyspinnerIsOn = BusyspinnerIsOn
local DrawSprite = DrawSprite
local DrawRect = DrawRect
local GetHudColour = GetHudColour

local SetTextFont = SetTextFont
local SetTextScale = SetTextScale
local SetTextColour = SetTextColour
local SetTextJustification = SetTextJustification
local SetTextWrap = SetTextWrap
local SetTextDropShadow = SetTextDropShadow
local SetTextOutline = SetTextOutline
local BeginTextCommandDisplayText = BeginTextCommandDisplayText
local AddTextComponentSubstringPlayerName = AddTextComponentSubstringPlayerName
local EndTextCommandDisplayText = EndTextCommandDisplayText

local function clamp(v, minV, maxV)
    if v < minV then return minV end
    if v > maxV then return maxV end
    return v
end

local TextJustification = { center = 0, left = 1, right = 2 }

local function GetColor(color)
    if type(color) == 'table' then
        return color
    end
    local r, g, b, a = GetHudColour(color)
    return { r, g, b, a }
end

local function DrawWrappedText(text, x, y, params)
    local font = params.font or 0
    local color = params.color or { 240, 240, 240, 255 }
    local scale = params.scale or 0.5
    local justification = params.justification or TextJustification.center
    local wrap = params.wrap
    local shadow = params.shadow
    local outline = params.outline

    SetTextFont(font)
    SetTextScale(0.0, scale)
    SetTextColour(color[1], color[2], color[3], color[4])
    SetTextJustification(justification)

    if wrap then
        SetTextWrap(0.0, wrap)
    end

    if shadow then
        SetTextDropShadow()
    end

    if outline then
        SetTextOutline()
    end

    BeginTextCommandDisplayText('STRING')
    if #text > 99 then
        AddTextComponentSubstringPlayerName(string.sub(text, 1, 99))
        AddTextComponentSubstringPlayerName(string.sub(text, 100))
    else
        AddTextComponentSubstringPlayerName(text)
    end
    EndTextCommandDisplayText(x, y)
end

local Layout = {
    gfxAlignWidth = 0.952,
    gfxAlignHeight = 0.949,
    initialX = 0.795,
    initialY = 0.923,
    initialBusySpinnerY = 0.887,
    bgBaseX = 0.874,
    progressBaseX = 0.913,
    checkpointBaseX = 0.9445,
    bgOffset = 0.008,
    bgThinOffset = 0.012,
    textOffset = -0.011,
    playerTitleOffset = -0.005,
    barOffset = 0.012,
    checkpointOffsetX = 0.0094,
    checkpointOffsetY = 0.012,
    timerBarWidth = 0.165,
    timerBarHeight = 0.035,
    timerBarThinHeight = 0.028,
    timerBarMargin = 0.0399,
    timerBarThinMargin = 0.0319,
    progressWidth = 0.069,
    progressHeight = 0.011,
    checkpointWidth = 0.012,
    checkpointHeight = 0.023,
    titleScale = 0.288,
    titleWrap = 0.867,
    textScale = 0.494,
    textWrap = 0.95,
    playerTitleScale = 0.447,
    textJustification = TextJustification
}

local L_gfxAlignWidth = Layout.gfxAlignWidth
local L_gfxAlignHeight = Layout.gfxAlignHeight
local L_initialX = Layout.initialX
local L_initialY = Layout.initialY
local L_initialBusySpinnerY = Layout.initialBusySpinnerY
local L_bgBaseX = Layout.bgBaseX
local L_progressBaseX = Layout.progressBaseX
local L_checkpointBaseX = Layout.checkpointBaseX
local L_bgOffset = Layout.bgOffset
local L_bgThinOffset = Layout.bgThinOffset
local L_textOffset = Layout.textOffset
local L_barOffset = Layout.barOffset
local L_checkpointOffsetX = Layout.checkpointOffsetX
local L_checkpointOffsetY = Layout.checkpointOffsetY
local L_timerBarWidth = Layout.timerBarWidth
local L_timerBarHeight = Layout.timerBarHeight
local L_timerBarThinHeight = Layout.timerBarThinHeight
local L_timerBarMargin = Layout.timerBarMargin
local L_timerBarThinMargin = Layout.timerBarThinMargin
local L_progressWidth = Layout.progressWidth
local L_progressHeight = Layout.progressHeight
local L_checkpointWidth = Layout.checkpointWidth
local L_checkpointHeight = Layout.checkpointHeight

local barCache = {}          
local submittedBars = {}   
local submittedCount = 0

local TYPE_TEXT = 1
local TYPE_BAR = 2
local TYPE_CHECKPOINT = 3

local CHECK_IN_PROGRESS = 0
local CHECK_COMPLETED = 1
local CHECK_FAILED = 2

local function GetOrCreateBar(typeId, title, count)
    -- Optimized: Use title directly as key to avoid string concatenation garbage
    local bar = barCache[title]
    
    -- If bar exists and type matches, reuse it
    if bar and bar.typeId == typeId then
        -- Update count for checkpoints if it changed
        if typeId == TYPE_CHECKPOINT then
             local c = clamp(count or 0, 0, 16)
             if bar.count ~= c then
                 bar.count = c
                 local states = bar.states
                 for i = 1, c do
                     states[i] = nil
                 end
             end
        end
        return bar
    end

    -- Create new bar if not found or type mismatch (overwrite logic)
    bar = {
        typeId = typeId,
        title = title,
        text = '',
        thin = false,
        highlightColor = nil,

        titleParams = {
            font = 0,
            color = { 240, 240, 240, 255 },
            scale = Layout.titleScale,
            justification = Layout.textJustification.right,
            wrap = Layout.titleWrap,
            shadow = false,
            outline = false,
        },

        textParams = {
            font = 0,
            color = { 240, 240, 240, 255 },
            scale = Layout.textScale,
            justification = Layout.textJustification.right,
            wrap = Layout.textWrap,
            shadow = false,
            outline = false,
        },
        bgColor = { 155, 155, 155, 255 },
        fgColor = { 240, 240, 240, 255 },
        progress = 0.0,
        fgWidth = 0.0,
        fgX = 0.0,
        count = count or 0,
        states = {},
        color = { 255, 255, 255, 255 },
        inProgressColor = { 255, 255, 255, 51 },
        failedColor = { 0, 0, 0, 255 },
    }

    if typeId == TYPE_CHECKPOINT then
        local c = clamp(count or 0, 0, 16)
        bar.count = c
        local states = bar.states
        for i = 1, c do
            states[i] = nil
        end
    end

    barCache[title] = bar
    return bar
end

local function PushBar(bar)
    submittedCount = submittedCount + 1
    submittedBars[submittedCount] = bar
end

function DrawTextTimerBar(title, text, options)
    title = tostring(title or '')
    local bar = GetOrCreateBar(TYPE_TEXT, title)
    bar.text = tostring(text or '')
    bar.typeId = TYPE_TEXT

    if options then
        if options.titleColor then bar.titleParams.color = GetColor(options.titleColor) end
        if options.titleScale then bar.titleParams.scale = options.titleScale end
        if options.hightlightColor then bar.highlightColor = GetColor(options.hightlightColor) else bar.highlightColor = nil end
        if options.textColor then bar.textParams.color = GetColor(options.textColor) end
        if options.textScale then bar.textParams.scale = options.textScale end
    end

    PushBar(bar)
end

function DrawBarTimerBar(title, progress, options)
    title = tostring(title or '')
    local bar = GetOrCreateBar(TYPE_BAR, title)
    bar.typeId = TYPE_BAR

    local p = clamp(progress or 0.0, 0.0, 1.0)
    bar.progress = p
    bar.fgWidth = L_progressWidth * p
    bar.fgX = (L_progressBaseX - (L_progressWidth * 0.5)) + (bar.fgWidth * 0.5)

    if options then
        if options.titleColor then bar.titleParams.color = GetColor(options.titleColor) end
        if options.titleScale then bar.titleParams.scale = options.titleScale end
        if options.hightlightColor then bar.highlightColor = GetColor(options.hightlightColor) else bar.highlightColor = nil end
        if options.backgroundColor then bar.bgColor = GetColor(options.backgroundColor) end
        if options.foregroundColor then bar.fgColor = GetColor(options.foregroundColor) end
    end

    PushBar(bar)
end

function DrawCheckpointTimerBar(title, checkpoints, options)
    title = tostring(title or '')
    local count = type(checkpoints) == 'table' and #checkpoints or 0
    count = clamp(count, 0, 16)

    local bar = GetOrCreateBar(TYPE_CHECKPOINT, title, count)
    bar.typeId = TYPE_CHECKPOINT

    if options then
        if options.titleColor then bar.titleParams.color = GetColor(options.titleColor) end
        if options.titleScale then bar.titleParams.scale = options.titleScale end
        if options.hightlightColor then bar.highlightColor = GetColor(options.hightlightColor) else bar.highlightColor = nil end
        if options.checkpointColor then bar.color = GetColor(options.checkpointColor) end
        if options.inProgressColor then bar.inProgressColor = GetColor(options.inProgressColor) end
        if options.failedColor then bar.failedColor = GetColor(options.failedColor) end
    end

    local states = bar.states
    if type(checkpoints) == 'table' then
        for i = 1, count do
            states[i] = checkpoints[i]
        end
    else
        for i = 1, count do
            states[i] = nil
        end
    end

    PushBar(bar)
end

exports('DrawTextTimerBar', DrawTextTimerBar)
exports('DrawCheckpointTimerBar', DrawCheckpointTimerBar)
exports('DrawBarTimerBar', DrawBarTimerBar)

local function DrawBackground(bar, y)
    local bgY = y + (bar.thin and Layout.bgThinOffset or Layout.bgOffset)

    if bar.highlightColor then
        local height = bar.thin and Layout.timerBarThinHeight or Layout.timerBarHeight
        local c = bar.highlightColor
        -- Optimized: Use DrawRect instead of DrawSprite for flat colors
        DrawRect(L_bgBaseX, bgY, L_timerBarWidth, height, c[1], c[2], c[3], c[4])
    end

    local height = bar.thin and Layout.timerBarThinHeight or Layout.timerBarHeight
    -- Optimized: Use DrawRect instead of DrawSprite for black background
    DrawRect(L_bgBaseX, bgY, L_timerBarWidth, height, 0, 0, 0, 140)
end

local function DrawTitle(bar, y)
    DrawWrappedText(bar.title, L_initialX, y, bar.titleParams)
end

local function DrawTextBar(bar, y)
    DrawBackground(bar, y)
    DrawTitle(bar, y)
    DrawWrappedText(bar.text, L_initialX, y + L_textOffset, bar.textParams)
end

local function DrawProgressBar(bar, y)
    DrawBackground(bar, y)
    DrawTitle(bar, y)
    local barY = y + Layout.barOffset
    local bg = bar.bgColor
    local fg = bar.fgColor
    DrawRect(L_progressBaseX, barY, L_progressWidth, L_progressHeight, bg[1], bg[2], bg[3], bg[4])
    DrawRect(bar.fgX, barY, bar.fgWidth, L_progressHeight, fg[1], fg[2], fg[3], fg[4])
end

local function DrawCheckpointBar(bar, y)
    DrawBackground(bar, y)
    DrawTitle(bar, y)

    local currentY = y + Layout.checkpointOffsetY
    local currentX = L_checkpointBaseX
    local states = bar.states

    for i = 1, bar.count do
        local state = states[i]
        local c = bar.inProgressColor
        if state then
            if state == CHECK_FAILED then
                c = bar.failedColor
            else
                c = bar.color
            end
        end

        DrawSprite('timerbars', 'circle_checkpoints', currentX, currentY, L_checkpointWidth, L_checkpointHeight, 0.0, c[1], c[2], c[3], c[4])
        currentX = currentX - L_checkpointOffsetX
    end
end

local hasTimerbarTexture = false
local hasDrawnInstructional = false

function SetTimerBarsHasDrawnInstructional(val)
    hasDrawnInstructional = val and true or false
end

exports('SetHasDrawnInstructional', SetTimerBarsHasDrawnInstructional)

CreateThread(function()
    RequestStreamedTextureDict('timerbars', true)
    while not HasStreamedTextureDictLoaded('timerbars') do
        Wait(0)
    end
    hasTimerbarTexture = true
    
    -- Optimization: Cache convar check
    local forceBusy = 0
    local lastConvarCheck = 0

    while true do
        if submittedCount == 0 or not hasTimerbarTexture then
            Wait(250)
        else
            -- Check convar every 2 seconds instead of every frame
            local now = GetGameTimer()
            if now - lastConvarCheck > 2000 then
                forceBusy = GetConvarInt and GetConvarInt('fb_timerbars_force_busyspinner', 0) or 0
                lastConvarCheck = now
            end

            HideHudComponentThisFrame(6)
            HideHudComponentThisFrame(7)
            HideHudComponentThisFrame(8)
            HideHudComponentThisFrame(9)

            SetScriptGfxAlign(82, 66)
            SetScriptGfxAlignParams(0.0, 0.0, L_gfxAlignWidth, L_gfxAlignHeight)

            local busySpinner = BusyspinnerIsOn()
            if not busySpinner then
                if hasDrawnInstructional then
                    busySpinner = true
                else
                    if forceBusy == 1 then
                        busySpinner = true
                    end
                end
            end

            local startY = busySpinner and L_initialBusySpinnerY or L_initialY

            for i = 1, submittedCount do
                local bar = submittedBars[i]
                if bar then
                    local t = bar.typeId
                    if t == TYPE_TEXT then
                        DrawTextBar(bar, startY)
                    elseif t == TYPE_BAR then
                        DrawProgressBar(bar, startY)
                    elseif t == TYPE_CHECKPOINT then
                        DrawCheckpointBar(bar, startY)
                    end

                    startY = startY - (bar.thin and L_timerBarThinMargin or L_timerBarMargin)
                end
            end

            ResetScriptGfxAlign()
            submittedCount = 0
            Wait(0)
        end
    end
end)
