{
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  programs.nh = {
    enable = true;
    flake = "/home/hare/cornflake";
  };

  nixpkgs.config.allowUnfree = true;
}
