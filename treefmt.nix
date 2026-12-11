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
    # The README's footnote, which mdformat would escape without it
    mdformat.plugins = ps: [ ps.mdformat-footnote ];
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
