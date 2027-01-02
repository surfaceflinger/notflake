{
  den,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.den.flakeModule
    inputs.den.flakeModules.strict
    inputs.den.flakeOutputs.nixosConfigurations
  ];

  den.default.includes = [
    den.batteries.flake-scope
    den.batteries.hostname
  ];

  den.schema.user = {
    classes = lib.mkDefault [ "homeManager" ];
    includes = [
      den.aspects.user
      den.batteries.define-user
      den.batteries.host-aspects
    ];
  };

  den.aspects.nixpkgs.nixos.nixpkgs.config.allowUnfree = true;

  den.schema.host.includes = [
    den.aspects.core
    den.aspects.nixpkgs
    den.batteries.user-aspects
  ];
}
