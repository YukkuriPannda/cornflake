{ config, ... }:
{
  imports = [
    ./theme-switcher.nix
  ];

  programs.nh = {
    enable = true;
    flake = "${config.home.homeDirectory}/cornflake";
  };

  home.activation = {
    makedir = ''
      mkdir -p ~/.config/cornflake
    '';
  };
}
