```lua

	['camera'] = {
        label = 'appareil photo',
        weight = 500,
        stack = true,
        close = true, 
        client = {
            export = 'nz_cam.camera',
        },
    },

	['sdcard'] = {
        label = 'carte sd',
        weight = 500,
        stack = false,
        close = true, 
        client = {
            export = 'nz_cam.sdcard',
        },
    },
