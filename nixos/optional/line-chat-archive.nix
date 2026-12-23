{ config, inputs, ... }:
{
  imports = [ inputs.line-chat-archive.nixosModules.default ];

  # Saves LINE chats as Markdown. It turns on Waydroid, whose LINE app it
  # reads; the image and LINE itself are set up by hand, once.
  programs.line-chat-archive.enable = true;

  # Waydroid's images and configuration. Android's own data, the apps and
  # their logins, is in the user's ~/.local/share/waydroid; /home is not
  # wiped on boot.
  environment.persistence.${config.impermanence.persist}.directories = [ "/var/lib/waydroid" ];
}
