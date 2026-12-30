-- Exercise the generated configuration, with no compositor or shell access.
local configPath = assert(arg[1], "expected the generated hyprland.lua path")
local fn, shift, f1, volume = 472, 50, 67, 123
local handler, switches, layout = nil, 0, 0
local input, bindings, flags, env = nil, {}, {}, {}
local window, sent
local function ignore() end
local function dispatcher(name)
    return setmetatable({}, {
        __index = function(_, key) return dispatcher(name .. "." .. key) end,
        __call = function(_, ...) return { name = name, args = table.pack(...) } end,
    })
end
local mock = {
    monitor = ignore, curve = ignore, animation = ignore, gesture = ignore,
    device = ignore, window_rule = ignore,
    dsp = dispatcher("dsp"),
    get_active_window = function() return window end,
    dispatch = function(action)
        assert(action.name == "dsp.send_key_state")
        table.insert(sent, action.args[1])
        return { ok = true }
    end,
    bind = function(key, action, options)
        assert(not bindings[key], "duplicate binding: " .. key)
        bindings[key], flags[key] = action, options or {}
    end,
    env = function(key, value)
        assert(not env[key], "duplicate environment variable: " .. key)
        env[key] = value
    end,
    config = function(settings)
        assert(not input and settings.input)
        input = settings.input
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

assert(loadfile(configPath, "t", { hl = mock, next = next }))()
assert(input.kb_layout == "us,ru" and input.kb_variant == "," and input.kb_options == "")
assert(input.touchpad.clickfinger_behavior == true)
assert(env.TERMINAL == "ghostty" and env.NIXOS_OZONE_WL == "1")
local function command(key, name)
    local action = assert(bindings[key], key)
    assert(action.name == "dsp." .. name, key)
    return action.args[1]
end
assert(command("SUPER + Return", "exec_cmd") == env.TERMINAL)
assert(command("SUPER + space", "exec_cmd") == "fuzzel")
assert(command("SUPER + Q", "window.close") == nil)
local shiftCmd = "SUPER + SHIFT + "
assert(command(shiftCmd .. "Q", "window.kill") == nil)
assert(command("SUPER + CTRL + SHIFT + M", "exec_cmd"):find("hyprshutdown"))
assert(command(shiftCmd .. "V", "window.float").action == "toggle")
assert(command(shiftCmd .. "E", "exec_cmd") == "dolphin")
assert(command(shiftCmd .. "Y", "window.pseudo") == nil)
assert(command(shiftCmd .. "J", "layout") == "togglesplit")
assert(command(shiftCmd .. "M", "workspace.toggle_special") == "magic")
assert(command(shiftCmd .. "U", "window.move").workspace == "special:magic")
assert(command("SUPER + mouse_down", "focus").workspace == "e+1")
assert(command("SUPER + mouse_up", "focus").workspace == "e-1")
assert(command("SUPER + mouse:272", "window.drag") == nil)
assert(command("SUPER + mouse:273", "window.resize") == nil)
for _, direction in ipairs({ "left", "right", "up", "down" }) do
    assert(command("SUPER + " .. direction, "focus").direction == direction)
end
for key in pairs(bindings) do
    assert(not key:find("CTRL") or key == "SUPER + CTRL + SHIFT + M", key)
end
assert(not bindings["SUPER + M"])

for key, action in pairs({
    MonBrightnessDown = "brightness-down", MonBrightnessUp = "brightness-up",
    DoNotDisturb = "focus", AudioPrev = "previous", AudioNext = "next",
    AudioPlay = "play-pause", AudioPause = "play-pause", AudioMute = "mute",
    AudioLowerVolume = "volume-down", AudioRaiseVolume = "volume-up",
}) do
    local name = "XF86" .. key
    local path = command(name, "exec_cmd")
    assert(path:match("^/nix/store/[^/]+/bin/panel%-control (.+)$") == action, name)
    local repeatable = action:match("%-up$") or action:match("%-down$")
    assert(flags[name].locked and (flags[name].repeating or false) == (repeatable ~= nil), name)
end
assert(not flags.XF86AudioMicMute.repeating)

local function edit(class, key, mods, code)
    window, sent = class and { class = class }, {}
    local result = bindings[key]()
    if not code then
        assert(result.pass_event and #sent == 0, key)
        return
    end
    assert(result.ok and #sent == 2, key)
    assert(sent[1].state == "down" and sent[2].state == "up", key)
    for _, event in ipairs(sent) do
        assert(event.mods == mods and event.key == "code:" .. code, key)
    end
end
local ghostty, zed = "com.mitchellh.ghostty", "dev.zed.Zed"
local function check(key, mods, code, terminalMods)
    edit(nil, key)
    edit(zed, key)
    edit("browser", key, mods, code)
    edit(ghostty, key, terminalMods, terminalMods and code)
end
for key, code in pairs({
    W = 25, T = 28, C = 54, V = 55, X = 53, A = 38, Z = 52,
    S = 39, N = 57, O = 32, F = 41, L = 46, R = 27, P = 33, J = 44,
}) do
    check("SUPER + " .. key, "CTRL", code, key:match("[CVWTA]") and "CTRL SHIFT")
end
for key, code in pairs({ T = 28, Z = 52, P = 33 }) do
    check("SUPER + SHIFT + " .. key, "CTRL SHIFT", code)
end
check("ALT + left", "CTRL", 113)
check("ALT + right", "CTRL", 114)
for digit = 1, 9 do
    check("ALT + " .. digit, "CTRL", 9 + digit)
end
assert(not bindings["ALT + 0"])

for workspace = 1, 10 do
    local key = workspace % 10
    local focus = bindings["SUPER + " .. key]
    local move = bindings["SUPER + SHIFT + " .. key]
    assert(focus.name == "dsp.focus" and focus.args[1].workspace == workspace)
    assert(move.name == "dsp.window.move" and move.args[1].workspace == workspace)
end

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
key(fn, 100, 1)
key(fn, 349, 0)
assert(switches == 3, "tap below the limit")
print("US/RU input: synthetic key sequences passed")
