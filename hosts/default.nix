inputs:
rec {
  hosts = {
    arcadia = import ./arcadia inputs;
    x1carbon = import ./x1carbon inputs;
    fungus = import ./fungus inputs;
  };
  nixos = builtins.mapAttrs (_: host: host.nixos) hosts;
  home-manager = builtins.mapAttrs (_: host: host.home-manager) hosts;
}
