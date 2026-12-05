_: {
  # luminous doesn't expose font keys over the portal, so fall back to settings.ini
  home.sessionVariables = {
    GDK_DEBUG = "default-settings";
    GTK_USE_PORTAL = "1"; # the kde backend serves the file dialog and its places
  };
  systemd.user.sessionVariables.GDK_DEBUG = "default-settings";

  stylix.targets.gtk.extraCss = "window, window.background, window.csd { border-radius: 0; }";
}
