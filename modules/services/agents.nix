{
  # The host selects prompts. OpenSSH alone owns SSH_AUTH_SOCK.
  programs.ssh.startAgent = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = false;
  };
}
