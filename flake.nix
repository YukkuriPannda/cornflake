{
  description = "my config flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    flake-utils.url = "github:numtide/flake-utils";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    zen-browser.url = "github:xaragon/zen-browser-flake";
    yoi.url = "git+ssh://git@gitea.hareworks.net/Hare/yoi.git?ref=develop";
    tourbox-linux.url = "github:HareK02/TourBox-Linux";

    kache.url = "github:kunobi-ninja/kache";
    kache.inputs.nixpkgs.follows = "nixpkgs";

    shojiwm.url = "github:bea4dev/ShojiWM";
    shojiwm.inputs.nixpkgs.follows = "nixpkgs";

    nix-index-database.url = "github:Mic92/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      ...
    }:
    {
      nixosConfigurations = (import ./hosts inputs).nixos // {
        sakura = import ./hosts/sakura inputs;
      };
      homeConfigurations = (import ./hosts inputs).home-manager;
    }
    // (inputs.flake-utils.lib.eachDefaultSystem (
      system:
      let
        hm = inputs.home-manager.packages.${system}.home-manager;
      in
      {
        packages.home-manager = hm;
        apps.home-manager = {
          type = "app";
          program = "${hm}/bin/home-manager";
          meta = {
            description = "Home Manager for Nix";
          };
        };
      }
    ));
}
