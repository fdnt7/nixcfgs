{ inputs, ... }:
{
  # LINE has no Linux client; this runs the Windows one under Wine.
  imports = [ inputs.line-desktop-nix.homeModules.default ];
  programs.line-desktop = {
    enable = true;
    # The LY Corporation Common Terms of Use, https://terms.line.me/line_terms
    acceptTerms = true;
    # Spaces Thai evenly, at the cost of a file of LINE's no longer matching its
    # signature.
    patchQt = true;
  };
}
