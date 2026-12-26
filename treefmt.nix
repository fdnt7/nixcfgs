# What this repository adds to the formatting devshell gives every project
# (mdformat, nixfmt, shfmt for .envrc, taplo).
{
  settings.excludes = [
    # No formatter reads ssh's allowed signers format
    "home/f/global/allowed-signers"
    # No formatter reads kitty's config format
    "home/k/features/desktop/kitty-breeze-light.conf"
    # Laid out by hand: kdlfmt drops the blank lines and one-line blocks
    "*.kdl"
    # Written by sops, which would fight a formatter over the layout
    "hosts/*/secrets.yaml"
    "home/*/secrets.yaml"
  ];

  programs = {
    # The README's footnote, which mdformat would escape without it. The package
    # comes from the nixpkgs PR that builds it with flit 3, as nixpkgs' flit 4
    # cannot. Once that is in flake.lock, use `ps.mdformat-footnote` again.
    # Refs: https://github.com/NixOS/nixpkgs/pull/607625
    mdformat.plugins = ps: [
      (ps.callPackage (builtins.fetchurl {
        url = "https://raw.githubusercontent.com/NixOS/nixpkgs/a86ebbbfd11f1bdf5555bec173f8181dd54dc603/pkgs/development/python-modules/mdformat-footnote/default.nix";
        sha256 = "sha256-8vsbmKMw4Fg4Douxoqni5yHn+nMx6eOuq/b/+e002j0=";
      }) { })
    ];
    oxfmt = {
      enable = true;
      includes = [ "*.jsonc" ];
    };
    # A bash script without the .sh it would be matched by
    shfmt.includes = [ "pkgs/tidynames/tidynames" ];
    stylua.enable = true;
    yamlfmt.enable = true;
  };
}
