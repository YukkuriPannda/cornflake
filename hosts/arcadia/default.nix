inputs:
let
  mkHost = import ../mkHost.nix inputs;
in
mkHost {
  system = "x86_64-linux";
  hostname = "Arcadia";
  users = [
    {
      username = "hare";
      home = ./hare/home-manager.nix;
      nixos = ./hare/nixos.nix;
    }
  ];
  systemModules = [
    inputs.kache.nixosModules.default
    inputs.tourbox-linux.nixosModules.default
    # inputs.shojiwm.nixosModules.default
    ./nixos.nix
  ];
}
