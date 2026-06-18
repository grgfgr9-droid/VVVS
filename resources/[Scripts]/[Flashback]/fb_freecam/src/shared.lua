FreeCam = {}
FreeCam.DefaultMaxDistance = 30.0
FreeCam.MouseSensitivity = 10.0
FreeCam.warningDistance = 2.0
FreeCam.DefaultSpeed = 5/10 -- 1/10, 2/10, 3/10, 4/10, 5/10, etc...
FreeCam.DisableAllMovement = true

FreeCam.Fovs = {
    MinFov = 1.0,
    MaxFov = 100.0,
    ZoomSpeed = 5.0,
    ZoomSmoothness = 0.1,
    TargetFov = 90.0
}

-- Differents boutons qui sont affiché en bas à droite (Scaleform)
FreeCam.InstructionsButtons = {
    { button = "~INPUT_FRONTEND_RRIGHT~",   text = "Retour" },
    { button = "~INPUT_CELLPHONE_UP~",      text = "Avancer" },
    { button = "~INPUT_CELLPHONE_DOWN~",    text = "Reculer" },
    { button = "~INPUT_JUMP~",              text = "Monter" },
    { button = "~INPUT_FRONTEND_LS~",       text = "Descendre" },
    { button = "~INPUT_TALK~",              text = "Vitesse"},
    { button = "~INPUT_WEAPON_WHEEL_PREV~", text = "Zoomer" },
    { button = "~INPUT_WEAPON_WHEEL_NEXT~", text = "Dezoomer" },
    { button = "~INPUT_VEH_HEADLIGHT~", text = "Cacher" },
}

FreeCam.Groups = {
    admin = true,
    superadmin = true,
    user = true
}

FreeCam.Command = {
    active = true,
    name = "freecam"
}