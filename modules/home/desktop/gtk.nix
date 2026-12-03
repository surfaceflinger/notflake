{ ... }: {
  imports = [ ./dconf.nix ];

  # gtk apps (electron included) use the portal, so the kde backend serves the
  # file dialog and its dolphin places
  home.sessionVariables.GTK_USE_PORTAL = "1";

  stylix.targets.gtk.extraCss = "window, window.background, window.csd { border-radius: 0; }";
}
