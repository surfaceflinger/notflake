{ den, inputs, ... }: {
  imports = [ inputs.den.flakeOutputs.packages ];

  den.aspects.packages.packages =
    { pkgs, ... }:
    let
      overlaid = import inputs.nixpkgs {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
        overlays = [ (import ../overlay.nix) ];
      };
    in
    (import ../overlay.nix) overlaid overlaid;

  den.schema.flake-system.includes = [ den.aspects.packages ];
}
