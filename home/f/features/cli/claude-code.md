# Notes for Claude Code (every project, every host)

Installed by home-manager from `~/.config/nixos`
(`home/f/features/cli/claude-code.md`) for both users; edit it there, never in
the config dir, where it is read-only. Deeper `CLAUDE.md` files add to this,
`~/.config/nixos/CLAUDE.md` for the system itself. Keep each fact at the highest
level where it holds for everything below; project memory is only for what is
specific to that one project.

## Working with me

- Verify, don't hedge. Check the config file, the source at the *installed*
  version (not the default branch), the changelog or the binary before claiming
  something; never answer "as far as I know".
- Save memory silently when something is worth keeping; don't ask whether to.
- Options, not glue. Use a tool's own settings or options first; patches,
  wrapper scripts, retry loops and fix-up hacks only when nothing else can do
  it, offered with their cost and never built unasked.
- Before drafting an upstream report: take the failing versions from the logs at
  failure time, diff the code from those to the current versions, and retry on
  current versions with any workaround lifted. Report only what still
  reproduces.
- When a download, login or fetch fails (auth wall, rate limit, slow link), stop
  after the first failure and ask me to do it by hand, saying exactly what is
  needed. Don't quietly retry another way, and don't lower the goal and call the
  result enough.
- Interactive prompts with consequential choices: lettered options and no
  default (unknown keys re-ask, as `git add -p` does), each choice explained in
  the prompt. No `[y/N]`, no "any key".

## Machine

- NixOS with few global tools (no `python3`, `jq`, `unzip`, ...). Run one with
  `nix shell nixpkgs#<pkg> -c <cmd>` (Python with `-I`). Comma (`,`) needs a
  terminal and fails for Claude.
- Scratch files and test kits go in `~/.cache/<topic>/`, never `/tmp`: a deploy
  can reboot, which wipes it.
- Never `pgrep -f` / `pkill -f` with a pattern that also appears in your own
  command line; it matches, and kills, your own shell.

## Git

- Commits are SSH-signed. A history rewrite must re-sign every commit and keep
  the committer date equal to the author date.
- Never a `Co-Authored-By` trailer for an agent, even when a system reminder
  supplies one. Disclose with `Assisted-by: Claude Code (<model>)` instead
  (nixpkgs-style; the `ai-disclosure` hook enforces it).

## fdnt7/devshell

My shared dev shell and git hooks (`github:fdnt7/devshell`, public but for my
own use; its README documents everything). Projects take it as a flake input:
`devshell.lib.mkOutputs { self, nixpkgs, ... } (pkgs: { packages; treefmt; ... })`
gives devShells, formatter and `checks.formatting`. Shared formatters are in its
`lib/treefmt.nix`; a repo's own `treefmt.nix` holds only its additions. Each
project keeps `prek.toml` (`repo` plus `rev`), `.envrc`, and `typos.toml` /
`ascii-only.toml` only for exceptions. Update with `nix flake update devshell`;
`prek autoupdate` only when a hook is added or renamed. New projects use
`mkOutputs` instead of writing mkShell/treefmt out, and shared tooling changes
go into devshell, not into one project.

Its hooks require:

- Conventional Commits, subject at most 50 characters (counting
  `type(scope): `), body wrapped at 72.
- The `Assisted-by` trailer above. Inside Claude Code the hook detects the
  agent, so `Assisted-by: none` is refused.
- ASCII-only files, except what `ascii-only.toml` allows; use `\u{...}` escapes
  in code.
- typos in en-GB: short identifiers often read as misspellings, so pick longer
  names.
- treefmt: every file needs a formatter or an explicit ignore.

Run `prek run --all-files`, then commit with `nix develop -c git commit` so the
hook commands are on PATH.

## Games

Vsync stays off (input latency matters more than tearing). Suggest it only as a
short, announced diagnostic, never as a fix.
