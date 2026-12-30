{ config, pkgs, username }:

let
  inherit (config.services.vesper.sudoNotices) package;
  gpg = config.programs.gnupg.agent;
  ssh = config.programs.ssh;
  units = config.systemd.user.services;
  listener = units.vesper-sudo-notices;
  home = config.home-manager.users.${username}.home;
  inherit (config.security.pam.services.sudo.rules) auth account;
  passive = rule:
    rule.enable && rule.control == "optional" && rule.modulePath == "${package}/lib/security/pam_vesper.so";
in
assert builtins.elem package home.packages;
assert builtins.all passive [ auth.vesper-begin auth.vesper-fallback account.vesper-finish ];
assert auth.vesper-begin.args == [ "begin" "user=${username}" ];
assert listener.unitConfig.ConditionUser == username && listener.serviceConfig.NoNewPrivileges;
assert listener.serviceConfig.ExecStart == "${package}/bin/vesper sudo-notices";
assert gpg.enable && !gpg.enableSSHSupport && ssh.startAgent;
assert ssh.enableAskPassword && ssh.askPassword == "${package}/bin/vesper-askpass";
assert !(config.environment.variables ? SSH_ASKPASS_REQUIRE);
# Check the actual generated selectors, not just the module enable flags.
# Never start an agent, invoke PAM or open a prompt during a build.
pkgs.runCommandLocal "check-vesper" { } ''
  for bin in vesper vesper-askpass vesper-pinentry; do
    test -x "${package}/bin/$bin"
  done
  test -r ${package}/share/applications/dev.vesper.Vesper.desktop
  test -r ${package}/lib/security/pam_vesper.so
  grep -Fq '${package}/bin/vesper-pinentry' ${gpg.settings.pinentry-program}
  grep -Fq '${pkgs.lib.getExe pkgs.pinentry-curses}' ${gpg.settings.pinentry-program}
  grep -Fq '${ssh.askPassword}' ${units.ssh-agent.environment.SSH_ASKPASS}
  touch "$out"
''
