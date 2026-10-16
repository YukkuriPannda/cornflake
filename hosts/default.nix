inputs:
rec {
  hosts = {
    arcadia = import ./arcadia inputs;
    x1carbon = import ./x1carbon inputs;
    fungus = import ./fungus inputs;
  };
  nixos = builtins.listToAttrs (
    map (host: {
      name = host.hostname;
      value = host.nixos;
    }) (builtins.attrValues hosts)
  );
  home-manager = builtins.foldl' (a: b: a // b) { } (map (h: h.home-manager) (builtins.attrValues hosts));
}
