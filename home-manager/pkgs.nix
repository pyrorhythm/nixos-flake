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
    telegram-desktop
    # Include the Exchange plugin and on-demand data services, not the
    # packaged XDG reminder autostart or a new login keyring.
    (buildEnv {
      name = "evolution-desktop";
      paths = [ evolutionWithPlugins ];
      pathsToLink = [ "/bin" "/share" ];
    })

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
    dbeaver-bin
    nodejs
    pnpm
    vulkan-tools
    mesa-demos
    gh
  ];
}
