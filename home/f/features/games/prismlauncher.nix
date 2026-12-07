{
  programs.prismlauncher = {
    enable = true;
    # Fabric's mod-conflict window is a separate Swing JVM that writes
    # ~/.java/ each time; the same report is in Prism's log pane.
    settings.JvmArgs = "-Dfabric.noGui=true";
  };
}
