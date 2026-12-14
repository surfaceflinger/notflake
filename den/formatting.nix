{
  config,
  den,
  inputs,
  lib,
  ...
}:
let
  treefmtFor =
    system:
    let
      pkgs = import inputs.nixpkgs { inherit system; };
      treefmt = inputs.treefmt-nix.lib.evalModule pkgs ../treefmt.nix;
    in
    {
      wrapper = treefmt.config.build.wrapper;
      check = treefmt.config.build.check (
        builtins.path {
          path = ../.;
          filter = path: _: builtins.baseNameOf path != ".git";
        }
      );
    };
  systems = config.den.systems;
in
{
  imports = [ inputs.den.flakeOutputs.checks ];

  flake.formatter = lib.genAttrs systems (system: (treefmtFor system).wrapper);

  den.aspects.formatting.checks = { pkgs, ... }: {
    formatting = (treefmtFor pkgs.stdenv.hostPlatform.system).check;
  };
  den.schema.flake-system.includes = [ den.aspects.formatting ];
}
