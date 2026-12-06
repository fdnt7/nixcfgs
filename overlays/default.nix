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

    # Discord 1.0.171 fails on launch with "Cannot find module
    # 'discord_desktop_core'" (NixOS/nixpkgs#587050). The package as of
    # its fix (NixOS/nixpkgs#596428), called with our own pkgs. Its
    # package.nix reads sibling files, so the whole directory is fetched.
    # Once nixos-unstable has 7bdf9f8, delete this entry.
    discord =
      let
        src = final.fetchFromGitHub {
          owner = "NixOS";
          repo = "nixpkgs";
          rev = "7bdf9f80aae7d213a657a1ff4601c12a9c57a143";
          sparseCheckout = [ "pkgs/by-name/di/discord" ];
          hash = "sha256-MPoxezZ4KUMd0WrXBiITPnC6eHZafUNKmmjy7uQadKo=";
        };
      in
      final.callPackage "${src}/pkgs/by-name/di/discord/package.nix" { };
  };
}
