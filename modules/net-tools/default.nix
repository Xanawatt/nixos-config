# Network troubleshooting tools.
#
# Usage:
#   imports = [ ../../modules/net-tools ];
#   my.netTools = {
#     enable = true;
#     gui = true;                 # Wireshark (Qt) instead of tshark only
#     users = [ "yourname" ];     # may capture without sudo
#   };
{ config, lib, pkgs, ... }:

let
  cfg = config.my.netTools;
in
{
  options.my.netTools = {
    enable = lib.mkEnableOption "network troubleshooting tools";

    gui = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install the Wireshark GUI rather than only tshark/dumpcap.";
    };

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "alice" ];
      description = "Users allowed to capture packets and use serial consoles (added to the wireshark and dialout groups).";
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Extra packages to install alongside the defaults.";
    };
  };

  config = lib.mkIf cfg.enable {
    # setcap wrapper so mtr works without sudo
    programs.mtr.enable = true;

    # dumpcap wrapper; members of the wireshark group can capture
    programs.wireshark = {
      enable = true;
      package = if cfg.gui then pkgs.wireshark else pkgs.wireshark-cli;
    };

    # LLDP/CDP neighbour discovery; lldpcli needs the daemon running
    services.lldpd.enable = true;

    users.users = lib.genAttrs cfg.users (_: {
      extraGroups = [ "wireshark" "dialout" ];  # dialout: serial consoles (tio)
    });

    environment.systemPackages = with pkgs; [
      # Reachability / path
      fping
      gping
      traceroute
      inetutils       # telnet, ftp, whois, hostname
      mtr
      trippy
      tcptraceroute
      ndisc6

      # DNS
      dig
      doggo
      (lib.hiPrio whois)  # shadow the weaker whois from inetutils

      # Throughput / usage
      iperf3
      # many devices/testers only speak iperf2; hiPrio so `iperf` isn't
      # iperf3's compat symlink (iperf3 stays available as `iperf3`)
      (lib.hiPrio iperf2)
      iftop
      bmon
      speedtest-cli

      # Capture
      tcpdump
      ngrep

      # Scanning / sockets
      nmap
      netcat
      socat
      arp-scan

      # Interfaces / L2
      ethtool
      net-tools       # ifconfig, netstat, arp, route
      iw
      wavemon

      # Addressing
      ipcalc
      sipcalc

      # Serial console
      tio

      # HTTP / TLS / misc
      curl
      openssl
      net-snmp
    ] ++ cfg.extraPackages;
  };
}
