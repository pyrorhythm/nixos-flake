{ lib, ... }:

let
  bezier = name: start: end: {
    _args = [ name { type = "bezier"; points = [ start end ]; } ];
  };
  animation = leaf: speed: curve: style:
    { inherit leaf speed; enabled = true; }
    // (if curve == "easy" then { spring = curve; } else { bezier = curve; })
    // lib.optionalAttrs (style != null) { inherit style; };
in
{
  wayland.windowManager.hyprland.settings = {
    config.animations.enabled = true;
    curve = [
      (bezier "easeOutQuint" [ 0.23 1 ] [ 0.32 1 ])
      (bezier "easeInOutCubic" [ 0.65 0.05 ] [ 0.36 1 ])
      (bezier "linear" [ 0 0 ] [ 1 1 ])
      (bezier "almostLinear" [ 0.5 0.5 ] [ 0.75 1 ])
      (bezier "quick" [ 0.15 0 ] [ 0.1 1 ])
      {
        _args = [
          "easy"
          {
            type = "spring";
            mass = 1;
            stiffness = 238.1191;
            damping = 24.21279333;
          }
        ];
      }
    ];
    animation = [
      (animation "global" 10 "default" null)
      (animation "border" 5.39 "easeOutQuint" null)
      (animation "windows" 4.79 "easy" null)
      (animation "windowsIn" 4.1 "easy" "popin 87%")
      (animation "windowsOut" 1.49 "linear" "popin 87%")
      (animation "fadeIn" 1.73 "almostLinear" null)
      (animation "fadeOut" 1.46 "almostLinear" null)
      (animation "fade" 3.03 "quick" null)
      (animation "layers" 3.81 "easeOutQuint" null)
      (animation "layersIn" 4 "easeOutQuint" "fade")
      (animation "layersOut" 1.5 "linear" "fade")
      (animation "fadeLayersIn" 1.79 "almostLinear" null)
      (animation "fadeLayersOut" 1.39 "almostLinear" null)
      (animation "workspaces" 1.94 "almostLinear" "fade")
      (animation "workspacesIn" 1.21 "almostLinear" "fade")
      (animation "workspacesOut" 1.94 "almostLinear" "fade")
      (animation "zoomFactor" 7 "quick" null)
    ];
  };
}
