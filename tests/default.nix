{ host, username }:

let
  inherit (host) config pkgs;
  home = config.home-manager.users.${username};
  hyprland = config.programs.hyprland.package;
  hyprConfig = home.xdg.configFile."hypr/hyprland.lua".source;
in
{
  vesper = import ./vesper.nix { inherit config pkgs username; };

  input = pkgs.runCommandLocal "check-hyprland-input" { } ''
    export HOME="$TMPDIR" XDG_RUNTIME_DIR="$TMPDIR"
    ${hyprland}/bin/Hyprland --verify-config --config ${hyprConfig}
    ${pkgs.lua}/bin/lua ${./input.lua} ${hyprConfig}
    ${pkgs.jq}/bin/jq -e '
      map({key: .context, value: .bindings}) | from_entries |
      .Workspace["super-w"][0] == "pane::CloseActiveItem" and
      .Workspace["super-t"] == "workspace::NewFile" and
      .Workspace["super-shift-t"] == "pane::ReopenClosedItem" and
      .Workspace["super-j"] == "workspace::ToggleBottomDock" and
      .Workspace["super-p"] == "file_finder::Toggle" and
      .Workspace["super-shift-p"] == "command_palette::Toggle" and
      (all(.[] | keys[]; test("^super-([0-9]|left|right|up|down)$") | not)) and
      (.Pane as $pane | all(range(1; 10); $pane["alt-\(.)"] == ["pane::ActivateItem", . - 1])) and
      .Editor["super-c"] == "editor::Copy" and
      .Terminal["super-c"] == "terminal::Copy" and
      .Terminal["super-v"] == "terminal::Paste" and
      .Terminal["super-a"] == "editor::SelectAll" and
      .Editor["alt-i"] == "editor::GoToImplementation" and
      .Editor["alt-q"] == "editor::Format" and
      .Pane["alt-z"] == "pane::GoBack" and
      ."Editor && edit_prediction"["alt-c"] == "editor::AcceptEditPrediction" and
      .Terminal["shift-enter"] == ["terminal::SendText", "\u001b\r"] and
      (del(.Terminal["shift-enter"]) | all(.[][]; type != "array" or (.[0] | startswith("terminal::Send") | not)))
    ' ${home.xdg.configFile."zed/keymap.json".source}
    touch "$out"
  '';
}
