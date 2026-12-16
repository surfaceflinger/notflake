{ pkgs, ... }: {
  # qt.enable would install qt5ct and Qt5 plugin paths; only Qt6 is needed
  environment.systemPackages = [ pkgs.qt6Packages.qt6ct ];

  environment.variables.QT_QPA_PLATFORMTHEME = "qt5ct";

  environment.profileRelativeSessionVariables = {
    QT_PLUGIN_PATH = [ "/${pkgs.qt6.qtbase.qtPluginPrefix}" ];
    QML2_IMPORT_PATH = [ "/${pkgs.qt6.qtbase.qtQmlPrefix}" ];
  };

  # qt6ct's xdg dialog theme blocks on host portal calls at startup; skip it
  # where QT_NO_XDG_DESKTOP_PORTAL is set, as in the kde portal backend
  nixpkgs.overlays = [
    (_final: prev: {
      qt6Packages = prev.qt6Packages.overrideScope (
        _final: prev: {
          qt6ct = prev.qt6ct.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [ ./qt6ct-no-xdg-dialogs.patch ];
          });
        }
      );
    })
  ];
}
