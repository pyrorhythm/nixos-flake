{
  programs.pi-coding-agent = {
    enable = true;
    # Merge the existing npm sources; Pi owns their installation and updates.
    mutableSettings = true;
    settings.packages = [
      "npm:billion-context"
      "npm:pi-web-access"
      "npm:pi-ask-questions@0.4.1"
      "npm:pi-background-tasks"
      "npm:@calesennett/pi-codex-fast"
    ];
  };
}
