{
  description = "Aurora Silicon NixOS workstation";

  inputs = {
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";
    helium.url = "github:oxcl/nix-flake-helium-browser";
    home-manager = {
      url = "github:nix-community/home-manager/b6cc56a63aff4bbf35f9b147820d3ff55a4acdce";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };

    # Replace just this file with the installer module for a host build.
    machine = {
      url = "path:./modules/hardware.nix";
      flake = false;
    };
  };

  outputs =
    { aurora, helium, home-manager, machine, ... }:
    let
      inherit (aurora.inputs) apple-silicon nixpkgs;
      system = "aarch64-linux";
      host = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          apple-silicon.nixosModules.default
          aurora.nixosModules.default
          aurora.nixosModules.image
          aurora.nixosModules.installed
          {
            nixpkgs.overlays = [
              apple-silicon.overlays.default
              aurora.overlays.default
            ];
            nix.registry.nixpkgs.flake = nixpkgs.lib.mkDefault nixpkgs;
            environment.systemPackages = [ helium.packages.${system}.default ];
          }
          machine.outPath
          ./modules
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "pre-home-manager";
              users.pyro = import ./home;
            };
          }
        ];
      };
      inherit (host) pkgs;
      hyprland = host.config.programs.hyprland.package;
      hyprConfig = host.config.home-manager.users.pyro.xdg.configFile."hypr/hyprland.lua".source;
    in
    {
      checks.${system}.input = pkgs.runCommandLocal "check-hyprland-input" { } ''
        export HOME="$TMPDIR" XDG_RUNTIME_DIR="$TMPDIR"
        ${hyprland}/bin/Hyprland --verify-config --config ${hyprConfig}
        cd ${./.}
        ${pkgs.lua}/bin/lua tests/input.lua
        touch "$out"
      '';

      nixosConfigurations = {
        aurora = host;
        ${host.config.networking.hostName} = host;
      };
    };
}
