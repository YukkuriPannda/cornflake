{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    v4l-utils
    ffmpeg
  ];
  boot.extraModprobeConfig = ''
    options v4l2loopback devices=2 video_nr=0,1 card_label="Scrcpy Source","OBS VirtualCamera" exclusive_caps=1
  '';
}
