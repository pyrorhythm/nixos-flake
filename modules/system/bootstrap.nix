{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    ghostty
    zed-editor
    fuzzel
    mako
    wl-clipboard
    git
    wget
    curl
    jq
    curl # Keep the original package order and duplicate for baseline parity.
    unzip
    dpkg
    patchelf
    file
    nodejs
    pnpm
    vulkan-tools
    mesa-demos
  ];
}
