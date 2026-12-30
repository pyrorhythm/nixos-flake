{ lib, pkgs, ... }:
let
  plugins = {
    pi-atlas = "7ee85c4abbc60404804e6e1c88d41c8dc6679481";
    pi-workspaces = "69c77767ed9ed5ab22b1012bcd5612910ec9145c";
  };
  url = name: "https://github.com/pyrorhythm/${name}.git";
in
{
  programs.pi-coding-agent.settings = {
    defaultTools = [ "+codemode" ];
    packages = lib.mkAfter (
      [ "npm:pi-goal@0.1.7" ]
      ++ lib.mapAttrsToList (name: rev: "git:${url name}@${rev}") plugins
    );
  };

  # Pi clones these private checkouts as the user, outside the Nix store.
  # Keep the existing ~/.gitconfig and unrelated GitHub credentials untouched.
  xdg.configFile."git/config".text = lib.generators.toGitINI {
    credential = lib.mapAttrs' (name: _: lib.nameValuePair (url name) {
      helper = "!${lib.getExe pkgs.gh} auth git-credential";
    }) plugins;
  };
}
