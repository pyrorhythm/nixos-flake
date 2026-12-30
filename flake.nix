{
  description = "Aurora Silicon NixOS workstation";

  inputs = {
    agent-skills = {
      url = "github:pyrorhythm/agent-skills/5134eced50c902aad8fb97bd249501b9555e27f3";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";

    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/b6cc56a63aff4bbf35f9b147820d3ff55a4acdce";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix/031cadb3ecf121a36c6808fd920bc7475e4215e7";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };

    sota-connect = {
      url = "github:pyrorhythm/sota-connect-flake/9fb2767f4e1edba0d9098d000888f47b713eb234";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };

    vesper = {
      url = "tarball+https://github.com/pyrorhythm/vesper/releases/download/v0.1.0/vesper-nix.tar.gz";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };

    # Replace just this file with the installer module for a host build.
    machine = {
      url = "path:./modules/hardware.nix";
      flake = false;
    };
  };

  outputs =
    { agent-skills, aurora, helium, home-manager, machine, sops-nix, sota-connect, vesper, ... }:
    let
      workstation = import ./hosts/nixos-navi {
        inherit agent-skills aurora helium home-manager machine sops-nix sota-connect vesper;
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
