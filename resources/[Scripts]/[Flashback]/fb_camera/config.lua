
Config = {}

Config.Debug = false

Config.Distance = 20.0
Config.ControlPointActivationRadius = 2.5
Config.Framework = "ESX" -- "ESX", "QB", or "standalone"

Config.RecordSampleMs = 40

Config.JobsTableQuery = 'SELECT identifier FROM users WHERE job = @job' -- FOR STANDALONE!

Config.Marker = {
    enabled = true,
    settings = {
        type = 22,
        scale = 1.0,
        bobUpAndDown = true,
        faceCamera = true,
        color = {
            r = 0,
            g = 255,
            b = 100,
            a = 100
        }
    }
}

Config.Cams = {
    {
        id  = 1,
        title = "Concessionaire",
        description = "Caméra du Concessionaire",

        camCoords = vector3(-40.374, -1081.264, 28.539),
        camHeading = 84.0, 
        minFov = 20.0,
        maxFov = 70.0,
        length = 30, 
        obj = "prop_cctv_cam_05a", 
        minCamHeightFov = 10,
        maxCamHeightFov = 2,
        background = "cardealer.png",

        permissions = {
            jobs = {
                {
                    name = "cardealer"                
                }
            },
            identifiers = {
                {
                    identifier = ""
                }
            }
        }
    },

    {
        id = 2,
        title = "Commissariat",
        description = "Commissariat de Mission Row",
        camCoords = vector3(424.433, -995.970, 33.937),
        camHeading = 132.7447, 
        minFov = 10.0,
        maxFov = 70.0,
        length = 190, 
        obj = "prop_cctv_cam_05a", 
        minCamHeightFov = 20,
        maxCamHeightFov = 10,
        background = "lspd.png",
        
        permissions = {
            jobs = {
                {
                    name = "police"
                }
            },
            identifiers = {
                {
                    identifier = ""     
                }
            }
        }
    },
    {
        id  = 3,
        title = "Concessionaire",
        description = "Caméra 2 du Concessionaire",
        camCoords = vector3(-54.671, -1081.057, 30.803),
        camHeading = 2.0, 
        minFov = 20.0,
        maxFov = 70.0,
        length = 30, 
        obj = "prop_cctv_cam_05a", 
        minCamHeightFov = 10,
        maxCamHeightFov = 2,
        background = "957583.jpg",

        permissions = {
            jobs = {
                {
                    name = "cardealer"                
                }
            },
            identifiers = {
                {
                    identifier = ""
                }
            }
        }
    },
    {
        id  = 4,
        title = "Banque",
        description = "Caméra du Coffre Fort",
        camCoords = vector3(272.557, 244.840, 103.318),
        camHeading = 234.0, 
        minFov = 20.0,
        maxFov = 70.0,
        length = 30, 
        obj = "prop_cctv_cam_05a", 
        minCamHeightFov = 10,
        maxCamHeightFov = 2,
        background = "957583.jpg",

        permissions = {
            jobs = {
                {
                    name = "police  "                
                }
            },
            identifiers = {
                {
                    identifier = ""
                }
            }
        }
    }
}