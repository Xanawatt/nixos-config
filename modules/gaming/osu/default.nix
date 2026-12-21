{ config, lib, pkgs, ... }:

{

  environment.systemPackages = [
    pkgs.osu-lazer-bin
    #pkgs.opentabletdriver
  ];

  hardware.opentabletdriver.enable = true;
  hardware.opentabletdriver.daemon.enable = true;

}
