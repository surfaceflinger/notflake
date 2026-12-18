{
  jaq,
  lib,
  remoteSources,
  runCommandLocal,
  ...
}:
let
  datasourceUid = "skogsduva-prometheus";

  # resolve grafana.com prometheus placeholders and strip import metadata for file provisioning
  placeholder = ''"^[$][{](?i:ds_prometheus|datasource)[}]$"'';
  datasourceVariable = ''"^(?i:ds_prometheus|datasource)$"'';

  normalize = ''
    walk(
      if type == "object" and (.datasource | type) == "string" and (.datasource | test(${placeholder}))
      then .datasource = { type: "prometheus", uid: $ds }
      else . end
    )
    | walk(
        if type == "object" and (.uid | type) == "string" and (.uid | test(${placeholder}))
        then .uid = $ds
        else . end
      )
    | if (.templating.list | type) == "array" then
        .templating.list |= map(select((.type == "datasource" and (.name | test(${datasourceVariable}))) | not))
      else . end
    | del(.__inputs, .__requires, .id, .version)
    | .uid = $uid
    | if [.. | strings | select(test("[$][{][Dd][Ss]_"))] | length > 0
      then error("unresolved datasource placeholder, map it in the placeholder list")
      else . end
    | select((.title | type) == "string" and .title != "" and (.panels | type) == "array")
  '';

  remote = lib.mapAttrsToList (uid: src: { inherit uid src; }) remoteSources;

  localDashboard = name: {
    uid = lib.removeSuffix ".yaml" (lib.removeSuffix ".yml" name);
    src = ./dashboards + "/${name}";
  };

  local =
    builtins.readDir ./dashboards
    |> lib.filterAttrs (
      name: type: type == "regular" && (lib.hasSuffix ".yaml" name || lib.hasSuffix ".yml" name)
    )
    |> builtins.attrNames
    |> map localDashboard;

  dashboards = remote ++ local;
in
runCommandLocal "grafana-dashboards"
  {
    nativeBuildInputs = [ jaq ];
    passthru.datasourceUid = datasourceUid;
  }
  ''
    mkdir $out
    ${lib.concatMapStringsSep "\n" (dashboard: ''
      jaq --from yaml '.' ${dashboard.src} \
        | jaq --arg uid '${dashboard.uid}' --arg ds '${datasourceUid}' -e '${normalize}' \
        > $out/${dashboard.uid}.json
    '') dashboards}
  ''
