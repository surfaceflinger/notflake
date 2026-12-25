{ lib, options, ... }:
let
  rootPrefix = toString ../. + "/";

  # den assigns synthetic "<class>@<aspect>" locations to aspect modules
  isLocal =
    definition:
    let
      file = definition.file or "";
    in
    file == "<unknown-file>" || builtins.match "[^/]+@.*" file != null || lib.hasPrefix rootPrefix file;

  render =
    value:
    if value == null then
      "null"
    else if builtins.isBool value then
      (if value then "true" else "false")
    else if builtins.isString value || builtins.isInt value || builtins.isFloat value then
      toString value
    else
      "<${builtins.typeOf value}>";

  check =
    option:
    let
      definitions = option.definitionsWithLocations;
      local = builtins.filter isLocal definitions;
      upstream = builtins.filter (definition: !(isLocal definition)) definitions;
      shared = builtins.tryEval (
        # defaults of disabled modules can depend on unset options
        option.highestPrio < (lib.mkOptionDefault null).priority && local != [ ] && upstream != [ ]
      );
      children =
        if option.type.name == "submodule" then
          option.valueMeta.configuration.options
        else if
          lib.elem option.type.name [
            "attrsOf"
            "lazyAttrsOf"
          ]
          && option.type.nestedTypes.elemType.name == "submodule"
        then
          let
            names = defs: lib.mergeAttrsList (lib.getValues defs);
            common = builtins.intersectAttrs (names local) (names upstream);
          in
          lib.modules.mapAttrsOfSubmodule (_: { opt, ... }: opt) option |> builtins.intersectAttrs common
        else
          { };
      nested = lib.collect lib.isOption children |> builtins.concatMap check;
      redundant = builtins.tryEval (
        builtins.all (definition: option.value == definition.value) definitions
      );
    in
    if !shared.value then
      [ ]
    else if nested != [ ] then
      nested
    else
      # freeform settings can match without any declared child options
      lib.optional redundant.value {
        path = lib.showOption option.loc;
        value = render option.value;
        local = lib.unique (map (definition: definition.file) local);
        upstream = lib.unique (map (definition: definition.file) upstream);
      };
in
lib.collect lib.isOption options |> builtins.concatMap check
