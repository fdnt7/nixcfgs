{ inputs, ... }:
{
  nix.settings = {
    # Enable flakes and new 'nix' command
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Profiles and channels under ~/.local/state/nix, not ~/.nix-profile
    # and ~/.nix-defexpr.
    use-xdg-base-directories = true;
  };

  # No channels: everything comes from flakes, and nixpkgs on NIX_PATH is the
  # system's own flake input (nixpkgs=flake:nixpkgs). Left on, the channel
  # entry points at a directory nix-channel never fills, and every nix-shell
  # warns that it does not exist.
  nix.channel.enable = false;

  # Disable if you don't want unfree packages
  nixpkgs.config.allowUnfree = true;

  nixpkgs.overlays = [ inputs.self.overlays.modifications ];
}
