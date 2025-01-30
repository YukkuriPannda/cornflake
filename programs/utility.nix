{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    zip
    unzip
    ripgrep
    btop
    bat

    wezterm
    kitty
    nixfmt-rfc-style
  ];}