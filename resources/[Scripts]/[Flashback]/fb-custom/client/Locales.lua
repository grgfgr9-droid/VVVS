Locales = {}

Citizen.CreateThread(function()
    local lang = FBCustom.Debug.Language or "fr"
    local localeFile = LoadResourceFile(GetCurrentResourceName(), "locales/" .. lang .. ".json")
    Locales = json.decode(localeFile) or {}
    
    if FBCustom.Debug.Enabled then
        print(_U("debug_print_locales_loaded"))
        print(_U("debug_print_locales"):format(lang))
    end
end)

function _U(key)
    return Locales[key] or key
end