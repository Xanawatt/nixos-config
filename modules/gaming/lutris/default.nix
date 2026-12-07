{ config, lib, pkgs, ... }:

{

  environment.systemPackages = [
    (pkgs.lutris.override {
      # Libraries
      extraLibraries = pkgs: [
        # List library dependencies here
      ];

      # Packages
      extraPkgs = pkgs: [
        # List package dependencies here
      ];
    })
  ];

}
