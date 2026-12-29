{ lib, pkgs, ... }:

let
  format = pkgs.formats.keyValue {
    listsAsDuplicateKeys = true;
    mkKeyValue = lib.generators.mkKeyValueDefault { } " = ";
  };
  colors = [
    "1c1c1c" "bd5757" "57965c" "d6ae58" "3574f0" "8150be" "238e82" "dfdfdf"
    "737373" "e37774" "73bd79" "f5d273" "548af7" "a571e6" "42b1a4" "ffffff"
  ];
in
{
  # The pinned HM module writes the legacy config, shadowed by config.ghostty.
  xdg.configFile."ghostty/config.ghostty".source = format.generate "config.ghostty" {
    font-family = "Maple Mono NF";
    font-size = 12;
    window-padding-x = 12;
    window-padding-y = 10;
    window-padding-balance = true;
    window-padding-color = "extend";
    background = "#181a22";
    background-opacity = 0.72;
    background-blur = true;
    foreground = "#dfdfdf";
    selection-background = "#2e436e";
    selection-foreground = "#dfdfdf";
    cursor-color = "#dfdfdf";
    cursor-text = "#181a22";
    cursor-opacity = 0.85;
    palette = lib.imap0 (index: color: "${toString index}=#${color}") colors;
  };
}
