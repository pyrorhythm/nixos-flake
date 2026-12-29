let
  mono = "Maple Mono NF";
  debug = adapter: {
    inherit adapter;
    request = "launch";
    cwd = "$ZED_WORKTREE_ROOT";
  };
  node = debug "JavaScript" // { type = "pwa-node"; };
in
{
  xdg.configFile."zed/keymap.json".source = ../configs/zed/keymap.json;

  programs.zed-editor = {
    enable = true;
    package = null; # Installed by pkgs.nix.
    mutableUserSettings = false;
    mutableUserDebug = false;
    userDebug = [
      (debug "Debugpy" // { label = "Debug active Python file"; program = "$ZED_FILE"; })
      (node // { label = "Debug active JavaScript file"; program = "$ZED_FILE"; })
      (node // { label = "JavaScript debug terminal"; console = "integratedTerminal"; })
    ];
    userSettings = {
      # GPUI on Linux can fall back to a bundled face for a missing primary.
      # Use the installed UI family until SF Pro is available on this host.
      ui_font_family = "Source Sans 3";
      ui_font_size = 16;
      ui_font_weight = 500;
      buffer_font_family = mono;
      buffer_font_size = 15;
      buffer_font_weight = 500;
      terminal = {
        font_family = mono;
        font_size = 15;
        toolbar.breadcrumbs = false;
      };
      theme = { mode = "dark"; light = "One Light"; dark = "One Dark"; };
      theme_overrides."One Dark" = {
        "background.appearance" = "blurred";
        background = "#181a22cc";
        "editor.background" = "#181a22dc";
        "editor.gutter.background" = "#181a22dc";
        "terminal.background" = "#181a22cc";
        "panel.background" = "#22242eb8";
        "title_bar.background" = "#272a34b8";
        "tab_bar.background" = "#181a2299";
        "tab.active_background" = "#383c49b8";
        "tab.inactive_background" = "#00000000";
        "status_bar.background" = "#22242eb8";
        "elevated_surface.background" = "#292c36f5";
        border = "#ffffff1a";
        "border.focused" = "#548af7";
      };
      preview_tabs.enabled = false;
      focus_follows_mouse.enabled = true;
      sticky_scroll.enabled = false;
      code_lens = "on";
      document_symbols = "on";
      format_on_save = "off";
      gutter.min_line_number_digits = 3;
      tabs = { show_close_button = "hidden"; file_icons = false; git_status = false; };
      title_bar = { show_user_picture = false; show_sign_in = false; show_branch_status_icon = false; };
      status_bar = { cursor_position_button = false; active_language_button = false; };
      toolbar = { breadcrumbs = false; code_actions = false; quick_actions = false; selections_menu = false; };
      project_panel = {
        button = false;
        git_status_indicator = true;
        bold_folder_labels = true;
        indent_size = 14;
      };
      git_panel = { dock = "bottom"; status_style = "label_color"; };
      outline_panel.dock = "right";
      scrollbar.show = "never";
    };
  };
}
