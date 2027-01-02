{ self, ... }: {
  den.aspects.nat.provides.desktop.homeManager =
    { config, pkgs, ... }:
    let
      colors = config.lib.stylix.colors;
      localPkgs = self.packages.${pkgs.stdenv.hostPlatform.system};
      desktop = "org.telegram.desktop.desktop";
    in
    {
      home.packages = [ localPkgs.telegram-desktop-hardened ];

      xdg = {
        autostart.entries = [ "${localPkgs.telegram-desktop-hardened}/share/applications/${desktop}" ];
        dataFile."telegram-themes/${colors.scheme-slug}.tdesktop-theme".source =
          localPkgs.telegram-theme.override
            { inherit colors; };
        mimeApps.defaultApplications."x-scheme-handler/tg" = desktop;
      };
    };
}
