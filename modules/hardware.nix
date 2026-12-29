# Build-only profile. The installed host supplies its own machine.nix instead.
{
  aurora.desktop = "minimal";
  aurora.imageLayout.perInstallDevices = true;
  system.stateVersion = "26.05";
  system.switch.enable = false;
}
