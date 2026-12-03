{ ... }: {
  imports = [ ./dconf.nix ];

  # gtk4 asks the settings portal for fonts, but luminous only exposes the
  # appearance keys; read the stylix values from settings.ini instead
  home.sessionVariables = {
    GDK_DEBUG = "default-settings";
    GTK_USE_PORTAL = "1"; # the kde backend serves the file dialog and its places
  };
  systemd.user.sessionVariables.GDK_DEBUG = "default-settings";

  stylix.targets.gtk.extraCss = "window, window.background, window.csd { border-radius: 0; }";
}
