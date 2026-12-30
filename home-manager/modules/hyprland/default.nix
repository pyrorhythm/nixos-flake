{
  imports = [
    ./monitors.nix
    ./appearance.nix
    ./animations.nix
    ./input.nix
    ./bindings.nix
    ./rules.nix
  ];

  services.hyprpolkitagent.enable = true;

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    # NixOS provides the compositor, portal and session integration.
    package = null;
    portalPackage = null;
    systemd.enable = false;

    # Define curves before their animations and register the input observer last.
    importantPrefixes = [
      "monitor"
      "env"
      "config"
      "curve"
      "animation"
      "gesture"
      "device"
      "bind"
      "window_rule"
    ];
  };
}
