{
  config,
  inputs,
  pkgs,
  ...
}:
{
  # Plasma's settings, declared. Only what is set here is written; anything
  # else changed in System Settings stays as it is.
  imports = [
    inputs.plasma-manager.homeModules.plasma-manager
    ./kitty-breeze.nix
  ];

  programs.plasma = {
    enable = true;

    input = {
      # As on fw16, in ../../../f/features/desktop/niri.kdl: Caps Lock is
      # Escape, and Thai beside English, switched with Meta+Space below.
      keyboard = {
        repeatDelay = 200;
        repeatRate = 40;
        options = [ "caps:escape" ];
        layouts = [
          { layout = "us"; }
          { layout = "th"; }
        ];
      };

      # No pointer acceleration on external mice, as on fw16. Per device
      # too: the two that were used with this machine before.
      mice = [
        {
          name = "Logitech PRO X 2 DEX";
          vendorId = "046d";
          productId = "40b8";
          accelerationProfile = "none";
        }
        {
          name = "Logitech USB Receiver";
          vendorId = "046d";
          productId = "c54d";
          accelerationProfile = "none";
        }
      ];

      # Plasma keeps touchpad settings per device. Both touchpads this
      # machine has reported, from the settings of its previous install.
      touchpads = [
        {
          name = "PIXA3854:00 093A:0274 Touchpad";
          vendorId = "093A";
          productId = "0274";
          naturalScroll = true;
        }
        {
          name = "PIXA3854:00 093A:0239 Touchpad";
          vendorId = "093A";
          productId = "0239";
          naturalScroll = true;
        }
      ];
    };

    # The stock bottom panel, moving out of the way of windows that would
    # cover it, with a 24-hour clock.
    panels = [
      {
        location = "bottom";
        hiding = "dodgewindows";
        widgets = [
          "org.kde.plasma.kickoff"
          "org.kde.plasma.pager"
          "org.kde.plasma.icontasks"
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.systemtray"
          { digitalClock.time.format = "24h"; }
          "org.kde.plasma.showdesktop"
        ];
      }
    ];

    # As Mod+Return on fw16.
    hotkeys.commands.terminal = {
      name = "Open a terminal";
      key = "Meta+Return";
      command = "kitty --single-instance";
    };

    shortcuts = {
      # Meta+Space switches the keyboard layout and Meta+W closes a
      # window, as on fw16. Meta+W is the overview by default, which moves
      # to Meta+O, as on fw16 too.
      "KDE Keyboard Layout Switcher"."Switch to Next Keyboard Layout" = "Meta+Space";
      kwin = {
        "Window Close" = [
          "Alt+F4"
          "Meta+W"
        ];
        Overview = "Meta+O";
      };
    };

    # The power profile follows the power source, as on fw16: everything
    # on the charger, the default on battery.
    powerdevil = {
      AC.powerProfile = "performance";
      battery.powerProfile = "balanced";
    };

    # Plasma's browser integration writes ~/.var/app/<browser>/ stubs for
    # Flatpak browsers at every login. None are used here, so the background
    # service that writes them stays off, as its switch in System Settings
    # would leave it. Plasma 6 still reads this from kded5rc.
    configFile.kded5rc."Module-browserintegrationflatpakintegrator".autoload = false;

    # The on-screen keyboard, which KWin shows by itself when the screen
    # is folded back into tablet mode. Set only in System Settings it was
    # once found unset after a while, so it is declared here and written
    # back at every activation. Left mutable on purpose: picking None and
    # then Plasma Keyboard again in System Settings restarts it.
    configFile.kwinrc.Wayland.InputMethod = "${pkgs.kdePackages.plasma-keyboard}/share/applications/org.kde.plasma.keyboard.desktop";
  };

  # On trial: Plasma copies its GTK settings to ~/.gtkrc-2.0 at every
  # login. Its writer is believed to follow this variable when it names a
  # single file. If ~/.gtkrc-2.0 still comes back, take this out again.
  home.sessionVariables.GTK2_RC_FILES = "${config.xdg.configHome}/gtk-2.0/gtkrc";

  # Klipper holds the clipboard, but Plasma has no command to read it.
  # `wl-copy` and `wl-paste` are for programs that shell out to them, such
  # as Claude Code pasting an image.
  home.packages = [ pkgs.wl-clipboard ];
}
