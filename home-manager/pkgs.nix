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
    # Keep the documentation outputs previously selected by NixOS.
    wget
    wget.info
    jq
    jq.doc
    unzip
    dpkg
    patchelf
    file

    # Development and diagnostics
    nodejs
    pnpm
    vulkan-tools
    mesa-demos
  ];
}
