{
  den.aspects.nat.provides.desktop.homeManager =
    { config, lib, ... }:
    let
      # schizofox does not expose finalPackage; reuse the configured package from home.packages
      schizofox = lib.findFirst (
        p: (p.pname or "") == "firefox-esr"
      ) (throw "schizofox package missing from home.packages") config.home.packages;
    in
    {
      stylix.base16Scheme = ./pink-dark.yaml;

      programs.k9s.enable = true;
      services.podman.enable = true;

      xdg.autostart.entries = [ "${schizofox}/share/applications/Schizofox.desktop" ];
    };
}
