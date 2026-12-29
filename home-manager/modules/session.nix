{ lib, osConfig, ... }:

let
  variables = {
    NIXOS_OZONE_WL = "1";
    TERMINAL = "ghostty";
  };
in
{
  home.sessionVariables = variables;
  systemd.user.sessionVariables = variables;
  wayland.windowManager.hyprland.settings.env = lib.mkAfter (
    lib.mapAttrsToList (name: value: { _args = [ name value ]; }) variables
  );

  # Keep the login bridge in sync until a fresh session works without it.
  assertions = lib.mapAttrsToList (name: value: {
    assertion = osConfig.environment.sessionVariables.${name} == value;
    message = "NixOS and Home Manager disagree on ${name}";
  }) variables;
}
