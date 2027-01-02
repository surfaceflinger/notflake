{
  den.aspects.nat.provides.desktop.homeManager =
    { config, ... }:
    let
      fonts = config.stylix.fonts;
    in
    {
      xdg = {
        autostart.entries = [ "${config.programs.vesktop.package}/share/applications/vesktop.desktop" ];
        mimeApps.defaultApplications."x-scheme-handler/discord" = "vesktop.desktop";
      };

      programs.vesktop = {
        enable = true;
        mutableSettings = true;

        settings = {
          disableMinSize = true;
          disableSmoothScroll = true;
          enableSplashScreen = false;
          hardwareVideoAcceleration = true;
          hardwareVideoEncoding = true;
          minimizeToTray = false;
          nativeTitleBar = true;
          tray = false;
          webRTCIPHandlingPolicy = "default_public_and_private_interfaces";
        };

        vencord = {
          mutableSettings = true;

          settings = {
            autoUpdateNotification = false;
            themeLinks = [
              "https://codeberg.org/AllPurposeMat/Disblock-Origin/raw/branch/master/DisblockOrigin.theme.css"
            ];
          };

          extraQuickCss = ''
            :root {
              --display-gif-button: unset;
              --display-hover-reaction-emoji: none;
              --display-super-reactions: none;
              --display-active-now: none;
              --display-clan-tags: none;
              --bool-show-name-gradients: false;
              --display-server-members-activity: none;
              --display-settings-billing-header: none;
              --display-settings-gift-inventory-tab: none;
              --font-primary: "${fonts.sansSerif.name}" !important;
              --font-display: "${fonts.sansSerif.name}" !important;
              --font-headline: "${fonts.sansSerif.name}" !important;
              --font-code: "${fonts.monospace.name}" !important;
            }
          '';
        };
      };
    };
}
