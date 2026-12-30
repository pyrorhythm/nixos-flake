{ config, lib, pkgs, ... }:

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
  shiftCmd = wm "SUPER + SHIFT";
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
  # Ghostty and Zed handle Alt+digits natively.
  tab = digit: shortcut "ALT + ${toString digit}" (chord "CTRL" (9 + digit)) null;
  mouse = button: action: bind "SUPER + mouse:${button}" (dispatch action null) { mouse = true; };
  control = import ../controls.nix { inherit pkgs; };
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
      (shiftCmd key "window.move" { inherit workspace; })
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
    (shortcut "ALT + left" (chord "CTRL" 113) null)
    (shortcut "ALT + right" (chord "CTRL" 114) null)

    (super "Return" "exec_cmd" config.home.sessionVariables.TERMINAL)
    (super "Q" "window.close" null)
    (shiftCmd "Q" "window.kill" null)
    (super "CTRL + SHIFT + M" "exec_cmd" "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
    (shiftCmd "E" "exec_cmd" "dolphin")
    (shiftCmd "V" "window.float" { action = "toggle"; })
    (super "space" "exec_cmd" "fuzzel")
    (shiftCmd "Y" "window.pseudo" null)
    (shiftCmd "J" "layout" "togglesplit")
  ]
  # Ctrl+0 resets zoom rather than selecting a tab in browsers.
  ++ map tab (lib.range 1 9)
  ++ map focus [ "left" "right" "up" "down" ]
  ++ lib.concatMap workspacePair (lib.range 1 10)
  ++ [
    (shiftCmd "M" "workspace.toggle_special" "magic")
    (shiftCmd "U" "window.move" { workspace = "special:magic"; })
    (super "mouse_down" "focus" { workspace = "e+1"; })
    (super "mouse_up" "focus" { workspace = "e-1"; })
    (mouse "272" "window.drag")
    (mouse "273" "window.resize")

    (repeatKey "MonBrightnessDown" "${control} brightness-down")
    (repeatKey "MonBrightnessUp" "${control} brightness-up")
    (media "DoNotDisturb" "${control} focus")
    (media "AudioPrev" "${control} previous")
    (media "AudioPlay" "${control} play-pause")
    (media "AudioPause" "${control} play-pause")
    (media "AudioNext" "${control} next")
    (media "AudioMute" "${control} mute")
    (media "AudioMicMute" "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
    (repeatKey "AudioLowerVolume" "${control} volume-down")
    (repeatKey "AudioRaiseVolume" "${control} volume-up")
  ];
}
