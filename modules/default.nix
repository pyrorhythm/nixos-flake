{
  imports = [
    ./system/bootstrap.nix
    ./system/locales.nix
  ];

  networking.hostName = "nixos-navi";

  # This is an installed system. Keep the existing mutable account and password.
  aurora.firstboot.passwordHooks = false;
  users.users.pyro = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    hashedPasswordFile = "/var/lib/aurora/owner-password.hash";
  };
}
