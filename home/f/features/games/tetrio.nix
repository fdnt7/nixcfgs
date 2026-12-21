{ pkgs, ... }:
{
  # The official client rather than the browser tab: no browser shortcuts
  # mid-game and an uncapped frame rate. TETR.IO Plus is left out; it is
  # `tetrio-desktop.override { withTetrioPlus = true; }` if ever wanted.
  #
  # The client forces `--in-process-gpu`. On nixpkgs' Electron (44 and 45
  # tested) that never draws a first frame on Wayland, so no window shows
  # up. Without the switch it runs natively with the GPU in its own
  # process; in a WebGL test that matched X11 at 165 Hz and was faster
  # uncapped, while `--disable-gpu-compositing` stalled. No other switch
  # undoes it, so it is removed from the client's main.js.
  home.packages = [
    (pkgs.tetrio-desktop.overrideAttrs (old: {
      nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.asar ];
      preInstall = ''
        asar extract opt/TETR.IO/resources/app.asar app
        substituteInPlace app/main.js \
          --replace-fail "app.commandLine.appendSwitch('--in-process-gpu');" ""
        asar pack app opt/TETR.IO/resources/app.asar
      '';
    }))
  ];
}
