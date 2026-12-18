{ self, ... }: {
  den.aspects.desktop.homeManager =
    { config, pkgs, ... }:
    let
      colors = config.lib.stylix.colors;
      localPkgs = self.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      home.packages = [ localPkgs.telegram-desktop-hardened ];

      xdg.dataFile."telegram-themes/${colors.scheme-slug}.tdesktop-theme".source =
        localPkgs.telegram-theme.override
          { inherit colors; };
    };
}
