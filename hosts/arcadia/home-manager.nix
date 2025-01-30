{ conifg, pkgs, ... }:
{
  imports = [
    ../../home-manager/hyprland.nix
    ../../home-manager/tofi.nix
    ../../home-manager/direnv.nix
    ../../home-manager/waybar.nix
  ];
  home = rec {
    username = "hare";
    homeDirectory = "/home/${username}";
    stateVersion = "24.11";
  };
  home.packages = with pkgs; [
    vscode
    vivaldi
    discord
    discord-canary
    helvum
    obs-studio
    superfile
    plemoljp
    plemoljp-nf
    prismlauncher
  ];
  programs.git = {
    enable = true;
    userName = "Hare";
    userEmail = "kei.hiracchi.0928@gmail.com";
  };

  fonts = {
    fontconfig = {
      defaultFonts = {
        serif = [ "Noto Serif" ];
        sansSerif = [ "Noto Sans" ];
        monospace = [ "PlemolJP NF Console" ];
      };
    };
  };
}
