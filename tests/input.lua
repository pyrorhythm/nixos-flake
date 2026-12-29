-- Run from the repository root with Lua; never connect to the live compositor.
local configure = dofile("home-manager/configs/hyprland/fn-tap.lua")
local fn, shift, f1, volume = 472, 50, 67, 123
local handler, switches, layout = nil, 0, 0
local mock = {
    config = function(settings)
        assert(settings.input.kb_layout == "us,ru" and settings.input.kb_variant == ",")
        assert(settings.input.kb_options == nil, "preserve existing XKB options")
    end,
    on = function(event, callback)
        assert(event == "input.keyboard.key" and not handler)
        handler = callback
    end,
    exec_cmd = function(command)
        assert(command == "hyprctl switchxkblayout main prev")
        switches, layout = switches + 1, 1 - layout
    end,
}

assert(not pcall(configure, mock), "no implicit tap duration")
configure(mock, 250) -- Fixture value only.
local function key(code, time, state)
    assert(handler(code, time, state) == nil, "must not consume input")
end

key(fn, 0, 0) -- Unmatched release after reload.
key(fn, 10, 1)
assert(switches == 0, "do not switch on press")
key(fn, 260, 0)
key(fn, 261, 0)
assert(switches == 1 and layout == 1, "one switch at the tap boundary")
key(fn, 300, 1)
key(fn, 551, 0)
assert(switches == 1, "long hold")

for _, other in ipairs({ shift, f1, volume }) do
    for _, first in ipairs({ fn, other }) do
        local second = first == fn and other or fn
        for _, release in ipairs({ first, second }) do
            key(first, 600, 1)
            key(second, 620, 1)
            key(release, 640, 0)
            key(release == first and second or first, 660, 0)
            assert(switches == 1, "chord must never toggle")
        end
    end
end

key(fn, 700, 1)
key(fn, 750, 1)
key(fn, 770, 0)
assert(switches == 1, "repeated press")
key(fn, 0xfffffff0, 1)
key(fn, 30, 0)
assert(switches == 2 and layout == 0, "timestamp wrap and return to US")
print("US/RU input: synthetic key sequences passed")
