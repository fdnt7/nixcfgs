{ config, ... }:
{
  # No perf is installed for its own sake: it is run from nixpkgs when
  # needed, and then keeps a copy of every binary it profiled in ~/.debug.
  # It knows no XDG path for its settings, only ~/.perfconfig or the file
  # this variable names.
  home.sessionVariables.PERF_CONFIG = "${config.xdg.configHome}/perf/config";

  xdg.configFile."perf/config".text = ''
    [buildid]
    dir = ${config.xdg.cacheHome}/perf
  '';
}
