{ inputs, pkgs, ... }: {
  imports = [ inputs.stylix.result.homeModules.stylix ];

  stylix = {
    enable = true;
    autoEnable = true;

    overlays.enable = false;

    targets.gnome.enable = false;
    targets.mangohud.enable = false;
    targets.wpaperd.enable = false;

    polarity = "dark";

    icons = {
      enable = true;
      dark = "oxygen";
      package = pkgs.kdePackages.oxygen-icons;
    };

    base16Scheme = ./moss-grey.yaml;

    cursor = {
      name = "shiina-mayuri-cursor";
      package = pkgs.shiina-mayuri-cursor;
      size = 32;
    };

    fonts = {
      monospace = {
        name = "Fairfax HD";
        package = pkgs.fairfax-hd;
      };
      sansSerif = {
        name = "IBM Plex Sans";
        package = pkgs.ibm-plex;
      };
      serif = {
        name = "Constructium";
        package = pkgs.constructium;
      };
      sizes.terminal = 11;
    };
  };
}
