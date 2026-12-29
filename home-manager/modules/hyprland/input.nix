{
  wayland.windowManager.hyprland = {
    settings = {
      fnTapMs._var = 250;
      config.input = {
        kb_layout = "us,ru";
        kb_variant = ",";
        kb_model = "";
        kb_options = "";
        kb_rules = "";
        follow_mouse = 1;
        sensitivity = 0;
        touchpad = {
          natural_scroll = false;
          clickfinger_behavior = true;
        };
      };
      gesture = {
        fingers = 3;
        direction = "horizontal";
        action = "workspace";
      };
      device = {
        name = "epic-mouse-v1";
        sensitivity = -0.5;
      };
    };
    extraConfig = builtins.readFile ../../configs/hyprland/fn-tap.lua;
  };
}
