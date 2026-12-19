{ config, lib, pkgs, ... }:

{

  environment.systemPackages = [
    pkgs.heroic
  ];

}
