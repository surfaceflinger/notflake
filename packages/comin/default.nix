{ inputs, pkgs }:
inputs.comin.packages.${pkgs.stdenv.hostPlatform.system}.comin.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./tack-support.patch ];
})
