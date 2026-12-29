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
      workstation = import ./hosts/nixos-navi {
        inherit aurora helium home-manager machine;
      };
      inherit (workstation) host;
    in
    {
      checks.${host.pkgs.stdenv.hostPlatform.system} = import ./tests workstation;

      nixosConfigurations = {
        aurora = host;
        ${host.config.networking.hostName} = host;
      };
    };
}
