# Sublime Text 4, optionally as the default app for text and code files.
#
# Usage:
#   imports = [ ../../modules/sublime ];
#   my.sublime = {
#     enable = true;
#     defaultEditor = true;  # open text/code files in Sublime (xdg-open, Thunar, ...)
#   };
{ config, lib, pkgs, ... }:

let
  cfg = config.my.sublime;
  desktop = "sublime_text.desktop";

  textTypes = [
    "text/plain"
    "text/markdown"
    "text/x-log"
    "text/csv"
    "text/x-csrc"
    "text/x-chdr"
    "text/x-c++src"
    "text/x-c++hdr"
    "text/x-java"
    "text/x-python"
    "text/x-python3"
    "text/x-script.python"
    "text/rust"
    "text/x-go"
    "text/x-shellscript"
    "application/x-shellscript"
    "text/x-makefile"
    "text/x-cmake"
    "text/x-nix"
    "text/x-lua"
    "text/javascript"
    "application/javascript"
    "application/typescript"
    "text/css"
    "text/x-sql"
    "application/json"
    "application/x-yaml"
    "application/yaml"
    "application/toml"
    "application/xml"
    "text/xml"
    "application/x-desktop"
    "text/x-patch"
    "text/x-diff"
  ];
in
{
  options.my.sublime = {
    enable = lib.mkEnableOption "Sublime Text 4";

    defaultEditor = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Make Sublime the default handler for common text and code MIME types.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.sublime4 ];

    # sublime4 still links against OpenSSL 1.1.
    nixpkgs.config.permittedInsecurePackages = [ "openssl-1.1.1w" ];

    xdg.mime.defaultApplications = lib.mkIf cfg.defaultEditor
      (lib.genAttrs textTypes (_: desktop));
  };
}
