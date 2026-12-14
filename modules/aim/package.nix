# `aim` launcher: installs AIM 5.1.3036 into its own Wine prefix on first
# run, then starts it. Prefix: $AIM_PREFIX or ~/.local/share/aim.
{ lib, fetchurl, writeShellApplication, makeDesktopItem, symlinkJoin, wine }:

let
  installer = fetchurl {
    # https://archive.org/details/aim513036 (linked from open-oscar-server docs/CLIENT.md)
    url = "https://archive.org/download/aim513036/aim513036.exe";
    hash = "sha256-QQu3HHFmp8WkLiLnNYQMuGnKtVDCxeDvXj4baQfeBRQ=";
  };

  launcher = writeShellApplication {
    name = "aim";
    runtimeInputs = [ wine ];
    text = ''
      export WINEPREFIX="''${AIM_PREFIX:-''${XDG_DATA_HOME:-$HOME/.local/share}/aim}"
      export WINEDEBUG="''${WINEDEBUG:--all}"
      # AIM doesn't need .NET; never prompt to download wine-mono
      export WINEDLLOVERRIDES="mscoree=''${WINEDLLOVERRIDES:+;$WINEDLLOVERRIDES}"

      find_aim() {
        find "$WINEPREFIX/drive_c" -maxdepth 4 -ipath '*/aim/aim.exe' -print -quit 2>/dev/null
      }

      exe="$(find_aim || true)"
      if [ -z "$exe" ]; then
        echo "aim: installing AIM 5.1.3036 into $WINEPREFIX" >&2
        mkdir -p "$WINEPREFIX"
        wineboot --init
        # Wise installer: /s = silent. Fall back to the interactive wizard.
        wine ${installer} /s || true
        wineserver --wait
        exe="$(find_aim || true)"
        if [ -z "$exe" ]; then
          echo "aim: silent install didn't work, starting the installer wizard" >&2
          wine ${installer}
          wineserver --wait
          exe="$(find_aim || true)"
        fi
        if [ -z "$exe" ]; then
          echo "aim: aim.exe not found under $WINEPREFIX/drive_c after install" >&2
          exit 1
        fi
      fi

      cd "$(dirname "$exe")"
      exec wine "$exe" "$@"
    '';
  };

  desktopItem = makeDesktopItem {
    name = "aim";
    desktopName = "AIM";
    genericName = "Instant Messenger";
    comment = "AOL Instant Messenger 5.1 (Wine) for open-oscar-server";
    exec = "aim";
    icon = "internet-chat";
    categories = [ "Network" "InstantMessaging" ];
  };
in
symlinkJoin {
  name = "aim-5.1.3036";
  paths = [ launcher desktopItem ];
  meta = {
    description = "AIM 5.1.3036 under Wine";
    platforms = [ "x86_64-linux" ];
    license = lib.licenses.unfree;
    mainProgram = "aim";
  };
}
