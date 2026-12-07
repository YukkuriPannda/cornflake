{ ... }:
{
  imports = [ ./orca-server.nix ];

  networking = {
    hostName = "sakura";
    networkmanager.enable = true;
    firewall = {
      enable = true;
      allowedTCPPorts = [ 22 ];
    };
  };

  boot = {
    initrd.availableKernelModules = [
      "virtio_pci"
      "virtio_blk"
      "virtio_scsi"
      "sd_mod"
    ];
    loader = {
      grub = {
        enable = true;
        device = "/dev/vda";
        efiSupport = false;
      };
      efi.canTouchEfiVariables = false;
    };
  };

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  services.tailscale.enable = true;
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      PubkeyAuthentication = true;
    };
  };

  users.users.sakura = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKChx5mNjDDDiFbkUY0KKkRS/JELf1sYoSNcvuDuUIjG pannda@PanndaPCv3"
    ];
  };

  users.users.pannda = {
    isNormalUser = true;
  };

  system.stateVersion = "26.11";
}
