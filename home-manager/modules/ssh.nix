{
  programs.ssh = {
    enable = true;
    package = null; # Use the system OpenSSH client.
    enableDefaultConfig = false;

    settings = {
      # Keep each identity scoped to its host.
      "github.com" = {
        User = "git";
        IdentityFile = "~/.ssh/main";
        IdentitiesOnly = true;
      };

      "*" = {
        ForwardAgent = false;
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
      };
    };
  };
}
