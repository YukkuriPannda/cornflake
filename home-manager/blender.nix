{ pkgs, ... }:
{
  home.packages = with pkgs; [
    (pkgs.blender-hip.overrideAttrs (oldAttrs: {
      # Workaround for this: https://github.com/NixOS/nixpkgs/pull/385913
      cmakeFlags = oldAttrs.cmakeFlags ++ [ "-DWITH_ASSERT_ABORT=OFF" ];
    }))
  ];
}