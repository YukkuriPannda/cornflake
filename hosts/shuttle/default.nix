inputs:
let
  mkHost = import ../mkHost.nix inputs;
in
mkHost {
  system = "x86_64-linux";
  hostname = "shuttle";
  users = [
    {
      username = "hare";
      home = ../shared/compute-server/hare/home-manager.nix;
      nixos = ../shared/compute-server/hare/nixos.nix;
    }
  ];
  systemModules = [
    ../../system/roles/compute-server.nix
    ./nixos.nix
  ];
}
