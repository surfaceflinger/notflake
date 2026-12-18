{
  config,
  den,
  inputs,
  lib,
  root,
  ...
}:
let
  treefmtFor =
    system:
    inputs.treefmt-nix.lib.evalModule (import inputs.nixpkgs { inherit system; }) {
      projectRootFile = "default.nix";
      programs = {
        nixfmt = {
          enable = true;
          strict = true;
        };
        deadnix.enable = true;
        statix.enable = true;
        ruff-format.enable = true;
        shellcheck.enable = true;
      };
      settings.excludes = [ ".tack/**" ];
    };
  src = builtins.path {
    path = root;
    filter = path: _: builtins.baseNameOf path != ".git";
  };
in
{
  imports = [ inputs.den.flakeOutputs.checks ];

  flake.formatter = lib.genAttrs config.den.systems (
    system: (treefmtFor system).config.build.wrapper
  );

  den.aspects.formatting.checks = { pkgs, ... }: {
    formatting = (treefmtFor pkgs.stdenv.hostPlatform.system).config.build.check src;
  };
  den.schema.flake-system.includes = [ den.aspects.formatting ];
}
