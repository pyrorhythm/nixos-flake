{ system, username, vesper }:

let
  package = vesper.packages.${system}.default;
in
{
  imports = [ vesper.nixosModules.default ];

  home-manager.users.${username}.home.packages = [ package ];

  # Select frontends for the existing agents, not new agents or key policies.
  services.vesper = {
    pinentry = { enable = true; inherit package; };
    askpass = { enable = true; inherit package; };
    sudoNotices = {
      enable = true;
      inherit package;
      user = username;
      # Scope !pam_silent to this account. Aurora still owns authentication.
      allowPamMessages = true;
    };
  };
}
