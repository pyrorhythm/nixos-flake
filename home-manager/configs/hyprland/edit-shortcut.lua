function(shortcuts)
    return function()
        local window = hl.get_active_window()
        -- Only Zed can distinguish its editor from its embedded terminal.
        if not window or window.class == "dev.zed.Zed" then
            return { pass_event = true }
        end

        local shortcut = shortcuts.default
        if window.class == "com.mitchellh.ghostty" then
            -- Never send terminal control sequences for unsupported edits.
            shortcut = shortcuts.ghostty
        end
        if not shortcut then return { pass_event = true } end

        -- Complete the pair here, rather than picking a possibly different
        -- application shortcut when Hyprland calls a release handler.
        local function send(state)
            return hl.dispatch(hl.dsp.send_key_state({
                mods = shortcut.mods, key = shortcut.key, state = state,
            }))
        end
        send("down")
        return send("up")
    end
end
