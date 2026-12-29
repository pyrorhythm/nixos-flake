{ host, username }:

let
  inherit (host) config pkgs;
  home = config.home-manager.users.${username};
  hyprland = config.programs.hyprland.package;
  hyprConfig = home.xdg.configFile."hypr/hyprland.lua".source;
in
{
  input = pkgs.runCommandLocal "check-hyprland-input" { } ''
    export HOME="$TMPDIR" XDG_RUNTIME_DIR="$TMPDIR"
    ${hyprland}/bin/Hyprland --verify-config --config ${hyprConfig}
    cd ${../.}
    ${pkgs.lua}/bin/lua tests/input.lua
    touch "$out"
  '';
}
