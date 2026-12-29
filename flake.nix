{
  description = "Aurora Silicon NixOS workstation";

  inputs = {
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";
    helium.url = "github:oxcl/nix-flake-helium-browser";

    # Replace just this file with the installer module for a host build.
    machine = {
      url = "path:./modules/hardware.nix";
      flake = false;
    };
  };

  outputs =
    { aurora, helium, machine, ... }:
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
        ];
      };
    in
    {
      nixosConfigurations = {
        aurora = host;
        ${host.config.networking.hostName} = host;
      };
    };
}
