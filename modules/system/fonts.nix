{ pkgs, ... }:

{
  fonts = {
    packages = with pkgs; [
      maple-mono.NF
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts.monospace = [ "Maple Mono NF" ];
  };
}
