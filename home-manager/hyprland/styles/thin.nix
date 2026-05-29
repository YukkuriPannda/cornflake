{ lib }:
{
  general = lib.mkForce {
    gaps_in = 0;
    gaps_out = 0;
    border_size = 2;
    col = {
      active_border = {
        colors = [
          "rgba(6e848cee)"
          "rgba(eeeeffee)"
        ];
        angle = 90;
      };
      inactive_border = "rgba(595959aa)";
    };
    layout = "dwindle";
    allow_tearing = true;
  };

  decoration = lib.mkForce {
    rounding = 0;
    blur = {
      enabled = true;
      size = 6;
      passes = 2;
      noise = 0.01;
      contrast = 0.8;
      brightness = 0.5;
      vibrancy = 0.25;
      vibrancy_darkness = 0.1;
    };
    shadow = {
      enabled = false;
    };
    dim_inactive = false;
  };

  animations = lib.mkForce {
    enabled = true;
    animation = [
      {
        leaf = "windowsIn";
        enabled = true;
        speed = 1;
        bezier = "default";
        style = "popin 90%";
      }
      {
        leaf = "windowsOut";
        enabled = true;
        speed = 100;
        bezier = "default";
        style = "popin 80%";
      }
      {
        leaf = "windowsMove";
        enabled = true;
        speed = 3;
        bezier = "default";
      }
      {
        leaf = "border";
        enabled = true;
        speed = 10;
        bezier = "default";
      }
      {
        leaf = "borderangle";
        enabled = true;
        speed = 8;
        bezier = "default";
      }
      {
        leaf = "fade";
        enabled = true;
        speed = 7;
        bezier = "default";
      }
      {
        leaf = "workspaces";
        enabled = true;
        speed = 5;
        bezier = "default";
        style = "slidefade 10%";
      }
    ];
  };
}
