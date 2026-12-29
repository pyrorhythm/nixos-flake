{ config, lib, ... }:

let
  inherit (lib.generators) mkLuaInline toLua;
  # Only the dispatcher call is an expression. Serialize every user argument.
  dispatch = name: arg:
    let
      args = lib.optionalString (arg != null) (toLua { multiline = false; } arg);
    in
    mkLuaInline "hl.dsp.${name}(${args})";
  bind = key: action: flags: {
    _args = [ key action ] ++ lib.optional (flags != { }) flags;
  };
  wm = mods: key: name: arg: bind "${mods} + ${key}" (dispatch name arg) { };
  super = wm "SUPER";
  ctrl = wm "CTRL";
  rare = wm "CTRL + SUPER";
  # XKB keycodes work even when the current layout has no Latin keysyms.
  chord = mods: code: { inherit mods; key = "code:${toString code}"; };
  shortcut = key: default: ghostty:
    let
      shortcuts = toLua { multiline = false; } { inherit default ghostty; };
    in
    bind key (mkLuaInline "editShortcut(${shortcuts})") { };
  edit = key: code: shortcut "SUPER + ${key}" (chord "CTRL" code)
    (if builtins.elem key [ "C" "V" "W" "T" "A" ] then chord "CTRL SHIFT" code else null);
  shifted = key: code: shortcut "SUPER + SHIFT + ${key}" (chord "CTRL SHIFT" code) null;
  tab = digit: shortcut "SUPER + ${toString digit}" (chord "CTRL" (9 + digit)) (chord "ALT" (9 + digit));
  mouse = button: action: bind "CTRL + mouse:${button}" (dispatch action null) { mouse = true; };
  media = key: command: bind "XF86${key}" (dispatch "exec_cmd" command) { locked = true; };
  repeatKey = key: command: bind "XF86${key}" (dispatch "exec_cmd" command) {
    locked = true;
    repeating = true;
  };
  focus = direction: ctrl direction "focus" { inherit direction; };
  workspacePair = workspace:
    let
      key = if workspace == 10 then "0" else toString workspace;
    in
    [
      (ctrl key "focus" { inherit workspace; })
      (super "SHIFT + ${key}" "window.move" { inherit workspace; })
    ];
in
{
  wayland.windowManager.hyprland.settings.editShortcut._var =
    mkLuaInline (builtins.readFile ../../configs/hyprland/edit-shortcut.lua);
  wayland.windowManager.hyprland.settings.bind = [
    (edit "W" 25)
    (edit "T" 28)
    (shifted "T" 28)
    (edit "C" 54)
    (edit "V" 55)
    (edit "X" 53)
    (edit "A" 38)
    (edit "Z" 52)
    (shifted "Z" 52)
    (edit "S" 39)
    (edit "N" 57)
    (edit "O" 32)
    (edit "F" 41)
    (edit "L" 46)
    (edit "R" 27)
    (edit "P" 33)
    (edit "J" 44)
    (shifted "P" 33)
    (shortcut "SUPER + left" (chord "" 110) null)
    (shortcut "SUPER + right" (chord "" 115) null)
    (shortcut "ALT + left" (chord "CTRL" 113) null)
    (shortcut "ALT + right" (chord "CTRL" 114) null)

    (super "Return" "exec_cmd" config.home.sessionVariables.TERMINAL)
    (super "Q" "window.close" null)
    (rare "SHIFT + Q" "window.kill" null)
    (rare "SHIFT + M" "exec_cmd" "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
    (rare "E" "exec_cmd" "dolphin")
    (rare "SHIFT + V" "window.float" { action = "toggle"; })
    (super "space" "exec_cmd" "fuzzel")
    (rare "R" "exec_cmd" "fuzzel")
    (rare "P" "window.pseudo" null)
    (rare "J" "layout" "togglesplit")
  ]
  # Ctrl+0 resets zoom rather than selecting a tab in browsers.
  ++ map tab (lib.range 1 9)
  ++ map focus [ "left" "right" "up" "down" ]
  ++ lib.concatMap workspacePair (lib.range 1 10)
  ++ [
    (rare "S" "workspace.toggle_special" "magic")
    (rare "SHIFT + S" "window.move" { workspace = "special:magic"; })
    (rare "mouse_down" "focus" { workspace = "e+1"; })
    (rare "mouse_up" "focus" { workspace = "e-1"; })
    (mouse "272" "window.drag")
    (mouse "273" "window.resize")

    (repeatKey "AudioRaiseVolume" "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+")
    (repeatKey "AudioLowerVolume" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
    (repeatKey "AudioMute" "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
    (repeatKey "AudioMicMute" "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
    (repeatKey "MonBrightnessUp" "brightnessctl -e4 -n2 set 5%+")
    (repeatKey "MonBrightnessDown" "brightnessctl -e4 -n2 set 5%-")
    (media "AudioNext" "playerctl next")
    (media "AudioPause" "playerctl play-pause")
    (media "AudioPlay" "playerctl play-pause")
    (media "AudioPrev" "playerctl previous")
  ];
}
