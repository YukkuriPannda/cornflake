{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    tmux
    zip
    unzip
    rar
    ripgrep
    btop-rocm
    bat
    wezterm
    libsixel
    nixfmt-rfc-style
  ];
}
