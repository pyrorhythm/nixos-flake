{ pkgs, heliumPackage, ... }:

{
  # Package availability only. Services, credentials and settings are separate.
  home.packages = with pkgs; [
    # Desktop
    ghostty
    zed-editor
    fuzzel
    mako
    wl-clipboard
    heliumPackage

    # Utilities
    fastfetch
    gnupg
    mihomo
    pinentry-tty
    wget
    jq
    unzip
    dpkg
    patchelf
    file

    # Development and diagnostics
    pi-coding-agent
    nodejs
    pnpm
    vulkan-tools
    mesa-demos
  ];
}
