{
  den,
  inputs,
  root,
  ...
}:
{
  imports = [ inputs.den.flakeOutputs.packages ];

  den.aspects.packages.packages =
    { pkgs, ... }:
    let
      inherit (pkgs) lib;
      base16 = inputs.stylix.inputs.base16.lib { inherit pkgs lib; };
      colors = base16.mkSchemeAttrs "${pkgs.base16-schemes}/share/themes/default-dark.yaml";
      scope = lib.makeScope pkgs.newScope (
        self:
        {
          inherit colors inputs;
        }
        // (
          builtins.readDir (root + "/packages")
          |> lib.filterAttrs (_: type: type == "directory")
          |> builtins.mapAttrs (name: _: self.callPackage (root + "/packages/${name}") { })
        )
      );
    in
    builtins.removeAttrs (scope.packages scope) [
      "colors"
      "inputs"
    ];
  den.schema.flake-system.includes = [ den.aspects.packages ];
}
