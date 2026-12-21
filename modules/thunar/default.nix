# Thunar file manager with the services it needs to feel complete
# outside of XFCE (trash, drive mounting, thumbnails, saved settings).
#
# Usage:
#   imports = [ ../../modules/thunar ];
#   my.thunar.enable = true;
{ config, lib, pkgs, ... }:

let
  cfg = config.my.thunar;
in
{
  options.my.thunar = {
    enable = lib.mkEnableOption "Thunar file manager";
  };

  config = lib.mkIf cfg.enable {
    programs.thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin # extract/create archives from the context menu
        thunar-volman         # auto-handle removable drives
      ];
    };

    programs.xfconf.enable = true;  # persist Thunar preferences
    services.gvfs.enable = true;    # trash, network shares, sidebar mounting
    services.udisks2.enable = true; # lets gvfs mount drives without sudo
    services.tumbler.enable = true; # thumbnails

    environment.systemPackages = with pkgs; [
      file-roller # backend for thunar-archive-plugin
    ];
  };
}
