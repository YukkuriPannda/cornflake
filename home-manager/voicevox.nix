{ pkgs, ... }:
{
  home.packages = with pkgs; [
    voicevox-core
    voicevox-engine
    voicevox
  ];
}
