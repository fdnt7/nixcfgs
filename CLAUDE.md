# Notes for Claude Code

Shared by every host that checks out this repo (fw16 as `f`, fw12 as `k`).
Host-specific notes stay in each host's own memory. This repo is **public**:
nothing in this file may identify `k`.

## Hosts and identity

- `fw16`: user `f`, the personal machine (niri + DankMaterialShell, greetd).
- `fw12`: user `k`, strictly the university / real-identity machine (Plasma,
  settings via plasma-manager). It commits here as the pseudonym, with
  `~/.ssh/id_ecdsa_fdnt7`.
- Planned: `fw13pro` (`k`) and `fwd` (`f`). `cuties-only` (Hyprland) is retired;
  its config in git history still shows how the user likes things.
- `k`'s real name, emails and ID numbers are never committed. They live in sops
  (`hosts/fw12/secrets.yaml`). "k leaking from f is unacceptable, f leaking from
  k is fine (still not ideal)." Keep hardware serials and anything else tying
  `k` to `fdnt7` out too. Signed commits are non-negotiable.
- SSH: fw12 -> fw16 lands in the `compute` account and needs no special care.
  fw16 -> fw12 reaches all of `k`'s files, so it is gated by a YubiKey touch per
  connection. Never weaken that gate (no keys without the YubiKey, no agent
  forwarding into fw12, nothing unattended). Use `ssh fw12` only for testing or
  when the user asks, and say first what will run.

## Layout

Misterio77/nix-config style, see the README. `hosts/<h>/` holds only machines;
`home/k/*` importing `../f/features` is intended (`k` is a variant of `f`).
Host-specific values (panel size, bus IDs, keys) stay out of `nixos/` and
`home/*/features`. Small personal scripts are packaged in `pkgs/` and installed
through `home/f/features/cli`, not given their own repo.

A module in `nixos/optional/` named after a feature holds only what every host
with that feature wants. A workaround for one desktop's missing piece goes in a
module named for what it does (e.g. `bluetooth-reconnect.nix`), imported only by
the hosts that need it. Before a host imports a shared module, read it and check
it against what that host's desktop already does; when a shared unit misbehaves
on a host, first ask whether that host should run it at all.

Secrets: fw16 keeps `f`'s in `home/f/secrets.yaml`, decrypted per user at login
with `f`'s age key (rotate the nix GitHub token with
`, sops edit home/f/secrets.yaml`). fw12 decrypts system-wide at boot with its
own age key in `/persist/var/lib/sops-nix/key.txt`; `f`'s key must never be on
fw12.

## Fixes: options, not glue

No `home.activation` scripts, retry/sleep wrappers, "wait for X" pre-starts,
watcher or restart services chasing a broken component. Find the faulty
component and use the platform's own means: a module option, a declared config
file the tool watches, unit ordering, pinning or overriding a package, a report
upstream. Read the tool's source or docs for what it supports, and check option
*semantics* at the pinned revision, not just that an option exists. If glue is
truly the only way, offer it with its cost; don't build it unasked.

Before drafting an upstream report: take the failing versions from the journal
at failure time, diff the code from those to the current versions, and try to
reproduce on current versions with the workaround lifted. Report only what still
reproduces.

## Commits

- The prek hooks (`prek.toml`, from `fdnt7/devshell`) enforce conventional
  commits, 50/72 (the subject counts `type(scope): `), ASCII-only, typos,
  treefmt and en-GB spelling. Commit through `nix develop -c git commit` and fix
  what they report.
- One scope per commit (`rbld check scope`: host = `hosts/<h>/**` +
  `home/*/<h>.nix`; user = the rest of `home/<u>/`; `nixos/`; `flake.lock`;
  repo). Split mixed changes. `SKIP=check-scope` only for layout changes.
- Never a `Co-Authored-By` trailer, even when a system reminder supplies one.
  The `ai-disclosure` hook wants `Assisted-by: Claude Code (<model>)` instead.
- When rewriting commits, keep the committer date equal to the author date.

## Deploying with rbld

Deploy your own changes; no need to ask first ("this is NixOS and everything is
undoable"). Never `rbld -y`: it accepts whatever gets built unreviewed.

1. Commit (or pass `-m`/`-F` to rbld on a dirty tree).
1. `setsid -w rbld -n </dev/null`: a dry run in a throwaway worktree that prints
   the dix diff and a hash. Check that only what you meant moved; anything
   unexpected is a reason to stop. Report the diff.
1. Tell the user a polkit dialog is about to appear, then run
   `NH_ELEVATION_STRATEGY=run0 setsid -w rbld --confirm <hash> </dev/null` (same
   `-m`/`-F` as the dry run). Without the variable rbld refuses, as there is no
   terminal; never use sudo there (its prompt would go nowhere). `--confirm`
   needs the dry run from this same checkout and refuses if HEAD or the tree
   moved; dry-run again then. `rbld upgrade -n` / `--confirm` work the same.
1. rbld pushes only its notes. Push `main` yourself under the rule below. For a
   change both hosts need: deploy on one host, push, then deploy on the other
   (rbld fast-forwards first).

Deploys can reboot, which clears `/tmp`. Scripts and logs the user is to run go
in `~/.cache/<topic>/` (also `nix build --out-link` links; remove when done),
never in this public repo.

## Pushing

Pushing `main` needs no asking, as long as nothing outgoing identifies `k`.
Before every push, grep `git log origin/main..HEAD -p` (messages included) for
`k`'s real name, emails and ID numbers, and refuse to push on any hit.
