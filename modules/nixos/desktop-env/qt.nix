{ pkgs, ... }: {
  # qt.enable would install qt5ct and Qt5 plugin paths; only Qt6 is needed
  environment.systemPackages = [ pkgs.qt6Packages.qt6ct ];

  environment.variables.QT_QPA_PLATFORMTHEME = "qt5ct";

  environment.profileRelativeSessionVariables = {
    QT_PLUGIN_PATH = [ "/${pkgs.qt6.qtbase.qtPluginPrefix}" ];
    QML2_IMPORT_PATH = [ "/${pkgs.qt6.qtbase.qtQmlPrefix}" ];
  };
}
