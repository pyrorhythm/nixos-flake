{ pkgs, ... }:

{
  home.packages = [ pkgs.maple-mono.NF ];
  fonts.fontconfig = {
    enable = true;
    defaultFonts.monospace = [ "Maple Mono NF" ];
  };

  # Keep normal collision checks even for Home Manager's default filenames.
  xdg.configFile = {
    "fontconfig/conf.d/10-hm-fonts.conf".force = false;
    "fontconfig/conf.d/52-hm-default-fonts.conf".force = false;
  };
}
