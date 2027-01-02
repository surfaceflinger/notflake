{
  den.aspects.desktop.homeManager = {
    home.sessionVariables = {
      GTK_USE_PORTAL = "1"; # use the portal file dialog
    };

    stylix.targets.gtk.extraCss = ''
      window, window.background, window.csd { border-radius: 0; }
      headerbar { min-height: 33px; }
      headerbar > windowhandle > box { padding-left: 5px; padding-right: 5px; }
      button:not(.circular):not(.pill):not(.titlebutton) {
        min-height: 22px;
        padding: 2px 7px;
        border-radius: 2px;
      }
      spinbutton, entry {
        min-height: 24px;
        padding-left: 6px;
        padding-right: 6px;
        border-radius: 2px;
      }
      menubar > item { padding: 2px 6px; }
      notebook > header > tabs > tab {
        min-height: 22px;
        padding: 1px 8px;
        border-radius: 2px;
      }
      popover > contents, menu, dialog, .card { border-radius: 2px; }
      windowcontrols > button { border-radius: 2px; }
      listview > row, list > row { min-height: 28px; }
    '';
  };
}
