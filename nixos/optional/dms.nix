{ pkgs, ... }:
{
  # Dux Shell, formerly DankMaterialShell: bar, launcher, notifications, lock
  # screen and idle handling in one shell, started as a user service with the
  # session. Its command and service are still `dms`. Its settings are per
  # user: ../../home/f/features/desktop/dms.nix.
  #
  # The lock screen needs no PAM service here: on NixOS the shell derives a
  # password-only stack from `login` into its state directory, and reads the
  # fingerprint reader through a second stack shipped in its package.
  programs.dux-shell = {
    enable = true;
    # The wallpaper fades in at login: the shell gives every later change a
    # transition, but showed the first one at once. Built here, as the shell
    # is one binary with its interface inside. Requested upstream:
    # https://github.com/duxlabs-dev/dux-shell/issues/3945
    # (taken into the maintainers' tracker on 2026-10-29).
    package = pkgs.dux-shell.overrideAttrs {
      patches = [ ./dux-wallpaper-startup-fade.patch ];
      # The build runs from core/, beside the interface the patch changes,
      # which is unpacked read-only.
      prePatch = "chmod -R u+w ../quickshell";
      patchFlags = [
        "-p1"
        "-d"
        ".."
      ];
      # The window draws frames only while this condition holds, so the fade
      # joins it. Substituted, not patched: upstream keeps adding terms to
      # the line, and a hunk on it stopped applying with 2.1.1.
      postPatch = ''
        substituteInPlace ../quickshell/Modules/WallpaperBackground.qml \
          --replace-fail \
            'readonly property bool renderActive: ' \
            'readonly property bool renderActive: startupFade.running || '
      '';
    };
  };

  # Battery state over D-Bus, for the shell's battery widget.
  services.upower.enable = true;
}
