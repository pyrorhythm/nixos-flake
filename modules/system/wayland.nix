{
  programs.hyprland.enable = true;

  # The current login shell does not source hm-session-vars.sh yet.
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    TERMINAL = "ghostty";
  };
}
