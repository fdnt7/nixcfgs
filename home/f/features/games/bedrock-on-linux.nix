{ inputs, pkgs, ... }:
{
  # Minecraft: Bedrock Edition, the Windows build under a patched Proton.
  # The launcher fetches the game and its Wine engine itself, into
  # ~/.local/share/bedrock-on-linux.
  home.packages = [
    inputs.bedrock-on-linux.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
