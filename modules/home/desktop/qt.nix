{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # qt6ct only finds the portal platform theme if qtbase's plugin dir is on
  # the path; the Home Manager profile alone is not enough
  qtPluginPath = lib.concatStringsSep ":" [
    "${config.home.profileDirectory}/${pkgs.qt6.qtbase.qtPluginPrefix}"
    "${pkgs.qt6.qtbase}/${pkgs.qt6.qtbase.qtPluginPrefix}"
  ];
in
{
  imports = [ inputs.phantomstyle.result.homeModules.default ];

  qt.enableQt5 = false;

  # qt6ct keeps the palette and fonts; only dialogs go through the portal
  stylix.targets.qt.standardDialogs = "xdgdesktopportal";

  home.sessionVariables.QT_PLUGIN_PATH = lib.mkForce qtPluginPath;
  systemd.user.sessionVariables.QT_PLUGIN_PATH = lib.mkForce qtPluginPath;

  xdg.configFile."kdeglobals".text = lib.generators.toINI { } {
    General.TerminalApplication = "ghostty";
    #UiSettings.ColorScheme = config.lib.stylix.colors.scheme;
    Icons.Theme = config.stylix.icons.dark;
  };
}
