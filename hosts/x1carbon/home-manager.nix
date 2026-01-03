{ pkgs, inputs, lib, ... }:
{
  home.stateVersion = "25.05";
  imports = [
    ../../home-manager/hyprland.nix
    ../../home-manager/hyprland-theme-thin.nix

    ../../home-manager/tofi.nix
    ../../home-manager/direnv.nix
    ../../home-manager/obs-studio.nix
  ];
  home.packages = with pkgs; [
    vivaldi
    discord
    helvum
    plemoljp
    plemoljp-nf
    prismlauncher
    scrcpy
    gimp
    zed-editor
    deno
    nodejs_latest
    # aseprite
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

  wayland.windowManager.hyprland.settings.input.sensitivity = -0.5;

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
