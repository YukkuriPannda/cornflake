inputs: rec {
  hosts = {
    amy = import ./amy inputs;
    arcadia = import ./arcadia inputs;
    fungus = import ./fungus inputs;
    shuttle = import ./shuttle inputs;
    x1carbon = import ./x1carbon inputs;
  };
  nixos = builtins.listToAttrs (
    map (host: {
      name = host.hostname;
      value = host.nixos;
    }) (builtins.attrValues hosts)
  );
  home-manager = builtins.foldl' (a: b: a // b) { } (
    map (h: h.home-manager) (builtins.attrValues hosts)
  );
}
