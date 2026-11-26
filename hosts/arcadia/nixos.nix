{ lib, pkgs, ... }:
let
  config.boot.kernelPackages = pkgs.linuxPackages_latest;
in
{
  system.stateVersion = "25.11";

  cornflake.greeter.monitors = [
    {
      output = "DP-1";
      mode = "5120x2880@60";
      position = "0x0";
      scale = 2;
    }
    {
      output = "DP-2";
      disabled = true;
    }
    {
      output = "DP-3";
      disabled = true;
    }
  ];

  imports = [
    ./hardware-configuration.nix

    ../../system/core
    ../../programs/ssh.nix
    ../../programs/utility.nix
    ../../programs/shell.nix
    ../../programs/docker.nix
    ../../programs/v4l2.nix
    ../../programs/desktop/hyprland.nix
    ../../programs/fcitx.nix
    ../../programs/steam.nix
  ];
  environment.systemPackages = with pkgs; [
    openssl
    vulkan-tools
    android-tools
    android-file-transfer

    rocmPackages.rocm-runtime
    rocmPackages.rocminfo
    rocmPackages.clr
    rocmPackages.rocm-smi

    wineWow64Packages.waylandFull
    winetricks

    bluez
    bluez-tools
    bluetuith
    obexftp
    fzf
    ghq
    gh
  ];
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # programs.shojiwm = {
  #   enable = true;
  #   initConfig = {
  #     enable = true;
  #     users = [ "hare" ];
  #   };
  # };

  programs.nix-ld.enable = true;

  services.kache = {
    enable = true;
    rustcWrapper = true;
    daemon.enable = true;
  };

  services.openssh.enable = true;

  services.udisks2.enable = true;

  networking.firewall.allowedTCPPorts = [
    8080
    22
    5173
    8000
    9001
    25565
  ];
  networking.firewall.allowedUDPPorts = [ ];

  services.udev.extraRules = ''
    ATTRS{idVendor}=="3151", ATTRS{idProduct}=="502d", MODE="0777"
    ATTRS{idVendor}=="414", ATTRS{idProduct}=="211a", MODE="0777"
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", MODE="0660", GROUP="input"
  '';
  services.tourbox-linux.enable = true;
  systemd.services.tourbox-linux.reloadIfChanged = lib.mkForce false;

  hardware.bluetooth = {
    enable = true;
    package = pkgs.bluez;
    powerOnBoot = true;
    settings = {
      General = {
        ControllerMode = "dual";
        Experimental = true;
        KernelExperimental = true;
        FastConnectable = true;
        # セキュリティレベルを調整
        Class = "0x000100";
        # ペアリングタイムアウトを延長
        PairableTimeout = 0;
      };
      Policy = {
        AutoEnable = true;
      };
    };
  };

  systemd.coredump.settings.Coredump = {
    Storage = "none";
    ProcessSizeMax = "0";
  };

  boot.kernelPackages = config.boot.kernelPackages;
  boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
  boot.kernelModules = [
    "v4l2loopback"
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.kernelModules = [ "amdgpu" ];
}
