{ pkgs, ... }:

{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
  };
  nixpkgs.config.allowUnfree = true;

  programs = {
    hyprland.enable = true;
    appimage = {
      enable = true;
      binfmt = true;
    };
    nix-ld.enable = true;
  };
  security.polkit.enable = true;

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    TERMINAL = "ghostty";
  };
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

  fonts = {
    packages = with pkgs; [
      maple-mono.NF
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts.monospace = [ "Maple Mono NF" ];
  };
}
