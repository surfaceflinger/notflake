final: _prev:
let
  entries = builtins.readDir ./packages;
  names = builtins.filter (name: entries.${name} == "directory") (builtins.attrNames entries);
in
builtins.listToAttrs (
  map (name: {
    inherit name;
    value = final.callPackage (./packages + "/${name}") { };
  }) names
)
