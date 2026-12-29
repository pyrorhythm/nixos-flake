{
  imports = [
    ./pkgs.nix
    ./modules
  ];
  home.stateVersion = "26.05";
  fonts.fontconfig.enable = false; # Keep the existing system font configuration.
}
