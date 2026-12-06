_: {
  home.sessionVariables = {
    GTK_USE_PORTAL = "1"; # the kde backend serves the file dialog and its places
  };

  stylix.targets.gtk.extraCss = "window, window.background, window.csd { border-radius: 0; }";
}
