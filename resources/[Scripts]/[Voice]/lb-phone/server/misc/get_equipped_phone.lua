function GetEquippedPhoneNumber(sourceOrIdentifier)
    local identifier = nil
    if type(sourceOrIdentifier) == "number" then
        identifier = GetIdentifier(sourceOrIdentifier)
    elseif type(sourceOrIdentifier) == "string" then
        identifier = sourceOrIdentifier
    end

    if not identifier or identifier == "" then
        return nil
    end

    if Config.Item.Unique then
        local last = MySQL.scalar.await("SELECT phone_number FROM phone_last_phone WHERE id = ?", { identifier })
        if last then
            return last
        end
    end

    local number = MySQL.scalar.await("SELECT phone_number FROM phone_phones WHERE id = ? LIMIT 1", { identifier })
    if number then
        return number
    end

    local owned = MySQL.scalar.await("SELECT phone_number FROM phone_phones WHERE owner_id = ? ORDER BY last_seen DESC LIMIT 1", { identifier })
    if owned then
        return owned
    end

    return nil
end