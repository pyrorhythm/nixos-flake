{ pkgs, ... }:

{
  # Separate per-user agents; OpenSSH owns SSH_AUTH_SOCK. No key loading.
  programs.ssh.startAgent = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = false;
    pinentryPackage = pkgs.pinentry-qt;
  };
}
