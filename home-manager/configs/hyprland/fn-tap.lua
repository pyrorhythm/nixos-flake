-- Load after the base Hyprland input settings. The caller supplies the tap limit.
local FN = 464 + 8 -- Linux KEY_FN plus the XKB offset used by Hyprland 0.57.

return function(hl, tapMs)
    assert(type(tapMs) == "number" and tapMs > 0, "expected a tap limit in milliseconds")
    hl.config({ input = { kb_layout = "us,ru", kb_variant = "," } })

    -- Observe, never consume. Keep only the currently pressed set, not a key history.
    local held, started = {}, nil
    return hl.on("input.keyboard.key", function(code, timeMs, state)
        local pressed = state ~= 0
        local tap = false
        if code ~= FN then
            started = nil -- Any intervening key cancels the tap, even if released first.
        elseif not pressed then
            -- Wayland key event times are unsigned 32-bit milliseconds.
            tap = started ~= nil and (timeMs - started) % 0x100000000 <= tapMs
            started = nil
        elseif state == 1 and next(held) == nil then
            started = timeMs
        else
            started = nil -- A repeat or a key already held before Fn.
        end
        held[code] = pressed or nil

        if tap then
            -- With two layouts, prev explicitly wraps from index 0 to 1.
            hl.exec_cmd("hyprctl switchxkblayout main prev")
        end
    end)
end
