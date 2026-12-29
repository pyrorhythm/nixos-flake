-- Exercise the generated configuration, with no compositor or shell access.
local configPath = assert(arg[1], "expected the generated hyprland.lua path")
local fn, shift, f1, volume = 472, 50, 67, 123
local handler, switches, layout = nil, 0, 0
local input, bindings, env = nil, {}, {}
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
    bind = function(key, action)
        assert(not bindings[key], "duplicate binding: " .. key)
        bindings[key] = action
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
assert(env.TERMINAL == "ghostty" and env.NIXOS_OZONE_WL == "1")
local function command(key, name)
    local action = assert(bindings["SUPER + " .. key], key)
    assert(action.name == "dsp." .. name, key)
    return action.args[1]
end
assert(command("Return", "exec_cmd") == env.TERMINAL)
assert(command("space", "exec_cmd") == "fuzzel")
assert(command("R", "exec_cmd") == "fuzzel")
assert(command("Q", "window.close") == nil)
assert(command("SHIFT + Q", "window.kill") == nil)
assert(command("SHIFT + V", "window.float").action == "toggle")

local function edit(class, key, mods, code)
    window, sent = class and { class = class }, {}
    local result = bindings["SUPER + " .. key]()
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
for key, code in pairs({ C = 54, V = 55, X = 53, A = 38, Z = 52, ["SHIFT + Z"] = 52 }) do
    edit(nil, key)
    edit("browser", key, key == "SHIFT + Z" and "CTRL SHIFT" or "CTRL", code)
    local supported = key == "C" or key == "V" or key == "A"
    edit(ghostty, key, "CTRL SHIFT", supported and code)
end
edit(zed, "A", "CTRL", 38)
for key, code in pairs({ C = 141, V = 143, X = 145, Z = 139, ["SHIFT + Z"] = 137 }) do
    edit(zed, key, "", code)
end
assert(not bindings["CTRL + C"])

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
