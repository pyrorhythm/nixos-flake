{ pkgs, ... }:

let
  policy = "share/polkit-1/actions/org.dpkg.pkexec.update-alternatives.policy";
in
{
  security.polkit.enable = true;

  # polkitd reads the system profile, not the user profile that now owns dpkg.
  environment.systemPackages = [
    (pkgs.linkFarm "dpkg-polkit-policy" { ${policy} = "${pkgs.dpkg}/${policy}"; })
  ];
}
