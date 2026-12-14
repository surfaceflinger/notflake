{ host, pathsFile }:
let
  n = import ../default.nix;
  system = n.nixosConfigurations.${host};
  inherit (system) lib;

  paths = builtins.fromJSON (builtins.readFile pathsFile);
  project = builtins.baseNameOf (toString ../.);
  isLocal =
    definition:
    definition.file == "<unknown-file>" || builtins.match ".*-${project}/.*" definition.file != null;
  eq =
    a: b:
    let
      result = builtins.tryEval (a == b);
    in
    result.success && result.value;

  render =
    value:
    if value == null then
      "null"
    else if builtins.isBool value then
      (if value then "true" else "false")
    else if builtins.isString value || builtins.isInt value || builtins.isFloat value then
      value
    else
      "<${builtins.typeOf value}>";

  check =
    path:
    let
      option = lib.attrByPath path null system.options;
      definitions =
        if builtins.isAttrs option && option ? definitionsWithLocations then
          option.definitionsWithLocations
        else
          [ ];
      local = builtins.filter isLocal definitions;
      upstream = builtins.filter (definition: !(isLocal definition)) definitions;
      value = option.value or null;
      allDefinitionsMatch = builtins.all (definition: eq value definition.value) definitions;
      redundant = local != [ ] && upstream != [ ] && allDefinitionsMatch;
    in
    lib.optional redundant {
      path = builtins.concatStringsSep "." path;
      value = render value;
    };
in
builtins.concatMap check paths
