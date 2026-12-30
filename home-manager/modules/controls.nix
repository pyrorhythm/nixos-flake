{ pkgs }:

pkgs.lib.getExe (pkgs.writeShellApplication {
  name = "panel-control";
  runtimeInputs = with pkgs; [ coreutils mako playerctl systemd util-linux wireplumber ];
  text = builtins.readFile ../configs/waybar/control.sh;
})
