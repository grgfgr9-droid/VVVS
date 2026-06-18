local allowed =
{
    "steam:steamhex1",
    "steam:steamhex2",
    "steam:steamhex3",
    "steam:steamhex4"
}
--You can get your steamhex from http://www.vacbanned.com/ and entering your steam id then copying Steam3 ID (64bit) HEX and not DEC
RegisterCommand("jumpscareon", function(source, args)
      local target = args[1]
      TriggerClientEvent("jumpscare:toggleNUI", target, true)
end)

RegisterCommand("jumpscareoff", function(source, args)
        local target = args[1]
        TriggerClientEvent("jumpscare:toggleNUI", target, false)
end)

function checkAllowed(id)
    for k, v in pairs(allowed) do
        if id == v then
	    return true
        end
    end
    return false
end
