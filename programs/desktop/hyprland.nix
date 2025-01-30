{ pkgs, ... }:
{
  programs = {
    hyprland = {
      enable = true;
      xwayland.enable = true;
      withUWSM = true;
    };
    hyprlock.enable = true;
    
    regreet.enable = true;
  };
  services.hypridle.enable = true;
  
  environment.systemPackages = with pkgs; [
    swww
    eww
  ];
}
