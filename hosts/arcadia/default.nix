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
      homeModule = [ ./hare/home-manager.nix ];
      userNixos = ./hare/nixos.nix;
    }
  ];
  systemModules = [ ./nixos.nix ];
}
