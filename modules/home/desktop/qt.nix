{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  c = config.lib.stylix.colors;
  argb = hex: "#ff${hex}";

  # QPalette::ColorRole order (0..21, including NoRole at 17 and Accent at 21)
  mkPalette =
    {
      fg,
      highlight,
      highlightedText,
    }:
    lib.concatStringsSep ", " (
      map argb [
        fg # WindowText
        c.base02 # Button
        c.base04 # Light
        c.base03 # Midlight
        c.base01 # Dark
        c.base02 # Mid
        fg # Text
        c.base07 # BrightText
        fg # ButtonText
        c.base01 # Base
        c.base00 # Window
        c.base00 # Shadow
        highlight # Highlight
        highlightedText # HighlightedText
        c.base0D # Link
        c.base0E # LinkVisited
        c.base02 # AlternateBase
        fg # NoRole
        c.base01 # ToolTipBase
        c.base05 # ToolTipText
        c.base04 # PlaceholderText
        highlight # Accent
      ]
    );

  activePalette = mkPalette {
    fg = c.base05;
    highlight = c.base0D;
    highlightedText = c.base00;
  };
  disabledPalette = mkPalette {
    fg = c.base03;
    highlight = c.base02;
    highlightedText = c.base03;
  };

  # qt6ct needs qtbase's plugin dir on the path to find the portal platform theme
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

  # stylix only themes Qt colors via kvantum, so feed qt6ct a palette directly
  qt.qt6ctSettings.Appearance.color_scheme_path = "${config.xdg.configHome}/qt6ct/colors/stylix.conf";
  xdg.configFile."qt6ct/colors/stylix.conf".text = lib.generators.toINI { } {
    ColorScheme = {
      active_colors = activePalette;
      disabled_colors = disabledPalette;
      inactive_colors = activePalette;
    };
  };

  home.sessionVariables.QT_PLUGIN_PATH = lib.mkForce qtPluginPath;
  systemd.user.sessionVariables.QT_PLUGIN_PATH = lib.mkForce qtPluginPath;

  xdg.configFile."kdeglobals".text = lib.generators.toINI { } {
    General.TerminalApplication = "ghostty";
    Icons.Theme = config.stylix.icons.dark;
  };
}
