{ pkgs, ... }:
{
  home.stateVersion = "26.05";

  imports = [
    ../../../../home-manager/direnv.nix
    ../../../../home-manager/fish
  ];

  home.packages = with pkgs; [ ];

  programs.git = {
    enable = true;
    settings.user = {
      name = "Hare";
      email = "kei.hiracchi.0928@gmail.com";
    };
  };
}
