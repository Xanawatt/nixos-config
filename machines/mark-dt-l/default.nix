# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./drives.nix
      ./hibernate.nix
      ../../modules/vscode/default.nix
      ../../modules/gaming
      ../../modules/net-tools
      ../../modules/aim
      ../../modules/thunar
      ../../modules/sublime
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    useOSProber = true;
  };

  networking.hostName = "mark-dt-l"; 

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Indiana/Indianapolis";
  time.hardwareClockInLocalTime = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.xanawatt = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
      tree
    ];
  };

  my.netTools = {
    enable = true;
    gui = true;
    users = [ "xanawatt" ];
  };

  my.aim.enable = true;  # also enables my.wine
  my.thunar.enable = true;
  my.sublime.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    git
    alacritty
    hyprland
    hyprpaper
    hyprlock
    foot
    kitty
    rofi
    quickshell
    pavucontrol

    slack
    
    python314

    unstable.claude-code

    (pkgs.btop.override { cudaSupport = true; })   # NVIDIA

    discord

    grim
    slurp
    wl-clipboard
    swappy

    securecrt

    spotify
    # Native Wayland renders a blank, offset window on Hyprland + NVIDIA; force XWayland.
    # (The package's launcher unsets QT_QPA_PLATFORM, so it must go through extraEnv.)
    (pkgs.plex-desktop.override { extraEnv.QT_QPA_PLATFORM = "xcb"; })

    step-cli
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.mtr.enable = true;
  programs.firefox.enable = true;

  programs.hyprland.enable = true;
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    open = false;
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };

  # GPU fan curve control (works on Wayland, unlike nvidia-settings).
  # Settings left empty so the curve can be set and saved from the LACT GUI.
  services.lact.enable = true;


  nixpkgs.config.allowUnfree = true;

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

  system.stateVersion = "26.11"; # Did you read the comment?
}

