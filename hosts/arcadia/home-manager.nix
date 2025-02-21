{ conifg, pkgs, ... }:
{
  imports = [
    ../../home-manager/hyprland.nix
    ./display.nix

    ../../home-manager/tofi.nix
    ../../home-manager/direnv.nix
    ../../home-manager/firefox.nix
    ../../home-manager/obs-studio.nix
  ];
  home.packages = with pkgs; [
    vscode
    vivaldi
    discord
    helvum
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

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "text/html" = "vivaldi-stable.desktop";
      "x-scheme-handler/http" = "vivaldi-stable.desktop";
      "x-scheme-handler/https" = "vivaldi-stable.desktop";
      "x-scheme-handler/about" = "vivaldi-stable.desktop";
      "x-scheme-handler/unknown" = "vivaldi-stable.desktop";
    };
  };
}
