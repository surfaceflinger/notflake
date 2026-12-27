{
  den.aspects.niri = {
    nixos = { pkgs, ... }: {
      xdg.portal.extraPortals = with pkgs; [
        xdg-desktop-portal-luminous
        lxqt.xdg-desktop-portal-lxqt
      ];

      # the lxqt portal hardcodes the lxqt platform theme; use the session's
      # qt6ct and skip its portal dialog theme so startup does not recurse
      systemd.user.services.xdg-desktop-portal-lxqt = {
        overrideStrategy = "asDropin";
        environment = {
          QT_QPA_PLATFORMTHEME = "qt5ct";
          QT_NO_XDG_DESKTOP_PORTAL = "1";
        };
      };

      xdg.portal.config.niri = {
        default = [
          "luminous"
          "lxqt"
        ];
        "org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];

        # these advertise the interface but need kwin or powerdevil, and a
        # backend that accepts the call and never answers hangs the app
        "org.freedesktop.impl.portal.GlobalShortcuts" = [ "none" ];
        "org.freedesktop.impl.portal.Inhibit" = [ "none" ];
        "org.freedesktop.impl.portal.InputCapture" = [ "none" ];
        "org.freedesktop.impl.portal.RemoteDesktop" = [ "none" ];
        "org.freedesktop.impl.portal.Wallpaper" = [ "none" ];
      };
    };

    homeManager = { config, ... }: {
      xdg.configFile."xdg-desktop-portal-luminous/config.toml".text = ''
        color_scheme = "${config.stylix.polarity}"
        accent_color = "${config.lib.stylix.colors.withHashtag.base0D}"
        contrast = "default"
        reduced_motion = "default"
        screenshot_permission_check = true
        remote_permission_check = true
        background_permission_default = "ask"
        usb_permission_check = true
      '';
    };
  };
}
