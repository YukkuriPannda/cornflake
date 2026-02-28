inputs:
let
  mkHost = import ../mkHost.nix inputs;
in
mkHost {
  system = "x86_64-linux";
  hostname = "Arcadia";
  username = "hare";
  systemModules = [ ./nixos.nix ];
  homeModule = [ ./home-manager.nix ];
}
