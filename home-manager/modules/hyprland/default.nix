{ osConfig, pkgs, ... }:

let
  # The installed configuration is the pinned example with two app changes.
  base = "${osConfig.programs.hyprland.package}/share/hypr/hyprland.lua";
in
{
  # The compositor resolves Home Manager symlinks before searching for Lua modules.
  xdg.configFile."hypr/hyprland.lua".source = pkgs.runCommandLocal "hyprland.lua" { } ''
    substitute ${base} "$out" \
      --replace-fail 'local terminal    = "kitty"' 'local terminal    = "ghostty"' \
      --replace-fail 'local menu        = "hyprlauncher"' 'local menu = "fuzzel"'
    printf '\n%s\n' 'dofile("${builtins.path { path = ../../configs/hyprland/fn-tap.lua; name = "input.lua"; }}")(hl, 250)' >> "$out"
  '';
}
