{ conifg, pkgs, ... }:
{
  imports = [
    ../../home-manager/hyprland.nix
    ../../home-manager/tofi.nix
    ../../home-manager/direnv.nix
  ];
  home.packages = with pkgs; [
    vscode
    vivaldi
    discord
    helvum
    obs-studio
    superfile
    plemoljp
    plemoljp-nf
    prismlauncher
    scrcpy
    tetrio-desktop
    kicad
    blender-hip
    gimp
    inkscape
    obsidian
    zed-editor
    easyeffects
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
