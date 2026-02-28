{
  pkgs,
  inputs,
  lib,
  ...
}:
{
  home.stateVersion = "25.05";
  imports = [
    inputs.nix-index-database.homeModules.nix-index
    ../display.nix
    ../../../home-manager/tofi.nix
    ../../../home-manager/hyprland
    ../../../home-manager/fnott.nix
    ../../../home-manager/wezterm
    ../../../home-manager/fish
    ../../../home-manager/vscode.nix
    ../../../home-manager/direnv.nix
    ../../../home-manager/firefox.nix
    ../../../home-manager/obs-studio.nix
    ../../../home-manager/zeditor.nix
    ../../../home-manager/blender.nix
    ../../../home-manager/voicevox.nix
  ];
  hare.hyprland = {
    input.sensitivity = -1.0;
    wallpaperCommand = "swww img /usr/share/wallpaper/arknights-02.jpg";
  };

  programs.nix-index-database.comma.enable = true;

  home.packages = with pkgs; [
    vivaldi
    google-chrome
    discord
    helvum
    plemoljp
    plemoljp-nf
    prismlauncher
    scrcpy
    tetrio-desktop
    kicad
    gimp
    inkscape
    obsidian
    kdePackages.filelight
    inputs.zen-browser.packages."${stdenv.hostPlatform.system}".default
    (deno.overrideAttrs (oldAttrs: {
      doCheck = false;
    }))
    nodejs_24
    godot
    unityhub
    nixd
    rust-analyzer
    beeper
    # aseprite
    bambu-studio
    orca-slicer

    vinegar

    antigravity

    davinci-resolve
  ];
  services.easyeffects = {
    enable = true;
  };

  programs.git = {
    enable = true;
    settings.user.name = "Hare";
    settings.user.email = "kei.hiracchi.0928@gmail.com";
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
