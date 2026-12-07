{ bash, runCommandLocal }:
# The script as it is, its shebang pinned to this bash; mv and the rest of
# coreutils are the system's.
runCommandLocal "tidynames"
  {
    buildInputs = [ bash ];
    meta.mainProgram = "tidynames";
  }
  ''
    install -Dm755 ${./tidynames} $out/bin/tidynames
    patchShebangs $out/bin
  ''
