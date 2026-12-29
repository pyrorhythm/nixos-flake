{ config, pkgs, ... }:

{
  home.packages = [ pkgs.fzf ];
  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      path = "$HOME/.local/state/zsh/history";
      size = 10000;
      save = 10000;
      append = true;
      share = false;
      ignoreSpace = true;
      ignoreAllDups = true;
      saveNoDups = true;
      findNoDups = true;
    };
    initContent = builtins.replaceStrings [ "@fzf@" ] [ "${pkgs.fzf}" ]
      (builtins.readFile ../configs/zsh/interactive.zsh);
  };
}
