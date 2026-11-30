{ lib, ... }:
let
  hardwareConfiguration = ./. + "/hardware-configuration.nix";
  hasHardwareConfiguration = builtins.pathExists hardwareConfiguration;
in
{
  # Add the generated hardware-configuration.nix to this directory before installation.
  imports = lib.optional hasHardwareConfiguration hardwareConfiguration;

  boot.isContainer = !hasHardwareConfiguration;
  warnings = lib.optionals (!hasHardwareConfiguration) [
    "shuttle has no hardware-configuration.nix and is only an evaluation placeholder"
  ];

  system.stateVersion = "26.11";
}
