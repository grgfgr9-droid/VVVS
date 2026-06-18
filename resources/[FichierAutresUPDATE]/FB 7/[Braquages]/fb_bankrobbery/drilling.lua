Scaleforms = {}

-- Load scaleforms
Scaleforms.LoadMovie = function(name)
  local scaleform = RequestScaleformMovie(name)
  while not HasScaleformMovieLoaded(scaleform) do Wait(0); end
  return scaleform
end

Scaleforms.LoadInteractive = function(name)
  local scaleform = RequestScaleformMovieInteractive(name)
  while not HasScaleformMovieLoaded(scaleform) do Wait(0); end
  return scaleform
end

Scaleforms.UnloadMovie = function(scaleform)
  SetScaleformMovieAsNoLongerNeeded(scaleform)
end

-- Text & labels
Scaleforms.LoadAdditionalText = function(gxt,count)
  for i=0,count,1 do
    if not HasThisAdditionalTextLoaded(gxt,i) then
      ClearAdditionalText(i, true)
      RequestAdditionalText(gxt, i)
      while not HasThisAdditionalTextLoaded(gxt,i) do Wait(0); end
    end
  end
end

Scaleforms.SetLabels = function(scaleform,labels)
  PushScaleformMovieFunction(scaleform, "SET_LABELS")
  for i=1,#labels,1 do
    local txt = labels[i]
    BeginTextCommandScaleformString(txt)
    EndTextCommandScaleformString()
  end
  PopScaleformMovieFunctionVoid()
end

-- Push method vals wrappers
Scaleforms.PopMulti = function(scaleform,method,...)
  PushScaleformMovieFunction(scaleform,method)
  for _,v in pairs({...}) do
    local trueType = Scaleforms.TrueType(v)
    if trueType == "string" then      
      PushScaleformMovieFunctionParameterString(v)
    elseif trueType == "boolean" then
      PushScaleformMovieFunctionParameterBool(v)
    elseif trueType == "int" then
      PushScaleformMovieFunctionParameterInt(v)
    elseif trueType == "float" then
      PushScaleformMovieFunctionParameterFloat(v)
    end
  end
  PopScaleformMovieFunctionVoid()
end

Scaleforms.PopFloat = function(scaleform,method,val)
  PushScaleformMovieFunction(scaleform,method)
  PushScaleformMovieFunctionParameterFloat(val)
  PopScaleformMovieFunctionVoid()
end

Scaleforms.PopInt = function(scaleform,method,val)
  PushScaleformMovieFunction(scaleform,method)
  PushScaleformMovieFunctionParameterInt(val)
  PopScaleformMovieFunctionVoid()
end

Scaleforms.PopBool = function(scaleform,method,val)
  PushScaleformMovieFunction(scaleform,method)
  PushScaleformMovieFunctionParameterBool(val)
  PopScaleformMovieFunctionVoid()
end

-- Push no args
Scaleforms.PopRet = function(scaleform,method)                
  PushScaleformMovieFunction(scaleform, method)
  return PopScaleformMovieFunction()
end

Scaleforms.PopVoid = function(scaleform,method)
  PushScaleformMovieFunction(scaleform, method)
  PopScaleformMovieFunctionVoid()
end

-- Get return
Scaleforms.RetBool = function(ret)
  return GetScaleformMovieFunctionReturnBool(ret)
end

Scaleforms.RetInt = function(ret)
  return GetScaleformMovieFunctionReturnInt(ret)
end

-- Util functions
Scaleforms.TrueType = function(val)
  if type(val) ~= "number" then return type(val); end

  local s = tostring(val)
  if string.find(s,'.') then 
    return "float"
  else
    return "int"
  end
end

Drilling = {}

Drilling.Start = function(callback)
  if not Drilling.Active then
    Drilling.Active = true
    Drilling.Init()
    Drilling.Update(callback)
  end
end

function setupScaleform(scaleform)
  if not scaleform then return end

  -- Helpers style "noclip" compatibles avec instructional_buttons
  local function Button(icon)
    PushScaleformMovieFunctionParameterString(icon)
  end
  local function ButtonMessage(text)
    BeginTextCommandScaleformString('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandScaleformString()
  end

  -- Nettoyer et préparer l’espace
  PushScaleformMovieFunction(scaleform, 'CLEAR_ALL'); PopScaleformMovieFunctionVoid()
  -- SET_CLEAR_SPACE peut causer des problèmes de visibilité si mal configuré, on le retire pour tester
  -- PushScaleformMovieFunction(scaleform, 'SET_CLEAR_SPACE'); PushScaleformMovieFunctionParameterInt(200); PopScaleformMovieFunctionVoid()

  -- Lignes d’aide (indices 3..0)
  -- Avancer
  PushScaleformMovieFunction(scaleform, 'SET_DATA_SLOT')
  PushScaleformMovieFunctionParameterInt(3)
  Button(GetControlInstructionalButton(0, 32, true))
  ButtonMessage('Avancer foret (Z/W/↑)')
  PopScaleformMovieFunctionVoid()
  -- Reculer
  PushScaleformMovieFunction(scaleform, 'SET_DATA_SLOT')
  PushScaleformMovieFunctionParameterInt(2)
  Button(GetControlInstructionalButton(0, 33, true))
  ButtonMessage('Reculer foret (S/↓)')
  PopScaleformMovieFunctionVoid()
  -- Augmenter vitesse
  PushScaleformMovieFunction(scaleform, 'SET_DATA_SLOT')
  PushScaleformMovieFunctionParameterInt(1)
  Button(GetControlInstructionalButton(0, 35, true))
  ButtonMessage('Augmenter vitesse (D/→)')
  PopScaleformMovieFunctionVoid()
  -- Réduire vitesse
  PushScaleformMovieFunction(scaleform, 'SET_DATA_SLOT')
  PushScaleformMovieFunctionParameterInt(0)
  Button(GetControlInstructionalButton(0, 34, true))
  ButtonMessage('Réduire vitesse (Q/A/←)')
  PopScaleformMovieFunctionVoid()

  -- Dessiner et définir un fond semi-transparent
  PushScaleformMovieFunction(scaleform, 'DRAW_INSTRUCTIONAL_BUTTONS'); PopScaleformMovieFunctionVoid()
  PushScaleformMovieFunction(scaleform, 'SET_BACKGROUND_COLOUR')
  PushScaleformMovieFunctionParameterInt(0)
  PushScaleformMovieFunctionParameterInt(0)
  PushScaleformMovieFunctionParameterInt(0)
  PushScaleformMovieFunctionParameterInt(110)
  PopScaleformMovieFunctionVoid()
end

Drilling.Init = function()
  if Drilling.Scaleform then
    Scaleforms.UnloadMovie(Drilling.Scaleform)
  end

  Citizen.Wait(10)

  Drilling.Scaleform = Scaleforms.LoadMovie("VAULT_LASER")
  
  Drilling.DrillSpeed = 0.0
  Drilling.DrillPos   = 0.0
  Drilling.DrillTemp  = 0.0
  Drilling.HoleDepth  = 0.0
  Drilling.OverheatAcc = 0.0
  Drilling.OverheatGrace = (Config.DrillOverheatGrace or 0.6)
  
  Scaleforms.PopVoid(Drilling.Scaleform, "REVEAL")
  Scaleforms.PopFloat(Drilling.Scaleform,"SET_LASER_WIDTH",     0.0)
  Scaleforms.PopFloat(Drilling.Scaleform,"SET_DRILL_POSITION",  0.0)
  Scaleforms.PopFloat(Drilling.Scaleform,"SET_TEMPERATURE",     0.0)
  Scaleforms.PopFloat(Drilling.Scaleform,"SET_HOLE_DEPTH",      0.0)

  -- Instructional overlay pour les contrôles du perçage
  Drilling.HelpSf = RequestScaleformMovie('instructional_buttons')
  while not HasScaleformMovieLoaded(Drilling.HelpSf) do Wait(0) end
  setupScaleform(Drilling.HelpSf)
end

Drilling.Update = function(callback)
  while Drilling.Active do
    Drilling.Draw()
    Drilling.HandleControls()
    Wait(0)
  end
  if Drilling.HelpSf then SetScaleformMovieAsNoLongerNeeded(Drilling.HelpSf); Drilling.HelpSf=nil end
  callback(Drilling.Result)
end

Drilling.Draw = function()
  -- Dessine d’abord le scaleform de perçage, puis l’overlay d’aide au-dessus
  SetScriptGfxDrawOrder(200)
  DrawScaleformMovieFullscreen(Drilling.Scaleform,255,255,255,255,0)
  if Drilling.HelpSf then
    SetScriptGfxDrawOrder(210)
    DrawScaleformMovieFullscreen(Drilling.HelpSf,255,255,255,255,0)
  end
end

Drilling.HandleControls = function()
  local last_pos = Drilling.DrillPos
  if IsControlJustPressed(0,172) or IsControlJustPressed(0,32) then
    Drilling.DrillPos = math.min(1.0,Drilling.DrillPos + 0.01)
    Scaleforms.PopVoid(Drilling.Scaleform,"burstOutSparks")
  elseif IsControlPressed(0,172) or IsControlPressed(0,32) then
    Drilling.DrillPos = math.min(1.0,Drilling.DrillPos + (0.1 * GetFrameTime() / (math.max(0.1,Drilling.DrillTemp) * 10)))
  elseif IsControlJustPressed(0,173) or IsControlJustPressed(0,33) then
    Drilling.DrillPos = math.max(0.0,Drilling.DrillPos - 0.01)
  elseif IsControlPressed(0,173) or IsControlPressed(0,33) then
    Drilling.DrillPos = math.max(0.0,Drilling.DrillPos - (0.1 * GetFrameTime()))
  end

  local last_speed = Drilling.DrillSpeed
  if IsControlJustPressed(0,175) or IsControlJustPressed(0,35) then
    Drilling.DrillSpeed = math.min(1.0,Drilling.DrillSpeed + 0.05)
  elseif IsControlPressed(0,175) or IsControlPressed(0,35) then
    Drilling.DrillSpeed = math.min(1.0,Drilling.DrillSpeed + (0.5 * GetFrameTime()))
  elseif IsControlJustPressed(0,174) or IsControlJustPressed(0,34) then
    Drilling.DrillSpeed = math.max(0.0,Drilling.DrillSpeed - 0.05)
  elseif IsControlPressed(0,174) or IsControlPressed(0,34) then
    Drilling.DrillSpeed = math.max(0.0,Drilling.DrillSpeed - (0.5 * GetFrameTime()))
  end

  local last_temp = Drilling.DrillTemp
  local heatGainBase = (Config.DrillHeatGainBase or 0.02)
  if last_pos < Drilling.DrillPos then
    local threshold = (Config.DrillSpeedThreshold or 0.30)
    local safeMin = (Config.DrillSafeMin or (threshold - 0.05))
    local safeMax = (Config.DrillSafeMax or (threshold + 0.25))
    
    if Drilling.DrillSpeed < threshold then
      if Drilling.DrillPos < 0.1 or Drilling.DrillPos <= (Drilling.HoleDepth + 0.02) then
        Drilling.DrillTemp = math.min(1.0, Drilling.DrillTemp + (heatGainBase * 0.5 * GetFrameTime()))
        Scaleforms.PopFloat(Drilling.Scaleform, "SET_DRILL_POSITION", Drilling.DrillPos)
      else
        Drilling.DrillPos = last_pos
        Drilling.DrillTemp = math.min(1.0, Drilling.DrillTemp + (heatGainBase * 0.5 * GetFrameTime()))
      end
    elseif Drilling.DrillSpeed <= safeMax then
      Drilling.DrillTemp = math.min(1.0, Drilling.DrillTemp + (heatGainBase * GetFrameTime() * (Drilling.DrillSpeed * 6)))
      Scaleforms.PopFloat(Drilling.Scaleform, "SET_DRILL_POSITION", Drilling.DrillPos)
    else
      Drilling.DrillTemp = math.min(1.0, Drilling.DrillTemp + (heatGainBase * GetFrameTime() * (Drilling.DrillSpeed * 10) + 0.02 * GetFrameTime()))
      Scaleforms.PopFloat(Drilling.Scaleform, "SET_DRILL_POSITION", Drilling.DrillPos)
    end
  else
    local coolBase = (Config.DrillHeatCoolBase or 0.06)
    
    -- Surchauffe moteur si vitesse excessive même sans percer
    if Drilling.DrillSpeed > 0.95 then
        Drilling.DrillTemp = math.min(1.0, Drilling.DrillTemp + (heatGainBase * 0.1 * GetFrameTime()))
    else
        local cooling = coolBase * GetFrameTime() * (1.0 - math.min(1.0, Drilling.DrillSpeed))
        if IsControlPressed(0,173) or IsControlPressed(0,33) then
          cooling = cooling * 2.0
        end
        Drilling.DrillTemp = math.max(0.0, Drilling.DrillTemp - cooling)
    end

    if Drilling.DrillPos < Drilling.HoleDepth then
      Drilling.DrillTemp = math.max(0.0, Drilling.DrillTemp - (0.015 * GetFrameTime()))
    end


    if Drilling.DrillPos ~= Drilling.HoleDepth then
      Scaleforms.PopFloat(Drilling.Scaleform, "SET_DRILL_POSITION", Drilling.DrillPos)
    end
  end

  if last_speed ~= Drilling.DrillSpeed then
    Scaleforms.PopFloat(Drilling.Scaleform,"SET_LASER_WIDTH",Drilling.DrillSpeed)
  end

  if last_temp ~= Drilling.DrillTemp then    
    Scaleforms.PopFloat(Drilling.Scaleform,"SET_TEMPERATURE",Drilling.DrillTemp)
  end

  if Drilling.DrillTemp >= 1.0 then
    Drilling.OverheatAcc = Drilling.OverheatAcc + GetFrameTime()
    if Drilling.OverheatAcc >= (Drilling.OverheatGrace or 0.6) then
      Drilling.Result = false
      Drilling.Active = false
      Scaleforms.PopFloat(Drilling.Scaleform,"SET_DRILL_POSITION", 0.0)
    end
  else
    Drilling.OverheatAcc = 0.0
  end

  if Drilling.DrillPos >= 1.0 then
    Drilling.Result = true
    Drilling.Active = false
  end

  Drilling.HoleDepth = (Drilling.DrillPos > Drilling.HoleDepth and Drilling.DrillPos or Drilling.HoleDepth)
end