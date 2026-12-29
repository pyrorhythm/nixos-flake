{ pkgs, ... }:

{
  home.packages = [ pkgs.source-sans ];

  programs.waybar = {
    enable = true;
    systemd = {
      enable = true;
      targets = [ "hyprland-session.target" ];
    };

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 32;
      exclusive = true;
      spacing = 14;

      modules-left = [ "hyprland/workspaces" ];
      modules-center = [ ]; # Keep the notch clear.
      modules-right = [
        "tray"
        "hyprland/language"
        "battery"
        "clock"
      ];

      "hyprland/workspaces".format = "{name}";
      tray = {
        icon-size = 16;
        spacing = 10;
      };
      "hyprland/language" = {
        keyboard-name = "apple-mtp-keyboard";
        format-en = "US";
        format-ru = "RU";
      };
      battery = {
        bat = "macsmc-battery";
        format = "{capacity}%";
      };
      clock.format = "{:%a %e %b  %H:%M}";
    };

    style = builtins.readFile ../configs/waybar/style.css;
  };
}
