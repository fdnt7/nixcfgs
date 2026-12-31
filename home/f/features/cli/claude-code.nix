{ config, ... }:
{
  programs.claude-code = {
    enable = true;
    configDir = "${config.xdg.configHome}/claude";
    # Claude Code saves its own preferences (model, theme) to settings.json,
    # so declared settings are merged into that file instead of owning it.
    mutableSettings = true;
    # No desktop notifications. The default sends them to kitty, also over SSH.
    settings.preferredNotifChannel = "notifications_disabled";
    # Keep sessions for a year. By default, those untouched for 30 days are
    # deleted without notice.
    settings.cleanupPeriodDays = 365;
    # The user-level CLAUDE.md, the same for every user and host.
    context = ./claude-code.md;
  };

  # Its links, such as the one that finishes a login in the browser. The
  # handler is an entry Claude Code writes for itself when it runs.
  xdg.mimeApps.defaultApplications."x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
}
