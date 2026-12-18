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

  den.schema.user = {
    classes = lib.mkDefault [ "homeManager" ];
    includes = [ den.aspects.user ];
  };

  den.schema.host.includes = [
    den.aspects.core
    den.aspects.nixpkgs
  ];
}
