{ pkgs, ... }:
{
  programs = {
    hyprland = {
      enable = true;
      xwayland.enable = true;
      withUWSM = true;
    };
    hyprlock.enable = true;
  };
  services.hypridle.enable = true;

  environment.systemPackages = with pkgs; [
    awww
    eww
  ];
}
