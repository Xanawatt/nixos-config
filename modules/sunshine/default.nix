# Sunshine host, used to stream a virtual Hyprland monitor to an iPad
# (Moonlight or Nightjar app) as a secondary screen.
#
# Usage:
#   imports = [ ../../modules/sunshine ];
#   my.sunshine = { enable = true; firewallInterfaces = [ "tailscale0" ]; };
#
# Then, in a Hyprland session, run `ipad-display` to create the virtual
# output, open https://localhost:47990 to set a login and pair the iPad.
{ config, lib, pkgs, ... }:

let
  cfg = config.my.sunshine;

  hyprctl = "hyprctl"; # resolved from the service PATH (system Hyprland's)

  # Creates a headless output sized for the iPad, placed right of the panel.
  # Idempotent: does nothing if the output already exists.
  ipadDisplay = pkgs.writeShellScriptBin "ipad-display" ''
    set -eu
    name=''${1:-${cfg.virtualDisplay.name}}
    mode=''${2:-${cfg.virtualDisplay.mode}}
    if ! ${hyprctl} monitors | grep -q "^Monitor $name "; then
      ${hyprctl} output create headless "$name"
    fi
    # Hyprland 0.5x uses a Lua config; `hyprctl keyword` no longer exists.
    ${hyprctl} eval "hl.monitor({output=\"$name\", mode=\"$mode\", position=\"auto-right\", scale=\"${toString cfg.virtualDisplay.scale}\"})"
    sleep 1 # let the output show up in the Wayland registry before capture starts
  '';

  # Removes the virtual output again.
  ipadDisplayOff = pkgs.writeShellScriptBin "ipad-display-off" ''
    name=''${1:-${cfg.virtualDisplay.name}}
    ${hyprctl} output remove "$name" || true
  '';
in
{
  options.my.sunshine = {
    enable = lib.mkEnableOption "Sunshine streaming host";
    firewallInterfaces = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "tailscale0" ];
      description = "Interfaces to open Sunshine's ports on. Empty leaves them closed.";
    };
    user = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "User running Sunshine; added to the uinput group so it can create virtual mouse/touch devices.";
    };
    virtualDisplay = {
      auto = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Create the virtual display when a stream starts and remove it when it ends.";
      };
      name = lib.mkOption { type = lib.types.str; default = "HEADLESS-2"; };
      mode = lib.mkOption {
        type = lib.types.str;
        default = "1280x960@60";
        description = ''
          Resolution of the iPad display. iPad 6th gen is 2048x1536 native (4:3),
          but scale != 1 shrinks the cursor on every monitor in Hyprland, so use a
          lower resolution at scale 1 and let Moonlight upscale it.
        '';
      };
      scale = lib.mkOption { type = lib.types.number; default = 1; };
    };
  };

  config = lib.mkIf cfg.enable {
    services.sunshine = {
      enable = true;
      autoStart = true;
      # wlr-screencopy works against Hyprland virtual outputs; KMS capture can't.
      capSysAdmin = false;
      settings = {
        capture = "wlr";
      } // lib.optionalAttrs cfg.virtualDisplay.auto {
        # Sunshine runs these when a client starts/stops a session.
        global_prep_cmd = builtins.toJSON [{
          do = "${ipadDisplay}/bin/ipad-display";
          undo = "${ipadDisplayOff}/bin/ipad-display-off";
        }];
      } // {
        output_name = cfg.virtualDisplay.name; # matched by Wayland output name
        encoder = "vaapi";
        adapter_name = "/dev/dri/renderD128";
      };
    };

    # VA-API driver for Intel Gen 8+ (Tiger Lake etc.); without it Sunshine
    # falls back to software x264.
    hardware.graphics.enable = true;
    hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];

    networking.firewall.interfaces = lib.genAttrs cfg.firewallInterfaces (_: {
      allowedTCPPorts = [ 47984 47989 47990 48010 ];
      allowedUDPPorts = [ 47998 47999 48000 48002 48010 5353 ];
    });

    hardware.uinput.enable = true;
    # Grant the logged-in seat user an ACL on /dev/uinput. Group membership
    # alone isn't enough: the systemd user manager (and so the Sunshine user
    # service) keeps the groups it had at first login until it restarts.
    services.udev.extraRules = ''
      KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess"
    '';
    users.users = lib.mkIf (cfg.user != null) {
      ${cfg.user}.extraGroups = [ "uinput" ];
    };

    environment.systemPackages = [ ipadDisplay ipadDisplayOff ];
  };
}
