{ pkgs, ... }:
{
  # AI image upscaler, run locally on the GPU through Vulkan with the
  # Real-ESRGAN family of models. There is no module for it.
  home.packages = [ pkgs.upscayl ];
}
