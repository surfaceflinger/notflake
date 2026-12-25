{
  den.aspects.nat.desktop.homeManager =
    { pkgs, ... }:
    let
      schizofoxDesktop = pkgs.makeDesktopItem {
        name = "schizofox";
        desktopName = "Schizofox";
        exec = "schizofox";
      };
    in
    {
      stylix.base16Scheme = ./pink-dark.yaml;

      programs.k9s.enable = true;
      services.podman.enable = true;

      xdg.autostart.entries = [ "${schizofoxDesktop}/share/applications/${schizofoxDesktop.name}" ];
    };
}
