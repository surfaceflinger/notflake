{ pkgs, ... }: {
  xdg.portal.extraPortals = with pkgs; [
    xdg-desktop-portal-luminous
    kdePackages.xdg-desktop-portal-kde
  ];

  xdg.portal.config.niri = {
    default = [
      "luminous"
      "kde"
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
}
