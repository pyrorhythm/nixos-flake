{ config, pkgs, ... }:

let
  control = import ./controls.nix { inherit pkgs; };
  island = pkgs.callPackage ../configs/waybar {
    waybar = config.programs.waybar.package;
  };
  drawer = name: {
    orientation = "horizontal";
    modules = [ name "${name}/slider" ];
    drawer = {
      transition-duration = 220;
      transition-left-to-right = false;
    };
  };
  scroll = name: {
    on-scroll-up = "${control} ${name}-up";
    on-scroll-down = "${control} ${name}-down";
    smooth-scrolling-threshold = 1.0;
  };
in
{
  home.packages = [ pkgs.source-sans pkgs.nerd-fonts.symbols-only ];

  services.mako = {
    enable = true;
    package = null; # Already installed in home-manager/pkgs.nix.
    settings."mode=do-not-disturb".invisible = true;
  };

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

      modules-left = [ "hyprland/workspaces" "cffi/island" ];
      modules-center = [ ]; # Keep the notch clear.
      modules-right = [
        "tray"
        "group/controls"
        "hyprland/language"
        "battery"
        "clock"
      ];

      "hyprland/workspaces".format = "{name}";
      "cffi/island" = {
        module_path = "${island}/lib/island.so";
        on-click = "${control} play-pause";
        on-click-middle = "${control} previous";
        on-click-right = "${control} next";
      };
      "group/controls" = {
        orientation = "horizontal";
        modules = [ "cffi/focus" "group/light" "group/sound" ];
      };
      "cffi/focus" = {
        module_path = "${island}/lib/island.so";
        focus = true;
        on-click = "${control} focus";
      };
      "group/light" = drawer "backlight";
      backlight = scroll "brightness" // {
        device = "apple-panel-bl";
        format = "";
        tooltip-format = "Brightness  {percent}%";
      };
      "backlight/slider" = {
        device = "apple-panel-bl";
        min = 1;
      };
      "group/sound" = drawer "pulseaudio";
      pulseaudio = scroll "volume" // {
        format = "{icon}";
        format-icons = [ "" "" "" ];
        format-muted = "󰝟";
        tooltip-format = "{desc}  {volume}%";
        on-click = "${control} mute";
      };
      "pulseaudio/slider" = {
        max = 100;
        unmute-on-volume-change = false;
      };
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
