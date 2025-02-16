{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    zip
    unzip
    ripgrep
    btop-rocm
    bat

    wezterm
    kitty
    nixfmt-rfc-style
  ];}