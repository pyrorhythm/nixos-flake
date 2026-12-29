{
  # The rootless module supplies the CLI and points it at the user socket.
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };
}
