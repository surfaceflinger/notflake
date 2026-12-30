{ inputs, self, ... }: {
  den.aspects.desktop.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.stylix.homeModules.stylix ];

      stylix = {
        enable = true;
        autoEnable = true;

        overlays.enable = false;

        targets = {
          gnome.enable = false;
          mangohud.enable = false;
          river-classic.enable = false;
          wpaperd.enable = false;
        };

        polarity = "dark";

        icons = {
          enable = true;
          dark = "Kaze-dark";
          light = "Kaze-light";
          package = self.packages.${pkgs.stdenv.hostPlatform.system}.kaze-icons.override {
            colors = config.lib.stylix.colors;
          };
        };

        base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/default-dark.yaml";

        cursor = {
          name = "shiina-mayuri-cursor";
          package = self.packages.${pkgs.stdenv.hostPlatform.system}.shiina-mayuri-cursor;
          size = 32;
        };

        fonts = {
          monospace = {
            name = "Cascadia Mono PL";
            package = pkgs.cascadia-code;
          };
          sansSerif = {
            name = "Atkinson Hyperlegible Next";
            package = pkgs.atkinson-hyperlegible-next;
          };
          serif = {
            name = "Lora";
            package = pkgs.lora;
          };
          sizes.applications = 12;
          sizes.terminal = 11;
        };
      };
    };
}
