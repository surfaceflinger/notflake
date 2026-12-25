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
      programs.k9s.enable = true;
      services.podman.enable = true;

      xdg.autostart.entries = [ "${schizofoxDesktop}/share/applications/${schizofoxDesktop.name}" ];
    };
}
