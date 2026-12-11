# nixcfgs

[![Built with Nix](https://img.shields.io/static/v1?logo=nixos&logoColor=white&label=&message=Built%20with%20Nix&color=41439a)](https://builtwithnix.org)
![License](https://img.shields.io/github/license/fdnt7/nixcfgs)
[![AI:W WRITE](https://img.shields.io/badge/AI-WRITE-grey?style=flat&logoSize=auto&labelColor=13171f)](https://0rwx.com)[^ai]

My NixOS configurations.

This repository holds the NixOS configurations for my hosts in a single
monorepo. Currently those are `fw16` and `fw12`; the earlier `cuties-only` is
retired and remains in the git history, and `fw12` was `lavender-pilled`.

## Structure

- [`nixos/global`](./nixos/global) - NixOS configuration shared by every host
- [`nixos/optional`](./nixos/optional) - opt-in features, one per file, imported
  by the hosts that want them
- [`nixos/users`](./nixos/users) - user accounts
- [`hosts/<name>`](./hosts) - a host, and nothing but hosts: its hardware, its
  list of imports, and whatever is specific to it
  - `fw16` - Framework Laptop 16, used by `f`, on niri with DankMaterialShell
  - `fw12` - Framework Laptop 12, used by `k`, on Plasma
- [`home/<user>`](./home) - Home Manager configuration: `global` for every host,
  `features` to opt into, and one `<host>.nix` listing what that host gets
- [`modules`](./modules) - reusable NixOS and Home Manager modules exported by
  the flake
- [`pkgs`](./pkgs) - packages of my own, exported by the flake
- [`overlays`](./overlays) - overlays exported by the flake, adding `pkgs` to
  nixpkgs

State that must survive a reboot is declared next to the feature that creates
it, through `environment.persistence`.

## Features

- Extensive utilisation of [Nix flakes](https://wiki.nixos.org/wiki/Flakes)
- Modular home configuration file management with
  [`home-manager`](https://github.com/nix-community/home-manager)
- Full disk encryption: one LUKS volume, via
  [`cryptsetup`](https://gitlab.com/cryptsetup/cryptsetup), holding
  [`Btrfs`](https://docs.kernel.org/filesystems/btrfs.html) subvolumes
- The whole disk declared with [`disko`](https://github.com/nix-community/disko)
  (`fw12`)
- Opt-in root persistence with
  [`impermanence`](https://github.com/nix-community/impermanence) where the root
  subvolume is cleared on every boot
- Secure Boot with my own keys, through
  [`lanzaboote`](https://github.com/nix-community/lanzaboote)
- Disk unlock by the TPM, bound to the Secure Boot state and a PIN, falling back
  to the passphrase
- Hibernation to a swap file inside the encrypted volume
- Declarative encrypted secrets management with
  [`sops-nix`](https://github.com/Mic92/sops-nix)
- The hosts on a [Tailscale](https://tailscale.com) tailnet of their own,
  alongside Mullvad VPN
- Hopefully a best practice compliant configuration structure with idiomatic nix
  usage as a language.

## Prerequisites

Before installation, this file must be present:

- `/persist/secrets/<user>.passwd` - the user's password hash, from
  `mkpasswd -m yescrypt`. Users are immutable, so without it nobody can log in.

And for the secrets to decrypt:

- `fw16`: `f`'s age key at `~/.config/sops/age/keys.txt`, which decrypts
  [`home/f/secrets.yaml`](./home/f/secrets.yaml) at login.
- `fw12`: the host's own age key at `/persist/var/lib/sops-nix/key.txt`.
  sops-nix creates it on the first activation; its recipient (`age-keygen -y` on
  the key) then goes into [`.sops.yaml`](./.sops.yaml), and
  [`hosts/fw12/secrets.yaml`](./hosts/fw12/secrets.yaml) is re-encrypted with
  `sops updatekeys` from a host that can already decrypt it.

## Installation

The first install boots with plain systemd-boot: Secure Boot and the TPM come
after, since both need the installed system. In the host's imports, put
`nixos/optional/systemd-boot.nix` in place of `nixos/optional/secure-boot.nix`
for now.

From the NixOS installer, in a clone of this repository (`fw12`, whose disk
disko declares):

```sh
# The LUKS passphrase, read once when the volume is created.
echo -n '<passphrase>' > /tmp/disk.key
sudo nix run github:nix-community/disko/latest -- \
  --mode destroy,format,mount --flake .#fw12

# The mounts come from disko, so leave them out.
sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
  > hosts/fw12/hardware-configuration.nix
git add hosts/fw12/hardware-configuration.nix

sudo mkdir -p /mnt/persist/secrets
mkpasswd -m yescrypt | sudo tee /mnt/persist/secrets/k.passwd > /dev/null

sudo nixos-install --flake .#fw12 --no-root-passwd
```

Then, on the installed system:

1. Secure Boot. Create the keys with `sudo sbctl create-keys`, swap
   `secure-boot.nix` back into the imports and rebuild, and check that
   `sudo sbctl verify` reports everything signed. Put the firmware into Setup
   Mode, run `sudo sbctl enroll-keys --microsoft`, and turn Secure Boot on.
1. TPM unlock. Enrol the slot with `systemd-cryptenroll` as in the host's
   `tpm-unlock.nix`. Enrol it again whenever the Secure Boot state changes, such
   as after a dbx update.
1. Hibernation. Read the swap file's offset with
   `btrfs inspect-internal map-swapfile -r /swap/swapfile` into the host's
   `hibernation.nix`.
1. The secrets, as in [Prerequisites](#prerequisites).

## Development

`direnv allow` (or `nix develop`) enters the dev shell from
[fdnt7/devshell](https://github.com/fdnt7/devshell), shared with my other
projects, and installs its git hooks with [prek](https://github.com/j178/prek).
`nix fmt` formats everything with treefmt. The hooks check formatting, spelling
and ASCII-only text, and commit messages: Conventional Commits, one scope per
commit, a length limit and an AI-use disclosure.

## Attributions

- [@Misterio77](https://github.com/Misterio77)'s
  [starter config template](https://github.com/Misterio77/nix-starter-configs)
  (standard version) and
  [personal configurations](https://github.com/Misterio77/nix-config/), which
  heavily inspired the structure of my own configuration.
- [@NotAShelf](https://github.com/notashelf)'s guide on
  [Full Disk Encryption and Impermanence on NixOS](https://notashelf.dev/posts/impermanence).

[^ai]: Commits disclose AI use from
    [`e519a91`](https://github.com/fdnt7/nixcfgs/commit/e519a91) on, by
    [ai-disclosure](https://github.com/fdnt7/devshell#ai-disclosure); earlier
    ones don't say.
