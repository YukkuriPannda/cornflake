{ pkgs, ... }:
{
  home.stateVersion = "26.05";
  imports = [
    ../../../home-manager/direnv.nix
    ../../../home-manager/wezterm
    ../../../home-manager/fish
  ];
  home.packages = with pkgs; [ ];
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
}
