{ config, pkgs, ... }: {
  home.packages = [ (pkgs.notepad-next-colors.override { colors = config.lib.stylix.colors; }) ];
}
