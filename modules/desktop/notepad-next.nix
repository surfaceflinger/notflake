{ self, ... }: {
  den.aspects.desktop.homeManager = { config, pkgs, ... }: {
    home.packages = [
      (self.packages.${pkgs.stdenv.hostPlatform.system}.notepad-next-colors.override {
        colors = config.lib.stylix.colors;
      })
    ];
  };
}
