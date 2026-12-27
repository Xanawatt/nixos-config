# Game streaming: Moonshine host (server) and Moonlight/Nightjar clients.
# Moonshine needs a GPU with Vulkan Video encode (NVIDIA RTX 20xx+, AMD RDNA2+,
# Intel Arc). For desktop/secondary-screen streaming use modules/sunshine.
#
# Usage:
#   imports = [ ../../modules/moonshine ];
#   my.moonshine.server = { enable = true; user = "xanawatt"; };
#   my.moonshine.client.enable = true;
#
# Nightjar has no nixpkgs package; on Linux it ships as a Flatpak, so the
# client option enables flatpak. Install it per
# https://github.com/RamazanKara/nightjar#install
{ config, lib, pkgs, ... }:

let
  cfg = config.my.moonshine;
in
{
  options.my.moonshine = {
    server = {
      enable = lib.mkEnableOption "Moonshine game streaming host";
      user = lib.mkOption {
        type = lib.types.str;
        description = "User Moonshine runs as (must be in users.users).";
      };
      firewallInterfaces = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [ "tailscale0" ];
        description = "Interfaces to open Moonshine ports on. Empty leaves them closed.";
      };
    };
    client.enable = lib.mkEnableOption "Moonlight client and Nightjar (Flatpak) support";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.server.enable {
      services.moonshine = {
        enable = true;
        user = cfg.server.user;
        # Default points at /usr/bin/steam, which doesn't exist on NixOS.
        settings.application = [
          {
            title = "Steam";
            command = [ "/run/current-system/sw/bin/steam" "-steamos3" "steam://open/bigpicture" ];
            steam_integration = true;
          }
        ];
        firewallInterfaces = cfg.server.firewallInterfaces;
      };
    })

    (lib.mkIf cfg.client.enable {
      environment.systemPackages = [ pkgs.moonlight-qt ];
      services.flatpak.enable = true; # for Nightjar
    })
  ];
}
