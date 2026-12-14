{
  den,
  inputs,
  lib,
  ...
}:
{
  imports = [ inputs.den.flakeModule ];

  den.default.includes = [
    den.batteries.flake-scope
    den.batteries.hostname
  ];

  den.schema.user.classes = lib.mkDefault [ "homeManager" ];

  den.schema.host = {
    config = {
      instantiate =
        args:
        inputs.nixpkgs.lib.nixosSystem (
          args
          // {
            specialArgs = (args.specialArgs or { }) // {
              inherit inputs;
            };
          }
        );

      includes = [
        den.batteries.mutual-provider
        den.aspects.core
        den.aspects.nixpkgs
      ];
    };
  };
}
