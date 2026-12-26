{ inputs, ... }:
{
  # Scrollable-tiling Wayland compositor. This registers the session and
  # sets up its portals; each user's configuration is in Home Manager.
  programs.niri.enable = true;

  # niri from its own flake, for Home Manager too; see ../../flake.nix.
  nixpkgs.overlays = [ inputs.niri.overlays.default ];
}
