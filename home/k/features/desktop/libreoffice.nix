{ pkgs, ... }:
{
  # Opens the .docx and .xlsx files courses hand out. The Qt 6 build, so it
  # takes Plasma's theme and file pickers. There is no module.
  home.packages = [ pkgs.libreoffice-qt6-fresh ];
}
