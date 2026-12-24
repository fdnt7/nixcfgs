{
  config,
  inputs,
  pkgs,
  ...
}:
{
  imports = [ inputs.line-chat-archive.nixosModules.default ];

  # Saves LINE chats as Markdown. It turns on Waydroid, whose LINE app it
  # reads; the image and LINE itself are set up by hand, once.
  programs.line-chat-archive.enable = true;

  # Waydroid puts Android's apps in the menu, but hides those on a list of its
  # own. Hide all: LINE is there for the archive only, and the rest is not used.
  virtualisation.waydroid.package = pkgs.waydroid-nftables.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace tools/services/user_manager.py --replace-fail \
        'if packageName in system_apps and not' 'if not'
    '';
  });

  # Waydroid's images and configuration. Android's own data, the apps and
  # their logins, is in the user's ~/.local/share/waydroid; /home is not
  # wiped on boot.
  environment.persistence.${config.impermanence.persist}.directories = [ "/var/lib/waydroid" ];
}
