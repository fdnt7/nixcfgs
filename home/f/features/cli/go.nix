{ config, ... }:
{
  # No Go toolchain is installed for its own sake: each project's dev shell
  # brings its own, and its go keeps the module cache in ~/go unless told
  # otherwise. go reads this from its own env file, so the setting reaches it
  # however it is started.
  programs.go = {
    enable = true;
    package = null;
    env.GOPATH = "${config.xdg.dataHome}/go";
  };
}
