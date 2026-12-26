# Framework Laptop 16 (AMD Ryzen AI 300 Series, NVIDIA expansion bay module)
{ inputs, pkgs, ... }:
{
  imports = [
    inputs.nixos-hardware.nixosModules.framework-16-amd-ai-300-series-nvidia

    ../../nixos/global
    ../../nixos/users/f.nix

    ../../nixos/optional/bluetooth-reconnect.nix
    ../../nixos/optional/dms.nix
    ../../nixos/optional/fingerprint.nix
    ../../nixos/optional/gaming.nix
    ../../nixos/optional/greetd.nix
    ../../nixos/optional/immich.nix
    ../../nixos/optional/mullvad.nix
    ../../nixos/optional/networkmanager.nix
    ../../nixos/optional/niri.nix
    ../../nixos/optional/pipewire.nix
    ../../nixos/optional/secure-boot.nix
    ../../nixos/optional/tailscale.nix
    ../../nixos/optional/tpm.nix

    ./autologin.nix
    ./compute.nix
    ./filesystems.nix
    ./graphics.nix
    ./headphones.nix
    ./hibernation.nix
    ./power.nix
    ./ssh.nix
    ./tpm-unlock.nix

    # Import your generated (nixos-generate-config) hardware configuration
    ./hardware-configuration.nix
  ];

  networking.hostName = "fw16"; # Define your hostname.

  # Not linuxPackages_latest: 7.4 lets NVMe requests grow past 128 KiB, and
  # at 132 KiB the root drive, a Kingston NV2 (2646:5017), reads from
  # addresses it was not given. Go back once the kernel lists the drive
  # with NVME_QUIRK_DMAPOOL_ALIGN_512, or when 7.3 reaches its end of life:
  # then the option is nvme.quirks=2646:5017:dmapool_align_512, which needs
  # sysctl.vm.mem_profiling=0 beside it to boot.
  # https://github.com/omacom/omarchy/issues/24197
  boot.kernelPackages = pkgs.linuxPackages_7_3;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "26.05"; # Did you read the comment?
}
