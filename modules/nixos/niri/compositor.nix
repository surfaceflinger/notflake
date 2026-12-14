{ inputs, pkgs, ... }:
let
  niriPkg = inputs.niri.packages.${pkgs.stdenv.hostPlatform.system}.niri;
in
{
  environment.systemPackages = [ niriPkg ];

  services.displayManager = {
    sessionPackages = [ niriPkg ];
    defaultSession = "niri";
  };
}
