{
  aurora,
  helium,
  home-manager,
  machine,
}:

let
  inherit (aurora.inputs) apple-silicon nixpkgs;
  system = "aarch64-linux";
  username = "pyro";
in
{
  inherit username;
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
      }
      machine.outPath
      {
        networking.hostName = "nixos-navi";
        aurora.firstboot.passwordHooks = false;
        users.users.${username} = {
          isNormalUser = true;
          extraGroups = [ "wheel" ];
          hashedPasswordFile = "/var/lib/aurora/owner-password.hash";
        };
      }
      ../../modules
      home-manager.nixosModules.home-manager
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "pre-home-manager";
          extraSpecialArgs.heliumPackage = helium.packages.${system}.default;
          users.${username} = import ../../home-manager;
        };
      }
    ];
  };
}
