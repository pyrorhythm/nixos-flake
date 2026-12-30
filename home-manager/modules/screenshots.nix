{ config, lib, pkgs, ... }:

let
  hyprscreen = pkgs.callPackage ../packages/hyprscreen.nix { };
  capture = pkgs.writeShellApplication {
    name = "capture-screenshot";
    runtimeInputs = with pkgs; [ grim slurp fuzzel jq coreutils config.programs.satty.package ];
    text = builtins.readFile ../configs/screenshots/capture.sh;
  };
  bind = code: mode: {
    _args = [
      "ALT + SHIFT + code:${toString code}"
      (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("${lib.getExe capture} ${mode}")'')
    ];
  };
in
{
  home.packages = [ pkgs.grim pkgs.slurp hyprscreen ];
  xdg.configFile."hyprscreen/hyprscreen.conf".source = ../configs/hyprscreen/hyprscreen.conf;
  programs.satty = {
    enable = true;
    settings.general = {
      app-id = "org.satty.satty";
      copy-command = "${pkgs.wl-clipboard}/bin/wl-copy";
      output-filename = "~/Pictures/Screenshots/Screenshot-%Y-%m-%d_%H-%M-%S-%3f.png";
      actions-on-enter = [ "save-to-clipboard" "exit" ];
      actions-on-escape = [ "exit" ];
    };
  };

  wayland.windowManager.hyprland.settings = {
    window_rule = [
      {
        name = "float-hyprscreen";
        match.class = "^land[.]hypr[.]Hyprscreen$";
        float = true;
      }
      {
        name = "float-satty";
        match.class = "^org[.]satty[.]satty$";
        float = true;
        size = "monitor_w*0.75 monitor_h*0.75";
        center = true;
      }
    ];
    bind = [
      (bind 39 "menu") # S
      (bind 10 "screen") # 1
      (bind 11 "window") # 2
      (bind 12 "region") # 3
      {
        _args = [
          "ALT + SHIFT + code:27" # R
          (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("${lib.getExe hyprscreen}")'')
        ];
      }
    ];
  };
}
