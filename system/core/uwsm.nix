{ pkgs, lib, ... }:
{
  programs.uwsm = {
    enable = true;
    waylandCompositors = {
      hyprland = {
        prettyName = "Hyprland";
        comment = "Hyprland compositor managed by UWSM";
        binPath = lib.mkDefault "${pkgs.hyprland}/bin/Hyprland";
      };
    };
  };
}
