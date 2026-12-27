{ config, lib, pkgs, inputs, ... }:
#let
#  sassafras = pkgs.callPackage ../../modules/sassafras/package.nix {};
#in


{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ../../modules/vscode/default.nix
      ../../modules/wireguard/default.nix
      ../../modules/networking/default.nix
      ../../modules/asdm/default.nix
#      ../../modules/zen/default.nix
#      ./modules/waybar/default.nix
#      ../../modules/sassafras/default.nix
      ../../modules/virtualization/default.nix
      ../../modules/bluetooth-pan-client/default.nix
      ../../modules/dhcp-server/default.nix
#      ../../modules/vertoxr/vertoxr.nix
      ../../modules/purdue-vpn/default.nix
      ../../modules/net-tools
      ../../modules/thunar
      ../../modules/sunshine
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "mark-ltw-l";
  networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];

  # Set your time zone.
  time.timeZone = "America/Indiana/Indianapolis";

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.schne112 = {
    isNormalUser = true;
    extraGroups = [ "wheel" "dialout" "docker"]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
      tree
      fastfetch
    ];
  };

  my.virtualisation = {
    enable = true;
    users = ["schne112"];
  };

  security.sudo.extraRules = [{
    users = ["schne112"];
    commands = [{
      command = "ALL";
      options = ["NOPASSWD"];
    }];
  }];

  programs.hyprland = {
    enable = true;
  };

  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    git
    alacritty
    pkgs.nix-ld
    unstable.hyprland
    hyprpaper
    unstable.hyprlock
    foot
    kitty
    waybar
    rofi
    unzip

    # frc
#    inputs.frc-nix.packages.${pkgs.stdenv.hostPlatform.system}.elastic-dashboard
#    inputs.frc-nix.packages.${pkgs.stdenv.hostPlatform.system}.pathplanner
#    inputs.frc-nix.packages.${pkgs.stdenv.hostPlatform.system}.roborioteamnumbersetter
#    inputs.frc-nix.packages.${pkgs.stdenv.hostPlatform.system}.sysid
#    inputs.frc-nix.packages.${pkgs.stdenv.hostPlatform.system}.wpilib-utility
#    inputs.frc-nix.packages.${pkgs.stdenv.hostPlatform.system}.advantagescope
#    inputs.frc-nix.packages.${pkgs.stdenv.hostPlatform.system}.vscode-wpilib

    # WinApps
    inputs.winapps.packages.${pkgs.stdenv.hostPlatform.system}.winapps
    inputs.winapps.packages.${pkgs.stdenv.hostPlatform.system}.winapps-launcher
    freerdp


    grim
#    wayrecorder
    slurp
    wl-clipboard
    swappy

    slack
    jq
    spotify
    plex-desktop
    securecrt
    file
    onedrive
    openjdk17
    htop
    gns3-gui

    lazygit
    wireguard-tools
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    step-cli
    drawio
    sublime4
    obsidian
    teams-for-linux
    python314
    google-chrome
    inputs.parsecgaming.packages.x86_64-linux.parsecgaming
    bluez
    bluez-tools
    quickshell
    adwaita-icon-theme

    # work pkgs
    #sassafras
    
    nautilus

    bottles
    rpi-imager
    openconnect
    screen
    putty
    gh
    ripgrep
    zoom-us
    mpv
    cifs-utils
    clatd

    libreoffice
    unstable.claude-code

    # for media keys
    playerctl

    eduvpn-client
    btop
    bottom

    ipmitool
  ];

  # playerctl keep track of which audio source played last
  services.playerctld.enable = true;

  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      # 198.18/15 is reserved for benchmarking, so it won't clash with LAN or VPN routes
      bip = "198.18.0.1/24";
      default-address-pools = [
        { base = "198.18.128.0/17"; size = 24; }
      ];
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
  ];

  nixpkgs.config.allowUnfree = true;    

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  programs.ssh.startAgent = true;

  # this is to fix vscode
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  
  environment.sessionVariables = {
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
  };

  # remove space between each line on the terminal
  programs.bash.interactiveShellInit = "PS1='[\u@\h:\w]\$ '";

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libGL
    ];
  };

  programs.thunar.enable = true;

  services.asdm = {
    enable = false;
  };

  # for sublime4
  nixpkgs.config.permittedInsecurePackages = [
    "openssl-1.1.1w"
  ];

  # WireGuard on demand: systemctl start|stop wg-quick-yuuko
  networking.wg-quick.interfaces.yuuko.autostart = false;

  age.secrets.wireguard.file = "${config.users.users.schne112.home}/.secrets/wireguard.age";

  networking.firewall.enable = false;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
#    settings = {
#      General = {
#        ControllerMode = "bredr";
#      };
#    };
  };

  services.udisks2.enable = true;

  # for raspberry pi building
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];  

  # work
#  services.sassafras.enable = true;

  #vertoxr.user = "schne112";
  #vertoxr.enable = true;
  #vertoxr.glassesVendorIds = [ "xxxx" ];

  programs.htop = {
    enable = true;
    settings = {
      show_program_path = 0;
      shadow_distribution_path_prefix = 1;
      highlight_base_name = 1;   # bold the actual executable name
    };
  };

  my.sunshine = { enable = true; user = "schne112"; firewallInterfaces = [ "wlp0s20f3" ]; };

  my.netTools = {
    enable = true;
    gui = true;
    users = [ "schne112" ];
  };  

  nix = {
    settings = {
      auto-optimise-store = true;
      experimental-features = [ "nix-command" "flakes" ];
      extra-substituters = [ "https://nixos-raspberrypi.cachix.org" ];
      extra-trusted-public-keys = [
        "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
      ];
    };
  };

  system.stateVersion = "26.05"; # Did you read the comment?

}

