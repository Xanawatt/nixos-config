# Wine for running Windows apps (e.g. AIM 5.x for open-oscar-server).
#
# Usage:
#   imports = [ ../../modules/wine ];
#   my.wine.enable = true;
{ config, lib, pkgs, ... }:

let
  cfg = config.my.wine;
in
{
  options.my.wine = {
    enable = lib.mkEnableOption "Wine (32- and 64-bit Windows apps)";

    package = lib.mkOption {
      type = lib.types.package;
      # new-style WoW64: runs 32-bit apps like AIM; cached on cache.nixos.org
      default = pkgs.wineWow64Packages.stable;
      defaultText = lib.literalExpression "pkgs.wineWow64Packages.stable";
      description = "Wine package to install.";
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Extra packages to install alongside Wine.";
    };
  };

  config = lib.mkIf cfg.enable {
    # 32-bit OpenGL/Vulkan drivers for 32-bit Windows apps
    hardware.graphics.enable32Bit = lib.mkDefault true;

    environment.systemPackages = [
      cfg.package
      pkgs.winetricks
    ] ++ cfg.extraPackages;
  };
}
