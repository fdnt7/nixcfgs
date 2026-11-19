{ config, ... }:
{
  # No Gradle is installed for its own sake: each project brings its own
  # through its wrapper or dev shell, and it keeps its caches, daemons and
  # wrapper downloads in ~/.gradle unless GRADLE_USER_HOME says otherwise.
  # The module's XDG default only takes effect from stateVersion 26.11.
  programs.gradle = {
    enable = true;
    package = null;
    home = "${config.xdg.dataHome}/gradle";
  };
}
