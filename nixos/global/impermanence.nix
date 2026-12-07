{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [ inputs.self.nixosModules.impermanence ];

  impermanence.enable = true;

  environment.persistence.${config.impermanence.persist} = {
    directories = [
      # impermanence recommends it
      "/var/lib/nixos"
      "/var/lib/systemd/coredump"
    ]
    # fwupd's history and the record of a firmware update waiting for the
    # reboot that applies it; without them the update's result is lost.
    ++ lib.optional config.services.fwupd.enable "/var/lib/fwupd";
    files = [
      "/etc/machine-id"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
      "/etc/ssh/ssh_host_rsa_key"
      "/etc/ssh/ssh_host_rsa_key.pub"
    ];
  };
}
