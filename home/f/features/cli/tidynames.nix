{ inputs, pkgs, ... }:
{
  # Kept here rather than in a repository of its own: one script with no
  # build, so a change to it is a rebuild, not a lock update. Other programs
  # name files the same way through `tidynames -s`.
  home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.tidynames ];
}
