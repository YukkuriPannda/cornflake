{
  imports = [
    ./theme-switcher.nix
  ];

    home.activation = {
        makedir = ''
            mkdir -p ~/.config/cornflake
        '';
      };
}
