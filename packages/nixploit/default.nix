{ inputs, stdenv }:
inputs.nixploit.packages.${stdenv.hostPlatform.system}.default.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./patches-text-values.patch ];
})
