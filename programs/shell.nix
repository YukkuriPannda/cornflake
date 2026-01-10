{ pkgs, ... }:
{
  programs = {
    fish.enable = true;
    git.enable = true;
    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };
  };

  environment.systemPackages = with pkgs; [
    fishPlugins.z
    bc
    jq
    tree
    socat
    acpi
    btrfs-progs
    duf
    lsof
    pciutils
  ];
}
