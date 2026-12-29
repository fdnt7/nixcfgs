# This file defines overlays
{ inputs, ... }:
{
  # This one brings our custom packages from the 'pkgs' directory
  additions = final: _prev: import ../pkgs final.pkgs;

  # This one contains whatever you want to overlay
  # You can change versions, add patches, set compilation flags, anything really.
  # https://nixos.wiki/wiki/Overlays
  modifications = final: prev: {
    # example = prev.example.overrideAttrs (oldAttrs: rec {
    # ...
    # });

    # Holding a key on the physical keyboard opens the accent popup, which takes
    # Qt's focus and never gives it back, so the on-screen keyboard stayed hidden
    # until it was restarted. The first tap after login was lost as well. Drop
    # this at Plasma 6.9, which reworks how the keyboard is shown (KDE bug
    # 521775).
    kdePackages = prev.kdePackages.overrideScope (
      _: kde: {
        plasma-keyboard = kde.plasma-keyboard.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./plasma-keyboard-stays-hidden.patch ];
        });
      }
    );
  };
}
