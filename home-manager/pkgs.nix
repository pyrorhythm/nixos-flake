{ pkgs, ... }:

{
  # Package availability only. Services, credentials and settings are separate.
  home.packages = with pkgs; [
    fastfetch
    gnupg
    mihomo
    pi-coding-agent
    pinentry-tty
  ];
}
