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
  super = key: name: arg: bind "SUPER + ${key}" (dispatch name arg) { };
  # XKB keycodes work even when the current layout has no Latin keysyms.
  chord = mods: code: { inherit mods; key = "code:${toString code}"; };
  edit = key: default: overrides:
    let
      shortcuts = toLua { multiline = false; } ({ inherit default; } // overrides);
    in
    bind "SUPER + ${key}" (mkLuaInline "editShortcut(${shortcuts})") { };
  mouse = button: action: bind "SUPER + mouse:${button}" (dispatch action null) { mouse = true; };
  media = key: command: bind "XF86${key}" (dispatch "exec_cmd" command) { locked = true; };
  repeatKey = key: command: bind "XF86${key}" (dispatch "exec_cmd" command) {
    locked = true;
    repeating = true;
  };
  focus = direction: super direction "focus" { inherit direction; };
  workspacePair = workspace:
    let
      key = if workspace == 10 then "0" else toString workspace;
    in
    [
      (super key "focus" { inherit workspace; })
      (super "SHIFT + ${key}" "window.move" { inherit workspace; })
    ];
in
{
  wayland.windowManager.hyprland.settings.editShortcut._var =
    mkLuaInline (builtins.readFile ../../configs/hyprland/edit-shortcut.lua);
  wayland.windowManager.hyprland.settings.bind = [
    # Zed shares a window class with its embedded terminal. Use dedicated
    # editing keys there instead of sending interrupt or suspend signals.
    (edit "C" (chord "CTRL" 54) { ghostty = chord "CTRL SHIFT" 54; zed = chord "" 141; })
    (edit "V" (chord "CTRL" 55) { ghostty = chord "CTRL SHIFT" 55; zed = chord "" 143; })
    (edit "X" (chord "CTRL" 53) { zed = chord "" 145; })
    (edit "A" (chord "CTRL" 38) { ghostty = chord "CTRL SHIFT" 38; })
    (edit "Z" (chord "CTRL" 52) { zed = chord "" 139; })
    (edit "SHIFT + Z" (chord "CTRL SHIFT" 52) { zed = chord "" 137; })

    (super "Return" "exec_cmd" config.home.sessionVariables.TERMINAL)
    (super "Q" "window.close" null)
    (super "SHIFT + Q" "window.kill" null)
    (super "M" "exec_cmd" "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
    (super "E" "exec_cmd" "dolphin")
    (super "SHIFT + V" "window.float" { action = "toggle"; })
    (super "space" "exec_cmd" "fuzzel")
    (super "R" "exec_cmd" "fuzzel")
    (super "P" "window.pseudo" null)
    (super "J" "layout" "togglesplit")
  ]
  ++ map focus [ "left" "right" "up" "down" ]
  ++ lib.concatMap workspacePair (lib.range 1 10)
  ++ [
    (super "S" "workspace.toggle_special" "magic")
    (super "SHIFT + S" "window.move" { workspace = "special:magic"; })
    (super "mouse_down" "focus" { workspace = "e+1"; })
    (super "mouse_up" "focus" { workspace = "e-1"; })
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
