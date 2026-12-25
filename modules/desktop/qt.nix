{ inputs, ... }: {
  den.aspects.desktop = {
    nixos = { pkgs, ... }: {
      # qt.enable would install qt5ct and Qt5 plugin paths; only Qt6 is needed
      environment.systemPackages = [ pkgs.qt6Packages.qt6ct ];
      environment.pathsToLink = [ "/share/color-schemes" ];

      environment.variables.QT_QPA_PLATFORMTHEME = "qt5ct";
      environment.sessionVariables.QT_NO_SYNTHESIZED_BOLD = 1;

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
    };

    homeManager =
      { config, lib, ... }:
      let
        c = config.lib.stylix.colors;
        argb = hex: "#ff${hex}";

        # QPalette::ColorRole order (0..21, including NoRole at 17 and Accent at 21)
        # phantom derives borders and bevels from Window and expects Base < Window < Button
        mkPalette =
          {
            fg,
            button ? c.base02,
            highlight,
            highlightedText,
          }:
          lib.concatStringsSep ", " (
            map argb [
              fg # WindowText
              button # Button
              c.base04 # Light
              c.base03 # Midlight
              c.base00 # Dark
              c.base02 # Mid
              fg # Text
              c.base07 # BrightText
              fg # ButtonText
              c.base00 # Base
              c.base01 # Window
              c.base00 # Shadow
              highlight # Highlight
              highlightedText # HighlightedText
              c.base0D # Link
              c.base0E # LinkVisited
              c.base01 # AlternateBase
              fg # NoRole
              c.base02 # ToolTipBase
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
        inactivePalette = mkPalette {
          fg = c.base05;
          highlight = c.base02;
          highlightedText = c.base05;
        };
        disabledPalette = mkPalette {
          fg = c.base03;
          button = c.base01;
          highlight = c.base02;
          highlightedText = c.base04;
        };
      in
      {
        imports = [ inputs.phantomstyle.homeModules.default ];

        qt.enableQt5 = false;

        # qt6ct keeps the palette and fonts; only dialogs go through the portal
        stylix.targets.qt.standardDialogs = "xdgdesktopportal";

        # stylix only themes Qt colors via kvantum, so feed qt6ct a palette directly
        qt.qt6ctSettings.Appearance.color_scheme_path = "${config.xdg.configHome}/qt6ct/colors/stylix.conf";
        xdg.configFile."qt6ct/colors/stylix.conf".text = lib.generators.toINI { } {
          ColorScheme = {
            active_colors = activePalette;
            disabled_colors = disabledPalette;
            inactive_colors = inactivePalette;
          };
        };

        xdg.configFile."kdeglobals".text = lib.generators.toINI { } {
          General.TerminalApplication = "ghostty";
          Icons.Theme = config.stylix.icons.dark;
        };
      };
  };
}
