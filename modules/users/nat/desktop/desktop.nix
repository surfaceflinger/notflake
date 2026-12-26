{ inputs, ... }: {
  den.aspects.nat.desktop.homeManager =
    { pkgs, ... }:
    let
      schizofox = inputs.schizofox.packages.${pkgs.stdenv.hostPlatform.system}.schizofox-wrapped;
    in
    {
      stylix.base16Scheme = ./pink-dark.yaml;

      programs.k9s.enable = true;
      services.podman.enable = true;

      xdg.autostart.entries = [ "${schizofox}/share/applications/Schizofox.desktop" ];
    };
}
