{
  imports = [
    ./polkit.nix
    ./sep.nix
  ];

  # Only explicitly provisioned service identities may decrypt secrets.
  sops.age.sshKeyPaths = [ ];
  sops.gnupg.sshKeyPaths = [ ];
}
