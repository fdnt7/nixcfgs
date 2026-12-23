{ config, ... }:
{
  # Android in a container, on the running kernel. The image is downloaded
  # by `waydroid init`, not by Nix, and is x86_64: an app with only ARM
  # libraries, such as LINE, needs a translation layer added to it.
  virtualisation.waydroid.enable = true;

  # The images, the container's configuration and what is added over the
  # images. Android's own data, the apps and their logins, is in the user's
  # ~/.local/share/waydroid; /home is not wiped on boot.
  environment.persistence.${config.impermanence.persist}.directories = [ "/var/lib/waydroid" ];
}
