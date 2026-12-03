{ config, pkgs, ... }:
let
  colors = config.lib.stylix.colors;
in
{
  home.packages = [ pkgs.telegram-desktop-hardened ];

  xdg.dataFile."telegram-themes/${colors.scheme-slug}.tdesktop-theme".source =
    pkgs.telegram-theme.override
      { inherit colors; };
}
