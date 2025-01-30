{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    zip
    unzip
    ripgrep
    btop
    bat

    neovim
    wezterm
    kitty
    nixfmt-rfc-style
  ];}