# AIM 5.1.3036 under Wine, for use with open-oscar-server.
#
# Usage:
#   imports = [ ../../modules/aim ];
#   my.aim.enable = true;
#
# Run `aim` (or the AIM desktop entry). The first run installs AIM into
# ~/.local/share/aim. Then, on the sign-on screen, go to
# Setup -> Sign On/Off -> Connection and set Host/Port to the server's
# OSCAR_ADVERTISED_LISTENERS_PLAIN (default 127.0.0.1 : 5190).
{ config, lib, pkgs, ... }:

let
  cfg = config.my.aim;
in
{
  imports = [ ../wine ];

  options.my.aim = {
    enable = lib.mkEnableOption "AIM 5.1 (Windows, via Wine)";
  };

  config = lib.mkIf cfg.enable {
    my.wine.enable = true;

    environment.systemPackages = [
      (pkgs.callPackage ./package.nix { wine = config.my.wine.package; })
    ];
  };
}
