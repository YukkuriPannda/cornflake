{
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../core/nix.nix
    ../core/boot.nix
    ../core/locale.nix
    ../core/network.nix
    ../../programs/ssh.nix
    ../../programs/shell.nix
  ];

  environment = {
    enableAllTerminfo = true;
    systemPackages = with pkgs; [
      btop
      curl
      duf
      git
      htop
      jq
      lm_sensors
      lsof
      pciutils
      ripgrep
      tmux
      wget
    ];
  };

  boot.tmp.cleanOnBoot = true;

  nix.settings = {
    auto-optimise-store = true;
    trusted-users = [ "@wheel" ];
  };

  networking.firewall = {
    allowedTCPPorts = [ 22 ];
    allowedUDPPorts = [ ];
  };

  programs.nix-ld.enable = true;

  services = {
    openssh = {
      openFirewall = true;
      settings = {
        KbdInteractiveAuthentication = false;
        PermitRootLogin = lib.mkForce "no";
        UseDns = lib.mkForce false;
      };
    };

    journald.settings.Journal = {
      MaxRetentionSec = "30day";
      SystemMaxUse = "1G";
    };
  };

  systemd.targets = {
    hibernate.enable = false;
    hybrid-sleep.enable = false;
    sleep.enable = false;
    suspend.enable = false;
  };
}
