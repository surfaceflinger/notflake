{ inputs, stdenv }:
inputs.ethereum-nix.packages.${stdenv.hostPlatform.system}.erigon.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./dual-stack.patch ];
})
