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
    pkgs:
    inputs.treefmt-nix.lib.evalModule pkgs {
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
  src = lib.fileset.toSource {
    inherit root;
    fileset =
      lib.fileset.fileFilter (
        file:
        file.type == "regular"
        && lib.any file.hasExt [
          "nix"
          "py"
          "pyi"
          "sh"
          "bash"
        ]
      ) root
      |> (fs: lib.fileset.difference fs (root + "/.tack"));
  };
in
{
  options.flake.formatter = lib.mkOption {
    default = { };
    type = lib.types.lazyAttrsOf lib.types.package;
  };

  config = {
    flake.formatter = lib.genAttrs config.den.systems (
      system: (treefmtFor inputs.nixpkgs.legacyPackages.${system}).config.build.wrapper
    );

    den.aspects.formatting.checks = { pkgs, ... }: {
      formatting = (treefmtFor pkgs).config.build.check src;
    };
    den.schema.flake-system.includes = [ den.aspects.formatting ];
  };
}
