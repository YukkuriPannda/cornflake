{ conifg, pkgs, ... }:
{
  home.stateVersion = "25.05";
  imports = [
    ../../home-manager/direnv.nix
    ../../home-manager/wezterm
    ../../home-manager/fish
  ];
  home.packages = with pkgs; [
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
