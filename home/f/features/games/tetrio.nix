{ pkgs, ... }:
{
  # The official client rather than the browser tab: no browser shortcuts
  # mid-game and an uncapped frame rate. TETR.IO Plus is left out; it is
  # `tetrio-desktop.override { withTetrioPlus = true; }` if ever wanted.
  home.packages = [ pkgs.tetrio-desktop ];
}
